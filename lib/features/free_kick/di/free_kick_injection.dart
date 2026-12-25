import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';

final _sl = GetIt.instance;

/// Desafio de Falta: só o recorde no aparelho (sem Firestore).
void registerFreeKickDependencies() {
  _sl.registerLazySingleton(() => GetFreeKickStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveFreeKickStatsUseCase(_sl()));
}
