import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_checkpoint.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_checkpoint_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_home_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_home_page.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_team_by_name_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _NoTeam implements GetTeamByNameCacheFirstUseCase {
  @override
  Stream<Either<Failure, TeamDTO?>> call(String name, {String id = '', bool force = false}) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child, {Map<String, WidgetBuilder> routes = const {}}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routes: routes,
      home: child,
    );

/// Um chute que entra na cobrança [setup].
FreeKickShot _goalShot(FreeKickSetup setup) {
  for (var p = 0.4; p <= 0.8; p += 0.02) {
    for (var yaw = -0.36; yaw <= 0.36; yaw += 0.01) {
      for (final c in [-1.0, -0.5, 0.0, 0.5, 1.0]) {
        final shot = FreeKickShot(power: p, yaw: yaw, curve: c);
        final sim = FreeKickSim(setup, shot)..run();
        if (sim.outcome == FreeKickOutcome.goal) return shot;
      }
    }
  }
  throw StateError('sem gol');
}

FreeKickGameCubit _cubit(PreferencesService prefs, {int startLevel = 1, String uid = 'u', int seed = 5}) =>
    FreeKickGameCubit(
      GetFreeKickStatsUseCase(prefs),
      SaveFreeKickStatsUseCase(prefs),
      uid: uid,
      seed: seed,
      startLevel: startLevel,
      getCheckpoint: GetFreeKickCheckpointUseCase(prefs),
      saveCheckpoints: SaveFreeKickCheckpointUseCase(prefs),
    );

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _fonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
  await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
  await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
  await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FreeKickAds.adsOnForTest = null;
  });
  tearDown(() {
    FreeKickAds.adsOnForTest = null;
    FreeKickAds.watchVideo = (_) async => RewardedOutcome.failed;
  });

  group('domínio', () {
    test('a 1ª fase de cada cenário', () {
      expect(FreeKickCheckpoint.levelOf(FreeKickVenue.dirt), 1);
      expect(FreeKickCheckpoint.levelOf(FreeKickVenue.dirtMud), 3);
      expect(FreeKickCheckpoint.levelOf(FreeKickVenue.finale), 17);
      for (final venue in FreeKickVenue.values) {
        expect(FreeKickVenue.forLevel(FreeKickCheckpoint.levelOf(venue)), venue);
      }
    });

    test('só oferece ao chegar num cenário novo, além do salvo, fora do teste do admin', () {
      expect(FreeKickCheckpoint.offered(level: 3, goals: 6, saved: 0), isTrue);
      expect(FreeKickCheckpoint.offered(level: 17, goals: 48, saved: 5), isTrue);
      // Terrão, fase do meio do cenário, já com gol na fase, já salvo, teste.
      expect(FreeKickCheckpoint.offered(level: 1, goals: 0, saved: 0), isFalse);
      expect(FreeKickCheckpoint.offered(level: 4, goals: 9, saved: 0), isFalse);
      expect(FreeKickCheckpoint.offered(level: 3, goals: 7, saved: 0), isFalse);
      expect(FreeKickCheckpoint.offered(level: 3, goals: 6, saved: 3), isFalse);
      expect(FreeKickCheckpoint.offered(level: 3, goals: 6, saved: 5), isFalse);
      expect(FreeKickCheckpoint.offered(level: 3, goals: 6, saved: 0, skipped: true), isFalse);
    });

    test('começar de um ponto salvo: a fase, 0 pontos, 3 vidas e os gols feitos', () {
      final start = FreeKickCareer.startAt(5);
      expect(start.level, 5);
      expect(start.score, 0);
      expect(start.halfLives, FreeKickCareer.maxHalfLives);
      expect(start.scored, 0);
      const goal = FreeKickGoalInfo(x: 0, y: 1, target: false, corner: false, woodwork: false, noChance: false);
      final (afterGoal, _) = start.apply(FreeKickOutcome.goal, goal: goal);
      expect(afterGoal.scored, 1);
      final (afterMiss, _) = afterGoal.apply(FreeKickOutcome.saved);
      expect(afterMiss.scored, 1);
      expect(afterMiss.withExtraLife().startGoals, start.startGoals);
      expect(afterMiss.skipLevel().startGoals, start.startGoals);
      var over = afterMiss;
      while (!over.over) {
        (over, _) = over.apply(FreeKickOutcome.saved);
      }
      expect(over.continueRun().scored, 1);
      expect(FreeKickCareer.startAt(1).goals, 0);
    });
  });

  group('cubit', () {
    test('começa na fase salva e as estatísticas contam só os gols feitos', () async {
      final prefs = PreferencesService();
      final cubit = _cubit(prefs, startLevel: 5);
      addTearDown(cubit.close);
      expect(cubit.state.setup.level, 5);
      expect(cubit.state.career.score, 0);
      cubit.shoot(_goalShot(cubit.state.setup));
      while (cubit.state.phase == FreeKickPhase.flying) {
        cubit.tick(1 / 30);
      }
      expect(cubit.state.career.scored, 1);
      await cubit.finish();
      final stats = await GetFreeKickStatsUseCase(prefs)('u');
      expect(stats.goals, 1);
      expect(stats.bestLevel, 5);
    });

    test('salvar grava a fase; o "Jogar de novo" de um ponto salvo usa o novo', () async {
      final prefs = PreferencesService();
      await prefs.setFreeKickCheckpoint('u', 3);
      final cubit = _cubit(prefs, startLevel: 3);
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.checkpoint, 3);
      // Mesma fase do salvo: não grava.
      expect(await cubit.saveCheckpoint(), isFalse);
      cubit.skipLevel();
      cubit.skipLevel();
      expect(cubit.state.setup.level, 5);
      expect(await cubit.saveCheckpoint(), isTrue);
      expect(await GetFreeKickCheckpointUseCase(prefs)('u'), 5);
      expect(cubit.state.checkpoint, 5);
      await cubit.finish();
      cubit.restart();
      expect(cubit.state.setup.level, 5);
      expect(cubit.state.career.goals, 12);
    });

    test('começou do início: o "Jogar de novo" segue no início', () async {
      final prefs = PreferencesService();
      final cubit = _cubit(prefs);
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);
      cubit.skipLevel();
      cubit.skipLevel();
      expect(await cubit.saveCheckpoint(), isTrue);
      await cubit.finish();
      cubit.restart();
      expect(cubit.state.setup.level, 1);
      expect(cubit.state.checkpoint, 3);
    });
  });

  group('telas', () {
    Future<FreeKickGameCubit> pumpGame(WidgetTester tester, PreferencesService prefs,
        {double width = 390, String uid = 'u'}) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Chegando na fase 3 sem nada salvo (a 1ª cobrança do terrão com lama).
      final cubit = _cubit(prefs, startLevel: 3, uid: uid);
      addTearDown(cubit.close);
      // Árvore nova a cada chamada (o State da tela não é reaproveitado).
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      return cubit;
    }

    testWidgets('o cartão aparece depois da vida extra; o vídeo até o fim salva', (tester) async {
      FreeKickAds.adsOnForTest = true;
      FreeKickAds.watchVideo = (_) async => RewardedOutcome.earned;
      final prefs = PreferencesService();
      final cubit = await pumpGame(tester, prefs);
      cubit.emit(FreeKickGameState(
        phase: FreeKickPhase.aiming,
        career: cubit.state.career,
        setup: cubit.state.setup,
        checkpoint: 0,
      ));
      await tester.pump();
      // A vida extra vem primeiro.
      expect(find.byKey(const ValueKey('free-kick-extra-life')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsOneWidget);
      expect(find.text('Terrão com lama'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-checkpoint-watch')));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsNothing);
      expect(await tester.runAsync(() => GetFreeKickCheckpointUseCase(prefs)('u')), 3);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('"Agora não" esconde; sem anúncio ou sem conta, nada', (tester) async {
      FreeKickAds.adsOnForTest = true;
      final prefs = PreferencesService();
      final cubit = await pumpGame(tester, prefs, width: 320);
      cubit.emit(FreeKickGameState(phase: FreeKickPhase.aiming, career: cubit.state.career, setup: cubit.state.setup));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('free-kick-checkpoint-skip')));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsNothing);

      FreeKickAds.adsOnForTest = false;
      final other = await pumpGame(tester, PreferencesService());
      other.emit(FreeKickGameState(phase: FreeKickPhase.aiming, career: other.state.career, setup: other.state.setup));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsNothing);

      FreeKickAds.adsOnForTest = true;
      final guest = await pumpGame(tester, PreferencesService(), uid: '');
      guest.emit(FreeKickGameState(phase: FreeKickPhase.aiming, career: guest.state.career, setup: guest.state.setup));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-card')), findsNothing);
    });

    testWidgets('tela inicial: a linha do ponto salvo e a folha de onde começar', (tester) async {
      tester.view.physicalSize = const Size(320, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      await tester.runAsync(() => prefs.setFreeKickCheckpoint('', 5));
      final cubit = FreeKickHomeCubit(GetFreeKickStatsUseCase(prefs), _NoTeam(),
          getCheckpoint: GetFreeKickCheckpointUseCase(prefs));
      addTearDown(cubit.close);
      Object? args;
      await tester.pumpWidget(_app(
        BlocProvider.value(value: cubit, child: const FreeKickHomePage()),
        routes: {
          AppRoutes.freeKickGamePage: (context) {
            args = ModalRoute.of(context)?.settings.arguments;
            return const Scaffold(body: Text('jogo'));
          },
        },
      ));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-line')), findsOneWidget);
      expect(find.text('Ponto salvo: Terrão com chuva · fase 5'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-play')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-start-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('free-kick-start-checkpoint')));
      await tester.pumpAndSettle();
      expect(find.text('jogo'), findsOneWidget);
      expect((args! as FreeKickGameArgs).startLevel, 5);
    });

    testWidgets('sem ponto salvo, o "Jogar" abre direto da fase 1', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      final cubit = FreeKickHomeCubit(GetFreeKickStatsUseCase(prefs), _NoTeam(),
          getCheckpoint: GetFreeKickCheckpointUseCase(prefs));
      addTearDown(cubit.close);
      Object? args;
      await tester.pumpWidget(_app(
        BlocProvider.value(value: cubit, child: const FreeKickHomePage()),
        routes: {
          AppRoutes.freeKickGamePage: (context) {
            args = ModalRoute.of(context)?.settings.arguments;
            return const Scaffold(body: Text('jogo'));
          },
        },
      ));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-checkpoint-line')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('free-kick-play')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-start-sheet')), findsNothing);
      expect((args! as FreeKickGameArgs).startLevel, 1);
    });
  });

  group('prévias PNG', () {
    final enabled = Platform.environment['FREE_KICK_CHECKPOINT_PREVIEW'] == '1';

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/free_kick_checkpoint_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    testWidgets('ponto salvo', (tester) async {
      await tester.runAsync(_fonts);
      FreeKickAds.adsOnForTest = true;
      final key = GlobalKey();
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();

      // Cartão no jogo (fase 5, terrão com chuva).
      final game = _cubit(prefs, startLevel: 5);
      addTearDown(game.close);
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(BlocProvider.value(value: game, child: const FreeKickGamePage(immersive: false))),
      ));
      game.emit(FreeKickGameState(phase: FreeKickPhase.aiming, career: game.state.career, setup: game.state.setup));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => shot(key, '1_cartao_no_jogo'));

      // Tela inicial com a linha e a folha.
      await tester.runAsync(() => prefs.setFreeKickCheckpoint('', 7));
      final home = FreeKickHomeCubit(GetFreeKickStatsUseCase(prefs), _NoTeam(),
          getCheckpoint: GetFreeKickCheckpointUseCase(prefs));
      addTearDown(home.close);
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(BlocProvider.value(value: home, child: const FreeKickHomePage())),
      ));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '2a_tela_inicial_topo'));
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '2_tela_inicial'));
      await tester.tap(find.byKey(const ValueKey('free-kick-play')));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '3_folha_inicio'));
    }, skip: !enabled);
  });
}
