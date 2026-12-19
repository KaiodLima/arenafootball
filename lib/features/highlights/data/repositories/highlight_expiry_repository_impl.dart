import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/datasources/highlight_expiry_datasource.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/domain/repositories/highlight_expiry_repository_interface.dart';

class HighlightExpiryRepositoryImpl implements IHighlightExpiryRepository {
  final HighlightExpiryDataSource _dataSource;
  final CacheStore _cache;

  HighlightExpiryRepositoryImpl(this._dataSource, this._cache);

  @override
  Future<Either<Failure, HighlightConfigDTO>> getConfig() => _dataSource.getConfig();

  @override
  Stream<Either<Failure, HighlightConfigDTO>> watchConfig() => _dataSource.watchConfig();

  @override
  Future<Either<Failure, void>> saveConfig(HighlightConfigDTO config) => _dataSource.saveConfig(config);

  @override
  Stream<Either<Failure, HighlightDTO?>> watchHighlight(String id) => _dataSource.watchHighlight(id);

  @override
  Stream<Either<Failure, HighlightVideoDay>> watchVideoDay(String userId) => _dataSource.watchVideoDay(userId);

  @override
  Future<Either<Failure, void>> renewHighlight({required String id, required DateTime until}) async {
    final response = await _dataSource.renewHighlight(id: id, until: until);
    // O cache dos destaques (formulário) fica velho.
    if (response.isRight) await _cache.delete(CacheKeys.highlights);
    return response;
  }
}
