import 'package:get_it/get_it.dart';
import 'package:arena_soccer/core/utils/http2_client.dart';
import 'package:arena_soccer/features/global_results/data/datasources/global_results_datasource.dart';
import 'package:arena_soccer/features/global_results/data/parsers/soccer_stats_parser.dart';
import 'package:arena_soccer/features/global_results/data/repositories/global_results_repository_impl.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/delete_global_results_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_global_results_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_match_details_cache_usecase.dart';

final _sl = GetIt.instance;

void registerGlobalResultsDependencies() {
  // DataSource
  _sl.registerLazySingleton(() => SoccerStatsParser());
  // HTTP/2: o Cloudflare do soccerstats.com barra (403) o HTTP/1.1 do cliente padrão.
  _sl.registerLazySingleton<GlobalResultsDataSource>(() => GlobalResultsDataSource(Http2Client(), _sl()));

  // Repository (interface -> impl)
  _sl.registerLazySingleton<IGlobalResultsRepository>(() => GlobalResultsRepositoryImpl(_sl(), _sl()));

  // UseCases
  _sl.registerLazySingleton(() => GetGlobalResultsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetMatchDetailsUseCase(_sl()));

  // Cache local (ver `cacheFirst`)
  _sl.registerLazySingleton(() => GetCachedGlobalResultsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveGlobalResultsCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => GetCachedMatchDetailsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveMatchDetailsCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => DeleteGlobalResultsCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => GetGlobalResultsCacheFirstUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => GetMatchDetailsCacheFirstUseCase(_sl(), _sl(), _sl()));
}
