import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/datasources/match_settings_datasource.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/match_settings_repository_interface.dart';

class MatchSettingsRepositoryImpl implements IMatchSettingsRepository {
  final MatchSettingsDataSource _dataSource;
  final CacheStore _cache;

  MatchSettingsRepositoryImpl(this._dataSource, this._cache);

  @override
  Future<Either<Failure, MatchSettingsDTO>> getSettings() => _dataSource.getSettings();

  @override
  Future<Either<Failure, void>> saveSettings(MatchSettingsDTO settings) async {
    final response = await _dataSource.saveSettings(settings);
    // O cadastro deste aparelho passa a ler a configuração nova.
    if (response.isRight) await deleteSettingsCache();
    return response;
  }

  @override
  Future<Either<Failure, CachedValue<MatchSettingsDTO>?>> getCachedSettings() => _cache.read(
        CacheKeys.matchSettings,
        (json) => MatchSettingsDTO.fromCache(Map<String, dynamic>.from(json as Map)),
      );

  @override
  Future<Either<Failure, void>> saveSettingsCache(MatchSettingsDTO settings) =>
      _cache.save(CacheKeys.matchSettings, settings.toCache());

  @override
  Future<void> deleteSettingsCache() => _cache.delete(CacheKeys.matchSettings);
}
