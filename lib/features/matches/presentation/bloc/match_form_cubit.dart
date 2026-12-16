import 'dart:async';
import 'package:arena_soccer/features/matches/domain/match_duration.dart';
import 'package:arena_soccer/features/matches/data/datasources/matches_datasource.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_region_championships_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/create_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_state.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/championship_groups_usecases.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/usecases/match_settings_usecases.dart';

/// Cadastro de partida (admin). As partidas já cadastradas na região
/// alimentam as sugestões (horários e locais) e o aviso de conflito.
class MatchFormCubit extends Cubit<MatchFormState> {
  final CreateMatchUseCase createMatchUseCase;
  final GetRegionsCacheFirstUseCase getRegionsUseCase;
  final GetTeamsCacheFirstUseCase getTeamsCacheFirstUseCase;
  final GetRegionMatchesCacheFirstUseCase getRegionMatchesUseCase;
  final GetRegionChampionshipsCacheFirstUseCase getRegionChampionshipsCacheFirstUseCase;

  /// Grupos do campeonato (campo "Fase"); nulo = sem o campo (testes antigos).
  final WatchChampionshipGroupsUseCase? watchChampionshipGroupsUseCase;

  /// Configuração geral (`config/partidas`): o valor inicial da chave
  /// "Início automático"; nulo = automático (testes antigos).
  final MatchSettingsCacheFirstUseCase? matchSettingsUseCase;

  MatchFormCubit(
    this.createMatchUseCase,
    this.getRegionsUseCase,
    this.getTeamsCacheFirstUseCase,
    this.getRegionMatchesUseCase,
    this.getRegionChampionshipsCacheFirstUseCase, [
    this.watchChampionshipGroupsUseCase,
    this.matchSettingsUseCase,
  ]) : super(const EditingMatchFormState());

  /// Temporada da partida (organizador: a do campeonato; nula = a atual).
  String? _season;

  void _edit(MatchFormData form) {
    if (!isClosed) emit(EditingMatchFormState(form: _suggestMatchday(_suggestRound(form))));
  }

  /// Sem escolha do usuário, a fase acompanha os times: o grupo que tem os
  /// dois (senão, sem fase).
  MatchFormData _suggestRound(MatchFormData form) {
    if (form.roundManual || !form.showsRound) return form;
    final group = form.groupOfTeams;
    final round = group == null ? null : MatchRound.group(groupId: group.id, groupName: group.description);
    return round == form.round ? form : form.copyWith(round: () => round);
  }

  /// Sem escolha do usuário, a rodada acompanha a data (partidas do
  /// campeonato já cadastradas, sem leitura nova).
  MatchFormData _suggestMatchday(MatchFormData form) {
    if (form.matchdayManual || !form.showsRound) return form;
    final matchday = form.suggestedMatchday;
    return matchday == form.matchday ? form : form.copyWith(matchday: () => matchday);
  }

  /// Grupos do campeonato [championshipId] (uma leitura por troca).
  Future<void> _loadGroups(int? championshipId) async {
    final useCase = watchChampionshipGroupsUseCase;
    if (useCase == null || championshipId == null || championshipId <= 0) return;
    final response = await useCase(championshipId: championshipId, season: _season).first;
    if (isClosed || state.form.championshipId != championshipId) return;
    final groups = [...response.fold((_) => const <GroupDTO>[], (list) => list)]
      ..sort((a, b) => a.description.compareTo(b.description));
    _edit(state.form.copyWith(groups: groups));
  }

  /// "Fase" escolhida pelo usuário (nula = sem fase).
  void selectRound(MatchRound? round) => _edit(state.form.copyWith(round: () => round, roundManual: true));

  /// "Rodada" escolhida pelo usuário (nula = sem rodada).
  /// "Partida de teste" (só o admin).
  void setTest(bool value) => _edit(state.form.copyWith(isTest: value));

  /// "Início automático" (admin e organizador): desligado = a partida só
  /// fica AO VIVO quando alguém tocar em "Iniciar".
  void setAutoStart(bool value) => _edit(state.form.copyWith(manualStart: !value, manualStartTouched: true));

  /// Valor inicial da chave pela configuração geral (cache de 1 h); não
  /// muda a escolha já feita na tela.
  Future<void> _loadStartDefault() async {
    final useCase = matchSettingsUseCase;
    if (useCase == null) return;
    final settings = await useCase.latest();
    if (isClosed || state.form.manualStartTouched) return;
    _edit(state.form.copyWith(manualStart: !settings.autoStart));
  }

  void selectMatchday(int? matchday) => _edit(state.form.copyWith(matchday: () => matchday, matchdayManual: true));

  /// [now] só para teste.
  Future<void> load({required String initialRegion, DateTime? now}) async {
    _edit(state.form.copyWith(
      regions: [initialRegion],
      selectedRegion: initialRegion,
      date: WatchMatchesUseCase.formatMatchDate(MatchTime.today(now ?? DateTime.now())),
    ));
    final loadRegion = _loadRegionData(initialRegion);
    final loadDefault = _loadStartDefault();

    final response = await getRegionsUseCase.names();
    final regions = response.fold((_) => <String>[], (list) => list);
    if (regions.isNotEmpty) {
      final current = state.form.selectedRegion ?? initialRegion;
      _edit(state.form.copyWith(regions: regions.contains(current) ? regions : [current, ...regions]));
    }
    await loadRegion;
    await loadDefault;
  }

  /// Organizador: cadastro só na competição [championship] (sede e
  /// competição fixas, sem amistoso; times só os inscritos nela).
  Future<void> loadForChampionship(ChampionshipDTO championship, {DateTime? now}) async {
    final region = championship.region;
    _season = championship.season.isEmpty ? null : championship.season;
    _edit(state.form.copyWith(
      regions: [region],
      selectedRegion: region,
      date: WatchMatchesUseCase.formatMatchDate(MatchTime.today(now ?? DateTime.now())),
    ));
    final loadDefault = _loadStartDefault();
    await _loadRegionData(region);
    await loadDefault;
    if (isClosed) return;
    final id = championship.championshipId;
    final form = state.form.copyWith(championships: [championship], championshipId: () => id);
    _edit(_withTeams(form.copyWith(teams: form.teamsFor(id))));
    await _loadGroups(id);
  }

  Future<void> selectRegion(String region) async {
    if (region == state.form.selectedRegion) return;
    _edit(state.form.copyWith(
      selectedRegion: region,
      teams: const [],
      regionTeams: const [],
      championships: const [],
      championshipId: () => null,
      existing: const [],
      groups: const [],
      round: () => null,
      roundManual: false,
      matchday: () => null,
      matchdayManual: false,
      clearTeams: true,
    ));
    await _loadRegionData(region);
  }

  /// Times da temporada atual, campeonatos da região e partidas já
  /// cadastradas nela. Com vários campeonatos, começa no mais antigo. O
  /// mandante começa no primeiro time e o visitante no último (como no app
  /// antigo); o local começa no mais usado.
  Future<void> _loadRegionData(String region) async {
    // Cache-first: fica com a última emissão (o remoto quando revalidou).
    final teamsFuture = getTeamsCacheFirstUseCase(region: region).last;
    // Todos da temporada (cache): os de fora da região, para intermunicipal.
    final seasonTeamsFuture = getTeamsCacheFirstUseCase().last;
    final matchesFuture = getRegionMatchesUseCase.latest(region: region);
    final championshipsFuture =
        getRegionChampionshipsCacheFirstUseCase(region: region, season: SeasonCollection.currentSeason).last;
    final teamsResponse = await teamsFuture;
    final matchesResponse = await matchesFuture;
    final championshipsResponse = await championshipsFuture;
    final seasonTeamsResponse = await seasonTeamsFuture;
    if (isClosed || state.form.selectedRegion != region) return;

    final regionTeams = teamsResponse.fold((_) => const <TeamDTO>[], (list) => list);
    // Sem as partidas, só faltam as sugestões e o aviso de conflito.
    final existing = matchesResponse.fold((_) => const <MatchDTO>[], (list) => list);
    // Sem os campeonatos, o UseCase resolve pelo campeonato da região.
    final championships =
        championshipsResponse.fold((_) => const <ChampionshipDTO>[], (list) => list).where((c) => c.isOpen).toList();
    final championshipId = championships.firstOrNull?.championshipId;

    var form = state.form.copyWith(
      regionTeams: regionTeams,
      seasonTeams: seasonTeamsResponse.fold((_) => const <TeamDTO>[], (list) => list),
      championships: championships,
      championshipId: () => championshipId,
      existing: existing,
    );
    form = _withTeams(form.copyWith(teams: form.teamsFor(championshipId)));
    if (form.venue.isEmpty && form.frequentVenues.isNotEmpty) form = form.copyWith(venue: form.frequentVenues.first);
    _edit(form);
    await _loadGroups(championshipId);
  }

  MatchFormData _withTeams(MatchFormData form) => form.teams.isEmpty
      ? form.copyWith(clearTeams: true)
      : form.copyWith(homeTeam: form.teams.first.name, awayTeam: form.teams.last.name);

  /// Outro campeonato (nulo = amistoso, sem campeonato): os times oferecidos
  /// passam a ser os dele; os escolhidos ficam se continuarem valendo.
  void selectChampionship(int? championshipId) {
    if (championshipId == state.form.championshipId) return;
    // Outra competição: os grupos e a fase da anterior não valem.
    final form = state.form.copyWith(
      championshipId: () => championshipId,
      groups: const [],
      round: () => null,
      roundManual: false,
      matchday: () => null,
      matchdayManual: false,
    );
    final teams = form.teamsFor(championshipId);
    bool offered(String? name) => name != null && teams.any((t) => t.name == name);
    final next = form.copyWith(teams: teams);
    _edit(offered(form.homeTeam) && offered(form.awayTeam) ? next : _withTeams(next));
    unawaited(_loadGroups(championshipId));
  }

  void selectHomeTeam(String team) => _edit(state.form.copyWith(homeTeam: team));

  void selectAwayTeam(String team) => _edit(state.form.copyWith(awayTeam: team));

  /// Inverte o mando.
  void swapTeams() {
    final form = state.form;
    if (form.homeTeam == null || form.awayTeam == null) return;
    _edit(form.copyWith(homeTeam: form.awayTeam, awayTeam: form.homeTeam));
  }

  /// Nulo = "A definir" (partida sem data, `data` vazia).
  void selectDate(DateTime? date) =>
      _edit(state.form.copyWith(date: date == null ? '' : WatchMatchesUseCase.formatMatchDate(date)));

  void selectTime(String time) => _edit(state.form.copyWith(time: time));

  void selectDuration(int minutes) => _edit(state.form.copyWith(durationMinutes: MatchDuration.clamp(minutes)));

  void selectVenue(String venue) => _edit(state.form.copyWith(venue: venue, customVenue: false));

  /// "Novo local": troca os chips pelo campo de texto.
  void startCustomVenue() => _edit(state.form.copyWith(venue: '', customVenue: true));

  void changeVenue(String value) => _edit(state.form.copyWith(venue: value));

  Future<void> submit() async {
    final form = state.form;
    if (!form.canSubmit || state is SubmittingMatchFormState) return;
    emit(SubmittingMatchFormState(form: form));

    final match = form.toMatch();
    // Região com campeonatos e nenhum escolhido = amistoso.
    final response = await createMatchUseCase(match, friendly: form.isFriendly, season: _season);
    if (isClosed) return;
    final queued = response.isLeft &&
        response.left is ErrorWithMessage &&
        (response.left as ErrorWithMessage).code == MatchesDataSource.queuedCode;
    if (queued) {
      _succeeded(form, match, offline: true);
      return;
    }
    response.fold(
      (failure) {
        AppLogger.e(
          'submit c${match.championshipId} casa=${match.homeTeamId} fora=${match.awayTeamId} regiao=${match.region}',
          name: 'MatchFormCubit',
          error: failure,
        );
        emit(ErrorMatchFormState(
          form: form,
          errorMessage: failure.toString(),
          errorCode: failure is ErrorWithMessage ? failure.code : null,
        ));
      },
      (_) => _succeeded(form, match),
    );
  }

  /// Montar uma rodada: data, hora e local ficam; os times são escolhidos de
  /// novo. A partida entra na lista para o aviso de conflito valer, e a lista
  /// é recarregada (o que outros cadastraram enquanto isso também conta).
  void _succeeded(MatchFormData form, MatchDTO match, {bool offline = false}) {
    final added = [...form.existing, match];
    emit(SuccessMatchFormState(
      offline: offline,
      form: form.copyWith(clearTeams: true, customVenue: false, existing: added),
    ));
    unawaited(_refreshExisting(form.selectedRegion, pending: match));
  }

  Future<void> _refreshExisting(String? region, {required MatchDTO pending}) async {
    if (region == null) return;
    final response = await getRegionMatchesUseCase.latest(region: region);
    if (isClosed || state.form.selectedRegion != region || response.isLeft) return;
    bool same(MatchDTO a, MatchDTO b) =>
        a.homeTeam == b.homeTeam && a.awayTeam == b.awayTeam && a.date == b.date && a.time == b.time;
    final remote = response.right;
    // A recém-salva ainda pode não estar no servidor (offline): fica a local.
    final merged = [...remote, if (!remote.any((m) => same(m, pending))) pending];
    _edit(state.form.copyWith(existing: merged));
  }
}
