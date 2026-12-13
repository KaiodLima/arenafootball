import 'package:get_it/get_it.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/ads/data/datasources/ads_config_datasource.dart';
import 'package:arena_soccer/features/ads/data/repositories/ads_config_repository_impl.dart';
import 'package:arena_soccer/features/ads/domain/repositories/ads_config_repository_interface.dart';
import 'package:arena_soccer/features/ads/domain/usecases/ads_config_usecases.dart';

final GetIt _sl = GetIt.instance;

/// Anúncios do AdMob: o serviço do SDK e a configuração do admin.
void registerAdsDependencies() {
  _sl.registerLazySingleton(() => AdsService());
  _sl.registerLazySingleton<AdsConfigDataSource>(() => AdsConfigDataSource(_sl()));
  _sl.registerLazySingleton<IAdsConfigRepository>(() => AdsConfigRepositoryImpl(_sl(), _sl()));
  _sl.registerLazySingleton(() => GetAdsConfigUseCase(_sl()));
  _sl.registerLazySingleton(() => GetCachedAdsConfigUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveAdsConfigCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => AdsConfigCacheFirstUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => SaveAdsConfigUseCase(_sl()));
}
