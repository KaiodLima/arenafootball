import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/global_results/data/datasources/global_results_datasource.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_state.dart';

/// Resultados pelo mundo do dia escolhido, com busca, filtros (ao vivo e
/// país), ligas favoritas e ligas recolhidas (as duas guardadas no aparelho).
class GlobalResultsCubit extends Cubit<GlobalResultsState> {
  final GetGlobalResultsCacheFirstUseCase getGlobalResultsCacheFirstUseCase;

  /// Sem ele (testes), favoritas e recolhidas valem só na sessão.
  final PreferencesService? preferences;

  GlobalResultsCubit(this.getGlobalResultsCacheFirstUseCase, {this.preferences})
      : super(const LoadingGlobalResultsState());

  bool _prefsLoaded = false;

  /// Troca de dia: mostra o carregando e zera o filtro ao vivo (a busca e o
  /// país ficam).
  Future<void> load(ResultsDay day) async {
    if (!_prefsLoaded) await _loadPreferences();
    emit(LoadingGlobalResultsState(
      day: day,
      query: state.query,
      country: state.country,
      favorites: state.favorites,
      collapsed: state.collapsed,
      expanded: state.expanded,
    ));
    await _fetch(day);
  }

  Future<void> _loadPreferences() async {
    _prefsLoaded = true;
    final prefs = preferences;
    if (prefs == null) return;
    final favorites = await prefs.getFavoriteLeagues();
    final folding = await prefs.getLeagueFolding();
    if (isClosed) return;
    _emitView(favorites: favorites, collapsed: folding.collapsed, expanded: folding.expanded);
  }

  /// Puxar para atualizar: recarrega o mesmo dia (ignora o cache local)
  /// mantendo a lista na tela.
  Future<void> refresh() => _fetch(state.day, force: true);

  /// Cache local primeiro (ver `cacheFirst`): o dia reaberto em poucos
  /// minutos aparece sem esperar o scraping.
  Future<void> _fetch(ResultsDay day, {bool force = false}) async {
    await for (final response in getGlobalResultsCacheFirstUseCase(day, force: force)) {
      // Ignora a resposta se o usuário trocou de dia enquanto carregava.
      if (isClosed || state.day != day) return;
      _apply(day, response);
    }
  }

  void _apply(ResultsDay day, Either<Failure, List<GlobalMatch>> response) {
    final s = state;
    response.fold(
      (failure) => emit(ErrorGlobalResultsState(
        day: day,
        errorMessage: failure.toString(),
        blocked: failure is ErrorWithMessage && failure.code == GlobalResultsDataSource.blockedCode,
        matches: s.matches,
        query: s.query,
        liveOnly: s.liveOnly,
        country: s.country,
        favorites: s.favorites,
        collapsed: s.collapsed,
        expanded: s.expanded,
      )),
      (matches) => emit(SuccessGlobalResultsState(
        day: day,
        matches: matches,
        query: s.query,
        // Sem jogos ao vivo, o filtro esvaziaria a tela.
        liveOnly: s.liveOnly && matches.any((m) => m.isLive),
        country: s.country,
        favorites: s.favorites,
        collapsed: s.collapsed,
        expanded: s.expanded,
      )),
    );
  }

  void setQuery(String query) => _emitView(query: query);

  void toggleLive() => _emitView(liveOnly: !state.liveOnly);

  /// País do filtro (vazio = todos).
  void setCountry(String country) => _emitView(country: country);

  /// Liga entra/sai das favoritas. Devolve se ficou favorita.
  Future<bool> toggleFavorite(String league) async {
    final favorites = {...state.favorites};
    final added = favorites.add(league);
    if (!added) favorites.remove(league);
    _emitView(favorites: favorites);
    await preferences?.setFavoriteLeagues(favorites);
    return added;
  }

  /// Recolhe/abre a liga; [collapsedNow] = como ela está na tela agora.
  Future<void> toggleCollapsed(String league, {required bool collapsedNow}) async {
    final collapsed = {...state.collapsed}..remove(league);
    final expanded = {...state.expanded}..remove(league);
    (collapsedNow ? expanded : collapsed).add(league);
    _emitView(collapsed: collapsed, expanded: expanded);
    await preferences?.setLeagueFolding(collapsed: collapsed, expanded: expanded);
  }

  void _emitView({
    String? query,
    bool? liveOnly,
    String? country,
    Set<String>? favorites,
    Set<String>? collapsed,
    Set<String>? expanded,
  }) {
    final s = state;
    if (s is LoadingGlobalResultsState) {
      emit(LoadingGlobalResultsState(
        day: s.day,
        query: query ?? s.query,
        country: country ?? s.country,
        favorites: favorites ?? s.favorites,
        collapsed: collapsed ?? s.collapsed,
        expanded: expanded ?? s.expanded,
      ));
    } else if (s is ErrorGlobalResultsState) {
      emit(ErrorGlobalResultsState(
        day: s.day,
        errorMessage: s.errorMessage,
        blocked: s.blocked,
        matches: s.matches,
        query: query ?? s.query,
        liveOnly: liveOnly ?? s.liveOnly,
        country: country ?? s.country,
        favorites: favorites ?? s.favorites,
        collapsed: collapsed ?? s.collapsed,
        expanded: expanded ?? s.expanded,
      ));
    } else {
      emit(SuccessGlobalResultsState(
        day: s.day,
        matches: s.matches,
        query: query ?? s.query,
        liveOnly: liveOnly ?? s.liveOnly,
        country: country ?? s.country,
        favorites: favorites ?? s.favorites,
        collapsed: collapsed ?? s.collapsed,
        expanded: expanded ?? s.expanded,
      ));
    }
  }
}
