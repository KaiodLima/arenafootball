import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/refresh_waiter.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delete_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_voting_paused_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_score_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/bulk_update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';

/// Partidas de um campeonato em tempo real + ações do admin (placar,
/// abrir/fechar votação, excluir). As ações gravam na mesma temporada da
/// lista; o stream traz a atualização. Também guarda o filtro por time e os
/// escudos (da coleção de times da região).
class MatchesCubit extends Cubit<MatchesState> with RefreshWaiter {
  final WatchMatchesUseCase watchMatchesUseCase;
  final UpdateMatchScoreUseCase updateMatchScoreUseCase;
  final ToggleMatchVotingUseCase toggleMatchVotingUseCase;
  final DeleteMatchUseCase deleteMatchUseCase;
  final GetTeamsCacheFirstUseCase getTeamsCacheFirstUseCase;
  final SetMatchPhaseUseCase setMatchPhaseUseCase;
  final DelayMatchUseCase delayMatchUseCase;

  /// "Editar partida" (data, horário, duração e local).
  final UpdateMatchInfoUseCase? updateMatchInfoUseCase;

  /// "Pausar/Retomar votação".
  final SetVotingPausedUseCase? setVotingPausedUseCase;

  /// "Editar várias partidas" (seleção na lista).
  final BulkUpdateMatchInfoUseCase? bulkUpdateMatchInfoUseCase;

  /// Escudos/cores dos times de fora da região (competição intermunicipal).
  final GetTeamsByIdsCacheFirstUseCase? getTeamsByIdsUseCase;
  StreamSubscription<Either<Failure, List<MatchDTO>>>? _subscription;
  String? _region;
  String? _season;
  int? _championshipId;
  MatchesFilter? _filter;

  /// Já houve um [watch] (o campeonato pode ser nulo = todas as competições).
  bool _started = false;

  /// Conta as cargas de escudos: só a mais recente é aplicada.
  int _crestsLoad = 0;

  /// Escudos/cores dos times de outras regiões (nome normalizado → valor),
  /// somados aos da região; e os times já pedidos (não pede de novo).
  final Map<String, String> _extraCrests = {};
  final Map<String, String> _extraColors = {};
  final Set<String> _askedTeams = {};

  MatchesCubit(
    this.watchMatchesUseCase,
    this.updateMatchScoreUseCase,
    this.toggleMatchVotingUseCase,
    this.deleteMatchUseCase,
    this.getTeamsCacheFirstUseCase,
    this.setMatchPhaseUseCase,
    this.delayMatchUseCase, [
    this.updateMatchInfoUseCase,
    this.setVotingPausedUseCase,
    this.bulkUpdateMatchInfoUseCase,
    this.getTeamsByIdsUseCase,
  ]) : super(const LoadingMatchesState());

  /// Recorte (dia) que está sendo ouvido; nulo antes do primeiro [watch].
  MatchesFilter? get filter => _filter;

  /// Já ouve as partidas deste campeonato na região/temporada.
  bool isWatching({int? championshipId, required String region, required String season}) =>
      _subscription != null && _championshipId == championshipId && _region == region && _season == season;

  /// Ouve as partidas do campeonato na região/temporada. Na aba de tabelas o
  /// cubit vive na home: voltar à aba com o mesmo campeonato/região/temporada
  /// não reabre a consulta (só troca o dia, se mudou); qualquer outra troca
  /// começa do zero (lista, filtro por time e escudos).
  void watch({
    int? championshipId,
    required MatchesFilter filter,
    required String region,
    required String season,
  }) {
    if (isWatching(championshipId: championshipId, region: region, season: season)) {
      if (filter != _filter) _subscribe(filter);
      return;
    }
    _region = region;
    _season = season;
    _championshipId = championshipId;
    _started = true;
    _extraCrests.clear();
    _extraColors.clear();
    _askedTeams.clear();
    emit(const LoadingMatchesState());
    _loadCrests(region: region, season: season);
    _subscribe(filter);
  }

  /// "Puxar para atualizar": reabre a escuta do dia atual e relê os escudos
  /// sem o cache (a lista fica na tela até chegar a resposta).
  Future<void> refresh() async {
    final filter = _filter;
    final region = _region;
    final season = _season;
    if (!_started || filter == null || region == null || season == null) return;
    final done = startRefreshWait();
    _loadCrests(region: region, season: season, force: true);
    _subscribe(filter);
    await done;
  }

  /// Troca o dia da aba de tabelas (ontem/hoje/amanhã) sem recarregar os
  /// escudos; a lista anterior fica na tela até chegar a nova.
  void selectDay(MatchesFilter filter) {
    if (!_started) return;
    _subscribe(filter);
  }

  void _subscribe(MatchesFilter filter) {
    _subscription?.cancel();
    _filter = filter;
    emit(LoadingMatchesState(
        matches: state.matches, teamFilter: state.teamFilter, crests: state.crests, colors: state.colors));
    _subscription = watchMatchesUseCase(
      championshipId: _championshipId,
      filter: filter,
      region: _region,
      season: _season,
    ).listen(
      (response) {
        markResponded();
        response.fold(
          (failure) => emit(ErrorMatchesState(
            errorMessage: failure.toString(),
            matches: state.matches,
            teamFilter: state.teamFilter,
            crests: state.crests,
            colors: state.colors,
          )),
          (matches) {
            emit(SuccessMatchesState(
                matches: matches, teamFilter: state.teamFilter, crests: state.crests, colors: state.colors));
            if ((_championshipId ?? 0) > 0) unawaited(_completeCrests(matches));
          },
        );
      },
    );
  }

  /// Escudos e cores são só decoração: se falhar, o card mostra o ícone padrão.
  Future<void> _loadCrests({required String region, required String season, bool force = false}) async {
    final load = ++_crestsLoad;
    await for (final response in getTeamsCacheFirstUseCase(region: region, season: season, force: force)) {
      if (isClosed || load != _crestsLoad) return;
      response.fold((_) => null, (teams) {
        final crests = {
          for (final team in teams)
            if (team.imageUrl.isNotEmpty) normalizeTeamName(team.name): team.imageUrl,
        };
        final colors = {
          for (final team in teams)
            if (team.primaryColor.isNotEmpty) normalizeTeamName(team.name): team.primaryColor,
        };
        _emitWith(crests: {...crests, ..._extraCrests}, colors: {...colors, ..._extraColors});
      });
    }
  }

  /// Competição com times de outras regiões (intermunicipal): os escudos e as
  /// cores que a carga da região não trouxe, pelos ids (cache da temporada;
  /// só os que faltam vão ao servidor). Falha = segue sem o escudo.
  Future<void> _completeCrests(List<MatchDTO> matches) async {
    final useCase = getTeamsByIdsUseCase;
    if (useCase == null) return;
    final ids = <String>{}, names = <String>{};
    for (final m in matches) {
      for (final (name, id) in [(m.homeTeam, m.homeTeamId), (m.awayTeam, m.awayTeamId)]) {
        final key = normalizeTeamName(name);
        if (key.isEmpty || state.crests.containsKey(key) || !_askedTeams.add(key)) continue;
        names.add(name.trim());
        if (id.isNotEmpty) ids.add(id);
      }
    }
    if (names.isEmpty) return;
    final championshipId = _championshipId;
    final response = await useCase(ids: ids.toList(), names: names.toList(), season: _season);
    if (isClosed || championshipId != _championshipId) return;
    response.fold((_) {}, (teams) {
      for (final team in teams) {
        final key = normalizeTeamName(team.name);
        if (team.imageUrl.isNotEmpty) _extraCrests[key] = team.imageUrl;
        if (team.primaryColor.isNotEmpty) _extraColors[key] = team.primaryColor;
      }
      if (_extraCrests.isEmpty && _extraColors.isEmpty) return;
      _emitWith(crests: {...state.crests, ..._extraCrests}, colors: {...state.colors, ..._extraColors});
    });
  }

  /// Mostra só as partidas de [team] (null = todas).
  void setTeamFilter(String? team) {
    if (team == state.teamFilter) return;
    _emitWith(teamFilter: team, clearFilter: team == null);
  }

  /// Reemite o estado atual trocando filtro/escudos. Um erro de ação (com a
  /// lista na tela) já virou snackbar e não é reemitido, para não repetir.
  void _emitWith(
      {String? teamFilter, bool clearFilter = false, Map<String, String>? crests, Map<String, String>? colors}) {
    final s = state;
    final filter = clearFilter ? null : (teamFilter ?? s.teamFilter);
    final newCrests = crests ?? s.crests;
    final newColors = colors ?? s.colors;
    emit(switch (s) {
      ErrorMatchesState() when s.matches.isEmpty => ErrorMatchesState(
          errorMessage: s.errorMessage,
          matches: s.matches,
          teamFilter: filter,
          crests: newCrests,
          colors: newColors,
        ),
      LoadingMatchesState() =>
        LoadingMatchesState(matches: s.matches, teamFilter: filter, crests: newCrests, colors: newColors),
      _ => SuccessMatchesState(matches: s.matches, teamFilter: filter, crests: newCrests, colors: newColors),
    });
  }

  Future<void> updateScore(MatchDTO match, {required String homeGoals, required String awayGoals}) async {
    final response = await updateMatchScoreUseCase(
      match: match,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
      season: _season,
    );
    _emitIfFailed(response);
  }

  Future<void> toggleVoting(MatchDTO match) async {
    _emitIfFailed(await toggleMatchVotingUseCase(match: match, season: _season));
  }

  /// Pausa ([paused]) ou retoma a votação aberta; devolve se gravou (o stream
  /// traz a partida nova).
  Future<bool> setVotingPaused(MatchDTO match, bool paused) async {
    final useCase = setVotingPausedUseCase;
    if (useCase == null) return false;
    final response = await useCase(match: match, paused: paused, season: _season);
    _emitIfFailed(response);
    return response.isRight;
  }

  /// Admin: inicia, intervalo, 2º tempo ou encerra a partida na mão.
  /// [offsetMinutes]: "começou há X minutos" (início e 2º tempo).
  Future<void> setPhase(MatchDTO match, MatchPhase phase, {int offsetMinutes = 0}) async {
    _emitIfFailed(
        await setMatchPhaseUseCase(match: match, phase: phase, offsetMinutes: offsetMinutes, season: _season));
  }

  /// Admin: a partida atrasou e começa às [newTime].
  Future<void> delay(MatchDTO match, String newTime) async {
    _emitIfFailed(await delayMatchUseCase(match: match, newTime: newTime, season: _season));
  }

  /// "Editar partida": devolve se gravou (o stream traz a partida nova).
  Future<bool> updateInfo(MatchDTO match, MatchInfoEdit info) async {
    final useCase = updateMatchInfoUseCase;
    if (useCase == null) return false;
    final response = await useCase(match: match, info: info, season: _season);
    _emitIfFailed(response);
    return response.isRight;
  }

  /// "Editar várias partidas": devolve quantas mudaram (nulo = falhou; o
  /// erro vira snackbar pelo estado). O stream traz as partidas novas.
  Future<int?> bulkUpdateInfo(List<MatchDTO> matches, BulkMatchEdit edit) async {
    final useCase = bulkUpdateMatchInfoUseCase;
    if (useCase == null) return null;
    final response = await useCase(matches: matches, edit: edit, season: _season);
    _emitIfFailed(response);
    return response.fold((_) => null, (count) => count);
  }

  Future<void> delete(MatchDTO match) async {
    _emitIfFailed(await deleteMatchUseCase(matchId: match.id, season: _season));
  }

  void _emitIfFailed(Either<Failure, Object?> response) {
    if (isClosed || response.isRight) return;
    emit(ErrorMatchesState(
      errorMessage: response.left.toString(),
      matches: state.matches,
      teamFilter: state.teamFilter,
      crests: state.crests,
      colors: state.colors,
    ));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
