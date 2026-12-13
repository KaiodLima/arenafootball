import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/ads/data/datasources/ads_config_datasource.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/repositories/ads_config_repository_interface.dart';

class AdsConfigRepositoryImpl implements IAdsConfigRepository {
  final AdsConfigDataSource _dataSource;
  final CacheStore _cache;

  AdsConfigRepositoryImpl(this._dataSource, this._cache);

  @override
  Future<Either<Failure, AdsConfigDTO>> getConfig() => _dataSource.getConfig();

  @override
  Future<Either<Failure, void>> saveConfig(AdsConfigDTO config) async {
    final response = await _dataSource.saveConfig(config);
    // Este aparelho passa a ler a configuração nova.
    if (response.isRight) await deleteConfigCache();
    return response;
  }

  @override
  Future<Either<Failure, CachedValue<AdsConfigDTO>?>> getCachedConfig() => _cache.read(
        CacheKeys.adsConfig,
        (json) => AdsConfigDTO.fromCache(Map<String, dynamic>.from(json as Map)),
      );

  @override
  Future<Either<Failure, void>> saveConfigCache(AdsConfigDTO config) =>
      _cache.save(CacheKeys.adsConfig, config.toCache());

  @override
  Future<void> deleteConfigCache() => _cache.delete(CacheKeys.adsConfig);
}
