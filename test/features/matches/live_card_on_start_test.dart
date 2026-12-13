import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/sync_live_match_card_usecase.dart';

class _Repo implements IMatchesRepository {
  @override
  Future<Either<Failure, void>> setManualStatus({
    required String matchId,
    required MatchManualStatus status,
    String? stampField,
    List<String> clearFields = const [],
    Map<String, Object> fields = const {},
    String? season,
  }) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sync implements SyncLiveMatchCardUseCase {
  final calls = <(MatchDTO, bool)>[];
  final bool fail;

  _Sync({this.fail = false});

  @override
  Future<Either<Failure, void>> call({
    required MatchDTO match,
    MatchDTO? before,
    String? season,
    bool createIfMissing = false,
  }) async {
    calls.add((match, createIfMissing));
    return fail ? Left(ErrorWithMessage('falhou')) : const Right(null);
  }
}

void main() {
  const match = MatchDTO(id: 'm1', homeTeam: 'Casa', awayTeam: 'Fora', date: '01/11', time: '17:55');

  test('iniciar cria o card ao vivo (amistoso também)', () async {
    final sync = _Sync();
    final started = await SetMatchPhaseUseCase(_Repo(), sync)(match: match, phase: MatchPhase.start, season: '2026');
    expect(started.isRight, isTrue);
    expect(sync.calls, hasLength(1));
    expect(sync.calls.single.$1.manualStatus, MatchManualStatus.live);
    expect(sync.calls.single.$2, isTrue);
  });

  test('intervalo, 2º tempo, encerrar e pausar não mexem no card', () async {
    final sync = _Sync();
    final useCase = SetMatchPhaseUseCase(_Repo(), sync);
    for (final phase in [MatchPhase.halfTime, MatchPhase.secondHalf, MatchPhase.finish, MatchPhase.wait]) {
      await useCase(match: match, phase: phase);
    }
    expect(sync.calls, isEmpty);
  });

  test('falha no card não desfaz o início', () async {
    final started = await SetMatchPhaseUseCase(_Repo(), _Sync(fail: true))(match: match, phase: MatchPhase.start);
    expect(started.isRight, isTrue);
  });
}
