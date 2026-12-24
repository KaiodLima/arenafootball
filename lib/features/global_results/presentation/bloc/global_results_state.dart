import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/results_view.dart';

class GlobalResultsState extends Equatable {
  final ResultsDay day;
  final List<GlobalMatch> matches;

  /// Busca por time, liga ou país.
  final String query;

  /// Mostra só os jogos em andamento (inclui intervalo).
  final bool liveOnly;

  /// País escolhido no filtro (como no site, "England"); vazio = todos.
  final String country;

  /// Ligas favoritas (fixas no topo), guardadas no aparelho.
  final Set<String> favorites;

  /// Ligas que o usuário recolheu / abriu (vencem o padrão da [ResultsView]).
  final Set<String> collapsed;
  final Set<String> expanded;

  const GlobalResultsState({
    this.day = ResultsDay.today,
    this.matches = const [],
    this.query = '',
    this.liveOnly = false,
    this.country = '',
    this.favorites = const {},
    this.collapsed = const {},
    this.expanded = const {},
  });

  int get liveCount => matches.where((m) => m.isLive).length;

  /// O que a tela mostra (ordem das ligas, resumo, destaques, países).
  ResultsView view({bool portuguese = true}) => ResultsView.of(
        matches,
        query: query,
        liveOnly: liveOnly,
        country: country,
        favorites: favorites,
        portuguese: portuguese,
      );

  @override
  List<Object?> get props => [day, matches, query, liveOnly, country, favorites, collapsed, expanded];
}

class LoadingGlobalResultsState extends GlobalResultsState {
  const LoadingGlobalResultsState({
    super.day,
    super.query,
    super.country,
    super.favorites,
    super.collapsed,
    super.expanded,
  });
}

class SuccessGlobalResultsState extends GlobalResultsState {
  const SuccessGlobalResultsState({
    required super.day,
    required super.matches,
    super.query,
    super.liveOnly,
    super.country,
    super.favorites,
    super.collapsed,
    super.expanded,
  });
}

class ErrorGlobalResultsState extends GlobalResultsState {
  final String errorMessage;

  /// O site barrou o acesso (403 do Cloudflare): a tela mostra o aviso próprio.
  final bool blocked;

  const ErrorGlobalResultsState({
    required super.day,
    required this.errorMessage,
    this.blocked = false,
    super.matches,
    super.query,
    super.liveOnly,
    super.country,
    super.favorites,
    super.collapsed,
    super.expanded,
  });

  @override
  List<Object?> get props => [...super.props, errorMessage, blocked];
}
