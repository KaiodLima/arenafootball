import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_first.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_ttl.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/domain/repositories/free_kick_ranking_repository.dart';

/// Uma aba do ranking (o top e a posição da conta), cache primeiro.
class GetFreeKickRankingCacheFirstUseCase {
  final IFreeKickRankingRepository _repository;

  GetFreeKickRankingCacheFirstUseCase(this._repository);

  Stream<Either<Failure, FreeKickRankingBoard>> call({
    required FreeKickRankingScope scope,
    String uid = '',
    String regionId = '',
    DateTime? now,
    bool force = false,
  }) {
    final at = (now ?? DateTime.now()).toUtc();
    final week = FreeKickWeek.startOf(at);
    final key = CacheKeys.freeKickRanking(
      scope: scope.name,
      weekMs: scope == FreeKickRankingScope.week ? week.millisecondsSinceEpoch : 0,
      regionId: regionId,
      uid: uid,
    );
    return cacheFirst<FreeKickRankingBoard>(
      readCache: () => _repository.getCachedBoard(key),
      fetchRemote: () => fetch(scope: scope, uid: uid, regionId: regionId, now: at),
      saveCache: (board) => _repository.saveBoardCache(key, board),
      ttl: CacheTtl.freeKickRanking,
      force: force,
      logName: 'FreeKickRanking',
    );
  }

  /// Lê do Firestore: o top e, com conta, a linha e a posição dela.
  Future<Either<Failure, FreeKickRankingBoard>> fetch({
    required FreeKickRankingScope scope,
    required String uid,
    required String regionId,
    required DateTime now,
  }) async {
    final week = FreeKickWeek.startOf(now);
    final top = await _repository.top(scope: scope, weekStart: week, regionId: regionId);
    if (top.isLeft) return Left(top.left);
    final sorted = [...top.right]..sort(FreeKickRankingEntry.compare);
    if (uid.isEmpty) return Right(FreeKickRankingBoard(top: sorted));
    final positions = freeKickRankingPositions(sorted);
    final index = sorted.indexWhere((e) => e.uid == uid);
    if (index >= 0) return Right(FreeKickRankingBoard(top: sorted, mine: sorted[index], myPosition: positions[index]));
    final mine = await _repository.mine(uid);
    // Falha na linha da conta: mostra o top sem ela.
    if (mine.isLeft || mine.right == null) return Right(FreeKickRankingBoard(top: sorted));
    final doc = mine.right!;
    final entry = scope == FreeKickRankingScope.week ? doc.week : doc.all;
    final points = scope == FreeKickRankingScope.week ? doc.record.weekPointsAt(now) : doc.record.best;
    final inRegion = regionId.isEmpty || entry.regionId == regionId;
    if (points <= 0 || !inRegion) return Right(FreeKickRankingBoard(top: sorted));
    final ahead = await _repository.aheadOf(scope: scope, weekStart: week, points: points, regionId: regionId);
    return Right(FreeKickRankingBoard(
      top: sorted,
      mine: entry,
      myPosition: ahead.isRight ? ahead.right + 1 : null,
    ));
  }
}

/// Manda a partida terminada ao ranking (só grava se melhorar).
class SubmitFreeKickScoreUseCase {
  final IFreeKickRankingRepository _repository;

  SubmitFreeKickScoreUseCase(this._repository);

  Future<Either<Failure, FreeKickRankingRecord?>> call({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRun run,
    DateTime? now,
  }) {
    if (uid.isEmpty || !run.plausible) return Future.value(const Right(null));
    return _repository.submit(
      uid: uid,
      name: name,
      photoUrl: photoUrl,
      regionId: regionId,
      run: run,
      now: (now ?? DateTime.now()).toUtc(),
    );
  }
}
