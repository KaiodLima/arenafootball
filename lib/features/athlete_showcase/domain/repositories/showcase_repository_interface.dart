import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';

abstract class IShowcaseRepository {
  Stream<Either<Failure, ShowcaseDTO?>> watch(String userId);

  Future<Either<Failure, void>> save(ShowcaseDTO showcase);

  /// Líderes (gols/assistências) da competição guardados no aparelho.
  Future<Either<Failure, CachedValue<ChampionshipLeaders>?>> getCachedLeaders(
      {required String? season, required int championshipId});

  Future<Either<Failure, void>> saveLeadersCache(ChampionshipLeaders leaders,
      {required String? season, required int championshipId});
}
