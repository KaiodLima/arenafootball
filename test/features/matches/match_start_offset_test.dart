import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_report_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/start_match_sheet.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/create_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Partida das 16:00 (Brasília) de 29/11/2026; "agora" = 16:22 em Brasília.
const _match = MatchDTO(id: 'm1', homeTeam: 'Alfa', awayTeam: 'Beta', date: '29/11/2026', time: '16:00');
final _now = DateTime.utc(2026, 11, 29, 19, 22);

class _Squads implements WatchTeamPlayersUseCase {
  @override
  Stream<Either<Failure, List<PlayerDTO>>> call({String teamId = '', required String teamName, String? season}) =>
      Stream.value(const Right([]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Save implements SaveMatchReportUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Phase implements SetMatchPhaseUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Voting implements ToggleMatchVotingUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Create implements CreatePlayerUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Delay implements DelayMatchUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region implements GetRegionMatchesCacheFirstUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Widget child) => MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

/// Abre a folha num botão e guarda o resultado.
Future<List<int?>> _open(WidgetTester tester, {bool secondHalf = false, MatchDTO match = _match}) async {
  final results = <int?>[];
  await tester.pumpWidget(_host(Builder(
    builder: (context) => TextButton(
      onPressed: () async => results.add(await showStartMatchSheet(context, match, secondHalf: secondHalf, now: _now)),
      child: const Text('abrir'),
    ),
  )));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  group('sugestão pelo horário', () {
    test('minutos desde o horário marcado (Brasília), de 0 a 120', () {
      expect(MatchClock.suggestedStartOffset(_match, _now), 22);
      expect(MatchClock.suggestedStartOffset(_match, DateTime.utc(2026, 11, 29, 18, 50)), 0);
      expect(MatchClock.suggestedStartOffset(_match, DateTime.utc(2026, 11, 29, 23)), 120);
      expect(MatchClock.suggestedStartOffset(_match.copyWith(time: ''), _now), 0);
    });
  });

  group('folha de início', () {
    testWidgets('padrão = o horário ("Pelo horário, ~22 min") e confirma com os minutos', (tester) async {
      final results = await _open(tester);
      expect(find.text('Quando a bola rolou?'), findsOneWidget);
      expect(find.text('Pelo horário, ~22 min'), findsOneWidget);
      expect(find.text('Começou há 22 min'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('start-offset-confirm')));
      await tester.pumpAndSettle();
      expect(results, [22]);
    });

    testWidgets('"Agora" e as fichas trocam o botão; "Outro" abre o −/+', (tester) async {
      final results = await _open(tester);
      await tester.tap(find.text('Agora'));
      await tester.pump();
      expect(find.text('Começou agora'), findsOneWidget);
      await tester.tap(find.text('10 min'));
      await tester.pump();
      expect(find.text('Começou há 10 min'), findsOneWidget);
      await tester.tap(find.text('Outro'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('start-offset-more')));
      await tester.tap(find.byKey(const ValueKey('start-offset-more')));
      await tester.pump();
      expect(find.text('12 min'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('start-offset-confirm')));
      await tester.pumpAndSettle();
      expect(results, [12]);
    });

    testWidgets('2º tempo: começa em "agora" (sem sugestão)', (tester) async {
      final results = await _open(tester, secondHalf: true);
      expect(find.text('Quando começou o 2º tempo?'), findsOneWidget);
      expect(find.text('2º tempo começou agora'), findsOneWidget);
      await tester.tap(find.text('5 min'));
      await tester.pump();
      expect(find.text('2º tempo começou há 5 min'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('start-offset-confirm')));
      await tester.pumpAndSettle();
      expect(results, [5]);
    });

    testWidgets('sugestão igual a uma ficha marca a própria ficha', (tester) async {
      final at20 = _match.copyWith(time: '16:02');
      final results = await _open(tester, match: at20);
      expect(find.text('Pelo horário, ~20 min'), findsOneWidget);
      expect(find.text('20 min'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('start-offset-confirm')));
      await tester.pumpAndSettle();
      expect(results, [20]);
    });
  });

  group('escalação confirmada depois do início', () {
    const lineup = MatchLineup(
      home: [
        LineupEntry(playerId: 'a', playerName: 'A'),
        LineupEntry(playerId: 'b', playerName: 'B'),
        LineupEntry(playerId: 'r', playerName: 'R', starter: false),
      ],
      away: [LineupEntry(playerId: 'x', playerName: 'X')],
    );

    test('em campo: titulares da escalação, sem olhar a hora da confirmação', () {
      final late = _match.copyWith(
        manualStatus: MatchManualStatus.live,
        startedAt: DateTime.utc(2026, 11, 29, 19),
        lineup: lineup,
        lineupConfirmed: true,
        lineupConfirmedAt: () => DateTime.utc(2026, 11, 29, 19, 30),
      );
      final onField = MatchReport.onField(
        lineup: late.lineup.home,
        substitutions: late.substitutions,
        bookings: late.bookings,
        side: MatchSide.home,
      );
      expect(onField, {'a', 'b'});
    });

    test('começou: o aviso diz que os titulares contam desde o início', () async {
      final c = MatchReportCubit(_Squads(), _Save(), _Phase(), _Voting(), _Create(), _Delay(), _Region());
      addTearDown(c.close);
      await c.load(match: _match.copyWith(lineup: lineup, manualStatus: MatchManualStatus.live));
      c.confirmLineup(now: _now);
      expect(c.state.match!.lineupConfirmed, isTrue);
      expect(c.state.notice, MatchReportNotice.lineupConfirmedLate);
    });

    test('antes do jogo: o aviso de sempre', () async {
      final c = MatchReportCubit(_Squads(), _Save(), _Phase(), _Voting(), _Create(), _Delay(), _Region());
      addTearDown(c.close);
      await c.load(match: _match.copyWith(lineup: lineup));
      c.confirmLineup(now: DateTime.utc(2026, 11, 29, 18));
      expect(c.state.notice, MatchReportNotice.lineupConfirmed);
      expect(MatchReport.kickedOff(_match, _now), isTrue);
      expect(MatchReport.kickedOff(_match.copyWith(manualStart: true), _now), isFalse);
      expect(MatchReport.kickedOff(_match.copyWith(manualStatus: MatchManualStatus.waiting), _now), isFalse);
    });
  });
}
