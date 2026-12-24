import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/athlete_showcase/data/datasources/showcase_datasource.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/repositories/showcase_repository_interface.dart';

class ShowcaseRepositoryImpl implements IShowcaseRepository {
  final ShowcaseDataSource _dataSource;
  final CacheStore _cache;

  ShowcaseRepositoryImpl(this._dataSource, this._cache);

  @override
  Stream<Either<Failure, ShowcaseDTO?>> watch(String userId) => _dataSource.watch(userId);

  @override
  Future<Either<Failure, void>> save(ShowcaseDTO showcase) => _dataSource.save(showcase);

  @override
  Future<Either<Failure, CachedValue<ChampionshipLeaders>?>> getCachedLeaders(
          {required String? season, required int championshipId}) =>
      _cache.read<ChampionshipLeaders>(
        CacheKeys.championshipLeaders(season: season, championshipId: championshipId),
        (json) => ChampionshipLeaders.fromCache(Map<String, dynamic>.from(json as Map)),
      );

  @override
  Future<Either<Failure, void>> saveLeadersCache(ChampionshipLeaders leaders,
          {required String? season, required int championshipId}) =>
      _cache.save(CacheKeys.championshipLeaders(season: season, championshipId: championshipId), leaders.toCache());
}
