import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/firebase/test_content.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_craque.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';

class MatchesDataSource {
  final FirebaseFirestore _firestore;

  MatchesDataSource(this._firestore);

  static const String _logName = 'MatchesDataSource';
  static const String _saveFallback = 'Não foi possível salvar a partida.';

  CollectionReference<Map<String, dynamic>> _matches(String? season) =>
      _firestore.collection(SeasonCollection.name('partidas', season));

  /// Partidas da temporada, das mais recentes para as mais antigas. Com
  /// [region], só as daquela região (filtro no servidor: cada doc lido é
  /// cobrado); sem ela, todas (admin/manutenção). O filtro por campeonato/dia
  /// é feito no UseCase.
  /// Partidas da temporada. Com [championshipId] (> 0), todas as da
  /// competição, de qualquer região (a intermunicipal tem partidas entre times
  /// de outras regiões, sem a região escolhida no `idsRegioes`); senão, as da
  /// [region] (também as entre regiões com time desta).
  Stream<Either<Failure, List<MatchDTO>>> watchMatches({String? season, String? region, int? championshipId}) {
    final byChampionship = championshipId != null && championshipId > 0;
    Query<Map<String, dynamic>> query = _matches(season);
    if (byChampionship) {
      // Sem orderBy: igualdade num campo só não pede índice composto por
      // coleção de temporada; a ordem (mais recentes primeiro) é feita aqui.
      query = query.where('id_campeonato', isEqualTo: championshipId);
    } else {
      if (region != null && region.isNotEmpty) {
        query = RegionRegistry.whereRegionOrIn(query, region, listField: MatchDTO.regionIdsField);
      }
      query = query.orderBy('dataRegistro', descending: true);
    }
    return query.snapshots().toEither(
      (snapshot) {
        // Partida de teste: só o admin vê.
        final matches = snapshot.docs.map(MatchDTO.fromFirestore).where((m) => TestContent.allows(m.isTest)).toList();
        if (byChampionship) matches.sort(newestFirst);
        return matches;
      },
      fallbackMessage: 'Não foi possível carregar as partidas.',
      logName: _logName,
    );
  }

  /// Mais recente pelo `dataRegistro` primeiro (o `orderBy` da consulta por região).
  static int newestFirst(MatchDTO a, MatchDTO b) {
    final ta = a.registeredAt, tb = b.registeredAt;
    if (ta == null || tb == null) return ta == null ? (tb == null ? 0 : 1) : -1;
    return tb.compareTo(ta);
  }

  /// Uma partida ao vivo (tela de detalhes); null se o doc foi apagado.
  Stream<Either<Failure, MatchDTO?>> watchMatch({required String matchId, String? season}) {
    return _matches(season).doc(matchId).snapshots().toEither(
      (doc) {
        if (!doc.exists) return null;
        final match = MatchDTO.fromFirestore(doc);
        return TestContent.allows(match.isTest) ? match : null;
      },
      fallbackMessage: 'Não foi possível carregar a partida.',
      logName: _logName,
    );
  }

  /// Gravação na fila do Firestore (sem conexão): a partida sai quando a rede voltar.
  static const String queuedCode = 'queued-offline';
  static const Duration offlineTimeout = Duration(seconds: 8);

  /// Cria a partida com `id_partida` = id do documento e `dataRegistro` do
  /// servidor, numa escrita só (o app antigo fazia `add()` + `set()`).
  Future<Either<Failure, void>> createMatch(MatchDTO match, {String? season}) async {
    try {
      final ref = _matches(season).doc();
      // Offline o `set` só termina quando o servidor confirma: depois do
      // [offlineTimeout] a gravação segue na fila do Firestore e o formulário
      // é liberado (`queuedCode`), em vez de girar para sempre.
      await ref.set({
        ...match.copyWith(id: ref.id).toMap(),
        'dataRegistro': FieldValue.serverTimestamp(),
      }).timeout(offlineTimeout);
      return const Right(null);
    } on TimeoutException {
      AppLogger.d('createMatch na fila (sem conexão)', name: _logName);
      return Left(ErrorWithMessage('Partida salva no aparelho', code: queuedCode));
    } catch (e) {
      AppLogger.e('createMatch', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível cadastrar a partida.'));
    }
  }

  Future<Either<Failure, void>> updateScore({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? season,
  }) =>
      _update(matchId, {'golTimeCasa': homeGoals, 'golTimeFora': awayGoals}, season: season);

  /// Lista de gols da partida (autor/assistência) e o placar contado dela.
  Future<Either<Failure, void>> updateGoals({
    required String matchId,
    required List<MatchGoal> goals,
    String? season,
  }) =>
      _update(matchId, goalsFields(goals), season: season);

  /// Campos gravados com a lista: os gols e o placar (contagem de cada lado).
  static Map<String, dynamic> goalsFields(List<MatchGoal> goals) => {
        MatchDTO.goalsField: [for (final g in goals) g.toMap()],
        'golTimeCasa': goals.where((g) => g.side == MatchSide.home).length,
        'golTimeFora': goals.where((g) => g.side == MatchSide.away).length,
      };

  /// Um gol a mais (card de gol): entra na lista, com o placar escolhido.
  Future<Either<Failure, void>> appendGoal({
    required String matchId,
    required MatchGoal goal,
    required int homeGoals,
    required int awayGoals,
    String? season,
  }) =>
      _update(
        matchId,
        {
          MatchDTO.goalsField: FieldValue.arrayUnion([goal.toMap()]),
          'golTimeCasa': homeGoals,
          'golTimeFora': awayGoals,
        },
        season: season,
      );

  /// Súmula: cartões, escalação (com a confirmação, as vagas e as
  /// formações [formations]), árbitro, observações e
  /// os dados do jogo (data, horário, duração, local), numa gravação.
  /// [lineupConfirmed]: grava `escalacaoConfirmada` (com a hora do servidor
  /// quando [stampConfirmation], a 1ª confirmação); falso apaga os dois campos.
  Future<Either<Failure, void>> updateReport({
    required String matchId,
    required List<MatchBooking> bookings,
    List<MatchSubstitution> substitutions = const [],
    List<MatchMissedPenalty> missedPenalties = const [],
    required MatchLineup lineup,
    bool lineupConfirmed = false,
    bool stampConfirmation = false,
    Map<MatchSide, String> formations = const {},
    required String referee,
    required String notes,
    required String date,
    required String time,
    required int durationMinutes,
    required String venue,
    String? season,
  }) =>
      _update(
        matchId,
        {
          MatchDTO.bookingsField: [for (final b in bookings) b.toMap()],
          MatchDTO.substitutionsField: [for (final s in substitutions) s.toMap()],
          MatchDTO.missedPenaltiesField: [for (final p in missedPenalties) p.toMap()],
          MatchDTO.lineupField: lineup.toMap(),
          if (lineupConfirmed) ...{
            MatchDTO.lineupConfirmedField: true,
            if (stampConfirmation) MatchDTO.lineupConfirmedAtField: FieldValue.serverTimestamp(),
          } else ...{
            MatchDTO.lineupConfirmedField: FieldValue.delete(),
            MatchDTO.lineupConfirmedAtField: FieldValue.delete(),
          },
          // Formação por time (`formacoes`); sem nenhuma = Livre nos dois.
          MatchDTO.formationsField: formations.isEmpty ? FieldValue.delete() : MatchDTO.formationsMap(formations),
          'arbitro': referee.trim(),
          'observacoes': notes.trim(),
          'data': date,
          'horario': time,
          'duracao': durationMinutes,
          'local': venue.trim(),
        },
        season: season,
      );

  /// "Editar partida": só data, horário, duração, local, o link da transmissão
  /// e, no amistoso, a região do jogo.
  Future<Either<Failure, void>> updateMatchInfo({
    required String matchId,
    required String date,
    required String time,
    required int durationMinutes,
    required String venue,
    MatchRound? round,
    bool writeRound = false,
    int? matchday,
    bool writeMatchday = false,
    bool? manualStart,
    String? streamUrl,
    String? region,
    List<String>? regionIds,
    String? season,
  }) =>
      _update(
        matchId,
        {
          'data': date,
          'horario': time,
          'duracao': durationMinutes,
          'local': venue,
          if (writeRound) ...roundFields(round),
          if (writeMatchday) MatchDTO.matchdayField: matchday ?? FieldValue.delete(),
          // Início automático: true = desligado; ligado apaga o campo.
          if (manualStart != null) MatchDTO.manualStartField: manualStart ? true : FieldValue.delete(),
          // Transmissão do YouTube: vazio apaga o campo.
          if (streamUrl != null) MatchDTO.streamField: streamUrl.isEmpty ? FieldValue.delete() : streamUrl,
          // Região do jogo do amistoso: o local + as regiões em que aparece.
          if (region != null && region.isNotEmpty) ...RegionRegistry.fieldsFor(region),
          if (regionIds != null)
            MatchDTO.regionIdsField: regionIds.isEmpty ? FieldValue.delete() : regionIds,
        },
        season: season,
      );

  /// Partidas por lote do "Editar várias": as regras do organizador fazem um
  /// `get` por partida e o lote aceita no máximo 20.
  static const int bulkChunk = 10;

  /// "Editar várias partidas": [changes] por id, gravadas em lotes de
  /// [bulkChunk] (cada lote é tudo ou nada). Os mesmos campos do
  /// [updateMatchInfo]; rodada 0 e início automático ligado apagam o campo.
  Future<Either<Failure, void>> bulkUpdateMatchInfo(Map<String, BulkMatchChange> changes, {String? season}) async {
    final entries = changes.entries.where((e) => !e.value.isEmpty).toList();
    try {
      for (var start = 0; start < entries.length; start += bulkChunk) {
        final batch = _firestore.batch();
        for (final entry in entries.skip(start).take(bulkChunk)) {
          batch.update(_matches(season).doc(entry.key), bulkFields(entry.value));
        }
        await batch.commit();
      }
      return const Right(null);
    } catch (e) {
      AppLogger.e('bulkUpdateMatchInfo n=${entries.length}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Campos do `update` de uma partida na edição em lote.
  static Map<String, Object> bulkFields(BulkMatchChange change) => {
        if (change.date != null) 'data': change.date!,
        if (change.time != null) 'horario': change.time!,
        if (change.durationMinutes != null) 'duracao': change.durationMinutes!,
        if (change.venue != null) 'local': change.venue!,
        if (change.matchday != null)
          MatchDTO.matchdayField: change.matchday! > 0 ? change.matchday! : FieldValue.delete(),
        if (change.manualStart != null) MatchDTO.manualStartField: change.manualStart! ? true : FieldValue.delete(),
      };

  /// Campos da fase no `update`: os da fase escolhida e os da outra apagados
  /// (nula = sem fase, apaga os quatro).
  static Map<String, Object> roundFields(MatchRound? round) {
    final delete = FieldValue.delete();
    return {
      MatchRound.groupIdField: delete,
      MatchRound.groupNameField: delete,
      MatchRound.outsideGroupsField: delete,
      MatchRound.stageField: delete,
      ...?round?.toMap(),
    };
  }

  /// `votacao` continua gravado como string. Abrir ou encerrar sempre tira
  /// a pausa (`votacaoPausada`).
  Future<Either<Failure, void>> setVotingOpen({required String matchId, required bool isOpen, String? season}) =>
      _update(matchId, {'votacao': isOpen.toString(), MatchDTO.votingPausedField: FieldValue.delete()}, season: season);

  /// Pausa ([paused]) ou retoma a votação aberta: `votacaoPausada: true` ou o
  /// campo apagado. `votacao` não muda (nada é apurado nem divulgado).
  Future<Either<Failure, void>> setVotingPaused({required String matchId, required bool paused, String? season}) =>
      _update(matchId, {MatchDTO.votingPausedField: paused ? true : FieldValue.delete()}, season: season);

  /// Craque definido manualmente: o mapa `craque` com a hora do servidor e,
  /// com [closeVoting], `votacao: "false"` na mesma gravação; [craque] nulo
  /// apaga o campo (as functions apuram de novo pelos votos).
  Future<Either<Failure, void>> setBestPlayer({
    required String matchId,
    MatchCraque? craque,
    bool closeVoting = false,
    String? season,
  }) =>
      _update(
        matchId,
        {
          MatchDTO.electedField: craque == null
              ? FieldValue.delete()
              : {...craque.toManualMap(), MatchCraque.setAtField: FieldValue.serverTimestamp()},
          if (craque != null && closeVoting) 'votacao': 'false',
          if (craque != null && closeVoting) MatchDTO.votingPausedField: FieldValue.delete(),
        },
        season: season,
      );

  /// Admin inicia, para no intervalo, começa o 2º tempo ou encerra a partida
  /// na mão (vale mais que o horário). [stampField] recebe a hora do servidor
  /// (relógio de jogo: `inicioEm`, `intervaloEm`, `segundoTempoEm`);
  /// [clearFields] são apagados (reiniciar a partida zera o relógio).
  Future<Either<Failure, void>> setManualStatus({
    required String matchId,
    required MatchManualStatus status,
    String? stampField,
    List<String> clearFields = const [],
    Map<String, Object> fields = const {},
    String? season,
  }) =>
      _update(
        matchId,
        {
          'status': status.key,
          'statusEm': FieldValue.serverTimestamp(),
          if (stampField != null) stampField: FieldValue.serverTimestamp(),
          for (final field in clearFields) field: FieldValue.delete(),
          ...fields,
        },
        season: season,
      );

  /// "Atrasou": grava o novo `horario` e o `horarioOriginal`; com
  /// [resetClock] (iniciada antes da hora) apaga o status e o relógio.
  Future<Either<Failure, void>> delayMatch({
    required String matchId,
    required String newTime,
    required String originalTime,
    required bool resetClock,
    String? season,
  }) =>
      _update(
        matchId,
        {
          'horario': newTime,
          'horarioOriginal': originalTime,
          if (resetClock)
            for (final field in const [
              'status',
              'statusEm',
              'inicioEm',
              'intervaloEm',
              'segundoTempoEm',
              MatchDTO.startOffsetField,
              MatchDTO.secondHalfOffsetField,
            ])
              field: FieldValue.delete(),
        },
        season: season,
      );

  Future<Either<Failure, void>> _update(String matchId, Map<String, dynamic> fields, {String? season}) async {
    try {
      await _matches(season).doc(matchId).update(fields);
      return const Right(null);
    } catch (e) {
      AppLogger.e('update id=$matchId fields=${fields.keys}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  Future<Either<Failure, void>> deleteMatch({required String matchId, String? season}) async {
    try {
      await _matches(season).doc(matchId).delete();
      return const Right(null);
    } catch (e) {
      AppLogger.e('deleteMatch id=$matchId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível excluir a partida.'));
    }
  }

  /// Partidas em que [playerId] foi eleito o craque (troféus do perfil).
  Future<Either<Failure, List<MatchDTO>>> getElectedMatches({required String playerId, String? season}) async {
    try {
      final result = await _matches(season).where('${MatchDTO.electedField}.idJogador', isEqualTo: playerId).get();
      // Partida de teste não vira troféu (nem para o admin).
      return Right(result.docs.map(MatchDTO.fromFirestore).where((m) => !m.isTest).toList());
    } catch (e) {
      AppLogger.e('getElectedMatches id=$playerId', name: 'MatchesDataSource', error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar os troféus.'));
    }
  }

  /// Quantas vezes [playerId] foi o craque na temporada (`count()`, uma leitura).
  Future<Either<Failure, int>> countElectedMatches({required String playerId, String? season}) async {
    try {
      final result =
          await _matches(season).where('${MatchDTO.electedField}.idJogador', isEqualTo: playerId).count().get();
      return Right(result.count ?? 0);
    } catch (e) {
      AppLogger.e('countElectedMatches id=$playerId', name: 'MatchesDataSource', error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar os troféus.'));
    }
  }
}
