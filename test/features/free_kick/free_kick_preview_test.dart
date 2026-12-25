// Prévia em PNG do Desafio de Falta (fora do CI):
// FREE_KICK_PREVIEW=1 flutter test test/features/free_kick/free_kick_preview_test.dart
// → build/free_kick_previews/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_keeper.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_replay.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_replay_runner.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_extra_life_card.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_game_over_sheet.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_replay_overlay.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

const _red = FreeKickTheme(
  primary: AppColors.teamRed,
  secondary: AppColors.white,
  wall: AppColors.teamNavy,
  wallShorts: AppColors.white,
  keeper: AppColors.teamYellow,
);

/// Cena no instante [at] do voo de [shot] (nulo = mirando).
FreeKickScene _sceneAt(FreeKickSetup setup, FreeKickTheme theme, {FreeKickShot? shot, double? at, bool aim = false}) {
  final scene = FreeKickScene(setup: setup, theme: theme)..clock = 0.3;
  if (aim && shot != null) {
    scene
      ..preview = FreeKickSim.previewPath(setup, shot)
      ..power = shot.power;
  }
  if (shot != null && at != null) {
    final sim = FreeKickSim(setup, shot);
    while (sim.time < at && !sim.finished) {
      sim.step();
      if (sim.goal != null && scene.goalAt == null) {
        scene
          ..goalAt = 0
          ..goalX = sim.goal!.x
          ..goalY = sim.goal!.y
          ..targetGoal = sim.goal!.target;
      }
    }
    scene
      ..ball = sim.position
      ..rotation = sim.rotation
      ..trail = List.of(sim.trail)
      ..keeper = sim.keeperPose
      ..flightTime = sim.time;
    if (scene.goalAt != null) scene.clock = 0.35;
  }
  return scene;
}

void main() {
  final enabled = Platform.environment['FREE_KICK_PREVIEW'] == '1';

  Future<void> shot(GlobalKey key, String name) async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('build/free_kick_previews')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  }

  Future<void> pumpScene(WidgetTester tester, GlobalKey key, FreeKickScene scene,
      {Widget? overlay, Offset? drag}) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (drag != null) scene.dragTo = drag;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: RepaintBoundary(
        key: key,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: FreeKickPainter(scene)),
            if (overlay != null) overlay,
          ],
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 800));
  }

  Widget hud(FreeKickSetup setup, FreeKickCareer career, FreeKickTheme theme, {VoidCallback? onSkipLevel}) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Material(
            type: MaterialType.transparency,
            child: FreeKickHud(career: career, setup: setup, theme: theme, onPause: () {}, onSkipLevel: onSkipLevel),
          ),
        ),
      );

  group('prévias PNG', () {
    testWidgets('cenas', (tester) async {
      await tester.runAsync(_fonts);
      final key = GlobalKey();
      final l1 = FreeKickSetup.forLevel(1, 3);
      final l1b = FreeKickSetup.forLevel(1, 1);
      const career = FreeKickCareer(score: 750, goals: 4, kicks: 6, streak: 2, halfLives: 5);

      // Mirando: puxando para baixo e à esquerda com arco.
      const curl = FreeKickShot(power: 0.58, yaw: 0.12, curve: -0.8);
      await pumpScene(tester, key, _sceneAt(l1, _red, shot: curl, aim: true),
          overlay: hud(l1, career, _red), drag: const Offset(250, 690));
      await tester.runAsync(() => shot(key, '1_mirando'));

      // Voo com curva, no meio.
      await pumpScene(tester, key, _sceneAt(l1, _red, shot: curl, at: 0.55), overlay: hud(l1, career, _red));
      await tester.runAsync(() => shot(key, '2_voo_curva'));

      // Gol: procura um chute que entre e mostra depois de cruzar.
      final goalShot = _findGoal(l1, target: true) ?? _findGoal(l1)!;
      final sim = FreeKickSim(l1, goalShot)..run();
      final (_, result) = career.apply(sim.outcome!, goal: sim.goal, strongCurve: goalShot.strongCurve);
      await pumpScene(
        tester,
        key,
        _sceneAt(l1, _red, shot: goalShot, at: sim.decidedAt! + 0.25),
        overlay: Stack(children: [
          hud(l1, career, _red),
          Align(
              alignment: const Alignment(0, 0.15),
              child: Material(type: MaterialType.transparency, child: FreeKickResultBanner(result: result))),
        ]),
      );
      await tester.runAsync(() => shot(key, '3_gol'));

      // Defesa do goleiro (chute central).
      const center = FreeKickShot(power: 0.55, yaw: 0);
      final saved = FreeKickSim(l1b, center)..run();
      final (_, savedResult) = career.apply(saved.outcome!);
      await pumpScene(
        tester,
        key,
        _sceneAt(l1b, _red, shot: center, at: saved.decidedAt! + 0.15),
        overlay: Stack(children: [
          hud(l1b, career, _red),
          Align(
              alignment: const Alignment(0, 0.15),
              child: Material(type: MaterialType.transparency, child: FreeKickResultBanner(result: savedResult))),
        ]),
      );
      await tester.runAsync(() => shot(key, '4_defesa_${saved.outcome!.name}'));

      // Fase alta: ângulo fechado, vento, barreira de 5 pulando.
      final l10 = FreeKickSetup.forLevel(10, 4);
      await pumpScene(
        tester,
        key,
        _sceneAt(l10, FreeKickTheme.brand, shot: const FreeKickShot(power: 0.7, yaw: 0.05, curve: 0.4), at: 0.3),
        overlay: hud(l10, const FreeKickCareer(score: 4200, goals: 28, kicks: 33, streak: 4), FreeKickTheme.brand),
      );
      await tester.runAsync(() => shot(key, '5_fase10'));

      // Defesa esticada: a bola na luva com o goleiro no mergulho (cena normal
      // e de perto, pela câmera do replay, para conferir o contato).
      final (gloveSetup, gloveShot) = _find((sim) =>
          sim.outcome == FreeKickOutcome.saved &&
          sim.savedBy == KeeperPart.glove &&
          sim.saveSpot!.y > 1.1 &&
          sim.keeper.poseAt(sim.decidedAt!).dive > 0.4)!;
      final gloveSim = FreeKickSim(gloveSetup, gloveShot)..run();
      final nearSave = _find((sim) => sim.outcome == FreeKickOutcome.goal && sim.nearMiss)!;
      final nearSim = FreeKickSim(nearSave.$1, nearSave.$2)..run();
      for (final (name, setup, kick, at) in [
        ('7_defesa_esticada', gloveSetup, gloveShot, gloveSim.decidedAt! - 1 / 120),
        ('8_gol_rente', nearSave.$1, nearSave.$2, nearSim.decidedAt! - 0.03),
      ]) {
        await pumpScene(tester, key, _sceneAt(setup, _red, shot: kick, at: at));
        await tester.runAsync(() => shot(key, name));
        final close = _sceneAt(setup, _red, shot: kick, at: at);
        close.cameraOverride =
            FreeKickCamera.replay(setup.ball, focus: close.ball, progress: 1, width: 390, height: 780);
        await pumpScene(tester, key, close);
        await tester.runAsync(() => shot(key, '${name}_perto'));
      }

      // Vida extra: o cartão antes do 1º chute e o HUD com 4 corações.
      await pumpScene(
        tester,
        key,
        _sceneAt(l1, _red),
        overlay: Stack(fit: StackFit.expand, children: [
          hud(l1, const FreeKickCareer(), _red),
          Material(
            type: MaterialType.transparency,
            child: FreeKickExtraLifeCard(theme: _red, busy: false, onWatch: () {}, onSkip: () {}),
          ),
        ]),
      );
      await tester.runAsync(() => shot(key, '11_vida_extra'));
      await pumpScene(tester, key, _sceneAt(l1, _red), overlay: hud(l1, const FreeKickCareer().withExtraLife(), _red));
      await tester.runAsync(() => shot(key, '12_quatro_vidas'));

      // Coração dentro do alvo e o banner da vida de volta.
      const hurt = FreeKickCareer(score: 400, goals: 2, kicks: 4, halfLives: 3);
      final heartScene = _sceneAt(l1, _red)..heart = true;
      await pumpScene(tester, key, heartScene, overlay: hud(l1, hurt, _red));
      await tester.runAsync(() => shot(key, '13_alvo_coracao'));
      final heartGoal = _findGoal(l1, target: true)!;
      final heartSim = FreeKickSim(l1, heartGoal)..run();
      final (healed, heartResult) =
          hurt.apply(heartSim.outcome!, goal: heartSim.goal, strongCurve: heartGoal.strongCurve, heart: true);
      final goalScene = _sceneAt(l1, _red, shot: heartGoal, at: heartSim.decidedAt! + 0.25)
        ..heart = true
        ..heartTaken = true;
      await pumpScene(
        tester,
        key,
        goalScene,
        overlay: Stack(children: [
          hud(l1, healed, _red),
          Align(
            alignment: const Alignment(0, 0.15),
            child: Material(type: MaterialType.transparency, child: FreeKickResultBanner(result: heartResult)),
          ),
        ]),
      );
      await tester.runAsync(() => shot(key, '14_vida_de_volta'));

      // Um cenário a cada 2 fases e o aviso do cenário novo.
      for (final (name, level, goals) in [
        ('21_cenario_terrao', 1, 1),
        ('24_cenario_terrao_lama', 3, 7),
        ('25_cenario_terrao_chuva', 5, 13),
        ('22_cenario_lama', 7, 19),
        ('15_cenario_tarde', 9, 25),
        ('17_cenario_chuva', 11, 31),
        ('23_cenario_neve', 13, 37),
        ('16_cenario_noite', 15, 43),
        ('18_cenario_final', 17, 49),
      ]) {
        final setup = FreeKickSetup.forLevel(level, 3);
        final scene = _sceneAt(setup, _red, shot: curl, aim: true)..clock = 1.0;
        await pumpScene(tester, key, scene,
            overlay: hud(setup, FreeKickCareer(score: goals * 150, goals: goals, kicks: goals + 2), _red),
            drag: const Offset(250, 690));
        await tester.runAsync(() => shot(key, name));
      }
      // Fase 12 → 13: chuva → neve.
      const before = FreeKickCareer(score: 1800, goals: 35, kicks: 37, streak: 2);
      final l3 = FreeKickSetup.forLevel(12, 3);
      final upGoal = _findGoal(l3)!;
      final upSim = FreeKickSim(l3, upGoal)..run();
      final (after, upResult) = before.apply(upSim.outcome!, goal: upSim.goal, strongCurve: upGoal.strongCurve);
      final l4 = FreeKickSetup.forLevel(13, 3);
      await pumpScene(
        tester,
        key,
        _sceneAt(l4, _red),
        overlay: Stack(children: [
          hud(l4, after, _red),
          Align(
            alignment: const Alignment(0, 0.15),
            child: Material(type: MaterialType.transparency, child: FreeKickResultBanner(result: upResult)),
          ),
        ]),
      );
      await tester.runAsync(() => shot(key, '19_novo_cenario'));

      // Botão "Fase +1" do admin (fase 7, com vento).
      final l7 = FreeKickSetup.forLevel(7, 3);
      await pumpScene(tester, key, _sceneAt(l7, _red),
          overlay: hud(l7, const FreeKickCareer(score: 300, goals: 18, kicks: 3, streak: 2), _red, onSkipLevel: () {}));
      await tester.runAsync(() => shot(key, '20_admin_fase_mais_1'));

      // Replay: começo e perto do gol (zoom, faixas e selo).
      for (final (name, share) in [('9_replay_inicio', 0.2), ('10_replay_perto_gol', 0.93)]) {
        final replay = FreeKickReplay.of(sim);
        final at = sim.decidedAt! * share;
        final scene = _sceneAt(l1, _red, shot: goalShot, at: at);
        final start = l1.ball.z;
        scene.cameraOverride = FreeKickCamera.replay(
          l1.ball,
          focus: scene.ball,
          progress: (start - scene.ball.z) / start,
          width: 390,
          height: 780,
          wall: l1.wallCenter,
          wallTop: l1.wallHeight + l1.wallJump,
        );
        expect(replay.duration, greaterThan(0));
        await pumpScene(
          tester,
          key,
          scene,
          overlay: Material(
            type: MaterialType.transparency,
            child: FreeKickReplayOverlay(
                frame: ValueNotifier(0), clock: () => 0, label: 'REPLAY', skip: 'Toque para pular'),
          ),
        );
        await tester.runAsync(() => shot(key, name));
      }
    });

    testWidgets('replay: a câmera passa por cima da barreira', (tester) async {
      await tester.runAsync(_fonts);
      final key = GlobalKey();
      // Falta longa com gol: o olho chega à barreira.
      final setup = FreeKickSetup.forLevel(13, 0);
      final goal = _findGoal(setup)!;
      final toGoal = Vec3(-setup.ball.x, 0, -setup.ball.z).normalized;
      final runner = FreeKickReplayRunner();
      final scene = FreeKickScene(setup: setup, theme: _red)..clock = 0.3;
      runner.startShot(setup, goal, scene);
      final shots = [
        ('21_replay_barreira_chegando', 4.0),
        ('22_replay_barreira_por_cima', 0.0),
        ('23_replay_barreira_depois', -3.0)
      ];
      var next = 0;
      for (var i = 0; i < 3000 && next < shots.length; i++) {
        if (runner.step(1 / 60, scene, const Size(390, 780))) break;
        final eye = scene.cameraOverride!.eye;
        final toWall = Vec3(setup.wallCenter.x - eye.x, 0, setup.wallCenter.z - eye.z).dot(toGoal);
        if (toWall > shots[next].$2) continue;
        await pumpScene(tester, key, scene);
        await tester.runAsync(() => shot(key, shots[next].$1));
        next++;
      }
      expect(next, shots.length);
    });

    testWidgets('fim de jogo', (tester) async {
      await tester.runAsync(_fonts);
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final prefs = PreferencesService();
      final cubit =
          FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u', seed: 1);
      addTearDown(cubit.close);
      final state = FreeKickGameState(
        phase: FreeKickPhase.over,
        career: const FreeKickCareer(score: 1850, goals: 9, kicks: 12, halfLives: 0),
        setup: FreeKickSetup.forLevel(4, 1),
        stats: const FreeKickStats(best: 1850, bestLevel: 4, goals: 30, games: 5),
        newRecord: true,
      );
      for (final (name, canContinue, width) in [
        ('6_fim_de_jogo', false, 390.0),
        ('6b_fim_de_jogo_continuar', true, 390.0),
        ('6c_fim_de_jogo_320', true, 320.0),
      ]) {
        FreeKickAds.adsOnForTest = canContinue;
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pt'),
            home: BlocProvider.value(
              value: cubit,
              child: Scaffold(
                backgroundColor: AppColors.black,
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: AppColors.surface,
                    child: FreeKickGameOverSheet(state: state, theme: _red, canContinue: canContinue),
                  ),
                ),
              ),
            ),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.runAsync(() => shot(key, name));
      }
      FreeKickAds.adsOnForTest = null;
    });
  }, skip: !enabled);
}

/// Procura um chute que vire gol nesta cobrança (no alvo, se [target]).
FreeKickShot? _findGoal(FreeKickSetup setup, {bool target = false}) {
  for (var p = 0.4; p <= 0.8; p += 0.02) {
    for (var yaw = -0.3; yaw <= 0.3; yaw += 0.02) {
      for (final c in [-1.0, -0.6, 0.0, 0.6, 1.0]) {
        final shot = FreeKickShot(power: p, yaw: yaw, curve: c);
        final sim = FreeKickSim(setup, shot)..run();
        if (sim.outcome == FreeKickOutcome.goal && (!target || sim.goal!.target)) return shot;
      }
    }
  }
  return null;
}

/// Procura uma cobrança (fase 1, algumas sementes) cujo voo satisfaz [test].
(FreeKickSetup, FreeKickShot)? _find(bool Function(FreeKickSim sim) test) {
  for (var seed = 0; seed < 10; seed++) {
    final setup = FreeKickSetup.forLevel(1, seed);
    for (var p = 0.35; p <= 0.75; p += 0.03) {
      for (var yaw = -0.33; yaw <= 0.33; yaw += 0.02) {
        for (final c in [-1.0, -0.5, 0.0, 0.5, 1.0]) {
          final shot = FreeKickShot(power: p, yaw: yaw, curve: c);
          final sim = FreeKickSim(setup, shot)..run();
          if (test(sim)) return (setup, shot);
        }
      }
    }
  }
  return null;
}
