import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_athlete_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_round_dtos.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_score_dto.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_ranking_view.dart';

/// Arena Fantasy: a configuração por campeonato (`fantasy/{idDocCampeonato}`),
/// as rodadas, o participante, a escalação e os atletas elegíveis.
class FantasyDataSource {
  final FirebaseFirestore _firestore;

  FantasyDataSource(this._firestore);

  static const String _logName = 'FantasyDataSource';

  DocumentReference<Map<String, dynamic>> _doc(String championshipDocId) =>
      _firestore.collection(FantasyConfigDTO.collection).doc(championshipDocId);

  DocumentReference<Map<String, dynamic>> _round(String fantasyId, int round) =>
      _doc(fantasyId).collection('rodadas').doc('$round');

  /// Configuração do [championship] (sem o doc = desligado com os padrões).
  Stream<Either<Failure, FantasyConfigDTO>> watchConfig(ChampionshipDTO championship) {
    return _doc(championship.id).snapshots().toEither(
          (doc) => FantasyConfigDTO.fromMap(doc.id, doc.data(), championship: championship),
          fallbackMessage: 'Não foi possível carregar o Arena Fantasy.',
          logName: _logName,
        );
  }

  /// Configuração pelo id do doc (link `/fantasy/<id>`), com as cópias do
  /// campeonato gravadas nela; nula = sem o doc.
  Future<Either<Failure, FantasyConfigDTO?>> getConfig(String championshipDocId) async {
    try {
      final doc = await _doc(championshipDocId).get();
      return Right(doc.exists ? FantasyConfigDTO.fromMap(doc.id, doc.data()) : null);
    } catch (e) {
      AppLogger.e('getConfig $championshipDocId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar o Arena Fantasy.'));
    }
  }

  /// Fantasy da temporada [season], ativos e desligados (selo, menu e home
  /// separam os ativos dos encerrados; um doc por campeonato, poucos).
  Stream<Either<Failure, List<FantasyConfigDTO>>> watchSeason(String season) {
    return _firestore
        .collection(FantasyConfigDTO.collection)
        .where('temporada', isEqualTo: season)
        .snapshots()
        .toEither(
          (snapshot) => [for (final doc in snapshot.docs) FantasyConfigDTO.fromMap(doc.id, doc.data())],
          fallbackMessage: 'Não foi possível carregar o Arena Fantasy.',
          logName: _logName,
        );
  }

  /// Admin grava a chave, os parâmetros e as cópias do campeonato.
  Future<Either<Failure, void>> saveConfig(FantasyConfigDTO config) async {
    try {
      await _doc(config.championshipDocId).set(
        {
          ...config.toAdminMap(),
          // Sem tabela própria: a padrão (apaga a que existia).
          if (config.scoringTable == null) 'pontuacao': FieldValue.delete(),
          'atualizadoEm': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveConfig ${config.championshipDocId}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível salvar o Arena Fantasy.'));
    }
  }

  /// Rodada [round] (nula = ainda não existe).
  Stream<Either<Failure, FantasyRoundDTO?>> watchRound(String fantasyId, int round) {
    return _round(fantasyId, round).snapshots().toEither(
          (doc) => doc.exists ? FantasyRoundDTO.fromMap(doc.id, doc.data()) : null,
          fallbackMessage: 'Não foi possível carregar a rodada.',
          logName: _logName,
        );
  }

  /// Participação da conta [uid] (nula = ainda não entrou).
  Stream<Either<Failure, FantasyParticipantDTO?>> watchParticipant(String fantasyId, String uid) {
    return _doc(fantasyId).collection('participantes').doc(uid).snapshots().toEither(
          (doc) => doc.exists ? FantasyParticipantDTO.fromMap(doc.id, doc.data() ?? const {}) : null,
          fallbackMessage: 'Não foi possível carregar a sua participação.',
          logName: _logName,
        );
  }

  /// Entra no Fantasy a partir da rodada atual [currentRound] (sem pontos
  /// retroativos).
  Future<Either<Failure, void>> join(
    String fantasyId, {
    required String uid,
    required String name,
    required String photoUrl,
    required int currentRound,
  }) async {
    try {
      await _doc(fantasyId).collection('participantes').doc(uid).set({
        'uid': uid,
        'nome': name,
        'urlImagem': photoUrl,
        'entrouEm': FieldValue.serverTimestamp(),
        'rodadaInicial': currentRound,
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('join $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível entrar no Arena Fantasy.'));
    }
  }

  /// Escalação da conta [uid] na rodada [round] (nula = ainda não montou).
  Stream<Either<Failure, FantasyLineupDTO?>> watchLineup(String fantasyId, int round, String uid) {
    return _round(fantasyId, round).collection('escalacoes').doc(uid).snapshots().toEither(
          (doc) => doc.exists ? FantasyLineupDTO.fromMap(doc.id, doc.data() ?? const {}) : null,
          fallbackMessage: 'Não foi possível carregar a sua escalação.',
          logName: _logName,
        );
  }

  /// Grava a escalação (as regras conferem prazo, vagas e inscrições).
  Future<Either<Failure, void>> saveLineup(String fantasyId, int round, FantasyLineupDTO lineup) async {
    try {
      await _round(fantasyId, round).collection('escalacoes').doc(lineup.uid).set(
        {...lineup.toOwnerMap(), 'atualizadoEm': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveLineup $fantasyId/$round', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível salvar a escalação.'));
    }
  }

  /// Atletas inscritos na competição: a consulta ordenada pelos gols da
  /// inscrição só traz quem tem a chave `inscricoes.c<id>` (índice automático,
  /// o mesmo do ranking por competição); fica quem tem time e posição.
  Future<Either<Failure, List<FantasyAthleteDTO>>> getEligibleAthletes(FantasyConfigDTO config) async {
    try {
      final key = PlayerEnrollment.keyOf(config.championshipId);
      final snapshot = await _firestore
          .collection(SeasonCollection.name('jogadores', config.season.isEmpty ? null : config.season))
          .orderBy('${PlayerEnrollment.field}.$key.nGols', descending: true)
          .get();
      final athletes = [
        for (final doc in snapshot.docs) FantasyAthleteDTO.of(PlayerDTO.fromFirestore(doc), config.championshipId),
      ].whereType<FantasyAthleteDTO>().toList();
      return Right(athletes);
    } catch (e) {
      AppLogger.e('getEligibleAthletes ${config.championshipDocId}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar os atletas.'));
    }
  }

  static const int rankingLimit = FantasyRankingView.rankingLimit;

  /// Ranking da rodada [round]: as escalações por `pontos` (top 50).
  Future<Either<Failure, List<FantasyRankingEntry>>> getRoundRanking(String fantasyId, int round) =>
      _ranking(_round(fantasyId, round).collection('escalacoes'), 'getRoundRanking $fantasyId/$round');

  /// Ranking geral: os participantes por `pontos` (top 50).
  Future<Either<Failure, List<FantasyRankingEntry>>> getOverallRanking(String fantasyId) =>
      _ranking(_doc(fantasyId).collection('participantes'), 'getOverallRanking $fantasyId');

  Future<Either<Failure, List<FantasyRankingEntry>>> _ranking(
    CollectionReference<Map<String, dynamic>> collection,
    String log,
  ) async {
    try {
      final snapshot = await collection.orderBy('pontos', descending: true).limit(rankingLimit).get();
      return Right([for (final doc in snapshot.docs) FantasyRankingEntry.fromMap(doc.id, doc.data())]);
    } catch (e) {
      AppLogger.e(log, name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar o ranking.'));
    }
  }

  /// Quantos têm mais que [points] na rodada [round] (nula = no geral):
  /// `count()`, uma leitura a cada mil.
  Future<Either<Failure, int>> countAbove(String fantasyId, double points, {int? round}) async {
    try {
      final collection = round == null
          ? _doc(fantasyId).collection('participantes')
          : _round(fantasyId, round).collection('escalacoes');
      final result = await collection.where('pontos', isGreaterThan: points).count().get();
      return Right(result.count ?? 0);
    } catch (e) {
      AppLogger.e('countAbove $fantasyId/$round', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível calcular a posição.'));
    }
  }

  /// Todas as rodadas do Fantasy (poucas).
  Future<Either<Failure, List<FantasyRoundDTO>>> getRounds(String fantasyId) async {
    try {
      final snapshot = await _doc(fantasyId).collection('rodadas').get();
      final rounds = [for (final doc in snapshot.docs) FantasyRoundDTO.fromMap(doc.id, doc.data())]
        ..sort((a, b) => a.number.compareTo(b.number));
      return Right(rounds);
    } catch (e) {
      AppLogger.e('getRounds $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar as rodadas.'));
    }
  }

  /// Escalação da conta [uid] na rodada [round] (uma leitura; nula = não jogou).
  Future<Either<Failure, FantasyLineupDTO?>> getLineup(String fantasyId, int round, String uid) async {
    try {
      final doc = await _round(fantasyId, round).collection('escalacoes').doc(uid).get();
      return Right(doc.exists ? FantasyLineupDTO.fromMap(doc.id, doc.data() ?? const {}) : null);
    } catch (e) {
      AppLogger.e('getLineup $fantasyId/$round', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar a escalação.'));
    }
  }

  /// Rodadas ao vivo (painel do admin; poucos docs).
  Stream<Either<Failure, List<FantasyRoundDTO>>> watchRounds(String fantasyId) {
    return _doc(fantasyId).collection('rodadas').snapshots().toEither(
          (snapshot) => [for (final doc in snapshot.docs) FantasyRoundDTO.fromMap(doc.id, doc.data())]
            ..sort((a, b) => b.number.compareTo(a.number)),
          fallbackMessage: 'Não foi possível carregar as rodadas.',
          logName: _logName,
        );
  }

  static const int participantsPage = 30;

  /// Participantes do mais recente ao mais antigo, 30 por vez (depois de
  /// [before], a hora de entrada do último da página anterior).
  Future<Either<Failure, List<FantasyParticipantDTO>>> getParticipants(String fantasyId, {DateTime? before}) async {
    try {
      var query = _doc(fantasyId).collection('participantes').orderBy('entrouEm', descending: true);
      if (before != null) query = query.startAfter([Timestamp.fromDate(before)]);
      final snapshot = await query.limit(participantsPage).get();
      return Right([for (final doc in snapshot.docs) FantasyParticipantDTO.fromMap(doc.id, doc.data())]);
    } catch (e) {
      AppLogger.e('getParticipants $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar os participantes.'));
    }
  }

  /// Admin: "Reapurar rodadas" (as functions apuram de novo as fechadas).
  Future<Either<Failure, void>> requestRescore(String fantasyId) async {
    try {
      await _doc(fantasyId).set(
        {'reapurarEm': FieldValue.serverTimestamp(), 'atualizadoEm': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
      return const Right(null);
    } catch (e) {
      AppLogger.e('requestRescore $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível pedir a reapuração.'));
    }
  }

  /// "Abrir/Fechar rodada" do admin: as functions aplicam (`acaoRodada`).
  /// [deadline] é o novo prazo ao reabrir.
  Future<Either<Failure, void>> requestRoundAction(String fantasyId, int round,
      {required bool open, DateTime? deadline}) async {
    try {
      await _doc(fantasyId).update({
        'acaoRodada': {
          'numero': round,
          'acao': open ? 'abrir' : 'fechar',
          'em': FieldValue.serverTimestamp(),
          if (open && deadline != null) 'prazo': Timestamp.fromDate(deadline),
        },
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('requestRoundAction $fantasyId/$round', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível mudar a rodada.'));
    }
  }

  /// "Zerar pontos de times": as functions tiram os pontos dos atletas dos
  /// times [teamIds] (1 a 10) em todas as rodadas (`zerarTimes`).
  Future<Either<Failure, void>> requestTeamsReset(String fantasyId, List<String> teamIds) async {
    try {
      await _doc(fantasyId).update({
        'zerarTimes': {'ids': teamIds, 'em': FieldValue.serverTimestamp()},
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('requestTeamsReset $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível pedir para zerar os times.'));
    }
  }

  /// "Zerar pontuações (testes)": as functions zeram os pontos do Fantasy.
  Future<Either<Failure, void>> requestReset(String fantasyId) async {
    try {
      await _doc(fantasyId).set(
        {'zerarEm': FieldValue.serverTimestamp(), 'atualizadoEm': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
      return const Right(null);
    } catch (e) {
      AppLogger.e('requestReset $fantasyId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível pedir para zerar as pontuações.'));
    }
  }

  /// "Craques da rodada": os atletas que mais pontuaram na rodada [round]
  /// (auditoria das functions por `total`; índice automático).
  Future<Either<Failure, List<FantasyAthleteScoreDTO>>> getTopAthletes(String fantasyId, int round,
      {int limit = 20}) async {
    try {
      final snapshot =
          await _round(fantasyId, round).collection('atletas').orderBy('total', descending: true).limit(limit).get();
      return Right([for (final doc in snapshot.docs) FantasyAthleteScoreDTO.fromMap(doc.id, doc.data())]);
    } catch (e) {
      AppLogger.e('getTopAthletes $fantasyId/$round', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar os craques da rodada.'));
    }
  }

  /// Pontuação auditada do atleta na rodada (nula = ainda sem apuração).
  Future<Either<Failure, FantasyAthleteScoreDTO?>> getAthleteScore(
      String fantasyId, int round, String athleteId) async {
    try {
      final doc = await _round(fantasyId, round).collection('atletas').doc(athleteId).get();
      return Right(doc.exists ? FantasyAthleteScoreDTO.fromMap(doc.id, doc.data() ?? const {}) : null);
    } catch (e) {
      AppLogger.e('getAthleteScore $fantasyId/$round/$athleteId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar a pontuação.'));
    }
  }
}
