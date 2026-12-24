import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_match_details_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_match_details_cubit.dart';

ScrapedMatchDetailsDTO _details(String scorer) => ScrapedMatchDetailsDTO(
      goals: [ScrapedGoalDTO(homeScore: 1, awayScore: 0, scorer: scorer, minute: '10', isHome: true)],
      homeForm: const [ScrapedFormDTO(outcome: 'w', opponent: 'C', score: '2:0', home: true, date: '19 Dec')],
      awayForm: const [ScrapedFormDTO(outcome: 'l', opponent: 'D', score: '1:0', home: false)],
      homeStats: const ScrapedTeamStatsDTO(rank: 2, played: 10, wins: 6, goalsFor: 15, pointsPerGame: 2.1),
      awayStats: const ScrapedTeamStatsDTO(rank: 8, played: 10, wins: 2, goalsFor: 9, pointsPerGame: 0.9),
    );

class _FakeRepository implements IGlobalResultsRepository {
  int calls = 0;
  bool fail = false;

  @override
  Future<Either<Failure, ScrapedMatchDetailsDTO>> getMatchDetails(String url) async {
    calls++;
    if (fail) return Left(ErrorWithMessage('erro'));
    return Right(_details('Fulano'));
  }

  @override
  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day) async => const Right([]);

  /// Cache local em memória (o real é o Hive), por URL.
  final detailsCache = <String, CachedValue<ScrapedMatchDetailsDTO>>{};

  @override
  Future<Either<Failure, CachedValue<ScrapedMatchDetailsDTO>?>> getCachedMatchDetails(String url) async =>
      Right(detailsCache[url]);

  @override
  Future<Either<Failure, void>> saveMatchDetailsCache(String url, ScrapedMatchDetailsDTO details) async {
    detailsCache[url] = CachedValue(details, DateTime.now());
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GlobalMatchDetailsCubit _cubit(_FakeRepository repository) => GlobalMatchDetailsCubit(GetMatchDetailsCacheFirstUseCase(
      GetMatchDetailsUseCase(repository),
      GetCachedMatchDetailsUseCase(repository),
      SaveMatchDetailsCacheUseCase(repository),
    ));

const _match = GlobalMatch(
  league: 'L',
  homeTeam: 'A',
  awayTeam: 'B',
  status: MatchStatus.finished,
  homeGoals: 1,
  awayGoals: 0,
  detailsUrl: 'https://x/pmatch.asp?m=1',
);

void main() {
  test('carrega uma vez, com gols, forma e números', () async {
    final repository = _FakeRepository();
    final cubit = _cubit(repository);

    await cubit.load(_match);
    await cubit.load(_match);

    expect(repository.calls, 1);
    final entry = cubit.state[_match.detailsUrl]!;
    expect(entry.status, DetailsStatus.loaded);
    expect(entry.details.goals.single.scorer, 'Fulano');
    expect(entry.details.homeForm.single.outcome, FormOutcome.win);
    expect(entry.details.awayForm.single.home, isFalse);
    expect(entry.details.homeStats!.rank, 2);
    expect(entry.details.homeStats!.winRate, closeTo(0.6, 0.001));
    expect(entry.details.awayStats!.goalsForAvg, closeTo(0.9, 0.001));
  });

  test('cache local: reaberto dentro da validade não refaz o scraping', () async {
    final repository = _FakeRepository();
    await _cubit(repository).load(_match);
    final reopened = _cubit(repository);
    await reopened.load(_match);
    expect(repository.calls, 1);
    expect(reopened.state[_match.detailsUrl]!.details.goals.single.scorer, 'Fulano');
  });

  test('cache local vencido: mostra o cache e busca de novo', () async {
    final repository = _FakeRepository();
    repository.detailsCache[_match.detailsUrl] =
        CachedValue(_details('Antigo'), DateTime.now().subtract(const Duration(minutes: 10)));
    final cubit = _cubit(repository);
    final scorers = <String>[];
    final sub = cubit.stream.listen((s) {
      final goals = s[_match.detailsUrl]?.details.goals ?? const [];
      if (goals.isNotEmpty) scorers.add(goals.single.scorer);
    });
    await cubit.load(_match);
    await Future<void>.delayed(Duration.zero);
    expect(scorers, ['Antigo', 'Fulano']);
    expect(repository.calls, 1);
    await sub.cancel();
  });

  test('falha marca o jogo e permite tentar de novo', () async {
    final repository = _FakeRepository()..fail = true;
    final cubit = _cubit(repository);

    await cubit.load(_match);
    expect(cubit.state[_match.detailsUrl]!.status, DetailsStatus.failed);

    repository.fail = false;
    await cubit.load(_match);
    expect(repository.calls, 2);
    expect(cubit.state[_match.detailsUrl]!.status, DetailsStatus.loaded);
  });

  test('detalhes: o cache vai e volta igual (sem números = nulo)', () {
    final details = _details('Fulano');
    final back = ScrapedMatchDetailsDTO.fromCache(details.toCache());
    expect(back, details);
    expect(ScrapedMatchDetailsDTO.fromCache(const ScrapedMatchDetailsDTO().toCache()), const ScrapedMatchDetailsDTO());
  });
}
