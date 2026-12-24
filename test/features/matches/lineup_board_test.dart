import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/lineup_board.dart';
import 'package:arena_soccer/features/matches/domain/lineup_pitch_preview.dart';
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
import 'package:arena_soccer/utils/constants/app_colors.dart';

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

    // O elenco inteiro (10) num bloco só, com a busca; sem o bloco dos não relacionados.
    expect(find.text('ELENCO (10)'), findsOneWidget);
    expect(find.textContaining('NÃO RELACIONADOS'), findsNothing);
    // Blocos por posição, na ordem do campo; cada atleta abaixo do rótulo do bloco dele.
    expect(find.text('Goleiros · 2'), findsOneWidget);
    expect(find.text('Sem posição · 1'), findsOneWidget);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Goleiros · 2'), lessThan(top('Álvaro')));
    expect(top('Álvaro'), lessThan(top('Zagueiros · 2')));
    expect(tester.getTopLeft(find.text('Álvaro')).dx, lessThan(tester.getTopLeft(find.text('Hugo')).dx));
    expect(top('Zagueiros · 2'), lessThan(top('Bruno')));
    expect(top('Bruno'), lessThan(top('Sem posição · 1')));
    expect(top('Sem posição · 1'), lessThan(top('Caio')));

    await tester.enterText(find.byKey(const ValueKey('report-lineup-search-casa')), 'fab');
    await tester.pumpAndSettle();
    expect(find.text('Fábio'), findsOneWidget);
    expect(find.text('Bruno'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('report-lineup-search-casa')), '');
    await tester.pumpAndSettle();

    // Titular em verde claro; os outros em branco.
    Color colorOf(String id) =>
        ((tester.widget<Container>(find.descendant(
                    of: find.byKey(ValueKey('report-card-$id')), matching: find.byType(Container)).first))
                .decoration! as BoxDecoration)
            .color!;
    expect(colorOf('a1'), AppColors.primarySoft);
    expect(colorOf('a3'), AppColors.surface);

    // TIT num não relacionado: vira titular (verde) e o cartão não sai do lugar.
    final before = tester.getTopLeft(find.byKey(const ValueKey('report-card-a3')));
    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('report-card-a3')), matching: find.byKey(const ValueKey('report-role-starter'))));
    // O campinho flutuante aparece (anima sem parar): sem pumpAndSettle.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(colorOf('a3'), AppColors.primarySoft);
    expect(tester.getTopLeft(find.byKey(const ValueKey('report-card-a3'))), before);
    expect(tester.takeException(), isNull);
    await cubit.close();
  });

  test('sectionsForSlot: posições que combinam com a vaga primeiro, sem posição no fim', () {
    final f = Formation.parse('4-3-3')!;
    final lineup = [const LineupEntry(playerId: 'a5', playerName: 'Ana', number: 7)];
    List<PlayerPosition?> order(int slot) =>
        LineupBoard.sectionsForSlot(_squad, lineup, f, slot).map((s) => s.position).toList();
    // Vaga 9 = ATA.
    expect(order(9).first, PlayerPosition.forward);
    expect(order(9).last, isNull);
    // Vaga 0 = GOL.
    expect(order(0).first, PlayerPosition.goalkeeper);
    expect(order(0).last, isNull);
    // Dentro do bloco: número e depois nome (Ana 7 antes de Zeca sem número).
    final forwards = LineupBoard.sectionsForSlot(_squad, lineup, f, 9).first.players.map((p) => p.name);
    expect(forwards, ['Ana', 'Zeca']);
  });

  group('LineupPitchPreview', () {
    test('vagas vazias: as livres da formação, nos lugares delas', () {
      final lineup = [
        const LineupEntry(playerId: 'a2', playerName: 'Álvaro', slot: 0),
        const LineupEntry(playerId: 'a1', playerName: 'Zeca', slot: 9),
      ];
      final empty = LineupPitchPreview.emptySpots(lineup, '4-3-3');
      expect(empty.map((e) => e.slot), [1, 2, 3, 4, 5, 6, 7, 8, 10]);
      final spots = LineupPitchPreview.spots(lineup, '4-3-3', const {});
      // As linhas da defesa ficam abaixo das do ataque (y cresce para o gol).
      final striker = spots.firstWhere((s) => s.entry.playerId == 'a1');
      expect(empty.firstWhere((e) => e.slot == 10).y, closeTo(striker.y, 0.001));
      expect(empty.firstWhere((e) => e.slot == 1).y, greaterThan(striker.y));
      expect(LineupPitchPreview.emptySpots(lineup, null), isEmpty);
      // Titular fora das vagas: sem vagas vazias (layout pela posição).
      expect(LineupPitchPreview.emptySpots([...lineup, const LineupEntry(playerId: 'x', playerName: 'X')], '4-3-3'),
          isEmpty);
    });

    final positions = {for (final p in _squad) p.id: p.position};

    test('sem formação: pelas linhas da posição, só os titulares', () {
      final spots = LineupPitchPreview.spots(
        const [
          LineupEntry(playerId: 'a2', playerName: 'Álvaro', starter: true),
          LineupEntry(playerId: 'a1', playerName: 'Zeca', starter: true),
          LineupEntry(playerId: 'a3', playerName: 'Bruno', starter: true),
          LineupEntry(playerId: 'a9', playerName: 'Gil', starter: false),
        ],
        null,
        positions,
      );
      final byId = {for (final s in spots) s.entry.playerId: s};
      expect(byId.keys, unorderedEquals(['a2', 'a1', 'a3']));
      // Goleiro embaixo, atacante no alto, zagueiro entre os dois.
      expect(byId['a2']!.y, greaterThan(byId['a3']!.y));
      expect(byId['a3']!.y, greaterThan(byId['a1']!.y));
      expect(LineupPitchPreview.formationOf(spots, null), isNull);
    });

    test('com a formação e as vagas completas: cada um na vaga', () {
      final lineup = [
        for (var i = 0; i < 7; i++)
          LineupEntry(playerId: _squad[i].id, playerName: _squad[i].name, starter: true, slot: i),
      ];
      final spots = LineupPitchPreview.spots(lineup, '3-2-1', positions);
      expect(spots, hasLength(7));
      expect(spots.every((s) => s.slot != null), isTrue);
      expect(LineupPitchPreview.formationOf(spots, '3-2-1')?.code, '3-2-1');
      // Vaga 0 = goleiro, o mais baixo do campo.
      final keeper = spots.firstWhere((s) => s.slot == 0);
      expect(spots.every((s) => s.y <= keeper.y), isTrue);
    });
  });

  testWidgets('campinho flutuante: aparece ao escalar, troca, arrasta, oculta e some ao confirmar', (tester) async {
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
        lineup: MatchLineup(
          home: [
            LineupEntry(playerId: 'a1', playerName: 'Zeca', starter: true, number: 9),
            LineupEntry(playerId: 'a2', playerName: 'Álvaro', starter: true, number: 1),
            LineupEntry(playerId: 'a7', playerName: 'Edu', starter: false, number: 13),
          ],
          away: [LineupEntry(playerId: 'b1', playerName: 'Beto', starter: true)],
        ),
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
    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final card = find.byKey(const ValueKey('floating-pitch'));
    Finder highlightOn(String id) => find.descendant(
        of: find.byKey(ValueKey('pitch-preview-$id')), matching: find.byKey(const ValueKey('pitch-preview-highlight')));
    expect(card, findsNothing);

    // Marca o reserva Edu como titular: o campinho aparece com ele em destaque.
    final eduRow = find.ancestor(
        of: find.text('Edu'), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_PlayerCard'));
    await tester.tap(find.descendant(of: eduRow, matching: find.byKey(const ValueKey('report-role-starter'))));
    await settle();
    expect(card, findsOneWidget);
    expect(highlightOn('a7'), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('Livre')), findsOneWidget);

    // Tocar noutra ficha troca o destaque.
    await tester.tap(find.byKey(const ValueKey('pitch-preview-a1')));
    await settle();
    expect(highlightOn('a1'), findsOneWidget);
    expect(find.text('9 · Zeca'), findsOneWidget);

    // Arrastar pela barra move o cartão.
    final before = tester.getTopLeft(card);
    await tester.drag(find.byKey(const ValueKey('floating-pitch-handle')), const Offset(-120, -300));
    await settle();
    final after = tester.getTopLeft(card);
    expect(after.dx, lessThan(before.dx));
    expect(after.dy, lessThan(before.dy));

    // O "x" oculta; tocar num titular mostra de novo, no mesmo lugar.
    await tester.tap(find.byKey(const ValueKey('floating-pitch-hide')));
    await settle();
    expect(card, findsNothing);
    await tester.tap(find.byKey(const ValueKey('report-starter-a2')));
    await settle();
    expect(card, findsOneWidget);
    expect(highlightOn('a2'), findsOneWidget);
    expect(tester.getTopLeft(card), after);

    // Confirmar as escalações: some.
    await tester.tap(find.byKey(const ValueKey('report-lineups-confirm')));
    await settle();
    expect(card, findsNothing);
    expect(tester.takeException(), isNull);
    await cubit.close();
  });

  testWidgets('campinho flutuante: escolhe a formação e preenche a vaga vazia com um do elenco', (tester) async {
    tester.view.physicalSize = const Size(1080, 9000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final cubit = MatchReportCubit(_Squads(), _Save(), _Phase(), _Voting(), _Create(), _Delay(), _RegionMatches());
    await cubit.load(
      match: const MatchDTO(id: 'm1', homeTeam: 'Alfa', awayTeam: 'Beta', homeTeamId: 'tA', awayTeamId: 'tB'),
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
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Finder row(String name) => find.ancestor(
        of: find.text(name), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_PlayerCard'));
    // Escala o goleiro Álvaro (os não relacionados já abertos, sem titulares).
    await tester.tap(find.descendant(of: row('Álvaro'), matching: find.byKey(const ValueKey('report-role-starter'))));
    await settle();
    expect(find.byKey(const ValueKey('floating-pitch')), findsOneWidget);

    // Formação pelo cartão: com 1 titular aparecem as de 5, 7 e 11.
    await tester.tap(find.byKey(const ValueKey('floating-pitch-formation')));
    await settle();
    expect(find.byKey(const ValueKey('formation-group-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('formation-group-11')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('formation-option-4-3-3')));
    await settle();
    expect(cubit.state.match!.formations, {MatchSide.home: '4-3-3'});
    expect(find.descendant(of: find.byKey(const ValueKey('floating-pitch')), matching: find.text('4-3-3')),
        findsOneWidget);
    // 10 vagas vazias (o goleiro ficou no gol).
    expect(find.byKey(const ValueKey('pitch-empty-0')), findsNothing);
    for (var slot = 1; slot <= 10; slot++) {
      expect(find.byKey(ValueKey('pitch-empty-$slot')), findsOneWidget);
    }

    // Vaga do centroavante: o atacante Zeca vem primeiro e entra titular nela.
    await tester.tap(find.byKey(const ValueKey('pitch-empty-9')));
    await settle();
    expect(find.text('DO ELENCO'), findsOneWidget);
    // Agrupados por posição: o bloco dos atacantes (Zeca) acima do dos zagueiros.
    final forwards = find.byKey(const ValueKey('slot-section-elenco-atacante'));
    expect(forwards, findsOneWidget);
    expect(find.descendant(of: forwards, matching: find.text('Atacantes · 2')), findsOneWidget);
    final zeca = tester.getTopLeft(find.byKey(const ValueKey('slot-player-a1'))).dy;
    expect(tester.getTopLeft(forwards).dy, lessThan(zeca));
    expect(zeca, lessThan(tester.getTopLeft(find.byKey(const ValueKey('slot-section-elenco-zagueiro'))).dy));
    expect(find.byKey(const ValueKey('slot-section-titulares-goleiro')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('slot-player-a1')));
    await settle();
    final entry = cubit.state.match!.lineup.home.firstWhere((e) => e.playerId == 'a1');
    expect(entry.starter, isTrue);
    expect(entry.slot, 9);
    expect(find.byKey(const ValueKey('pitch-empty-9')), findsNothing);
    expect(
      find.descendant(
          of: find.byKey(const ValueKey('pitch-preview-a1')),
          matching: find.byKey(const ValueKey('pitch-preview-highlight'))),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('floating-pitch-hide')));
    await settle();
    await cubit.close();
  });

  testWidgets('número da camisa: salvar e fechar sem erro', (tester) async {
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

    Future<void> closeWith(String button) async {
      await tester.tap(find.text('9').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '7');
      await tester.tap(find.text(button).last);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
    }

    await closeWith('Cancelar');
    expect(cubit.state.match!.lineup.home.single.number, 9);
    await closeWith('SALVAR');
    expect(cubit.state.match!.lineup.home.single.number, 7);
    expect(tester.takeException(), isNull);
    await cubit.close();
  });

  /// Súmula aberta na aba Escalação com [lineup] no mandante.
  Future<MatchReportCubit> openLineupTab(WidgetTester tester, List<LineupEntry> lineup, {GlobalKey? boundary}) async {
    final cubit = MatchReportCubit(_Squads(), _Save(), _Phase(), _Voting(), _Create(), _Delay(), _RegionMatches());
    await cubit.load(
      match: MatchDTO(
        id: 'm1',
        homeTeam: 'Alfa',
        awayTeam: 'Beta',
        homeTeamId: 'tA',
        awayTeamId: 'tB',
        lineup: MatchLineup(home: lineup),
      ),
    );
    await tester.pumpWidget(RepaintBoundary(
      key: boundary ?? UniqueKey(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        theme: ThemeData(fontFamily: 'Roboto'),
        home: BlocProvider.value(value: cubit, child: const MatchReportPage()),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Escalação'));
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('grade da escalação: cabe em 320 px, número e TIT | RES no cartão', (tester) async {
    tester.view.physicalSize = const Size(320, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = await openLineupTab(tester, const [
      LineupEntry(playerId: 'a1', playerName: 'Zeca', number: 9),
      LineupEntry(playerId: 'a7', playerName: 'Edu', starter: false),
    ]);
    addTearDown(cubit.close);
    expect(tester.takeException(), isNull);
    expect(find.text('TIT'), findsWidgets);
    expect(find.text('RES'), findsWidgets);
    final edu = find.ancestor(
        of: find.text('Edu'), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_PlayerCard'));
    expect(tester.getSize(edu).width, lessThan(110), reason: '3 por linha');
    // Reserva sem número: o selo com o lápis abre a edição.
    await tester.tap(find.descendant(of: edu, matching: find.byIcon(Icons.edit_rounded)));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('prévia da grade da escalação', (tester) async {
    Future<void> font(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final file = File(path);
        if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
      await loader.load();
    }

    await tester.runAsync(() async {
      await font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    Directory('build/lineup_grid_previews').createSync(recursive: true);
    tester.view.physicalSize = const Size(780, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final cases = {
      'misto': const [
        LineupEntry(playerId: 'a1', playerName: 'Zeca', number: 9),
        LineupEntry(playerId: 'a2', playerName: 'Álvaro', number: 1),
        LineupEntry(playerId: 'a3', playerName: 'Bruno'),
        LineupEntry(playerId: 'a7', playerName: 'Edu', starter: false, number: 13),
      ],
    };
    for (final entry in cases.entries) {
      final key = GlobalKey();
      final cubit = await openLineupTab(tester, entry.value, boundary: key);
      addTearDown(cubit.close);
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      File('build/lineup_grid_previews/${entry.key}.png').writeAsBytesSync(png!);
    }
  }, skip: Platform.environment['LINEUP_GRID_PREVIEW'] != '1');
}
