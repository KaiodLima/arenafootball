import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/repositories/showcase_repository_interface.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/get_championship_leaders_cache_first_usecase.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/athlete_showcase_cubit.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';

/// Vitrine em memória: [showcases] por conta; gravações em [saved].
class FakeShowcaseRepository implements IShowcaseRepository {
  final Map<String, ShowcaseDTO> showcases;
  final saved = <ShowcaseDTO>[];

  FakeShowcaseRepository([Map<String, ShowcaseDTO>? showcases]) : showcases = showcases ?? {};

  @override
  Stream<Either<Failure, ShowcaseDTO?>> watch(String userId) => Stream.value(Right(showcases[userId]));

  @override
  Future<Either<Failure, void>> save(ShowcaseDTO showcase) async {
    saved.add(showcase);
    showcases[showcase.userId] = showcase;
    return const Right(null);
  }

  @override
  Future<Either<Failure, CachedValue<ChampionshipLeaders>?>> getCachedLeaders(
          {required String? season, required int championshipId}) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> saveLeadersCache(ChampionshipLeaders leaders,
          {required String? season, required int championshipId}) async =>
      const Right(null);
}

/// Competições por temporada.
class FakeSeasonChampionships implements GetSeasonChampionshipsCacheFirstUseCase {
  final Map<String, List<ChampionshipDTO>> bySeason;

  FakeSeasonChampionships([this.bySeason = const {}]);

  @override
  Stream<Either<Failure, List<ChampionshipDTO>>> call(String season, {bool force = false}) =>
      Stream.value(Right(bySeason[season] ?? const []));

  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) =>
      call(season).last;
}

/// Líderes por competição; [calls] registra quais foram pedidas.
class FakeLeaders implements GetChampionshipLeadersCacheFirstUseCase {
  final Map<int, ChampionshipLeaders> byId;
  final calls = <int>[];

  FakeLeaders([this.byId = const {}]);

  @override
  Stream<Either<Failure, ChampionshipLeaders>> call({required String? season, required int championshipId}) {
    calls.add(championshipId);
    return Stream.value(Right(byId[championshipId] ?? const ChampionshipLeaders()));
  }
}

AthleteShowcaseCubit fakeShowcaseCubit({
  Map<String, ShowcaseDTO>? showcases,
  Map<String, List<ChampionshipDTO>> championships = const {},
  Map<int, ChampionshipLeaders> leaders = const {},
}) =>
    AthleteShowcaseCubit(
      WatchShowcaseUseCase(FakeShowcaseRepository(showcases)),
      FakeSeasonChampionships(championships),
      FakeLeaders(leaders),
    );
