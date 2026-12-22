import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/datasources/matches_datasource.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delete_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_score_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';

class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _matches = [
  // Intermunicipal: um jogo com time da região e um entre times de fora.
  MatchDTO(id: 'a', homeTeam: 'Tigres', homeTeamId: 't1', awayTeam: 'Leões', awayTeamId: 't2', championshipId: 9),
  MatchDTO(id: 'b', homeTeam: 'Leões', homeTeamId: 't2', awayTeam: 'Unidos', awayTeamId: 't3', championshipId: 9),
];

class _Watch extends _Unused implements WatchMatchesUseCase {
  int? championshipId;

  @override
  Stream<Either<Failure, List<MatchDTO>>> call({
    int? championshipId,
    required MatchesFilter filter,
    String? region,
    String? season,
    DateTime? now,
  }) {
    this.championshipId = championshipId;
    return Stream.value(const Right(_matches));
  }
}

/// Times da região: só os Tigres.
class _RegionTeams extends _Unused implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.value(const Right([TeamDTO(id: 't1', name: 'Tigres', imageUrl: 'https://x/t1.png')]));
}

class _ByIds extends _Unused implements GetTeamsByIdsCacheFirstUseCase {
  final asked = <List<String>>[];

  @override
  Future<Either<Failure, List<TeamDTO>>> call({
    required List<String> ids,
    List<String> names = const [],
    String? season,
    bool force = false,
  }) async {
    asked.add(ids);
    return const Right([
      TeamDTO(id: 't2', name: 'Leões', imageUrl: 'https://x/t2.png', primaryColor: '#C62828'),
      TeamDTO(id: 't3', name: 'Unidos', imageUrl: 'https://x/t3.png'),
    ]);
  }
}

class _Score extends _Unused implements UpdateMatchScoreUseCase {}

class _Voting extends _Unused implements ToggleMatchVotingUseCase {}

class _Delete extends _Unused implements DeleteMatchUseCase {}

class _Phase extends _Unused implements SetMatchPhaseUseCase {}

class _Delay extends _Unused implements DelayMatchUseCase {}

void main() {
  test('competição: pede a consulta pela competição e completa os escudos dos times de fora', () async {
    final watch = _Watch();
    final byIds = _ByIds();
    final cubit = MatchesCubit(
        watch, _Score(), _Voting(), _Delete(), _RegionTeams(), _Phase(), _Delay(), null, null, null, byIds);
    addTearDown(cubit.close);
    cubit.watch(championshipId: 9, filter: MatchesFilter.all, region: 'Floresta', season: '2026');
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(watch.championshipId, 9);
    expect(cubit.state.matches, hasLength(2));
    expect(cubit.state.crestOf('Tigres'), 'https://x/t1.png');
    expect(cubit.state.crestOf('Leões'), 'https://x/t2.png');
    expect(cubit.state.crestOf('Unidos'), 'https://x/t3.png');
    expect(cubit.state.colorOf('Leões'), '#C62828');
    // Uma busca só, sem o time que a região já trouxe (ou que já foi pedido).
    expect(byIds.asked, hasLength(1));
    expect(byIds.asked.single, isNot(contains('t1')));
  });

  test('sem competição: não busca escudos de fora', () async {
    final byIds = _ByIds();
    final cubit = MatchesCubit(
        _Watch(), _Score(), _Voting(), _Delete(), _RegionTeams(), _Phase(), _Delay(), null, null, null, byIds);
    addTearDown(cubit.close);
    cubit.watch(filter: MatchesFilter.all, region: 'Floresta', season: '2026');
    await Future<void>.delayed(Duration.zero);
    expect(byIds.asked, isEmpty);
  });

  test('ordem da consulta por competição: mais recentes primeiro, sem data no fim', () {
    final list = [
      MatchDTO(homeTeam: 'A', awayTeam: 'B', id: '1', registeredAt: DateTime(2026, 1, 1)),
      const MatchDTO(homeTeam: 'A', awayTeam: 'B', id: '2'),
      MatchDTO(homeTeam: 'A', awayTeam: 'B', id: '3', registeredAt: DateTime(2026, 3, 1)),
    ]..sort(MatchesDataSource.newestFirst);
    expect(list.map((m) => m.id), ['3', '1', '2']);
  });
}
