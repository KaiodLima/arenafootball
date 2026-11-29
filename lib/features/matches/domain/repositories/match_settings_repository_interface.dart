import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';

abstract class IMatchSettingsRepository {
  Future<Either<Failure, MatchSettingsDTO>> getSettings();

  Future<Either<Failure, void>> saveSettings(MatchSettingsDTO settings);

  /// Do cache local (nunca falha: sem cache = `Right(null)`).
  Future<Either<Failure, CachedValue<MatchSettingsDTO>?>> getCachedSettings();

  Future<Either<Failure, void>> saveSettingsCache(MatchSettingsDTO settings);

  Future<void> deleteSettingsCache();
}
