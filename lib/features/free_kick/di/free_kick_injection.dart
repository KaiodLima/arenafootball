import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_checkpoint_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';

final _sl = GetIt.instance;

/// Desafio de Falta: o recorde, os lances salvos e o ponto salvo no aparelho (sem Firestore).
void registerFreeKickDependencies() {
  _sl.registerLazySingleton(() => GetFreeKickStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetFreeKickClipsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickClipsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetFreeKickCheckpointUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickCheckpointUseCase(_sl()));
}
