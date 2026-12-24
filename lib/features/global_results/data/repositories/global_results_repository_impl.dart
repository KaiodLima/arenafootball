import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/datasources/global_results_datasource.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';

class GlobalResultsRepositoryImpl implements IGlobalResultsRepository {
  final GlobalResultsDataSource _dataSource;
  final CacheStore _cache;
  final DateTime Function() _now;

  GlobalResultsRepositoryImpl(this._dataSource, this._cache, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  @override
  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day) => _dataSource.getMatches(day);

  @override
  Future<Either<Failure, ScrapedMatchDetailsDTO>> getMatchDetails(String url) => _dataSource.getMatchDetails(url);

  @override
  Future<Either<Failure, CachedValue<List<ScrapedMatchDTO>>?>> getCachedMatches(ResultsDay day) => _cache.read(
        _matchesKey(day),
        (json) => [for (final item in json as List) ScrapedMatchDTO.fromCache(Map<String, dynamic>.from(item as Map))],
      );

  @override
  Future<Either<Failure, void>> saveMatchesCache(ResultsDay day, List<ScrapedMatchDTO> matches) =>
      _cache.save(_matchesKey(day), [for (final match in matches) match.toCache()]);

  @override
  Future<Either<Failure, CachedValue<ScrapedMatchDetailsDTO>?>> getCachedMatchDetails(String url) => _cache.read(
        CacheKeys.matchDetails(url),
        (json) => ScrapedMatchDetailsDTO.fromCache(Map<String, dynamic>.from(json as Map)),
      );

  @override
  Future<Either<Failure, void>> saveMatchDetailsCache(String url, ScrapedMatchDetailsDTO details) =>
      _cache.save(CacheKeys.matchDetails(url), details.toCache());

  @override
  Future<void> deleteGlobalResultsCache() => _cache.deleteWhere(CacheKeys.isGlobalResultsKey);

  String _matchesKey(ResultsDay day) => CacheKeys.globalResults(day: day.name, date: _now());
}
