import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/free_kick/data/datasources/free_kick_ranking_datasource.dart';
import 'package:arena_soccer/features/free_kick/data/dtos/free_kick_ranking_dto.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/domain/repositories/free_kick_ranking_repository.dart';

class FreeKickRankingRepositoryImpl implements IFreeKickRankingRepository {
  final FreeKickRankingDataSource _dataSource;
  final CacheStore _cache;

  FreeKickRankingRepositoryImpl(this._dataSource, this._cache);

  @override
  Future<Either<Failure, List<FreeKickRankingEntry>>> top({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    String regionId = '',
  }) =>
      _dataSource.top(scope: scope, weekStart: weekStart, regionId: regionId);

  @override
  Future<Either<Failure, FreeKickRankingMine?>> mine(String uid) async {
    final result = await _dataSource.mine(uid);
    if (result.isLeft) return Left(result.left);
    final data = result.right;
    if (data == null) return const Right(null);
    return Right(FreeKickRankingMine(
      record: FreeKickRankingDTO.recordOf(data),
      week: FreeKickRankingDTO.entryOf(data, uid, FreeKickRankingScope.week),
      all: FreeKickRankingDTO.entryOf(data, uid, FreeKickRankingScope.all),
    ));
  }

  @override
  Future<Either<Failure, int>> aheadOf({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    required int points,
    String regionId = '',
  }) =>
      _dataSource.aheadOf(scope: scope, weekStart: weekStart, points: points, regionId: regionId);

  @override
  Future<Either<Failure, FreeKickRankingRecord?>> submit({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRun run,
    required DateTime now,
  }) async {
    final result = await _dataSource.submit(
      uid: uid,
      name: name,
      photoUrl: photoUrl,
      regionId: regionId,
      run: run,
      now: now,
    );
    if (result.isRight && result.right != null) await _cache.deleteWhere(CacheKeys.isFreeKickRankingKey);
    return result;
  }

  @override
  Future<Either<Failure, CachedValue<FreeKickRankingBoard>?>> getCachedBoard(String key) =>
      _cache.read(key, (json) => FreeKickRankingDTO.boardFromCache(Map<String, dynamic>.from(json as Map)));

  @override
  Future<Either<Failure, void>> saveBoardCache(String key, FreeKickRankingBoard board) =>
      _cache.save(key, FreeKickRankingDTO.boardToCache(board));
}
