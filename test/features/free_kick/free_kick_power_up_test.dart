import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_life_heart.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_power_up.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

const _target = FreeKickGoalInfo(x: 3, y: 2, target: true, corner: false, woodwork: false, noChance: false);
const _plain = FreeKickGoalInfo(x: 0, y: 1, target: false, corner: false, woodwork: false, noChance: false);

/// Um chute que para na barreira da cobrança [setup].
FreeKickShot _wallShot(FreeKickSetup setup) {
  for (var p = 0.3; p <= 0.8; p += 0.02) {
    for (var yaw = -0.3; yaw <= 0.3; yaw += 0.01) {
      final shot = FreeKickShot(power: p, yaw: yaw);
      final sim = FreeKickSim(setup, shot)..run();
      if (sim.outcome == FreeKickOutcome.wall) return shot;
    }
  }
  throw StateError('sem chute na barreira');
}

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

FreeKickGameCubit _cubit(PreferencesService prefs, {int seed = 5}) => FreeKickGameCubit(
      GetFreeKickStatsUseCase(prefs),
      SaveFreeKickStatsUseCase(prefs),
      uid: 'u',
      seed: seed,
    );

/// Mirando com [powers] poderes guardados.
void _aimWith(FreeKickGameCubit cubit, int powers, {bool powerUp = false}) {
  cubit.emit(FreeKickGameState(
    phase: FreeKickPhase.aiming,
    career: FreeKickCareer(powers: powers),
    setup: cubit.state.setup,
    kick: cubit.state.kick,
    powerUp: powerUp,
  ));
}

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
    FreeKickAds.adsOnForTest = false;
  });
  tearDown(() {
    FreeKickAds.adsOnForTest = null;
    FreeKickAds.watchVideo = (_) async => RewardedOutcome.failed;
  });

  group('domínio', () {
    test('raio no alvo: sorteio fixo em ~1/5, nunca com 2 poderes nem com o coração', () {
      const career = FreeKickCareer();
      var offered = 0;
      for (var seed = 0; seed < 400; seed++) {
        final a = FreeKickPowerUp.offered(seed: seed, career: career, heart: false);
        expect(FreeKickPowerUp.offered(seed: seed, career: career, heart: false), a);
        expect(FreeKickPowerUp.offered(seed: seed, career: career, heart: true), isFalse);
        expect(FreeKickPowerUp.offered(seed: seed, career: const FreeKickCareer(powers: 2), heart: false), isFalse);
        if (a) offered++;
      }
      expect(offered / 400, inInclusiveRange(0.13, 0.28));
    });

    test('gol pelo alvo com o raio dá +1 poder (até 2); fora do alvo ou errando, não', () {
      const career = FreeKickCareer();
      final (one, r1) = career.apply(FreeKickOutcome.goal, goal: _target, powerUp: true);
      expect(one.powers, 1);
      expect(r1.powerEarned, isTrue);
      // Pontos normais: o mesmo que o gol pelo alvo sem o raio.
      final (plainTarget, r0) = career.apply(FreeKickOutcome.goal, goal: _target);
      expect(r1.points, r0.points);
      expect(plainTarget.powers, 0);
      expect(r0.powerEarned, isFalse);
      final (noTarget, r2) = career.apply(FreeKickOutcome.goal, goal: _plain, powerUp: true);
      expect(noTarget.powers, 0);
      expect(r2.powerEarned, isFalse);
      final (miss, r3) = career.apply(FreeKickOutcome.saved, powerUp: true);
      expect(miss.powers, 0);
      expect(r3.powerEarned, isFalse);
      // Teto de 2.
      final (two, _) = one.apply(FreeKickOutcome.goal, goal: _target, powerUp: true);
      final (still, r4) = two.apply(FreeKickOutcome.goal, goal: _target, powerUp: true);
      expect(two.powers, 2);
      expect(still.powers, 2);
      expect(r4.powerEarned, isFalse);
      // Errar não tira o poder guardado.
      final (afterMiss, _) = two.apply(FreeKickOutcome.wide);
      expect(afterMiss.powers, 2);
    });

    test('usar gasta 1; os poderes seguem na vida extra, segunda chance e "Fase +1"', () {
      const career = FreeKickCareer(powers: 2);
      expect(career.usePower().powers, 1);
      expect(career.usePower().usePower().powers, 0);
      expect(const FreeKickCareer().usePower().powers, 0);
      expect(career.withExtraLife().powers, 2);
      expect(career.skipLevel().powers, 2);
      var over = career;
      while (!over.over) {
        (over, _) = over.apply(FreeKickOutcome.wide);
      }
      expect(over.continueRun().powers, 2);
      expect(FreeKickCareer.startAt(5).powers, 0);
    });

    test('sem barreira: o chute que batia nela passa', () {
      final setup = FreeKickSetup.forLevel(3, 11);
      expect(setup.hasWall, isTrue);
      final free = setup.withoutWall();
      expect(free.hasWall, isFalse);
      expect(free.seed, setup.seed);
      expect(free.level, setup.level);
      final shot = _wallShot(setup);
      final sim = FreeKickSim(free, shot)..run();
      expect(sim.outcome, isNot(FreeKickOutcome.wall));
    });

    test('lance salvo: "semBarreira" no JSON (falso no lance antigo) e o replay sem barreira', () {
      final clip = FreeKickClip(
        id: 1,
        level: 3,
        seed: 11,
        power: 0.5,
        yaw: 0,
        curve: 0,
        points: 100,
        noWall: true,
        savedAt: DateTime(2026, 12, 25),
      );
      final map = clip.toMap();
      expect(map['semBarreira'], isTrue);
      final back = FreeKickClip.fromMap(map)!;
      expect(back.noWall, isTrue);
      expect(back.setup.hasWall, isFalse);
      final old = FreeKickClip.fromMap(map..remove('semBarreira'))!;
      expect(old.noWall, isFalse);
      expect(old.setup.hasWall, isTrue);
      expect(old.toMap().containsKey('semBarreira'), isFalse);
    });
  });

  group('cubit', () {
    test('usar só mirando, com poder e uma vez por cobrança', () {
      final cubit = _cubit(PreferencesService());
      addTearDown(cubit.close);
      // Sem poder: nada.
      expect(cubit.usePower(), isFalse);
      expect(cubit.state.setup.hasWall, isTrue);
      _aimWith(cubit, 2);
      expect(cubit.usePower(), isTrue);
      expect(cubit.state.noWall, isTrue);
      expect(cubit.state.setup.hasWall, isFalse);
      expect(cubit.state.career.powers, 1);
      // De novo na mesma cobrança: não gasta.
      expect(cubit.usePower(), isFalse);
      expect(cubit.state.career.powers, 1);
    });

    test('voando não usa; a próxima cobrança volta com a barreira', () async {
      final cubit = _cubit(PreferencesService());
      addTearDown(cubit.close);
      _aimWith(cubit, 1);
      cubit.shoot(const FreeKickShot(power: 0.2, yaw: 0.3));
      expect(cubit.usePower(), isFalse);
      while (cubit.state.phase == FreeKickPhase.flying) {
        cubit.tick(0.1);
      }
      await cubit.next();
      expect(cubit.state.noWall, isFalse);
      expect(cubit.state.setup.hasWall, isTrue);
      expect(cubit.state.career.powers, 1);
    });

    test('o raio é sorteado com a cobrança e nunca junto do coração', () async {
      final cubit = _cubit(PreferencesService(), seed: 9);
      addTearDown(cubit.close);
      var seen = 0;
      for (var i = 0; i < 40; i++) {
        cubit.emit(FreeKickGameState(
          phase: FreeKickPhase.result,
          career: const FreeKickCareer(halfLives: 4),
          setup: cubit.state.setup,
          kick: cubit.state.kick,
        ));
        await cubit.next();
        expect(cubit.state.powerUp && cubit.state.heart, isFalse);
        if (cubit.state.powerUp) seen++;
      }
      expect(seen, greaterThan(0));
      expect(FreeKickLifeHeart.offered(seed: 1, career: const FreeKickCareer()), isFalse);
    });

    test('gol sem barreira: pontos normais e o lance salvo leva o "sem barreira"', () {
      final cubit = _cubit(PreferencesService());
      addTearDown(cubit.close);
      _aimWith(cubit, 1);
      cubit.usePower();
      final shot = _goalShot(cubit.state.setup);
      cubit.shoot(shot);
      while (cubit.state.phase == FreeKickPhase.flying) {
        cubit.tick(0.1);
      }
      expect(cubit.state.result!.isGoal, isTrue);
      expect(cubit.state.result!.points, greaterThanOrEqualTo(FreeKickCareer.basePoints));
      final clip = cubit.clipOf(FreeKickTheme.brand)!;
      expect(clip.noWall, isTrue);
      final replay = FreeKickSim(clip.setup, clip.shot)..run();
      expect(replay.outcome, FreeKickOutcome.goal);
    });
  });

  group('telas', () {
    Future<FreeKickGameCubit> pumpGame(WidgetTester tester, {double width = 390}) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = _cubit(PreferencesService());
      addTearDown(cubit.close);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      return cubit;
    }

    testWidgets('o botão só com poder; o toque tira a barreira e mostra "Tiro livre"', (tester) async {
      final cubit = await pumpGame(tester);
      expect(find.byKey(const ValueKey('free-kick-power')), findsNothing);
      _aimWith(cubit, 2);
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-power')), findsOneWidget);
      expect(find.text('Tirar barreira'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-power')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(cubit.state.noWall, isTrue);
      expect(cubit.state.career.powers, 1);
      expect(find.byKey(const ValueKey('free-kick-power')), findsNothing);
      expect(find.byKey(const ValueKey('free-kick-power-active')), findsOneWidget);
      expect(find.text('Tiro livre'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('320 px: HUD com o botão e o banner do poder sem estouro', (tester) async {
      final cubit = await pumpGame(tester, width: 320);
      _aimWith(cubit, 2);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(_app(Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: FreeKickResultBanner(
            result: const FreeKickKickResult(
              outcome: FreeKickOutcome.goal,
              points: 250,
              bonuses: [FreeKickBonus.target, FreeKickBonus.corner, FreeKickBonus.curve],
              powerEarned: true,
            ),
          ),
        ),
      )));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const ValueKey('free-kick-power-earned')), findsOneWidget);
      expect(find.text('+1 poder: sem barreira'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('prévias PNG', () {
    final enabled = Platform.environment['FREE_KICK_POWER_PREVIEW'] == '1';

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/free_kick_power_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    testWidgets('poder sem barreira', (tester) async {
      await tester.runAsync(_fonts);
      final key = GlobalKey();
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final game = FreeKickGameCubit(
        GetFreeKickStatsUseCase(PreferencesService()),
        SaveFreeKickStatsUseCase(PreferencesService()),
        uid: 'u',
        seed: 5,
        startLevel: 9,
      );
      addTearDown(game.close);
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(BlocProvider.value(value: game, child: const FreeKickGamePage(immersive: false))),
      ));
      // O raio dentro do alvo.
      game.emit(FreeKickGameState(
        phase: FreeKickPhase.aiming,
        career: game.state.career,
        setup: game.state.setup,
        kick: 1,
        powerUp: true,
      ));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => shot(key, '1_raio_no_alvo'));

      // Com 2 poderes: o botão no placar.
      game.emit(FreeKickGameState(
        phase: FreeKickPhase.aiming,
        career: const FreeKickCareer(goals: 24, startGoals: 24, powers: 2),
        setup: game.state.setup,
        kick: 2,
      ));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => shot(key, '2_botao_no_hud'));

      // Usou: a barreira sumindo e depois o tiro livre.
      await tester.tap(find.byKey(const ValueKey('free-kick-power')));
      // O relógio da cena anda até 1/20 s por quadro: quadro a quadro.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(() => shot(key, '3_barreira_sumindo'));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(() => shot(key, '4_tiro_livre'));

      // O banner do poder ganho.
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: FreeKickResultBanner(
              result: const FreeKickKickResult(
                outcome: FreeKickOutcome.goal,
                points: 250,
                bonuses: [FreeKickBonus.target],
                powerEarned: true,
              ),
            ),
          ),
        )),
      ));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() => shot(key, '5_banner_poder'));
    }, skip: !enabled);
  });
}
