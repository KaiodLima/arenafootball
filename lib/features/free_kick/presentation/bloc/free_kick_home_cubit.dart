import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_checkpoint_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_team_by_name_cache_first_usecase.dart';

class FreeKickHomeState extends Equatable {
  final FreeKickStats stats;
  final FreeKickTheme theme;
  final bool loading;

  /// "Meus lances": quantos salvos e quantos espaços.
  final int clips;
  final int clipCapacity;

  /// Ponto salvo (a fase; 0 = nenhum).
  final int checkpoint;

  const FreeKickHomeState({
    this.stats = FreeKickStats.empty,
    this.theme = FreeKickTheme.brand,
    this.loading = true,
    this.clips = 0,
    this.clipCapacity = FreeKickClipBook.freeSlots,
    this.checkpoint = 0,
  });

  FreeKickHomeState copyWith(
          {FreeKickStats? stats,
          FreeKickTheme? theme,
          bool? loading,
          int? clips,
          int? clipCapacity,
          int? checkpoint}) =>
      FreeKickHomeState(
        stats: stats ?? this.stats,
        theme: theme ?? this.theme,
        loading: loading ?? this.loading,
        clips: clips ?? this.clips,
        clipCapacity: clipCapacity ?? this.clipCapacity,
        checkpoint: checkpoint ?? this.checkpoint,
      );

  @override
  List<Object?> get props => [stats, theme, loading, clips, clipCapacity, checkpoint];
}

/// Tela inicial do Desafio de Falta: o recorde da conta (no aparelho) e as
/// cores do time do coração (o mesmo caminho da carteirinha, com cache).
class FreeKickHomeCubit extends Cubit<FreeKickHomeState> {
  final GetFreeKickStatsUseCase getStats;
  final GetTeamByNameCacheFirstUseCase getTeam;

  /// Lances salvos (nulo = sem a contagem, como nos testes antigos).
  final GetFreeKickClipsUseCase? getClips;

  /// Ponto salvo (nulo = sem a escolha de onde começar).
  final GetFreeKickCheckpointUseCase? getCheckpoint;

  FreeKickHomeCubit(this.getStats, this.getTeam, {this.getClips, this.getCheckpoint})
      : super(const FreeKickHomeState());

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
    final book = await getClips?.call(uid);
    final checkpoint = await getCheckpoint?.call(uid);
    if (isClosed) return;
    emit(state.copyWith(
      stats: stats,
      loading: false,
      clips: book?.clips.length,
      clipCapacity: book?.capacity,
      checkpoint: checkpoint,
    ));
  }
}
