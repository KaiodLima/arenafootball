import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/refresh_waiter.dart';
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
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/features/teams/domain/usecases/watch_teams_usecase.dart';
import 'package:arena_soccer/features/teams/presentation/bloc/teams_cubit.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';

/// Cada chamada abre uma escuta nova (como reabrir a consulta do Firestore).
class _WatchTeams implements WatchTeamsUseCase {
  final List<StreamController<Either<Failure, List<TeamDTO>>>> streams = [];

  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season}) {
    final controller = StreamController<Either<Failure, List<TeamDTO>>>();
    streams.add(controller);
    return controller.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Waiter with RefreshWaiter {}

class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _WatchMatches extends _Unused implements WatchMatchesUseCase {
  int calls = 0;

  @override
  Stream<Either<Failure, List<MatchDTO>>> call({
    int? championshipId,
    required MatchesFilter filter,
    String? region,
    String? season,
    DateTime? now,
  }) {
    calls++;
    return Stream.value(const Right([]));
  }
}

class _Crests extends _Unused implements GetTeamsCacheFirstUseCase {
  final List<bool> forced = [];

  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) {
    forced.add(force);
    return const Stream.empty();
  }
}

class _Score extends _Unused implements UpdateMatchScoreUseCase {}

class _Voting extends _Unused implements ToggleMatchVotingUseCase {}

class _Delete extends _Unused implements DeleteMatchUseCase {}

class _Phase extends _Unused implements SetMatchPhaseUseCase {}

class _Delay extends _Unused implements DelayMatchUseCase {}

void main() {
  group('RefreshWaiter', () {
    test('termina quando chega a resposta (depois do mínimo)', () async {
      final waiter = _Waiter();
      var done = false;
      final future = waiter
          .startRefreshWait(minimum: const Duration(milliseconds: 20), limit: const Duration(seconds: 5))
          .then((_) => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(done, isFalse);
      waiter.markResponded();
      await future;
      expect(done, isTrue);
    });

    test('termina no limite de tempo sem resposta', () async {
      final waiter = _Waiter();
      final watch = Stopwatch()..start();
      await waiter.startRefreshWait(minimum: Duration.zero, limit: const Duration(milliseconds: 50));
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(45));
    });
  });

  test('TeamsCubit.refresh reabre a escuta e espera a resposta', () async {
    final useCase = _WatchTeams();
    final cubit = TeamsCubit(useCase)..watch(region: 'Floresta', season: '2025');
    expect(useCase.streams, hasLength(1));

    var done = false;
    final refresh = cubit.refresh().then((_) => done = true);
    expect(useCase.streams, hasLength(2));
    await Future<void>.delayed(RefreshWaiter.minimumDuration + const Duration(milliseconds: 50));
    expect(done, isFalse);

    useCase.streams.last.add(const Right([]));
    await refresh;
    expect(done, isTrue);
    await cubit.close();
  });

  test('MatchesCubit.refresh reabre as partidas e relê os escudos sem o cache', () async {
    final watch = _WatchMatches();
    final crests = _Crests();
    final cubit = MatchesCubit(watch, _Score(), _Voting(), _Delete(), crests, _Phase(), _Delay())
      ..watch(filter: MatchesFilter.today, region: 'Floresta', season: '2025');
    await cubit.refresh();
    expect(watch.calls, 2);
    expect(crests.forced, [false, true]);
    await cubit.close();
  });

  testWidgets('puxar um estado vazio chama o onRefresh', (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ArenaRefresh(
          onRefresh: () async => calls++,
          child: const RefreshableFill(child: Center(child: Text('vazio'))),
        ),
      ),
    ));
    await tester.fling(find.text('vazio'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });
}
