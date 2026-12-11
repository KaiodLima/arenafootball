import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_first.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/cache/cache_ttl.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/repositories/ads_config_repository_interface.dart';

/// Configuração dos anúncios (`config/anuncios`), sempre do Firestore.
class GetAdsConfigUseCase {
  final IAdsConfigRepository _repository;

  GetAdsConfigUseCase(this._repository);

  Future<Either<Failure, AdsConfigDTO>> call() => _repository.getConfig();
}

/// Do cache local (nunca falha: sem cache = `Right(null)`).
class GetCachedAdsConfigUseCase {
  final IAdsConfigRepository _repository;

  GetCachedAdsConfigUseCase(this._repository);

  Future<Either<Failure, CachedValue<AdsConfigDTO>?>> call() => _repository.getCachedConfig();
}

class SaveAdsConfigCacheUseCase {
  final IAdsConfigRepository _repository;

  SaveAdsConfigCacheUseCase(this._repository);

  Future<Either<Failure, void>> call(AdsConfigDTO config) => _repository.saveConfigCache(config);
}

/// Configuração pelo fluxo [cacheFirst] (validade [CacheTtl.adsConfig]), para
/// o `AdsCubit`. O painel do admin lê sempre o Firestore e salvar apaga o cache.
class AdsConfigCacheFirstUseCase {
  final GetAdsConfigUseCase _get;
  final GetCachedAdsConfigUseCase _getCached;
  final SaveAdsConfigCacheUseCase _saveCache;

  AdsConfigCacheFirstUseCase(this._get, this._getCached, this._saveCache);

  Stream<Either<Failure, AdsConfigDTO>> call({bool force = false}) => cacheFirst<AdsConfigDTO>(
        readCache: _getCached.call,
        fetchRemote: _get.call,
        saveCache: _saveCache.call,
        ttl: CacheTtl.adsConfig,
        force: force,
        logName: 'AdsConfigCacheFirstUseCase',
      );
}

/// Admin grava a configuração dos anúncios.
class SaveAdsConfigUseCase {
  final IAdsConfigRepository _repository;

  SaveAdsConfigUseCase(this._repository);

  Future<Either<Failure, void>> call(AdsConfigDTO config) => _repository.saveConfig(config);
}
