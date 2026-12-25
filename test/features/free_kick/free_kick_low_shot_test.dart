import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_how_to_sheet.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

List<DragPoint> _line(double dx, double dy, {double bend = 0, int steps = 10}) => [
      for (var i = 0; i <= steps; i++)
        DragPoint(
          100 + dx * i / steps + bend * (1 - (2 * i / steps - 1) * (2 * i / steps - 1)),
          300 + dy * i / steps,
        ),
    ];

/// Cobrança central (bola de frente para o gol) na fase [level].
FreeKickSetup _setup(int level, {int seed = 0}) {
  for (var s = seed; s < seed + 400; s++) {
    final setup = FreeKickSetup.forLevel(level, s);
    if (setup.ball.x.abs() < 3) return setup;
  }
  return FreeKickSetup.forLevel(level, seed);
}

/// Mira da rasteira que cruza a barreira no meio dela.
FreeKickShot _lowAtWall(FreeKickSetup setup, double power) {
  var best = const FreeKickShot(power: 0.5, yaw: 0, low: true);
  var bestGap = double.infinity;
  for (var yaw = -0.36; yaw <= 0.36; yaw += 0.002) {
    final shot = FreeKickShot(power: power, yaw: yaw, low: true);
    final sim = FreeKickSim(setup, shot);
    Vec3? at;
    while (!sim.finished) {
      sim.step();
      final along =
          (Vec3(sim.position.x, 0, sim.position.z) - Vec3(setup.ball.x, 0, setup.ball.z)).dot(setup.wallForward);
      if (along >= FreeKickField.wallDistance) {
        at = sim.position;
        break;
      }
    }
    if (at == null) continue;
    final across = (Vec3(at.x, 0, at.z) - setup.wallCenter).dot(setup.wallAcross);
    final mid = setup.wallOffsets.reduce((a, b) => a + b) / setup.wallOffsets.length;
    final gap = (across - mid).abs();
    if (gap < bestGap) {
      bestGap = gap;
      best = shot;
    }
  }
  return best;
}

FreeKickSetup _withJump(FreeKickSetup s, double jump) => FreeKickSetup(
      level: s.level,
      seed: s.seed,
      ball: s.ball,
      wallCenter: s.wallCenter,
      wallAcross: s.wallAcross,
      wallForward: s.wallForward,
      wallOffsets: s.wallOffsets,
      wallHeight: s.wallHeight,
      wallJump: jump,
      wind: 0,
      keeperStartX: s.keeperStartX,
      keeperReaction: s.keeperReaction,
      keeperSpeed: s.keeperSpeed,
      keeperError: s.keeperError,
      target: s.target,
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
    FreeKickAds.adsOnForTest = false;
  });
  tearDown(() => FreeKickAds.adsOnForTest = null);

  group('gesto', () {
    test('deslizar para o gol = rasteira, a mira para o mesmo lado do dedo', () {
      final straight = FreeKickShot.fromDrag(_line(0, -150), 300)!;
      expect(straight.low, isTrue);
      expect(straight.power, closeTo(0.5, 0.01));
      expect(straight.yaw, closeTo(0, 0.001));
      expect(straight.elevation, 0);
      final right = FreeKickShot.fromDrag(_line(60, -150), 300)!;
      expect(right.low, isTrue);
      expect(right.yaw, greaterThan(0));
      final left = FreeKickShot.fromDrag(_line(-60, -150), 300)!;
      expect(left.yaw, lessThan(0));
      // Curto demais não chuta.
      expect(FreeKickShot.fromDrag(_line(0, -20), 300), isNull);
    });

    test('o arco do dedo vira a curva da bola (o mesmo desenho)', () {
      // Dedo abrindo para a direita e voltando: a bola sai para a direita e
      // curva para a esquerda.
      final shot = FreeKickShot.fromDrag(_line(0, -150, bend: 30), 300)!;
      expect(shot.low, isTrue);
      expect(shot.curve, lessThan(0));
      final other = FreeKickShot.fromDrag(_line(0, -150, bend: -30), 300)!;
      expect(other.curve, greaterThan(0));
      // Efeito pela metade no chão.
      expect(shot.spin, closeTo(shot.curve * FreeKickShot.maxSpin * 0.5, 1e-9));
    });

    test('puxar para trás segue o estilingue de sempre', () {
      final pull = FreeKickShot.fromDrag(_line(-60, 150, bend: 20), 300)!;
      expect(pull.low, isFalse);
      expect(pull.yaw, greaterThan(0));
      expect(pull.elevation, greaterThan(0));
      expect(pull.spin, closeTo(pull.curve * FreeKickShot.maxSpin, 1e-9));
    });
  });

  group('física', () {
    test('rente ao chão e chega ao gol de longe', () {
      final setup = _setup(10);
      expect(setup.distance, greaterThanOrEqualTo(22));
      final sim = FreeKickSim(setup.withoutWall(), const FreeKickShot(power: 0.5, yaw: 0.1, low: true));
      var highest = 0.0;
      while (!sim.finished && sim.outcome == null) {
        sim.step();
        if (sim.position.y > highest) highest = sim.position.y;
      }
      expect(highest, lessThan(0.3));
      // Não morre antes do gol (gol, defesa ou fora, nunca "fraco").
      expect(sim.outcome, isNot(FreeKickOutcome.short));
    });

    test('a mira prevista corre no gramado', () {
      final setup = _setup(6);
      final path = FreeKickSim.previewPath(setup, const FreeKickShot(power: 0.6, yaw: 0, low: true));
      expect(path.length, greaterThan(5));
      for (final p in path) {
        expect(p.y, lessThan(0.3));
      }
    });

    test('barreira parada bloqueia; pulando, a rasteira passa por baixo', () {
      final base = _setup(10);
      final still = _withJump(base, 0);
      final shot = _lowAtWall(still, 0.7);
      expect(FreeKickSim(still, shot).run(), FreeKickOutcome.wall);
      final jumping = _withJump(base, 0.45);
      expect(FreeKickSim(jumping, shot).run(), isNot(FreeKickOutcome.wall));
      // O vão do pulo: só os pés saem do chão.
      expect(jumping.wallLiftAt(FreeKickSetup.wallJumpDuration / 2), closeTo(0.45, 1e-9));
      expect(jumping.wallHeightAt(0.2), closeTo(jumping.wallHeight + jumping.wallLiftAt(0.2), 1e-9));
      expect(still.wallLiftAt(0.3), 0);
    });

    test('dá para fazer gol rasteiro', () {
      final setup = _setup(2);
      FreeKickShot? goal;
      for (var p = 0.3; p <= 1 && goal == null; p += 0.05) {
        for (var yaw = -0.36; yaw <= 0.36 && goal == null; yaw += 0.01) {
          for (final c in [-1.0, 0.0, 1.0]) {
            final shot = FreeKickShot(power: p, yaw: yaw, curve: c, low: true);
            if (FreeKickSim(setup, shot).run() == FreeKickOutcome.goal) {
              goal = shot;
              break;
            }
          }
        }
      }
      expect(goal, isNotNull);
    });
  });

  group('compatibilidade', () {
    test('chutes altos dão o mesmo resultado de antes da rasteira', () {
      // Referências gravadas com o código anterior à rasteira.
      for (final (level, seed, power, yaw, curve, outcome, x, y, z) in _baseline) {
        final sim =
            FreeKickSim(FreeKickSetup.forLevel(level, seed), FreeKickShot(power: power, yaw: yaw, curve: curve));
        expect(sim.run().name, outcome, reason: 'fase $level semente $seed');
        expect(sim.position.x, closeTo(x, 1e-6));
        expect(sim.position.y, closeTo(y, 1e-6));
        expect(sim.position.z, closeTo(z, 1e-6));
      }
    });

    test('lance salvo: "rasteira" no JSON, falso no antigo, e o replay refaz', () {
      final clip = FreeKickClip(
        id: 1,
        level: 2,
        seed: 4,
        power: 0.6,
        yaw: 0.05,
        curve: 0.2,
        points: 100,
        low: true,
        savedAt: DateTime(2026, 12, 25),
      );
      final map = clip.toMap();
      expect(map['rasteira'], isTrue);
      final back = FreeKickClip.fromMap(map)!;
      expect(back.low, isTrue);
      expect(back.shot.low, isTrue);
      expect(FreeKickSim(back.setup, back.shot).run(), FreeKickSim(clip.setup, clip.shot).run());
      final old = FreeKickClip.fromMap(map..remove('rasteira'))!;
      expect(old.low, isFalse);
      expect(old.shot.low, isFalse);
      expect(old.toMap().containsKey('rasteira'), isFalse);
    });

    test('o lance do gol rasteiro leva a rasteira', () {
      final cubit = FreeKickGameCubit(
        GetFreeKickStatsUseCase(PreferencesService()),
        SaveFreeKickStatsUseCase(PreferencesService()),
        uid: 'u',
        seed: 5,
      );
      addTearDown(cubit.close);
      final setup = cubit.state.setup;
      FreeKickShot? goal;
      for (var p = 0.3; p <= 1 && goal == null; p += 0.05) {
        for (var yaw = -0.36; yaw <= 0.36 && goal == null; yaw += 0.01) {
          for (final c in [-1.0, 0.0, 1.0]) {
            final shot = FreeKickShot(power: p, yaw: yaw, curve: c, low: true);
            if (FreeKickSim(setup, shot).run() == FreeKickOutcome.goal) {
              goal = shot;
              break;
            }
          }
        }
      }
      expect(goal, isNotNull);
      cubit.shoot(goal!);
      while (cubit.state.phase == FreeKickPhase.flying) {
        cubit.tick(0.1);
      }
      final clip = cubit.clipOf(const FreeKickGamePage().theme)!;
      expect(clip.low, isTrue);
      expect(FreeKickSim(clip.setup, clip.shot).run(), FreeKickOutcome.goal);
    });
  });

  group('telas', () {
    Future<FreeKickGameCubit> pumpGame(WidgetTester tester, {double width = 390}) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = FreeKickGameCubit(
        GetFreeKickStatsUseCase(PreferencesService()),
        SaveFreeKickStatsUseCase(PreferencesService()),
        uid: 'u',
        seed: 3,
      );
      addTearDown(cubit.close);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      return cubit;
    }

    for (final width in [390.0, 320.0]) {
      testWidgets('deslizar para cima chuta rasteiro (${width.toInt()} px)', (tester) async {
        final cubit = await pumpGame(tester, width: width);
        final scene = FreeKickScene(setup: cubit.state.setup, theme: const FreeKickGamePage().theme);
        final (ball, _) = FreeKickPainter.ballOnScreen(scene, tester.view.physicalSize)!;
        final gesture = await tester.startGesture(ball);
        for (var i = 1; i <= 6; i++) {
          await gesture.moveTo(ball + Offset(0, -110) * (i / 6));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(find.byKey(const ValueKey('free-kick-low-label')), findsOneWidget);
        await gesture.up();
        await tester.pump();
        expect(cubit.state.phase, FreeKickPhase.flying);
        expect(cubit.sim!.shot.low, isTrue);
        expect(find.byKey(const ValueKey('free-kick-low-label')), findsNothing);
        for (var t = 0.0; t < 3; t += 0.032) {
          await tester.pump(const Duration(milliseconds: 32));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"Como jogar" tem o passo da rasteira', (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(onPressed: () => showFreeKickHowTo(context), child: const Text('abrir')),
      )));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Falta rasteira'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('"Como jogar": "Jogar" fecha e começa, "Entendi" só fecha (320 px)', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var played = 0;
      await tester.pumpWidget(_app(Builder(
        builder: (context) =>
            TextButton(onPressed: () => showFreeKickHowTo(context, onPlay: () => played++), child: const Text('abrir')),
      )));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('free-kick-how-play')));
      await tester.pumpAndSettle();
      expect(played, 1);
      expect(find.byKey(const ValueKey('free-kick-how-sheet')), findsNothing);
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entendi'));
      await tester.pumpAndSettle();
      expect(played, 1);
      expect(find.byKey(const ValueKey('free-kick-how-sheet')), findsNothing);
    });
  });

  group('prévias PNG', () {
    final enabled = Platform.environment['FREE_KICK_LOW_PREVIEW'] == '1';

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/free_kick_low_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    testWidgets('falta rasteira', (tester) async {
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
        startLevel: 7,
      );
      addTearDown(game.close);
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(BlocProvider.value(value: game, child: const FreeKickGamePage(immersive: false))),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      final scene = FreeKickScene(setup: game.state.setup, theme: const FreeKickGamePage().theme);
      final (ball, _) = FreeKickPainter.ballOnScreen(scene, tester.view.physicalSize)!;
      final gesture = await tester.startGesture(ball);
      for (var i = 1; i <= 6; i++) {
        await gesture.moveTo(ball + Offset(12, -130) * (i / 6));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(() => shot(key, '1_mira_rasteira'));
      await gesture.up();
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(() => shot(key, '2_rolando'));

      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(Builder(
          builder: (context) =>
              TextButton(onPressed: () => showFreeKickHowTo(context, onPlay: () {}), child: const Text('abrir')),
        )),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '3_como_jogar'));
      await tester.drag(find.textContaining('Faça a curva'), const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '3b_como_jogar_fim'));
    }, skip: !enabled);
  });
}

/// (fase, semente, força, mira, efeito, resultado, x, y, z) gravados antes
/// da rasteira.
const List<(int, int, double, double, double, String, double, double, double)> _baseline = [
  (1, 3, 0.5, 0.0, 0.0, 'saved', 4.984272075874674, 0.25654555509093513, 3.9251792443177607),
  (2, 7, 0.62, 0.12, 0.6, 'over', 6.04153927707755, 0.42448716611257964, -17.4524604499131),
  (5, 11, 0.7, -0.2, -1.0, 'over', -15.353045932048376, 0.3527730817633727, -15.65962518668981),
  (8, 21, 0.45, 0.05, 0.3, 'wall', 4.6278051061960985, 0.46827498828053304, 21.611142237957644),
  (11, 4, 0.8, 0.25, 0.9, 'over', 8.924094382393456, 0.821331241295358, -18.004374441108826),
  (14, 9, 0.3, -0.1, 0.0, 'wall', -5.684786031328148, 0.11, 24.527162813886992),
  (17, 2, 0.55, 0.18, -0.5, 'goal', 2.7471891385634297, 0.11, -1.4099271766500252),
  (4, 13, 0.66, -0.05, 1.0, 'over', 2.6391381453139466, 0.5450652760843028, -17.651229970165023),
];
