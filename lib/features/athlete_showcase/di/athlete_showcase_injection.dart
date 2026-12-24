import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/athlete_showcase/data/datasources/showcase_datasource.dart';
import 'package:arena_soccer/features/athlete_showcase/data/repositories/showcase_repository_impl.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/repositories/showcase_repository_interface.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/get_championship_leaders_cache_first_usecase.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';

final _sl = GetIt.instance;

void registerAthleteShowcaseDependencies() {
  // DataSource
  _sl.registerLazySingleton<ShowcaseDataSource>(() => ShowcaseDataSource(_sl()));

  // Repository (interface -> impl)
  _sl.registerLazySingleton<IShowcaseRepository>(() => ShowcaseRepositoryImpl(_sl(), _sl()));

  // UseCases
  _sl.registerLazySingleton(() => WatchShowcaseUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveShowcaseUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => GetChampionshipLeadersCacheFirstUseCase(_sl(), _sl()));
}
