import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/free_kick/data/datasources/free_kick_ranking_datasource.dart';
import 'package:arena_soccer/features/free_kick/data/repositories/free_kick_ranking_repository_impl.dart';
import 'package:arena_soccer/features/free_kick/domain/repositories/free_kick_ranking_repository.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_ranking_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_checkpoint_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';

final _sl = GetIt.instance;

/// Desafio de Falta: o recorde, os lances salvos e o ponto salvo no aparelho, e o
/// ranking (`ranking_falta`).
void registerFreeKickDependencies() {
  _sl.registerLazySingleton(() => GetFreeKickStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetFreeKickClipsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickClipsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetFreeKickCheckpointUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickCheckpointUseCase(_sl()));
  _sl.registerLazySingleton(() => FreeKickRankingDataSource(_sl()));
  _sl.registerLazySingleton<IFreeKickRankingRepository>(() => FreeKickRankingRepositoryImpl(_sl(), _sl()));
  _sl.registerLazySingleton(() => GetFreeKickRankingCacheFirstUseCase(_sl()));
  _sl.registerLazySingleton(() => SubmitFreeKickScoreUseCase(_sl()));
}
