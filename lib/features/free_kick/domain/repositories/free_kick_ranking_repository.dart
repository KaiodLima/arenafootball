import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';

/// Doc da conta no ranking: o registro e a linha de cada aba.
class FreeKickRankingMine {
  final FreeKickRankingRecord record;
  final FreeKickRankingEntry week;
  final FreeKickRankingEntry all;

  const FreeKickRankingMine({required this.record, required this.week, required this.all});
}

abstract class IFreeKickRankingRepository {
  Future<Either<Failure, List<FreeKickRankingEntry>>> top({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    String regionId = '',
  });

  Future<Either<Failure, FreeKickRankingMine?>> mine(String uid);

  Future<Either<Failure, int>> aheadOf({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    required int points,
    String regionId = '',
  });

  /// Grava a partida (se melhorar) e apaga o cache do ranking.
  Future<Either<Failure, FreeKickRankingRecord?>> submit({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRun run,
    required DateTime now,
  });

  Future<Either<Failure, CachedValue<FreeKickRankingBoard>?>> getCachedBoard(String key);

  Future<Either<Failure, void>> saveBoardCache(String key, FreeKickRankingBoard board);
}
