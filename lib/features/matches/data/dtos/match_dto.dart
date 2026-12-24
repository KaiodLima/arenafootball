import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_craque.dart';

/// Início/fim marcado na mão pelo admin (`status`); vale mais que o horário.
enum MatchManualStatus {
  none(''),
  live('andamento'),

  /// Intervalo marcado pelo admin: relógio parado entre os tempos.
  halfTime('intervalo'),
  finished('encerrada'),

  /// Atrasou sem horário novo: pausada até o admin iniciar (sem relógio).
  waiting('aguardando');

  final String key;

  const MatchManualStatus(this.key);

  static MatchManualStatus fromKey(String? key) =>
      values.firstWhere((s) => s.key.isNotEmpty && s.key == key, orElse: () => none);
}

/// Documento das coleções `partidas` / `partidas{ano}`.
class MatchDTO extends Equatable {
  /// Campo com as regiões da partida entre regiões (consulta por região).
  static const String regionIdsField = 'idsRegioes';

  /// Campo com os gols da partida (autor e assistência).
  static const String goalsField = 'gols';

  /// Duração de partida sem o campo `duracao` (cadastros antigos).
  static const int defaultDurationMinutes = 90;

  /// Id do documento (gravado também em `id_partida`).
  /// Campo do craque eleito (mapa {nome, idJogador, idTime, votos, percentual}).
  static const String electedField = 'craque';

  final String id;

  /// Nomes dos times (cópia para exibir; o vínculo é pelos ids).
  final String homeTeam;
  final String awayTeam;

  /// `idTimeC` / `idTimeF`: ids dos times; vazios em partidas antigas (antes
  /// da migração), quando vale o nome.
  final String homeTeamId;
  final String awayTeamId;

  /// Data no formato "dd/MM" digitado pelo admin (é texto, não Timestamp).
  final String date;
  final String time;

  /// `horarioOriginal`: o 1º horário cadastrado, gravado quando o admin
  /// atrasa a partida ("Atrasou"); vazio = nunca atrasou.
  final String originalTime;
  final String venue;

  /// `id_campeonato`: número do campeonato da região.
  final int championshipId;

  /// Fase: grupo do campeonato (`idGrupo`/`grupo`) ou mata-mata
  /// (`foraDosGrupos`/`fase`); nula = sem fase (partida antiga).
  final MatchRound? round;

  /// `rodada`: número da rodada da competição (1 em diante); nulo = sem
  /// rodada (amistoso ou partida antiga). Base das rodadas do Arena Fantasy.
  final int? matchday;

  static const matchdayField = 'rodada';

  /// Partida de teste do admin (`teste: true`): só o admin vê, os pushes vão
  /// só para os admins e não conta na classificação nem nos números dos atletas.
  final bool isTest;
  static const testField = 'teste';

  /// `inicioManual` (true): início automático desligado. A partida não fica
  /// AO VIVO pelo horário: espera o admin/organizador tocar em "Iniciar"
  /// (ausente = automático, como sempre). Ver `MatchStart`.
  final bool manualStart;
  static const manualStartField = 'inicioManual';
  final String region;
  final int homeGoals;
  final int awayGoals;

  /// `votacao`: gravado como string "true"/"false".
  final bool isVotingOpen;

  /// `votacaoPausada` (true): votação aberta, mas sem receber votos até o
  /// admin/organizador retomar. Só vale com [isVotingOpen].
  final bool isVotingPaused;
  static const votingPausedField = 'votacaoPausada';
  final String votingTitle;
  final String bestPlayer;

  /// `craque`: eleito pelos votos, gravado pelas functions quando a votação
  /// fecha (id em `jogadores{ano}` e nome); vazio = sem eleito ou antiga.
  final String electedPlayerId;
  final String electedPlayerName;

  /// `craque` inteiro (votos, %, e se foi definido manualmente); nulo = sem
  /// craque. [electedPlayerId]/[electedPlayerName] são cópias dele.
  final MatchCraque? craque;

  /// `quantidadeVotos`: gravado como string.
  final String votesCount;

  /// `dataRegistro`: momento do cadastro (ordenação da lista).
  final DateTime? registeredAt;

  /// `idsRegioes`: regiões dos dois times quando são de regiões diferentes
  /// (campeonato intermunicipal): a partida aparece na aba TABELAS das duas.
  final List<String> regionIds;

  /// `gols`: os gols com autor/assistência (vazio em partidas antigas: o
  /// placar fica só em [homeGoals]/[awayGoals]).
  final List<MatchGoal> goals;

  /// `duracao` em minutos: o fim é o horário + a duração.
  final int durationMinutes;

  /// `status`: iniciada/encerrada na mão pelo admin.
  final MatchManualStatus manualStatus;

  /// Relógio de jogo (hora do servidor das ações do admin): `inicioEm`
  /// (iniciou), `intervaloEm` (intervalo), `segundoTempoEm` (2º tempo) e
  /// `statusEm` (última mudança; início das partidas antigas sem `inicioEm`).
  final DateTime? startedAt;
  final DateTime? halfTimeAt;
  final DateTime? secondHalfAt;
  final DateTime? statusAt;

  /// "Começou há X minutos": minutos já jogados quando o admin tocou em
  /// "Iniciar" (`inicioAjusteMin`) e no "2º tempo" (`segundoTempoAjusteMin`),
  /// 0 a 120. O início efetivo é o horário do toque menos o ajuste
  /// (`MatchClock.effectiveStart`).
  final int startOffsetMinutes;
  final int secondHalfOffsetMinutes;
  static const String startOffsetField = 'inicioAjusteMin';
  static const String secondHalfOffsetField = 'segundoTempoAjusteMin';

  /// Teto do ajuste (o mesmo das regras e das functions).
  static const int maxOffsetMinutes = 120;

  /// Ajuste gravado: inteiro de 0 a [maxOffsetMinutes]; o resto vale 0.
  static int offsetOf(Object? value) {
    final n = value is num ? value.toInt() : 0;
    return n <= 0 ? 0 : (n > maxOffsetMinutes ? maxOffsetMinutes : n);
  }

  /// Súmula: cartões (`cartoes`), escalação (`escalacao`), árbitro
  /// (`arbitro`) e observações (`observacoes`); vazios em partidas sem súmula.
  final List<MatchBooking> bookings;

  /// Substituições da súmula (`substituicoes`).
  final List<MatchSubstitution> substitutions;

  /// Pênaltis perdidos da súmula (`penaltisPerdidos`); o convertido é um gol
  /// com `penalti` na lista [goals].
  final List<MatchMissedPenalty> missedPenalties;
  final MatchLineup lineup;

  /// `escalacaoConfirmada`: o admin/organizador confirmou as escalações na
  /// súmula (o detalhe mostra o campinho). `escalacaoConfirmadaEm`: hora do
  /// servidor da confirmação.
  final bool lineupConfirmed;
  final DateTime? lineupConfirmedAt;

  /// `formacoes` ({casa: '4-3-3', fora: '4-4-2'}): formação escolhida na
  /// súmula por time; lado ausente = Livre (o campinho arruma pela posição).
  final Map<MatchSide, String> formations;
  final String referee;
  final String notes;

  /// `transmissao`: link do vídeo do YouTube da transmissão (normalizado,
  /// `YoutubeLink.normalize`); vazio = sem transmissão. Ver `MatchStream`.
  final String streamUrl;
  static const streamField = 'transmissao';

  const MatchDTO({
    this.id = '',
    required this.homeTeam,
    required this.awayTeam,
    this.homeTeamId = '',
    this.awayTeamId = '',
    this.date = '',
    this.time = '',
    this.originalTime = '',
    this.venue = '',
    this.championshipId = 0,
    this.round,
    this.matchday,
    this.isTest = false,
    this.manualStart = false,
    this.region = '',
    this.homeGoals = 0,
    this.awayGoals = 0,
    this.isVotingOpen = false,
    this.isVotingPaused = false,
    this.votingTitle = '',
    this.bestPlayer = '',
    this.electedPlayerId = '',
    this.electedPlayerName = '',
    this.craque,
    this.votesCount = '',
    this.registeredAt,
    this.regionIds = const [],
    this.goals = const [],
    this.durationMinutes = defaultDurationMinutes,
    this.manualStatus = MatchManualStatus.none,
    this.startedAt,
    this.halfTimeAt,
    this.secondHalfAt,
    this.statusAt,
    this.startOffsetMinutes = 0,
    this.secondHalfOffsetMinutes = 0,
    this.bookings = const [],
    this.substitutions = const [],
    this.missedPenalties = const [],
    this.lineup = const MatchLineup(),
    this.lineupConfirmed = false,
    this.lineupConfirmedAt,
    this.formations = const {},
    this.referee = '',
    this.notes = '',
    this.streamUrl = '',
  });

  static const String bookingsField = 'cartoes';
  static const String lineupField = 'escalacao';
  static const String lineupConfirmedField = 'escalacaoConfirmada';
  static const String lineupConfirmedAtField = 'escalacaoConfirmadaEm';
  static const String formationsField = 'formacoes';

  /// `formacoes` lido: só os lados com código.
  static Map<MatchSide, String> formationsOf(Object? raw) => raw is Map
      ? {
          for (final side in MatchSide.values)
            if ((raw[side.key]?.toString() ?? '').trim().isNotEmpty) side: raw[side.key].toString().trim(),
        }
      : const {};

  /// `formacoes` para gravar ({casa, fora}).
  static Map<String, String> formationsMap(Map<MatchSide, String> formations) =>
      {for (final e in formations.entries) e.key.key: e.value};
  static const String substitutionsField = 'substituicoes';
  static const String missedPenaltiesField = 'penaltisPerdidos';

  static DateTime? _time(Object? value) => value is Timestamp ? value.toDate() : null;

  /// Rodada gravada: inteiro positivo; o resto vira nulo.
  static int? matchdayOf(Object? value) {
    final number = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
    return number != null && number > 0 ? number : null;
  }

  static int _int(Object? value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  // Edição e exclusão sempre pelo id do documento.
  factory MatchDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      MatchDTO._fromData(doc.id, doc.data() ?? const {}, _time);

  /// Hora guardada no cache (milissegundos).
  static DateTime? _cacheTime(Object? value) =>
      value is num ? DateTime.fromMillisecondsSinceEpoch(value.toInt()) : null;

  /// Partida do cache local ([toCache]): região pelo id, com o nome atual.
  factory MatchDTO.fromCache(Map<String, dynamic> json) =>
      MatchDTO._fromData(json['id']?.toString() ?? '', json, _cacheTime);

  factory MatchDTO._fromData(String id, Map<String, dynamic> data, DateTime? Function(Object?) timeOf) {
    return MatchDTO(
      id: id,
      homeTeam: data['timeC']?.toString() ?? '',
      awayTeam: data['timeF']?.toString() ?? '',
      homeTeamId: data['idTimeC']?.toString() ?? '',
      awayTeamId: data['idTimeF']?.toString() ?? '',
      date: data['data']?.toString() ?? '',
      time: data['horario']?.toString() ?? '',
      originalTime: data['horarioOriginal']?.toString() ?? '',
      venue: data['local']?.toString() ?? '',
      championshipId: _int(data['id_campeonato']),
      round: MatchRound.fromMap(data),
      matchday: matchdayOf(data[matchdayField]),
      isTest: data[testField] == true,
      manualStart: data[manualStartField] == true,
      region: RegionRegistry.nameFromDoc(data),
      homeGoals: _int(data['golTimeCasa']),
      awayGoals: _int(data['golTimeFora']),
      isVotingOpen: data['votacao'] == 'true',
      isVotingPaused: data[votingPausedField] == true,
      votingTitle: data['tituloVotacao']?.toString() ?? '',
      bestPlayer: data['melhorJogador']?.toString() ?? '',
      electedPlayerId: (data[electedField] as Map?)?['idJogador']?.toString() ?? '',
      electedPlayerName: (data[electedField] as Map?)?['nome']?.toString() ?? '',
      craque: MatchCraque.fromMap(data[electedField], timeOf),
      votesCount: data['quantidadeVotos']?.toString() ?? '',
      registeredAt: timeOf(data['dataRegistro']),
      regionIds: (data[regionIdsField] as List?)?.map((id) => id.toString()).toList() ?? const [],
      goals: MatchGoal.listFrom(data[goalsField]),
      durationMinutes: _int(data['duracao']) > 0 ? _int(data['duracao']) : defaultDurationMinutes,
      manualStatus: MatchManualStatus.fromKey(data['status']?.toString()),
      startedAt: timeOf(data['inicioEm']),
      halfTimeAt: timeOf(data['intervaloEm']),
      secondHalfAt: timeOf(data['segundoTempoEm']),
      statusAt: timeOf(data['statusEm']),
      startOffsetMinutes: offsetOf(data[startOffsetField]),
      secondHalfOffsetMinutes: offsetOf(data[secondHalfOffsetField]),
      bookings: MatchBooking.listFrom(data[bookingsField]),
      substitutions: MatchSubstitution.listFrom(data[substitutionsField]),
      missedPenalties: MatchMissedPenalty.listFrom(data[missedPenaltiesField]),
      lineup: MatchLineup.fromMap(data[lineupField]),
      lineupConfirmed: data[lineupConfirmedField] == true,
      lineupConfirmedAt: timeOf(data[lineupConfirmedAtField]),
      formations: formationsOf(data[formationsField]),
      referee: data['arbitro']?.toString() ?? '',
      notes: data['observacoes']?.toString() ?? '',
      streamUrl: data[streamField]?.toString().trim() ?? '',
    );
  }

  /// Documento completo. `dataRegistro` só entra quando conhecido (no
  /// cadastro o DataSource grava o horário do servidor).
  Map<String, dynamic> toMap() => {
        'id_partida': id,
        'timeC': homeTeam,
        'timeF': awayTeam,
        'idTimeC': homeTeamId,
        'idTimeF': awayTeamId,
        'data': date,
        'horario': time,
        if (originalTime.isNotEmpty) 'horarioOriginal': originalTime,
        'local': venue,
        'id_campeonato': championshipId,
        ...?round?.toMap(),
        if (matchday != null) matchdayField: matchday!,
        if (isTest) testField: true,
        if (manualStart) manualStartField: true,
        ...RegionRegistry.fieldsFor(region),
        'golTimeCasa': homeGoals,
        'golTimeFora': awayGoals,
        'votacao': isVotingOpen.toString(),
        if (isVotingPaused) votingPausedField: true,
        'tituloVotacao': votingTitle,
        'melhorJogador': bestPlayer,
        'quantidadeVotos': votesCount,
        if (registeredAt != null) 'dataRegistro': Timestamp.fromDate(registeredAt!),
        if (regionIds.isNotEmpty) regionIdsField: regionIds,
        if (goals.isNotEmpty) goalsField: [for (final g in goals) g.toMap()],
        'duracao': durationMinutes,
        if (manualStatus != MatchManualStatus.none) 'status': manualStatus.key,
        if (startOffsetMinutes > 0) startOffsetField: startOffsetMinutes,
        if (secondHalfOffsetMinutes > 0) secondHalfOffsetField: secondHalfOffsetMinutes,
        if (bookings.isNotEmpty) bookingsField: [for (final b in bookings) b.toMap()],
        if (substitutions.isNotEmpty) substitutionsField: [for (final s in substitutions) s.toMap()],
        if (missedPenalties.isNotEmpty) missedPenaltiesField: [for (final p in missedPenalties) p.toMap()],
        if (!lineup.isEmpty) lineupField: lineup.toMap(),
        if (lineupConfirmed) lineupConfirmedField: true,
        if (lineupConfirmed && lineupConfirmedAt != null)
          lineupConfirmedAtField: Timestamp.fromDate(lineupConfirmedAt!),
        if (formations.isNotEmpty) formationsField: formationsMap(formations),
        if (referee.isNotEmpty) 'arbitro': referee,
        if (notes.isNotEmpty) 'observacoes': notes,
        if (streamUrl.isNotEmpty) streamField: streamUrl,
      };

  /// Para o cache local (JSON): os campos do doc com as horas em
  /// milissegundos, o craque eleito e a região pelo id ([fromCache]).
  Map<String, dynamic> toCache() {
    int? ms(DateTime? value) => value?.millisecondsSinceEpoch;
    return {
      ...toMap(),
      'id': id,
      'dataRegistro': ms(registeredAt),
      'inicioEm': ms(startedAt),
      'intervaloEm': ms(halfTimeAt),
      'segundoTempoEm': ms(secondHalfAt),
      'statusEm': ms(statusAt),
      lineupConfirmedAtField: ms(lineupConfirmedAt),
      if (craque != null)
        electedField: craque!.toCache()
      else if (electedPlayerId.isNotEmpty || electedPlayerName.isNotEmpty)
        electedField: {'idJogador': electedPlayerId, 'nome': electedPlayerName},
    };
  }

  MatchDTO copyWith({
    String? id,
    String? homeTeam,
    String? awayTeam,
    String? homeTeamId,
    String? awayTeamId,
    String? date,
    String? time,
    String? originalTime,
    String? venue,
    int? championshipId,
    MatchRound? Function()? round,
    int? Function()? matchday,
    bool? isTest,
    bool? manualStart,
    String? region,
    int? homeGoals,
    int? awayGoals,
    bool? isVotingOpen,
    bool? isVotingPaused,
    String? votingTitle,
    String? bestPlayer,
    MatchCraque? Function()? craque,
    String? votesCount,
    DateTime? registeredAt,
    List<String>? regionIds,
    List<MatchGoal>? goals,
    int? durationMinutes,
    MatchManualStatus? manualStatus,
    DateTime? startedAt,
    DateTime? halfTimeAt,
    DateTime? secondHalfAt,
    DateTime? statusAt,
    int? startOffsetMinutes,
    int? secondHalfOffsetMinutes,
    List<MatchBooking>? bookings,
    List<MatchSubstitution>? substitutions,
    List<MatchMissedPenalty>? missedPenalties,
    MatchLineup? lineup,
    bool? lineupConfirmed,
    DateTime? Function()? lineupConfirmedAt,
    Map<MatchSide, String>? formations,
    String? referee,
    String? notes,
    String? streamUrl,
  }) {
    return MatchDTO(
      id: id ?? this.id,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      homeTeamId: homeTeamId ?? this.homeTeamId,
      awayTeamId: awayTeamId ?? this.awayTeamId,
      date: date ?? this.date,
      time: time ?? this.time,
      originalTime: originalTime ?? this.originalTime,
      venue: venue ?? this.venue,
      championshipId: championshipId ?? this.championshipId,
      round: round != null ? round() : this.round,
      matchday: matchday != null ? matchday() : this.matchday,
      isTest: isTest ?? this.isTest,
      manualStart: manualStart ?? this.manualStart,
      region: region ?? this.region,
      homeGoals: homeGoals ?? this.homeGoals,
      awayGoals: awayGoals ?? this.awayGoals,
      isVotingOpen: isVotingOpen ?? this.isVotingOpen,
      isVotingPaused: isVotingPaused ?? this.isVotingPaused,
      votingTitle: votingTitle ?? this.votingTitle,
      bestPlayer: bestPlayer ?? this.bestPlayer,
      electedPlayerId: craque != null ? (craque()?.playerId ?? '') : electedPlayerId,
      electedPlayerName: craque != null ? (craque()?.playerName ?? '') : electedPlayerName,
      craque: craque != null ? craque() : this.craque,
      votesCount: votesCount ?? this.votesCount,
      registeredAt: registeredAt ?? this.registeredAt,
      regionIds: regionIds ?? this.regionIds,
      goals: goals ?? this.goals,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      manualStatus: manualStatus ?? this.manualStatus,
      startedAt: startedAt ?? this.startedAt,
      halfTimeAt: halfTimeAt ?? this.halfTimeAt,
      secondHalfAt: secondHalfAt ?? this.secondHalfAt,
      statusAt: statusAt ?? this.statusAt,
      startOffsetMinutes: startOffsetMinutes ?? this.startOffsetMinutes,
      secondHalfOffsetMinutes: secondHalfOffsetMinutes ?? this.secondHalfOffsetMinutes,
      bookings: bookings ?? this.bookings,
      substitutions: substitutions ?? this.substitutions,
      missedPenalties: missedPenalties ?? this.missedPenalties,
      lineup: lineup ?? this.lineup,
      lineupConfirmed: lineupConfirmed ?? this.lineupConfirmed,
      lineupConfirmedAt: lineupConfirmedAt != null ? lineupConfirmedAt() : this.lineupConfirmedAt,
      formations: formations ?? this.formations,
      referee: referee ?? this.referee,
      notes: notes ?? this.notes,
      streamUrl: streamUrl ?? this.streamUrl,
    );
  }

  /// "Iniciar partida" de novo: relógio zerado a partir de [startedAt]
  /// (sem intervalo nem 2º tempo), com [offsetMinutes] já jogados.
  MatchDTO withRestartedClock(DateTime startedAt, {int offsetMinutes = 0}) => MatchDTO(
        id: id,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        homeTeamId: homeTeamId,
        awayTeamId: awayTeamId,
        date: date,
        time: time,
        originalTime: originalTime,
        venue: venue,
        championshipId: championshipId,
        round: round,
        matchday: matchday,
        isTest: isTest,
        manualStart: manualStart,
        region: region,
        homeGoals: homeGoals,
        awayGoals: awayGoals,
        isVotingOpen: isVotingOpen,
        isVotingPaused: isVotingPaused,
        votingTitle: votingTitle,
        bestPlayer: bestPlayer,
        electedPlayerId: electedPlayerId,
        electedPlayerName: electedPlayerName,
        craque: craque,
        votesCount: votesCount,
        registeredAt: registeredAt,
        regionIds: regionIds,
        goals: goals,
        durationMinutes: durationMinutes,
        manualStatus: MatchManualStatus.live,
        startedAt: startedAt,
        statusAt: statusAt,
        startOffsetMinutes: offsetOf(offsetMinutes),
        bookings: bookings,
        substitutions: substitutions,
        missedPenalties: missedPenalties,
        lineup: lineup,
        lineupConfirmed: lineupConfirmed,
        lineupConfirmedAt: lineupConfirmedAt,
        formations: formations,
        referee: referee,
        notes: notes,
        streamUrl: streamUrl,
      );

  /// Atrasou: novo horário [newTime] (guardando o 1º em [originalTime]) e,
  /// com [resetClock], volta para antes do jogo (sem status nem relógio).
  MatchDTO withDelay(String newTime, {required String originalTime, required bool resetClock}) => MatchDTO(
        id: id,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        homeTeamId: homeTeamId,
        awayTeamId: awayTeamId,
        date: date,
        time: newTime,
        originalTime: originalTime,
        venue: venue,
        championshipId: championshipId,
        round: round,
        matchday: matchday,
        isTest: isTest,
        manualStart: manualStart,
        region: region,
        homeGoals: homeGoals,
        awayGoals: awayGoals,
        isVotingOpen: isVotingOpen,
        isVotingPaused: isVotingPaused,
        votingTitle: votingTitle,
        bestPlayer: bestPlayer,
        electedPlayerId: electedPlayerId,
        electedPlayerName: electedPlayerName,
        craque: craque,
        votesCount: votesCount,
        registeredAt: registeredAt,
        regionIds: regionIds,
        goals: goals,
        durationMinutes: durationMinutes,
        manualStatus: resetClock ? MatchManualStatus.none : manualStatus,
        startedAt: resetClock ? null : startedAt,
        halfTimeAt: resetClock ? null : halfTimeAt,
        secondHalfAt: resetClock ? null : secondHalfAt,
        statusAt: resetClock ? null : statusAt,
        startOffsetMinutes: resetClock ? 0 : startOffsetMinutes,
        secondHalfOffsetMinutes: resetClock ? 0 : secondHalfOffsetMinutes,
        bookings: bookings,
        substitutions: substitutions,
        missedPenalties: missedPenalties,
        lineup: lineup,
        lineupConfirmed: lineupConfirmed,
        lineupConfirmedAt: lineupConfirmedAt,
        formations: formations,
        referee: referee,
        notes: notes,
        streamUrl: streamUrl,
      );

  /// Nome do craque para exibir: o `craque` (eleito ou definido
  /// manualmente) e, nas partidas antigas, o `melhorJogador`.
  String get bestPlayerName {
    final name = craque?.playerName.trim() ?? '';
    return name.isNotEmpty ? name : bestPlayer.trim();
  }

  /// Votação aberta e recebendo votos (não pausada).
  bool get isVotingActive => isVotingOpen && !isVotingPaused;

  /// Começa depois do horário cadastrado (o admin marcou "Atrasou").
  bool get delayed => originalTime.trim().isNotEmpty && originalTime.trim() != time.trim();

  @override
  List<Object?> get props => [
        id,
        homeTeam,
        awayTeam,
        homeTeamId,
        awayTeamId,
        date,
        time,
        originalTime,
        venue,
        championshipId,
        round,
        matchday,
        isTest,
        manualStart,
        region,
        homeGoals,
        awayGoals,
        isVotingOpen,
        isVotingPaused,
        votingTitle,
        bestPlayer,
        electedPlayerId,
        electedPlayerName,
        craque,
        votesCount,
        registeredAt,
        regionIds,
        goals,
        durationMinutes,
        manualStatus,
        startedAt,
        halfTimeAt,
        secondHalfAt,
        statusAt,
        startOffsetMinutes,
        secondHalfOffsetMinutes,
        bookings,
        substitutions,
        missedPenalties,
        lineup,
        lineupConfirmed,
        lineupConfirmedAt,
        formations,
        referee,
        notes,
        streamUrl,
      ];
}
