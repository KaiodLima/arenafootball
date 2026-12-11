import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';

abstract class IAdsConfigRepository {
  Future<Either<Failure, AdsConfigDTO>> getConfig();

  Future<Either<Failure, void>> saveConfig(AdsConfigDTO config);

  /// Do cache local (nunca falha: sem cache = `Right(null)`).
  Future<Either<Failure, CachedValue<AdsConfigDTO>?>> getCachedConfig();

  Future<Either<Failure, void>> saveConfigCache(AdsConfigDTO config);

  Future<void> deleteConfigCache();
}
