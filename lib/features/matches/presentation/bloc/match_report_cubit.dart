import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/lineup_carry.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/matches/domain/match_squads.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_voting_paused_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/usecases/create_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';

/// Situação do atleta na escalação.
enum LineupRole { none, starter, sub }

/// Aviso de ação concluída na súmula.
enum MatchReportNotice {
  saved,
  playerAdded,
  phaseChanged,
  eventAdded,
  startersFull,
  lineupConfirmed,

  /// Escalação confirmada com o jogo já iniciado: os titulares contam desde o
  /// início; trocas já feitas entram com o minuto delas.
  lineupConfirmedLate,
}

class MatchReportState extends Equatable {
  /// A partida como está gravada (base do "tem mudança") e a em edição.
  final MatchDTO? original;
  final MatchDTO? match;

  /// Gols de quando abriu (base da diferença nos números dos atletas).
  final List<MatchGoal> goalsBefore;
  final List<PlayerDTO> homeSquad;
  final List<PlayerDTO> awaySquad;
  final bool loadingSquads;
  final bool saving;

  /// Ação imediata em andamento (fase do jogo, votação, atleta novo).
  final bool busy;
  final bool publishCards;
  final MatchReportNotice? notice;

  /// Cards de gol publicados no último salvar (−1 = falhou).
  final int publishedCards;
  final String? errorMessage;

  /// Último lance lançado (o "Desfazer" do aviso).
  final ReportEvent? lastEvent;

  /// Lados com a escalação copiada do último jogo confirmado do time na
  /// mesma competição (rascunho: só grava no "Salvar súmula").
  final Map<MatchSide, CarriedLineup> carriedFrom;

  const MatchReportState({
    this.original,
    this.match,
    this.goalsBefore = const [],
    this.homeSquad = const [],
    this.awaySquad = const [],
    this.loadingSquads = true,
    this.saving = false,
    this.busy = false,
    this.publishCards = true,
    this.notice,
    this.publishedCards = 0,
    this.errorMessage,
    this.lastEvent,
    this.carriedFrom = const {},
  });

  List<PlayerDTO> squadOf(MatchSide side) => side == MatchSide.home ? homeSquad : awaySquad;

  /// Atletas para os lances: os relacionados do lado (se lançou escalação),
  /// senão o elenco da competição.
  List<PlayerDTO> pickableOf(MatchSide side) {
    final squad = squadOf(side);
    final lineup = match?.lineup.of(side) ?? const [];
    if (lineup.isEmpty) return squad;
    final ids = {for (final e in lineup) e.playerId};
    return squad.where((p) => ids.contains(p.id)).toList();
  }

  List<ReportEvent> get timeline => match == null
      ? const []
      : MatchReport.timeline(match!.goals, match!.bookings, match!.substitutions, match!.missedPenalties);

  /// Ids de quem está em campo do [side] (nulo = sem escalação: elenco todo).
  Set<String>? onFieldOf(MatchSide side) {
    final m = match;
    if (m == null) return null;
    return MatchReport.onField(
      lineup: m.lineup.of(side),
      substitutions: m.substitutions,
      bookings: m.bookings,
      side: side,
    );
  }

  LineupRole roleOf(MatchSide side, String playerId) {
    final entry = match?.lineup.of(side).where((e) => e.playerId == playerId).firstOrNull;
    if (entry == null) return LineupRole.none;
    return entry.starter ? LineupRole.starter : LineupRole.sub;
  }

  /// Algo da súmula mudou desde que abriu (a fase e a votação gravam na hora).
  bool get dirty {
    final a = original;
    final b = match;
    if (a == null || b == null) return false;
    final goalsSame = goalsBefore.length == b.goals.length &&
        ![for (var i = 0; i < b.goals.length; i++) goalsBefore[i] == b.goals[i]].contains(false);
    return !goalsSame ||
        a.bookings.length != b.bookings.length ||
        [for (var i = 0; i < b.bookings.length; i++) a.bookings[i] == b.bookings[i]].contains(false) ||
        a.substitutions.length != b.substitutions.length ||
        [for (var i = 0; i < b.substitutions.length; i++) a.substitutions[i] == b.substitutions[i]].contains(false) ||
        a.missedPenalties.length != b.missedPenalties.length ||
        [for (var i = 0; i < b.missedPenalties.length; i++) a.missedPenalties[i] == b.missedPenalties[i]]
            .contains(false) ||
        a.lineup != b.lineup ||
        a.lineupConfirmed != b.lineupConfirmed ||
        !mapEquals(a.formations, b.formations) ||
        a.referee != b.referee ||
        a.notes != b.notes ||
        a.date != b.date ||
        a.time != b.time ||
        a.venue != b.venue ||
        a.durationMinutes != b.durationMinutes;
  }

  /// Quantas mudanças a súmula tem desde que abriu (a barra de salvar).
  int get changeCount {
    final a = original;
    final b = match;
    if (a == null || b == null) return 0;
    int diff<T>(List<T> before, List<T> after, String Function(T) id) {
      final old = {for (final x in before) id(x): x};
      final now = {for (final x in after) id(x): x};
      final ids = {...old.keys, ...now.keys};
      return ids.where((k) => old[k] != now[k]).length;
    }

    var count = diff<MatchGoal>(goalsBefore, b.goals, (g) => g.id) +
        diff<MatchBooking>(a.bookings, b.bookings, (c) => c.id) +
        diff<MatchSubstitution>(a.substitutions, b.substitutions, (s) => s.id) +
        diff<MatchMissedPenalty>(a.missedPenalties, b.missedPenalties, (p) => p.id);
    for (final side in MatchSide.values) {
      count += diff<LineupEntry>(a.lineup.of(side), b.lineup.of(side), (e) => e.playerId);
    }
    count += [
      a.lineupConfirmed != b.lineupConfirmed,
      for (final side in MatchSide.values) a.formations[side] != b.formations[side],
      a.referee != b.referee,
      a.notes != b.notes,
      a.date != b.date,
      a.time != b.time,
      a.venue != b.venue,
      a.durationMinutes != b.durationMinutes,
    ].where((changed) => changed).length;
    return count;
  }

  /// Lances novos desde que abriu (gols, cartões e substituições): o card ao
  /// vivo da partida sobe no feed.
  int get newEvents {
    final a = original;
    final b = match;
    if (a == null || b == null) return newGoals;
    final bookings = {for (final x in a.bookings) x.id};
    final subs = {for (final x in a.substitutions) x.id};
    return newGoals +
        b.bookings.where((x) => !bookings.contains(x.id)).length +
        b.substitutions.where((x) => !subs.contains(x.id)).length;
  }

  /// Gols novos desde que abriu (os que viram card).
  int get newGoals {
    final ids = {for (final g in goalsBefore) g.id};
    return (match?.goals ?? const []).where((g) => !ids.contains(g.id)).length;
  }

  MatchReportState copyWith({
    MatchDTO? original,
    MatchDTO? match,
    List<MatchGoal>? goalsBefore,
    List<PlayerDTO>? homeSquad,
    List<PlayerDTO>? awaySquad,
    bool? loadingSquads,
    bool? saving,
    bool? busy,
    bool? publishCards,
    MatchReportNotice? Function()? notice,
    int? publishedCards,
    String? Function()? errorMessage,
    ReportEvent? Function()? lastEvent,
    Map<MatchSide, CarriedLineup>? carriedFrom,
  }) {
    return MatchReportState(
      original: original ?? this.original,
      match: match ?? this.match,
      goalsBefore: goalsBefore ?? this.goalsBefore,
      homeSquad: homeSquad ?? this.homeSquad,
      awaySquad: awaySquad ?? this.awaySquad,
      loadingSquads: loadingSquads ?? this.loadingSquads,
      saving: saving ?? this.saving,
      busy: busy ?? this.busy,
      publishCards: publishCards ?? this.publishCards,
      notice: notice != null ? notice() : null,
      publishedCards: publishedCards ?? this.publishedCards,
      errorMessage: errorMessage != null ? errorMessage() : null,
      lastEvent: lastEvent != null ? lastEvent() : this.lastEvent,
      carriedFrom: carriedFrom ?? this.carriedFrom,
    );
  }

  @override
  List<Object?> get props => [
        original,
        match,
        goalsBefore,
        homeSquad,
        awaySquad,
        loadingSquads,
        saving,
        busy,
        publishCards,
        notice,
        publishedCards,
        errorMessage,
        lastEvent,
        carriedFrom,
      ];
}

/// Súmula da partida (admin): lances (gols e cartões com minuto), escalação,
/// dados do jogo, fases e votação. Lances, escalação e dados ficam em edição
/// até "Salvar súmula"; fase, votação e atleta novo gravam na hora.
class MatchReportCubit extends Cubit<MatchReportState> {
  final WatchTeamPlayersUseCase watchTeamPlayersUseCase;
  final SaveMatchReportUseCase saveMatchReportUseCase;
  final SetMatchPhaseUseCase setMatchPhaseUseCase;
  final ToggleMatchVotingUseCase toggleMatchVotingUseCase;
  final CreatePlayerUseCase createPlayerUseCase;
  final DelayMatchUseCase delayMatchUseCase;
  final GetRegionMatchesCacheFirstUseCase getRegionMatchesUseCase;

  /// "Votação pausada" (aba Jogo).
  final SetVotingPausedUseCase? setVotingPausedUseCase;
  String? _season;

  /// Temporada da partida (exportar a súmula).
  String? get season => _season;

  MatchReportCubit(
    this.watchTeamPlayersUseCase,
    this.saveMatchReportUseCase,
    this.setMatchPhaseUseCase,
    this.toggleMatchVotingUseCase,
    this.createPlayerUseCase,
    this.delayMatchUseCase,
    this.getRegionMatchesUseCase, [
    this.setVotingPausedUseCase,
  ]) : super(const MatchReportState());

  Future<void> load({required MatchDTO match, String? season, String Function()? newId}) async {
    _season = season;
    final goals = MatchGoal.forEditing(
      saved: match.goals,
      homeGoals: match.homeGoals,
      awayGoals: match.awayGoals,
      newId: newId ?? MatchGoal.newId,
    );
    final opened = match.copyWith(goals: goals);
    emit(MatchReportState(original: opened, match: opened, goalsBefore: goals));
    final home = watchTeamPlayersUseCase(teamId: match.homeTeamId, teamName: match.homeTeam, season: season).first;
    final away = watchTeamPlayersUseCase(teamId: match.awayTeamId, teamName: match.awayTeam, season: season).first;
    final homeResponse = await home;
    final awayResponse = await away;
    if (isClosed) return;
    emit(state.copyWith(
      homeSquad: homeResponse.fold((_) => const [], (list) => matchSquad(list, match, MatchSide.home)),
      awaySquad: awayResponse.fold((_) => const [], (list) => matchSquad(list, match, MatchSide.away)),
      loadingSquads: false,
    ));
    await _carryLineups(season);
  }

  /// Time com a escalação vazia (e a partida sem confirmação) ganha a da
  /// última partida confirmada dele na mesma competição, como rascunho (conta
  /// como mudança, não confirma). Lê a lista das partidas da região (cache).
  Future<void> _carryLineups(String? season) async {
    final match = state.match;
    if (match == null || match.lineupConfirmed || match.championshipId <= 0 || match.region.isEmpty) return;
    final sides = [
      for (final side in MatchSide.values)
        if (match.lineup.of(side).isEmpty) side
    ];
    if (sides.isEmpty) return;
    final response = await getRegionMatchesUseCase.latest(region: match.region, season: season);
    if (isClosed) return;
    final matches = response.fold((_) => const <MatchDTO>[], (list) => list);
    if (matches.isEmpty) return;
    var edited = state.match!;
    final carried = {...state.carriedFrom};
    for (final side in sides) {
      // O admin pode ter mexido enquanto a lista chegava.
      if (edited.lineupConfirmed || edited.lineup.of(side).isNotEmpty) continue;
      final source = LineupCarry.sourceFor(edited, side, matches);
      if (source == null) continue;
      final copy = LineupCarry.copy(source.match, source.side, state.squadOf(side));
      if (copy.entries.isEmpty) continue;
      final formations = {...edited.formations};
      final formation = Formation.parse(copy.formation);
      if (formation == null) {
        formations.remove(side);
      } else {
        formations[side] = formation.code;
      }
      edited = edited.copyWith(formations: formations);
      edited = edited.copyWith(lineup: edited.lineup.withSide(side, _withSlots(edited, side, copy.entries)));
      carried[side] = LineupCarry.describe(source.match, source.side);
    }
    if (carried.length == state.carriedFrom.length) return;
    emit(state.copyWith(match: edited, carriedFrom: carried));
  }

  /// "Limpar" da faixa da escalação copiada: o [side] volta à escalação
  /// vazia e à formação Livre.
  void clearCarried(MatchSide side) {
    final match = state.match;
    if (match == null || !state.carriedFrom.containsKey(side)) return;
    final formations = {...match.formations}..remove(side);
    final carried = {...state.carriedFrom}..remove(side);
    emit(state.copyWith(
      match: MatchReport.keepLineupConfirmation(
        match.copyWith(formations: formations, lineup: match.lineup.withSide(side, const [])),
      ),
      carriedFrom: carried,
    ));
  }

  /// Edição da súmula; sem titular num dos times, a confirmação das
  /// escalações cai sozinha.
  void _edit(MatchDTO match) => emit(state.copyWith(match: MatchReport.keepLineupConfirmation(match)));

  // ------------------------------------------------------------------ lances

  /// Gol do [side]; [penalty] = gol de pênalti (sem garçom).
  void addGoal(
    MatchSide side, {
    PlayerDTO? scorer,
    PlayerDTO? assistant,
    int? minute,
    bool penalty = false,
    String Function()? newId,
  }) {
    final match = state.match;
    if (match == null) return;
    final validAssist = !penalty && assistant != null && assistant.id != scorer?.id ? assistant : null;
    final goal = MatchGoal(
      id: (newId ?? MatchGoal.newId)(),
      side: side,
      scorerId: scorer?.id ?? '',
      scorerName: scorer?.name ?? '',
      assistantId: validAssist?.id ?? '',
      assistantName: validAssist?.name ?? '',
      minute: minute,
      penalty: penalty,
    );
    emit(state.copyWith(
      match: match.copyWith(goals: [...match.goals, goal]),
      lastEvent: () => ReportEvent.goal(goal),
      notice: () => MatchReportNotice.eventAdded,
    ));
  }

  void updateGoal(String id, {PlayerDTO? scorer, PlayerDTO? assistant, int? minute}) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(goals: [
      for (final g in match.goals)
        if (g.id != id)
          g
        else
          MatchGoal(
            id: g.id,
            side: g.side,
            scorerId: scorer?.id ?? '',
            scorerName: scorer?.name ?? '',
            assistantId: !g.penalty && assistant != null && assistant.id != scorer?.id ? assistant.id : '',
            assistantName: !g.penalty && assistant != null && assistant.id != scorer?.id ? assistant.name : '',
            minute: minute,
            penalty: g.penalty,
          ),
    ]));
  }

  void removeGoal(String id) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(goals: match.goals.where((g) => g.id != id).toList()));
  }

  void addBooking(MatchSide side, {required PlayerDTO player, required BookingType type, int? minute}) {
    final match = state.match;
    if (match == null) return;
    final booking = MatchBooking(
      id: MatchBooking.newId(),
      side: side,
      type: type,
      playerId: player.id,
      playerName: player.name,
      minute: minute,
    );
    emit(state.copyWith(
      match: match.copyWith(bookings: MatchReport.addBooking(match.bookings, booking)),
      lastEvent: () => ReportEvent.booking(booking),
      notice: () => MatchReportNotice.eventAdded,
    ));
  }

  /// Substituição: [playerOut] sai e [playerIn] entra no [side]. Quem entra
  /// e não estava na escalação vira reserva dela (ganha número e aparece).
  void addSubstitution(
    MatchSide side, {
    required PlayerDTO playerOut,
    required PlayerDTO playerIn,
    int? minute,
    String Function()? newId,
  }) {
    final match = state.match;
    if (match == null || playerOut.id == playerIn.id) return;
    final sub = MatchSubstitution(
      id: (newId ?? MatchSubstitution.newId)(),
      side: side,
      outId: playerOut.id,
      outName: playerOut.name,
      inId: playerIn.id,
      inName: playerIn.name,
      minute: minute,
    );
    final lineup = match.lineup.of(side);
    final listed = lineup.any((e) => e.playerId == playerIn.id);
    final entries =
        listed ? lineup : [...lineup, LineupEntry(playerId: playerIn.id, playerName: playerIn.name, starter: false)];
    emit(state.copyWith(
      match: match.copyWith(
        substitutions: [...match.substitutions, sub],
        lineup: match.lineup.withSide(side, entries),
      ),
      lastEvent: () => ReportEvent.substitution(sub),
      notice: () => MatchReportNotice.eventAdded,
    ));
  }

  void removeSubstitution(String id) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(substitutions: match.substitutions.where((s) => s.id != id).toList()));
  }

  /// Pênalti perdido do [side]: o cobrador [taker], como perdeu ([miss]) e,
  /// defendido, o goleiro [keeper] do outro time (opcional). Não muda o placar.
  void addMissedPenalty(
    MatchSide side, {
    PlayerDTO? taker,
    required PenaltyMiss miss,
    PlayerDTO? keeper,
    int? minute,
    String Function()? newId,
  }) {
    final match = state.match;
    if (match == null) return;
    final saved = miss == PenaltyMiss.saved;
    final penalty = MatchMissedPenalty(
      id: (newId ?? MatchMissedPenalty.newId)(),
      side: side,
      playerId: taker?.id ?? '',
      playerName: taker?.name ?? '',
      minute: minute,
      miss: miss,
      keeperId: saved ? keeper?.id ?? '' : '',
      keeperName: saved ? keeper?.name ?? '' : '',
    );
    emit(state.copyWith(
      match: match.copyWith(missedPenalties: [...match.missedPenalties, penalty]),
      lastEvent: () => ReportEvent.missedPenalty(penalty),
      notice: () => MatchReportNotice.eventAdded,
    ));
  }

  void removeMissedPenalty(String id) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(missedPenalties: match.missedPenalties.where((p) => p.id != id).toList()));
  }

  /// Apaga o lance [event] (gol, cartão, substituição ou pênalti perdido).
  void removeEvent(ReportEvent event) {
    if (event.isGoal) {
      removeGoal(event.id);
    } else if (event.isMissedPenalty) {
      removeMissedPenalty(event.id);
    } else if (event.isSubstitution) {
      removeSubstitution(event.id);
    } else {
      removeBooking(event.id);
    }
  }

  /// "Desfazer" do aviso: tira o último lance lançado (o vermelho de 2º
  /// amarelo sai junto com o amarelo).
  void undoLast() {
    final event = state.lastEvent;
    if (event == null) return;
    removeEvent(event);
    emit(state.copyWith(lastEvent: () => null));
  }

  void removeBooking(String id) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(bookings: MatchReport.removeBooking(match.bookings, id)));
  }

  // --------------------------------------------------------------- escalação

  void setRole(MatchSide side, PlayerDTO player, LineupRole role) {
    final match = state.match;
    if (match == null) return;
    final current = match.lineup.of(side);
    // No máximo 11 titulares: o 12º não entra (escalação antiga com mais só diminui).
    if (role == LineupRole.starter && !MatchReport.canAddStarter(current, player.id)) {
      emit(state.copyWith(notice: () => MatchReportNotice.startersFull));
      return;
    }
    final existing = current.where((e) => e.playerId == player.id).firstOrNull;
    final rest = current.where((e) => e.playerId != player.id).toList();
    final entries = role == LineupRole.none
        ? rest
        : [
            ...rest,
            (existing ?? LineupEntry(playerId: player.id, playerName: player.name)).copyWith(
              starter: role == LineupRole.starter,
              // Reserva não tem vaga: virar reserva libera a vaga.
              slot: role == LineupRole.starter ? null : () => null,
            ),
          ];
    _edit(match.copyWith(lineup: match.lineup.withSide(side, _withSlots(match, side, entries))));
  }

  /// Posições do elenco do [side] (id → `posicao`), para sugerir as vagas.
  Map<String, String> _positions(MatchSide side) => {for (final p in state.squadOf(side)) p.id: p.position};

  /// Com formação no [side], o titular sem vaga vai para a 1ª vaga livre
  /// compatível (quem já tem vaga fica); Livre, ninguém tem vaga.
  List<LineupEntry> _withSlots(MatchDTO match, MatchSide side, List<LineupEntry> entries) {
    final formation = Formation.parse(match.formations[side]);
    if (formation == null) return [for (final e in entries) e.slot == null ? e : e.copyWith(slot: () => null)];
    return formation.suggestSlots(entries, _positions(side));
  }

  // ---------------------------------------------------------------- formação

  /// Formação do [side] ([formation] nula = Livre, sem vagas). Trocando de
  /// formação, quem está numa vaga da mesma função continua nela; o resto é
  /// sugerido pela posição.
  void setFormation(MatchSide side, Formation? formation) {
    final match = state.match;
    if (match == null) return;
    final previous = Formation.parse(match.formations[side]);
    if (formation?.code == previous?.code) return;
    final formations = {...match.formations};
    var entries = match.lineup.of(side);
    if (formation == null) {
      formations.remove(side);
      entries = [for (final e in entries) e.copyWith(slot: () => null)];
    } else {
      formations[side] = formation.code;
      entries = [
        for (final e in entries)
          e.slot != null &&
                  previous != null &&
                  formation.seatOf(e.slot!) != null &&
                  formation.roleOf(e.slot!) == previous.roleOf(e.slot!)
              ? e
              : e.copyWith(slot: () => null),
      ];
      entries = formation.suggestSlots(entries, _positions(side));
    }
    _edit(match.copyWith(formations: formations, lineup: match.lineup.withSide(side, entries)));
  }

  /// Põe o titular [playerId] na vaga [slot] (quem estava nela troca de lugar com ele).
  void assignSlot(MatchSide side, int slot, String playerId) {
    final match = state.match;
    if (match == null || Formation.parse(match.formations[side]) == null) return;
    final entries = Formation.swapSlot(match.lineup.of(side), playerId, slot);
    _edit(match.copyWith(lineup: match.lineup.withSide(side, entries)));
  }

  /// Vaga vazia escolhida no campinho/editor: titular troca de vaga; reserva
  /// ou não relacionado entra como titular nela (o 12º recebe o aviso).
  void fillSlot(MatchSide side, int slot, PlayerDTO player) {
    final match = state.match;
    final formation = Formation.parse(match?.formations[side]);
    if (match == null || formation == null || formation.seatOf(slot) == null) return;
    final current = match.lineup.of(side);
    final existing = current.where((e) => e.playerId == player.id).firstOrNull;
    if (existing != null && existing.starter) return assignSlot(side, slot, player.id);
    if (!MatchReport.canAddStarter(current, player.id)) {
      emit(state.copyWith(notice: () => MatchReportNotice.startersFull));
      return;
    }
    final entries = [
      for (final e in current)
        if (e.playerId != player.id)
          // Quem ocupava a vaga (não deveria haver) fica sem ela.
          e.starter && e.slot == slot ? e.copyWith(slot: () => null) : e,
      (existing ?? LineupEntry(playerId: player.id, playerName: player.name)).copyWith(starter: true, slot: () => slot),
    ];
    _edit(match.copyWith(lineup: match.lineup.withSide(side, formation.suggestSlots(entries, _positions(side)))));
  }

  /// "Sugerir pela posição": refaz todas as vagas do [side].
  void suggestSlots(MatchSide side) {
    final match = state.match;
    final formation = Formation.parse(match?.formations[side]);
    if (match == null || formation == null) return;
    final entries = formation.suggestSlots(match.lineup.of(side), _positions(side), keep: false);
    _edit(match.copyWith(lineup: match.lineup.withSide(side, entries)));
  }

  /// "Confirmar escalações": o campinho aparece no detalhe depois do
  /// "Salvar súmula". Precisa de pelo menos um titular em cada time.
  void confirmLineup({DateTime? now}) {
    final match = state.match;
    if (match == null || match.lineupConfirmed || !MatchReport.canConfirmLineup(match.lineup)) return;
    // Reconfirmar antes de salvar mantém a hora já gravada.
    final original = state.original;
    final at = original != null && original.lineupConfirmed ? original.lineupConfirmedAt : null;
    emit(state.copyWith(
      match: match.copyWith(lineupConfirmed: true, lineupConfirmedAt: () => at),
      notice: () => MatchReport.kickedOff(match, now ?? DateTime.now())
          ? MatchReportNotice.lineupConfirmedLate
          : MatchReportNotice.lineupConfirmed,
    ));
  }

  /// "Desfazer" da confirmação (o campinho some depois do "Salvar súmula").
  void undoLineupConfirmation() {
    final match = state.match;
    if (match == null || !match.lineupConfirmed) return;
    _edit(match.copyWith(lineupConfirmed: false, lineupConfirmedAt: () => null));
  }

  void setNumber(MatchSide side, String playerId, int? number) {
    final match = state.match;
    if (match == null) return;
    final entries = [
      for (final e in match.lineup.of(side)) e.playerId == playerId ? e.copyWith(number: () => number) : e,
    ];
    _edit(match.copyWith(lineup: match.lineup.withSide(side, entries)));
  }

  /// Cadastro rápido: o atleta entra no time e na competição da partida e
  /// na escalação (titular até completar 11; depois, reserva).
  Future<void> addPlayer(MatchSide side, {required String name, String position = '', File? photo}) async {
    final match = state.match;
    if (match == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final home = side == MatchSide.home;
    final teamId = home ? match.homeTeamId : match.awayTeamId;
    final team = home ? match.homeTeam : match.awayTeam;
    final player = PlayerDTO(
      id: MatchReport.newDocId(),
      name: name.trim(),
      team: team,
      teamId: teamId,
      position: position,
      enrollments: [
        if (match.championshipId > 0)
          PlayerEnrollment(championshipId: match.championshipId, teamId: teamId, team: team),
      ],
      hasEnrollmentField: match.championshipId > 0,
    );
    final response = await createPlayerUseCase(player, photo: photo);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(busy: false, errorMessage: () => failure.toString())),
      (created) {
        final squad = [...state.squadOf(side), created]
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        emit(state.copyWith(
          busy: false,
          homeSquad: home ? squad : null,
          awaySquad: home ? null : squad,
          notice: () => MatchReportNotice.playerAdded,
        ));
        final starters = MatchReport.lineupCount(state.match!.lineup.of(side)).starters;
        setRole(side, created, starters < MatchReport.maxStarters ? LineupRole.starter : LineupRole.sub);
      },
    );
  }

  // ------------------------------------------------------------ dados do jogo

  void setInfo({String? date, String? time, int? durationMinutes, String? venue, String? referee, String? notes}) {
    final match = state.match;
    if (match == null) return;
    _edit(match.copyWith(
      date: date,
      time: time,
      durationMinutes: durationMinutes,
      venue: venue,
      referee: referee,
      notes: notes,
    ));
  }

  void togglePublishCards(bool value) => emit(state.copyWith(publishCards: value));

  // ------------------------------------------------------ ações que gravam já

  /// [offsetMinutes]: "começou há X minutos" (início e 2º tempo).
  Future<void> setPhase(MatchPhase phase, {int offsetMinutes = 0}) async {
    final match = state.match;
    if (match == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final response =
        await setMatchPhaseUseCase(match: match, phase: phase, offsetMinutes: offsetMinutes, season: _season);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(busy: false, errorMessage: () => failure.toString())),
      (updated) => emit(state.copyWith(busy: false, match: updated, notice: () => MatchReportNotice.phaseChanged)),
    );
  }

  /// "Atrasou": grava já o novo horário (no original e no editado, sem
  /// contar como mudança da súmula) e, iniciada antes da hora, zera o relógio.
  Future<void> delay(String newTime) async {
    final match = state.match;
    if (match == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final response = await delayMatchUseCase(match: state.original ?? match, newTime: newTime, season: _season);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(busy: false, errorMessage: () => failure.toString())),
      (updated) => emit(state.copyWith(
        busy: false,
        original: updated.copyWith(goals: state.original?.goals),
        match: match.withDelay(
          updated.time,
          originalTime: updated.originalTime,
          resetClock: DelayMatchUseCase.resetsClock(match),
        ),
        notice: () => MatchReportNotice.phaseChanged,
      )),
    );
  }

  Future<void> toggleVoting() async {
    final match = state.match;
    if (match == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final response = await toggleMatchVotingUseCase(match: match, season: _season);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(busy: false, errorMessage: () => failure.toString())),
      (updated) => emit(state.copyWith(
        busy: false,
        match: match.copyWith(isVotingOpen: updated.isVotingOpen, isVotingPaused: updated.isVotingPaused),
        original: state.original?.copyWith(isVotingOpen: updated.isVotingOpen, isVotingPaused: updated.isVotingPaused),
      )),
    );
  }

  /// Pausa ([paused]) ou retoma a votação aberta: grava na hora, como o
  /// [toggleVoting], sem virar mudança da súmula. Devolve se gravou.
  Future<bool> setVotingPaused(bool paused) async {
    final match = state.match;
    final useCase = setVotingPausedUseCase;
    if (match == null || useCase == null || state.busy) return false;
    emit(state.copyWith(busy: true));
    final response = await useCase(match: match, paused: paused, season: _season);
    if (isClosed) return false;
    response.fold(
      (failure) => emit(state.copyWith(busy: false, errorMessage: () => failure.toString())),
      (_) => emit(state.copyWith(
        busy: false,
        match: match.copyWith(isVotingPaused: paused),
        original: state.original?.copyWith(isVotingPaused: paused),
      )),
    );
    return response.isRight;
  }

  /// "Definir craque"/"Voltar para a votação" (a folha já gravou): o craque e
  /// a votação da partida [saved] entram na súmula sem virar mudança.
  void applyBestPlayer(MatchDTO saved) {
    final match = state.match;
    if (match == null) return;
    emit(state.copyWith(
      match: match.copyWith(
          craque: () => saved.craque, isVotingOpen: saved.isVotingOpen, isVotingPaused: saved.isVotingPaused),
      original: state.original?.copyWith(
          craque: () => saved.craque, isVotingOpen: saved.isVotingOpen, isVotingPaused: saved.isVotingPaused),
    ));
  }

  Future<void> save() async {
    final original = state.original;
    final match = state.match;
    if (original == null || match == null || state.saving || !state.dirty) return;
    emit(state.copyWith(saving: true));
    final response = await saveMatchReportUseCase(
      original: original,
      goalsBefore: state.goalsBefore,
      edited: match,
      publishCards: state.publishCards,
      season: _season,
    );
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(saving: false, errorMessage: () => failure.toString())),
      (saved) => emit(state.copyWith(
        saving: false,
        original: saved.match,
        match: saved.match,
        goalsBefore: saved.match.goals,
        publishedCards: saved.publishedCards,
        carriedFrom: const {},
        notice: () => MatchReportNotice.saved,
      )),
    );
  }
}
