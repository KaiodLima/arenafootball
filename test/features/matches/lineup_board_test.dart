import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/lineup_board.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_report_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/page/match_report_page.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/create_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

PlayerDTO _p(String id, String name, PlayerPosition? position) =>
    PlayerDTO(id: id, name: name, team: 'Alfa', teamId: 'tA', position: position?.key ?? '');

// Elenco fora de ordem, com acento e sem posição.
final _squad = [
  _p('a1', 'Zeca', PlayerPosition.forward),
  _p('a2', 'Álvaro', PlayerPosition.goalkeeper),
  _p('a3', 'Bruno', PlayerPosition.defender),
  _p('a4', 'Caio', null),
  _p('a5', 'Ana', PlayerPosition.forward),
  _p('a6', 'Diego', PlayerPosition.midfielder),
  _p('a7', 'Edu', PlayerPosition.fullBack),
  _p('a8', 'Fábio', PlayerPosition.defensiveMidfielder),
  _p('a9', 'Gil', PlayerPosition.defender),
  _p('a10', 'Hugo', PlayerPosition.goalkeeper),
];

class _Squads implements WatchTeamPlayersUseCase {
  @override
  Stream<Either<Failure, List<PlayerDTO>>> call({String teamId = '', required String teamName, String? season}) =>
      Stream.value(Right(teamName == 'Alfa' ? _squad : const <PlayerDTO>[]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Save implements SaveMatchReportUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Delay implements DelayMatchUseCase {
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

class _RegionMatches implements GetRegionMatchesCacheFirstUseCase {
  @override
  Future<Either<Failure, List<MatchDTO>>> latest({required String region, String? season, bool force = false}) async =>
      const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LineupBoard', () {
    test('blocos na ordem do campo, por número e nome sem acento', () {
      final sections = LineupBoard.sections(_squad, const [LineupEntry(playerId: 'a1', playerName: 'Zeca', number: 9)]);
      expect(sections.map((s) => s.position), [
        PlayerPosition.goalkeeper,
        PlayerPosition.defender,
        PlayerPosition.fullBack,
        PlayerPosition.defensiveMidfielder,
        PlayerPosition.midfielder,
        PlayerPosition.forward,
        null,
      ]);
      expect(sections.first.players.map((p) => p.name), ['Álvaro', 'Hugo']);
      // Com número antes dos sem número.
      expect(sections[5].players.map((p) => p.name), ['Zeca', 'Ana']);
    });

    test('titulares por linha e aviso sem goleiro', () {
      final starters = [_squad[0], _squad[2], _squad[6], _squad[5]];
      final counts = LineupBoard.lineCounts(starters);
      expect((counts.goalkeepers, counts.defenders, counts.midfielders, counts.forwards), (0, 2, 1, 1));
      expect(LineupBoard.missingGoalkeeper(starters), isTrue);
      expect(LineupBoard.missingGoalkeeper([...starters, _squad[1]]), isFalse);
      expect(LineupBoard.missingGoalkeeper(const []), isFalse);
      // Titular sem posição: não dá para saber.
      expect(LineupBoard.missingGoalkeeper([...starters, _squad[3]]), isFalse);
    });

    test('busca sem acento', () {
      expect(LineupBoard.search(_squad, 'alv').map((p) => p.id), ['a2']);
      expect(LineupBoard.search(_squad, 'FABIO').map((p) => p.id), ['a8']);
      expect(LineupBoard.search(_squad, '  '), hasLength(_squad.length));
    });

    test('recolhido por padrão com o time completo', () {
      expect(LineupBoard.collapsedByDefault(10), isFalse);
      expect(LineupBoard.collapsedByDefault(11), isTrue);
    });
  });

  testWidgets('aba Escalação: setores, resumo, busca e recolher', (tester) async {
    tester.view.physicalSize = const Size(1080, 9000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final cubit = MatchReportCubit(_Squads(), _Save(), _Phase(), _Voting(), _Create(), _Delay(), _RegionMatches());
    await cubit.load(
      match: const MatchDTO(
        id: 'm1',
        homeTeam: 'Alfa',
        awayTeam: 'Beta',
        homeTeamId: 'tA',
        awayTeamId: 'tB',
        lineup: MatchLineup(home: [LineupEntry(playerId: 'a1', playerName: 'Zeca', starter: true, number: 9)]),
      ),
    );
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: BlocProvider.value(value: cubit, child: const MatchReportPage()),
    ));
    await tester.pump();
    await tester.tap(find.text('Escalação'));
    await tester.pumpAndSettle();

    // Resumo: 1 atacante titular e o aviso sem goleiro.
    expect(find.text('1 ATA'), findsOneWidget);
    expect(find.byKey(const ValueKey('report-no-goalkeeper')), findsOneWidget);

    // Não relacionados: 9, por setor, com a busca.
    expect(find.text('NÃO RELACIONADOS (9)'), findsOneWidget);
    expect(find.text('Goleiros · 2'), findsOneWidget);
    expect(find.text('Sem posição · 1'), findsOneWidget);
    final top = tester.getTopLeft(find.text('Álvaro')).dy;
    expect(top, lessThan(tester.getTopLeft(find.text('Bruno')).dy));
    expect(tester.getTopLeft(find.text('Bruno')).dy, lessThan(tester.getTopLeft(find.text('Caio')).dy));

    await tester.enterText(find.byKey(const ValueKey('report-lineup-search-casa')), 'fab');
    await tester.pumpAndSettle();
    expect(find.text('Fábio'), findsOneWidget);
    expect(find.text('Bruno'), findsNothing);

    // Recolher e abrir.
    await tester.tap(find.byKey(const ValueKey('report-unrelated-casa')));
    await tester.pumpAndSettle();
    expect(find.text('Fábio'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('report-unrelated-casa')));
    await tester.pumpAndSettle();
    expect(find.text('Fábio'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cubit.close();
  });
}
