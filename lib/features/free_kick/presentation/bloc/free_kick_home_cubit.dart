import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_team_by_name_cache_first_usecase.dart';

class FreeKickHomeState extends Equatable {
  final FreeKickStats stats;
  final FreeKickTheme theme;
  final bool loading;

  const FreeKickHomeState({this.stats = FreeKickStats.empty, this.theme = FreeKickTheme.brand, this.loading = true});

  FreeKickHomeState copyWith({FreeKickStats? stats, FreeKickTheme? theme, bool? loading}) => FreeKickHomeState(
        stats: stats ?? this.stats,
        theme: theme ?? this.theme,
        loading: loading ?? this.loading,
      );

  @override
  List<Object?> get props => [stats, theme, loading];
}

/// Tela inicial do Desafio de Falta: o recorde da conta (no aparelho) e as
/// cores do time do coração (o mesmo caminho da carteirinha, com cache).
class FreeKickHomeCubit extends Cubit<FreeKickHomeState> {
  final GetFreeKickStatsUseCase getStats;
  final GetTeamByNameCacheFirstUseCase getTeam;

  FreeKickHomeCubit(this.getStats, this.getTeam) : super(const FreeKickHomeState());

  Future<void> load({required String uid, String favoriteTeam = '', String favoriteTeamId = ''}) async {
    await reloadStats(uid);
    if (favoriteTeam.trim().isEmpty && favoriteTeamId.isEmpty) return;
    await for (final response in getTeam(favoriteTeam, id: favoriteTeamId)) {
      if (isClosed) return;
      final team = response.fold((_) => null, (team) => team);
      if (team != null) emit(state.copyWith(theme: FreeKickTheme.of(team)));
    }
  }

  Future<void> reloadStats(String uid) async {
    final stats = await getStats(uid);
    if (isClosed) return;
    emit(state.copyWith(stats: stats, loading: false));
  }
}
