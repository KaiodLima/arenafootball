import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_keeper.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_life_heart.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_replay.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_home_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_home_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_replay_runner.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_team_by_name_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoTeam implements GetTeamByNameCacheFirstUseCase {
  @override
  Stream<Either<Failure, TeamDTO?>> call(String name, {String id = '', bool force = false}) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Cobrança central e sem vento, para os testes da física.
FreeKickSetup _setup({double z = 20, double x = 0, double wallJump = 0, double wind = 0, double keeperX = 0}) {
  final ball = Vec3(x, FreeKickField.ballRadius, z);
  final forward = Vec3(-x, 0, -z).normalized;
  return FreeKickSetup(
    level: 1,
    seed: 0,
    ball: ball,
    wallCenter: Vec3(x, 0, z) + forward * FreeKickField.wallDistance,
    wallAcross: Vec3(-forward.z, 0, forward.x),
    wallForward: forward,
    wallOffsets: const [-0.53, 0, 0.53],
    wallHeight: 1.82,
    wallJump: wallJump,
    wind: wind,
    keeperStartX: keeperX,
    keeperReaction: 0.45,
    keeperSpeed: 4.6,
    keeperError: 0,
    target: const FreeKickTarget(x: 3.11, y: 1.94),
  );
}

FreeKickSim _fly(FreeKickSetup setup, FreeKickShot shot) => FreeKickSim(setup, shot)..run();

/// Onde a bola cruza o plano do gol sem barreira nem goleiro (x).
double _landingX(FreeKickSetup setup, FreeKickShot shot) {
  final path = FreeKickSim.previewPath(setup, shot, fraction: 1);
  return path.last.x;
}

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

void main() {
  group('gesto → chute', () {
    test('o tamanho do puxão dá a força, com mínimo e máximo', () {
      expect(FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(0, 10)], 200), isNull);
      final half = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(0, 100)], 200)!;
      expect(half.power, closeTo(0.5, 1e-9));
      expect(half.yaw, 0);
      expect(half.curve, 0);
      final huge = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(0, 900)], 200)!;
      expect(huge.power, 1);
      expect(huge.speed, FreeKickShot.maxSpeed);
    });

    test('puxar para a esquerda mira à direita, com limite', () {
      final right = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(-60, 120)], 200)!;
      expect(right.yaw, greaterThan(0));
      final left = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(60, 120)], 200)!;
      expect(left.yaw, lessThan(0));
      final wild = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(-500, 10)], 200)!;
      expect(wild.yaw.abs(), lessThanOrEqualTo(FreeKickShot.maxYaw));
    });

    test('o arco do dedo vira efeito com sinal e limite', () {
      const straight = [DragPoint(0, 0), DragPoint(0, 60), DragPoint(0, 120)];
      expect(FreeKickShot.fromDrag(straight, 200)!.curve, 0);
      // Arco para a direita da linha do puxão = bola curva para a direita.
      final bowRight = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(20, 60), DragPoint(0, 120)], 200)!;
      expect(bowRight.curve, greaterThan(0));
      final bowLeft = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(-20, 60), DragPoint(0, 120)], 200)!;
      expect(bowLeft.curve, lessThan(0));
      final huge = FreeKickShot.fromDrag(const [DragPoint(0, 0), DragPoint(200, 60), DragPoint(0, 120)], 200)!;
      expect(huge.curve, 1);
      expect(huge.strongCurve, isTrue);
    });
  });

  group('física', () {
    test('chute fraco e baixo bate na barreira; mais forte passa por cima', () {
      final setup = _setup();
      expect(_fly(setup, const FreeKickShot(power: 0.3, yaw: 0)).outcome, FreeKickOutcome.wall);
      final over = _fly(setup, const FreeKickShot(power: 0.95, yaw: 0)).outcome;
      expect(over, FreeKickOutcome.over);
    });

    test('a barreira que pula segura o chute que passaria raspando', () {
      const shot = FreeKickShot(power: 0.56, yaw: 0);
      final still = _fly(_setup(keeperX: -3), shot);
      expect(still.outcome, isNot(FreeKickOutcome.wall));
      expect(_fly(_setup(keeperX: -3, wallJump: 0.45), shot).outcome, FreeKickOutcome.wall);
    });

    test('o efeito curva para o lado do giro e o vento empurra', () {
      final setup = _setup();
      const straight = FreeKickShot(power: 0.55, yaw: 0);
      final base = _landingX(setup, straight);
      expect(_landingX(setup, const FreeKickShot(power: 0.55, yaw: 0, curve: 1)), greaterThan(base + 1.5));
      expect(_landingX(setup, const FreeKickShot(power: 0.55, yaw: 0, curve: -1)), lessThan(base - 1.5));
      expect(_landingX(_setup(wind: 2.5), straight), greaterThan(base + 0.5));
    });

    test('mira larga sai pela linha de fundo', () {
      expect(_fly(_setup(), const FreeKickShot(power: 0.6, yaw: 0.3)).outcome, FreeKickOutcome.wide);
    });

    test('trave: fora volta, dentro entra', () {
      // Procura chutes que batem na trave direita por fora e por dentro.
      final setup = _setup(keeperX: -3);
      final outcomes = <FreeKickOutcome>{};
      var woodworkGoal = false;
      for (var yaw = 0.15; yaw <= 0.22; yaw += 0.0005) {
        final sim = _fly(setup, FreeKickShot(power: 0.5, yaw: yaw));
        outcomes.add(sim.outcome!);
        if (sim.goal?.woodwork ?? false) woodworkGoal = true;
      }
      expect(outcomes, contains(FreeKickOutcome.post));
      expect(woodworkGoal, isTrue);
    });

    test('a bola parada antes do gol é "fraco demais"', () {
      final setup = _setup(z: 30);
      final sim = FreeKickSim(setup, const FreeKickShot(power: 0.13, yaw: 0.36));
      final outcome = sim.run();
      expect(outcome, anyOf(FreeKickOutcome.short, FreeKickOutcome.wide));
    });
  });

  group('goleiro', () {
    test('defende o chute no meio e não alcança o ângulo com curva', () {
      final setup = _setup(x: 6, keeperX: 0);
      // Desvia da barreira (que cobre o lado da bola) e vai no meio.
      var saved = false;
      for (var yaw = -0.2; yaw <= 0.2 && !saved; yaw += 0.01) {
        final sim = _fly(setup, FreeKickShot(power: 0.5, yaw: yaw));
        if (sim.outcome == FreeKickOutcome.saved) saved = true;
      }
      expect(saved, isTrue);
      // Com efeito forte, algum gol no ângulo existe.
      var cornerGoal = false;
      for (var yaw = -0.3; yaw <= 0.3 && !cornerGoal; yaw += 0.01) {
        for (final curve in [-1.0, 1.0]) {
          final sim = _fly(setup, FreeKickShot(power: 0.55, yaw: yaw, curve: curve));
          if (sim.goal?.corner ?? false) cornerGoal = true;
        }
      }
      expect(cornerGoal, isTrue);
    });

    test('a curva engana a leitura do goleiro', () {
      final setup = _setup();
      const curved = FreeKickShot(power: 0.55, yaw: 0, curve: 1);
      final read = FreeKickKeeper.read(setup, FreeKickSim.predictCrossing(setup, curved));
      final real = _landingX(setup, curved);
      expect((read.targetX - real).abs(), greaterThan(1));
    });

    test('espera o tempo de reação e tem alcance limitado', () {
      final setup = _setup();
      final keeper = FreeKickKeeper.read(setup, const Vec3(9, 2, 0));
      final early = keeper.poseAt(0.3);
      expect(early.feet.x, setup.keeperStartX);
      expect(early.dive, 0);
      final late = keeper.poseAt(3);
      final reach = (late.gloves - P2(setup.keeperStartX, FreeKickKeeper.groundFeet)).length;
      expect(reach, lessThanOrEqualTo(FreeKickKeeper.maxReach + FreeKickKeeper.diveGloveSpread + 1e-6));
    });

    test('o corpo é rígido: as luvas nunca passam do comprimento do corpo', () {
      final setup = _setup();
      for (var x = -5.0; x <= 5; x += 0.5) {
        for (var y = 0.2; y <= 2.6; y += 0.4) {
          final keeper = FreeKickKeeper.read(setup, Vec3(x, y, 0));
          for (var t = 0.0; t <= 2; t += 0.1) {
            final pose = keeper.poseAt(t);
            for (final glove in [pose.gloveA, pose.gloveB]) {
              expect((glove - pose.feet).length, lessThanOrEqualTo(FreeKickKeeper.bodyLength + 0.12));
            }
            expect((pose.feet - P2(setup.keeperStartX, FreeKickKeeper.groundFeet)).length,
                lessThanOrEqualTo(FreeKickKeeper.maxShift + 1e-6));
          }
        }
      }
    });

    test('toda defesa tem a bola encostada numa forma desenhada e dentro da boca do gol', () {
      var saves = 0;
      for (var seed = 0; seed < 6; seed++) {
        for (final level in [1, 4, 9]) {
          final setup = FreeKickSetup.forLevel(level, seed);
          for (var power = 0.3; power <= 0.75; power += 0.05) {
            for (var yaw = -0.36; yaw <= 0.36; yaw += 0.04) {
              for (final curve in [-1.0, 0.0, 1.0]) {
                final sim = FreeKickSim(setup, FreeKickShot(power: power, yaw: yaw, curve: curve))..run();
                if (sim.outcome != FreeKickOutcome.saved) continue;
                saves++;
                final spot = sim.saveSpot!;
                final pose = sim.keeper.poseAt(sim.decidedAt!);
                // Folga do passo de 1/120 s (a bola anda ~0,2 m por passo).
                expect(FreeKickKeeper.contact(pose, spot.x, spot.y).clearance, lessThanOrEqualTo(0.02));
                expect(spot.x.abs(), lessThanOrEqualTo(FreeKickField.goalHalfWidth + FreeKickSim.mouthMargin));
                expect(spot.y, lessThanOrEqualTo(FreeKickField.goalHeight + FreeKickSim.mouthMargin));
              }
            }
          }
        }
      }
      expect(saves, greaterThan(20));
    });

    test('bola que ia para fora não vira defesa', () {
      // Goleiro parado no canto direito; chute bem aberto à direita.
      final setup = _setup(keeperX: 3.6);
      for (var yaw = 0.22; yaw <= 0.32; yaw += 0.01) {
        final sim = _fly(setup, FreeKickShot(power: 0.55, yaw: yaw));
        if (sim.outcome == FreeKickOutcome.saved) {
          expect(sim.saveSpot!.x.abs(), lessThanOrEqualTo(FreeKickField.goalHalfWidth + FreeKickSim.mouthMargin));
        }
      }
    });

    test('a bola encaixada fica junto das luvas', () {
      var checked = false;
      for (var seed = 0; seed < 12 && !checked; seed++) {
        final setup = FreeKickSetup.forLevel(1, seed);
        for (var yaw = -0.3; yaw <= 0.3 && !checked; yaw += 0.02) {
          for (var power = 0.3; power <= 0.6 && !checked; power += 0.05) {
            final sim = FreeKickSim(setup, FreeKickShot(power: power, yaw: yaw));
            while (!sim.finished && !sim.caught) {
              sim.step();
            }
            if (!sim.caught) continue;
            checked = true;
            for (var i = 0; i < 60; i++) {
              sim.step();
              final gloves = sim.keeperPose.gloves;
              expect((P2(sim.position.x, sim.position.y) - gloves).length, lessThan(0.3));
            }
          }
        }
      }
      expect(checked, isTrue);
    });
  });

  group('replay', () {
    test('grua: sobe antes da barreira, fica no alto sobre ela e desce depois', () {
      expect(FreeKickCamera.craneRaise(10), 0);
      expect(FreeKickCamera.craneRaise(0), 1);
      expect(FreeKickCamera.craneRaise(-10), 0);
      expect(FreeKickCamera.craneRaise(2.5), closeTo(0.5, 1e-9));
    });

    test('a câmera passa por cima da barreira, nunca pelo meio', () {
      // Uma falta longa com gol, em que o olho chega à linha da barreira.
      var crossed = false;
      for (var seed = 0; seed < 12 && !crossed; seed++) {
        final setup = FreeKickSetup.forLevel(13, seed);
        FreeKickSim? goal;
        for (var p = 0.45; p <= 0.85 && goal == null; p += 0.02) {
          for (var yaw = -0.3; yaw <= 0.3 && goal == null; yaw += 0.02) {
            for (final c in [-1.0, 0.0, 1.0]) {
              final sim = FreeKickSim(setup, FreeKickShot(power: p, yaw: yaw, curve: c))..run();
              if (sim.outcome == FreeKickOutcome.goal) {
                goal = sim;
                break;
              }
            }
          }
        }
        if (goal == null) continue;
        Vec3 dir(Vec3 v) => Vec3(v.x, 0, v.z);
        for (final wall in [true, false]) {
          final s = wall ? setup : setup.withoutWall();
          final runner = FreeKickReplayRunner();
          final scene = FreeKickScene(setup: s, theme: FreeKickTheme.brand);
          runner.startShot(s, goal.shot, scene);
          final toGoal = dir(Vec3(-s.ball.x, 0, -s.ball.z)).normalized;
          for (var i = 0; i < 2000 && !runner.step(1 / 60, scene, const Size(390, 780)); i++) {
            final eye = scene.cameraOverride!.eye;
            final toWall = dir(setup.wallCenter - eye).dot(toGoal);
            if (toWall.abs() >= 1) continue;
            if (wall) {
              crossed = true;
              expect(eye.y, greaterThan(setup.wallHeight + setup.wallJump));
            } else {
              expect(eye.y, lessThan(setup.wallHeight + setup.wallJump));
            }
          }
        }
      }
      expect(crossed, isTrue);
    });

    test('barreira no replay: transparente com a bola atrás e some perto da lente', () {
      expect(FreeKickPainter.replayWallAlpha(depth: 10, ballBehind: true), FreeKickPainter.replayWallGhost);
      expect(FreeKickPainter.replayWallAlpha(depth: 10, ballBehind: false), 1);
      expect(FreeKickPainter.replayWallAlpha(depth: FreeKickPainter.minWallDepth, ballBehind: false), 0);
      final mid = FreeKickPainter.minWallDepth + FreeKickPainter.replayWallFade / 2;
      expect(FreeKickPainter.replayWallAlpha(depth: mid, ballBehind: false), closeTo(0.5, 1e-9));
    });

    test('passa no gol, na trave e na defesa apertada; não na barreira nem fora', () {
      final setup = _setup();
      expect(FreeKickReplay.shouldPlay(_fly(setup, const FreeKickShot(power: 0.3, yaw: 0))), isFalse);
      expect(FreeKickReplay.shouldPlay(_fly(_setup(), const FreeKickShot(power: 0.6, yaw: 0.3))), isFalse);
      var goal = false;
      var post = false;
      for (var yaw = 0.15; yaw <= 0.22; yaw += 0.0005) {
        final sim = _fly(_setup(keeperX: -3), FreeKickShot(power: 0.5, yaw: yaw));
        if (sim.outcome == FreeKickOutcome.goal) {
          goal = true;
          expect(FreeKickReplay.shouldPlay(sim), isTrue);
        }
        if (sim.outcome == FreeKickOutcome.post) {
          post = true;
          expect(FreeKickReplay.shouldPlay(sim), isTrue);
        }
      }
      expect(goal && post, isTrue);
    });

    test('a linha do tempo vai do chute até depois da decisão, devagar', () {
      final sim = _fly(_setup(keeperX: -3), const FreeKickShot(power: 0.5, yaw: 0.17));
      final replay = FreeKickReplay.of(sim);
      expect(replay.flightTimeAt(0), 0);
      expect(replay.flightTimeAt(replay.duration), closeTo(sim.decidedAt! + FreeKickReplay.tail, 1e-9));
      expect(replay.duration, greaterThan(sim.decidedAt! * 2));
    });

    test('a bola parada na marca, a saída lenta, o meio rápido e o final lento', () {
      final sim = _fly(_setup(keeperX: -3), const FreeKickShot(power: 0.5, yaw: 0.17));
      final replay = FreeKickReplay.of(sim, leadIn: 0.5);
      // Parada na marca.
      expect(replay.flightTimeAt(0.25), 0);
      expect(replay.flightTimeAt(0.5), 0);
      // Saída a 0,3×.
      expect(replay.flightTimeAt(0.5 + 0.2), closeTo(0.06, 1e-9));
      final launchClock = 0.5 + FreeKickReplay.launch / FreeKickReplay.slowSpeed;
      expect(replay.flightTimeAt(launchClock), closeTo(FreeKickReplay.launch, 1e-9));
      // Meio a 0,6×.
      expect(replay.flightTimeAt(launchClock + 0.1), closeTo(FreeKickReplay.launch + 0.06, 1e-9));
      final decided = sim.decidedAt!;
      final fastEnd = decided * FreeKickReplay.fastShare;
      final fastClock = launchClock + (fastEnd - FreeKickReplay.launch) / FreeKickReplay.fastSpeed;
      expect(
        replay.duration,
        closeTo(fastClock + (decided + FreeKickReplay.tail - fastEnd) / FreeKickReplay.slowSpeed, 1e-9),
      );
      expect(replay.finishedAt(replay.duration), isTrue);
      expect(replay.finishedAt(replay.duration - 0.01), isFalse);
      // Sem pré-rolo, a saída segue lenta.
      final now = FreeKickReplay.of(sim, leadIn: 0);
      expect(now.flightTimeAt(0.1), closeTo(0.03, 1e-9));
      expect(now.duration, closeTo(replay.duration - 0.5, 1e-9));
    });

    test('o replay começa com a bola na marca', () {
      final setup = FreeKickSetup.forLevel(1, 3);
      final sim = FreeKickSim(setup, const FreeKickShot(power: 0.6, yaw: 0.05))..run();
      final scene = FreeKickScene(setup: setup, theme: FreeKickTheme.brand);
      final runner = FreeKickReplayRunner()..start(sim, scene);
      runner.step(1 / 60, scene, const Size(390, 780));
      expect((scene.ball - setup.ball).length, lessThan(1e-9));
      expect(scene.cameraOverride, isNotNull);
      for (var i = 0; i < 45; i++) {
        runner.step(1 / 60, scene, const Size(390, 780));
      }
      expect((scene.ball - setup.ball).length, greaterThan(0.01));
    });
  });

  group('carreira', () {
    const goal = FreeKickGoalInfo(x: 3, y: 2, target: true, corner: true, woodwork: false, noChance: false);
    const plain = FreeKickGoalInfo(x: 0, y: 1, target: false, corner: false, woodwork: false, noChance: false);

    test('cenário a cada 2 fases, a grande final de vez no fim', () {
      const expected = {
        1: FreeKickVenue.dirt,
        2: FreeKickVenue.dirt,
        3: FreeKickVenue.dirtMud,
        4: FreeKickVenue.dirtMud,
        5: FreeKickVenue.dirtRain,
        7: FreeKickVenue.mud,
        9: FreeKickVenue.sunset,
        11: FreeKickVenue.rain,
        13: FreeKickVenue.snow,
        15: FreeKickVenue.night,
        16: FreeKickVenue.night,
        17: FreeKickVenue.finale,
        30: FreeKickVenue.finale,
      };
      expected.forEach((level, venue) => expect(FreeKickVenue.forLevel(level), venue, reason: 'fase $level'));
    });

    test('cenário novo só quando a subida de fase troca de cenário', () {
      final (_, r12) = const FreeKickCareer(goals: 2).apply(FreeKickOutcome.goal, goal: plain);
      expect(r12.levelUp, isTrue);
      expect(r12.newVenue, isNull);
      final (_, r23) = const FreeKickCareer(goals: 5).apply(FreeKickOutcome.goal, goal: plain);
      expect(r23.levelUp, isTrue);
      expect(r23.newVenue, FreeKickVenue.dirtMud);
      final (_, r89) = const FreeKickCareer(goals: 23).apply(FreeKickOutcome.goal, goal: plain);
      expect(r89.levelUp, isTrue);
      expect(r89.newVenue, FreeKickVenue.sunset);
      final (_, same) = const FreeKickCareer(goals: 9).apply(FreeKickOutcome.goal, goal: plain);
      expect(same.levelUp, isFalse);
      expect(same.newVenue, isNull);
    });

    testWidgets('banner mostra o aviso do cenário novo', (tester) async {
      await tester.pumpWidget(_app(const Material(
        child: FreeKickResultBanner(
          result: FreeKickKickResult(outcome: FreeKickOutcome.goal, levelUp: true, newVenue: FreeKickVenue.rain),
        ),
      )));
      expect(find.byKey(const ValueKey('free-kick-new-venue')), findsOneWidget);
      expect(find.text('Novo cenário: Chuva'), findsOneWidget);
    });

    test('coração no alvo: só com vida faltando, sorteio fixo em ~1/3 das cobranças', () {
      const full = FreeKickCareer();
      final (hurt, _) = full.apply(FreeKickOutcome.wide);
      var offered = 0;
      for (var seed = 0; seed < 300; seed++) {
        expect(FreeKickLifeHeart.offered(seed: seed, career: full), isFalse);
        final a = FreeKickLifeHeart.offered(seed: seed, career: hurt);
        expect(FreeKickLifeHeart.offered(seed: seed, career: hurt), a);
        if (a) offered++;
      }
      expect(offered / 300, inInclusiveRange(0.25, 0.42));
      expect(FreeKickLifeHeart.offered(seed: 1, career: full.withExtraLife()), isFalse);
    });

    test('gol no alvo com o coração devolve uma vida inteira, até o teto', () {
      final (hurt, _) = const FreeKickCareer().apply(FreeKickOutcome.wide);
      expect(hurt.halfLives, 4);
      final (back, result) = hurt.apply(FreeKickOutcome.goal, goal: goal, heart: true);
      expect(back.halfLives, 6);
      expect(result.lifeRecovered, isTrue);
      expect(result.targetHit, isTrue);
      final (half, plainResult) = hurt.apply(FreeKickOutcome.goal, goal: goal);
      expect(half.halfLives, 5);
      expect(plainResult.lifeRecovered, isFalse);
      // Fora do alvo ou errando, o coração não vale.
      final (noTarget, r2) = hurt.apply(FreeKickOutcome.goal, goal: plain, heart: true);
      expect(noTarget.halfLives, 4);
      expect(r2.lifeRecovered, isFalse);
      final (miss, r3) = hurt.apply(FreeKickOutcome.saved, heart: true);
      expect(miss.halfLives, 2);
      expect(r3.lifeRecovered, isFalse);
      // Teto: com meia vida faltando, só completa.
      final (almost, _) = back.apply(FreeKickOutcome.goal, goal: goal);
      final (capped, _) = (const FreeKickCareer(halfLives: 5)).apply(FreeKickOutcome.goal, goal: goal, heart: true);
      expect(almost.halfLives, 6);
      expect(capped.halfLives, 6);
      // Com a vida extra do vídeo, o teto é 4 corações.
      final (bonusHurt, _) = const FreeKickCareer().withExtraLife().apply(FreeKickOutcome.wide);
      final (bonusBack, _) = bonusHurt.apply(FreeKickOutcome.goal, goal: goal, heart: true);
      expect(bonusBack.halfLives, 8);
    });

    test('segunda chance: a mesma partida com 3 corações, uma vez só', () {
      var career = const FreeKickCareer().withExtraLife();
      (career, _) = career.apply(FreeKickOutcome.goal, goal: plain);
      (career, _) = career.apply(FreeKickOutcome.goal, goal: plain);
      (career, _) = career.apply(FreeKickOutcome.goal, goal: plain);
      expect(career.level, 2);
      expect(career.canContinue, isFalse);
      for (var i = 0; i < 4; i++) {
        (career, _) = career.apply(FreeKickOutcome.wide);
      }
      expect(career.over, isTrue);
      expect(career.canContinue, isTrue);
      final again = career.continueRun();
      expect(again.halfLives, 6);
      expect(again.score, career.score);
      expect(again.goals, 3);
      expect(again.level, 2);
      expect(again.kicks, career.kicks);
      expect(again.streak, 0);
      expect(again.bestStreak, 3);
      expect(again.bonusLife, isFalse);
      var lost = again;
      for (var i = 0; i < 3; i++) {
        (lost, _) = lost.apply(FreeKickOutcome.wide);
      }
      expect(lost.over, isTrue);
      expect(lost.canContinue, isFalse);
      expect(lost.continueRun(), same(lost));
    });

    test('Fase +1 do admin: sobe a fase sem mexer em pontos, vidas e sequência', () {
      const start = FreeKickCareer(score: 250, halfLives: 4, goals: 1, kicks: 2, streak: 1, bestStreak: 1);
      final up = start.skipLevel();
      expect(start.level, 1);
      expect(up.level, 2);
      expect(up.goals, FreeKickCareer.goalsPerLevel);
      expect(up.score, 250);
      expect(up.halfLives, 4);
      expect(up.streak, 1);
      expect(up.kicks, 2);
      expect(up.skipped, isTrue);
      expect(up.skipLevel().level, 3);
      // Continua marcada depois de um chute.
      final (after, _) = up.apply(FreeKickOutcome.wide);
      expect(after.skipped, isTrue);
      expect(start.skipped, isFalse);
    });

    test('vida extra do vídeo: só antes do 1º chute e uma vez; teto de 4 corações', () {
      const fresh = FreeKickCareer();
      final bonus = fresh.withExtraLife();
      expect(bonus.halfLives, 8);
      expect(bonus.maxHalfLivesNow, 8);
      expect(bonus.canGetExtraLife, isFalse);
      expect(bonus.withExtraLife().halfLives, 8);
      final (afterKick, _) = fresh.apply(FreeKickOutcome.wide);
      expect(afterKick.canGetExtraLife, isFalse);
      expect(afterKick.withExtraLife().halfLives, 4);
      // O ½ do alvo respeita o teto novo e a vida extra segue na partida.
      final (missed, _) = bonus.apply(FreeKickOutcome.wide);
      final (hit, _) = missed.apply(FreeKickOutcome.goal, goal: goal);
      expect(hit.halfLives, 7);
      expect(hit.bonusLife, isTrue);
      final (full, _) = bonus.apply(FreeKickOutcome.goal, goal: goal);
      expect(full.halfLives, 8);
    });

    test('gol simples vale 100; bônus somam; sequência multiplica', () {
      var career = const FreeKickCareer();
      FreeKickKickResult result;
      (career, result) = career.apply(FreeKickOutcome.goal, goal: plain);
      expect(result.points, 100);
      (career, result) = career.apply(FreeKickOutcome.goal, goal: goal, strongCurve: true);
      // (100 + 150 + 50 + 50) × 1,5
      expect(result.points, 525);
      expect(result.bonuses, [FreeKickBonus.target, FreeKickBonus.corner, FreeKickBonus.curve]);
      expect(career.streak, 2);
      expect(career.multiplier, 2);
    });

    test('erro tira uma vida e zera a sequência; alvo devolve meia', () {
      var career = const FreeKickCareer();
      (career, _) = career.apply(FreeKickOutcome.wall);
      expect(career.halfLives, 4);
      expect(career.streak, 0);
      (career, _) = career.apply(FreeKickOutcome.goal, goal: goal);
      expect(career.halfLives, 5);
      (career, _) = career.apply(FreeKickOutcome.saved);
      (career, _) = career.apply(FreeKickOutcome.wide);
      expect(career.halfLives, 1);
      expect(career.over, isFalse);
      (career, _) = career.apply(FreeKickOutcome.over);
      expect(career.over, isTrue);
    });

    test('sobe de fase a cada 3 gols', () {
      var career = const FreeKickCareer();
      FreeKickKickResult result = const FreeKickKickResult(outcome: FreeKickOutcome.goal);
      for (var i = 0; i < 3; i++) {
        (career, result) = career.apply(FreeKickOutcome.goal, goal: plain);
      }
      expect(career.level, 2);
      expect(result.levelUp, isTrue);
      expect(const FreeKickCareer().multiplier, 1);
      expect(const FreeKickCareer(streak: 9).multiplier, 3);
    });

    test('a mesma semente gera a mesma cobrança; as fases ficam mais difíceis', () {
      final a = FreeKickSetup.forLevel(5, 42);
      final b = FreeKickSetup.forLevel(5, 42);
      expect(a.ball.x, b.ball.x);
      expect(a.wind, b.wind);
      expect(a.target.x, b.target.x);
      final easy = FreeKickSetup.forLevel(1, 1);
      final hard = FreeKickSetup.forLevel(10, 1);
      expect(easy.wind, 0);
      expect(easy.wallJump, 0);
      expect(hard.wallOffsets.length, greaterThan(easy.wallOffsets.length));
      expect(hard.keeperReaction, lessThan(easy.keeperReaction));
      expect(hard.keeperSpeed, greaterThan(easy.keeperSpeed));
    });

    test('recorde: soma a partida e avisa o novo recorde', () {
      const stats = FreeKickStats(best: 500, bestLevel: 2, goals: 10, games: 3);
      final (next, record) = stats.withRun(score: 800, level: 3, goals: 7, streak: 4);
      expect(record, isTrue);
      expect(next.best, 800);
      expect(next.goals, 17);
      expect(next.games, 4);
      final (_, worse) = next.withRun(score: 100, level: 1, goals: 1, streak: 1);
      expect(worse, isFalse);
      expect(FreeKickStats.fromJson(next.toJson()), next);
      expect(FreeKickStats.fromJson('lixo'), FreeKickStats.empty);
    });
  });

  group('recorde com a segunda chance', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('perde, continua e perde de novo: conta uma partida com o total', () async {
      final prefs = PreferencesService();
      await prefs.setFreeKickStats('u', const FreeKickStats(best: 50, goals: 10, games: 4).toJson());
      final cubit =
          FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u', seed: 2);
      addTearDown(cubit.close);
      Future<void> play(FreeKickShot shot) async {
        cubit.shoot(shot);
        while (cubit.state.phase == FreeKickPhase.flying) {
          cubit.tick(1 / 30);
        }
        await cubit.next();
      }

      // Um gol (se der) e depois erros até acabar.
      FreeKickShot? goal;
      for (var yaw = -0.36; yaw <= 0.36 && goal == null; yaw += 0.01) {
        for (final c in [-1.0, 0.0, 1.0]) {
          final shot = FreeKickShot(power: 0.5, yaw: yaw, curve: c);
          if ((FreeKickSim(cubit.state.setup, shot)..run()).outcome == FreeKickOutcome.goal) {
            goal = shot;
            break;
          }
        }
      }
      await play(goal!);
      while (cubit.state.phase != FreeKickPhase.over) {
        await play(const FreeKickShot(power: 0.13, yaw: 0));
      }
      var stats = await GetFreeKickStatsUseCase(prefs)('u');
      expect(stats.games, 5);
      expect(stats.goals, 11);
      final firstScore = cubit.state.career.score;
      expect(firstScore, greaterThan(50));
      expect(cubit.state.newRecord, isTrue);

      cubit.continueRun();
      expect(cubit.state.phase, FreeKickPhase.aiming);
      expect(cubit.state.career.score, firstScore);
      while (cubit.state.phase != FreeKickPhase.over) {
        await play(const FreeKickShot(power: 0.13, yaw: 0));
      }
      stats = await GetFreeKickStatsUseCase(prefs)('u');
      expect(stats.games, 5);
      expect(stats.goals, 11);
      expect(stats.best, firstScore);
      expect(cubit.state.newRecord, isTrue);
      cubit.continueRun();
      expect(cubit.state.phase, FreeKickPhase.over);

      // Partida nova conta de novo.
      cubit.restart();
      await play(const FreeKickShot(power: 0.13, yaw: 0));
      await cubit.finish();
      stats = await GetFreeKickStatsUseCase(prefs)('u');
      expect(stats.games, 6);
    });

    test('Fase +1: só mirando, a cobrança nova é da fase seguinte e a partida não grava', () async {
      final prefs = PreferencesService();
      const before = FreeKickStats(best: 50, goals: 10, games: 4);
      await prefs.setFreeKickStats('u', before.toJson());
      final cubit =
          FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u', seed: 2);
      addTearDown(cubit.close);
      final kick = cubit.state.kick;
      cubit.skipLevel();
      expect(cubit.state.phase, FreeKickPhase.aiming);
      expect(cubit.state.career.level, 2);
      expect(cubit.state.kick, kick + 1);
      expect(cubit.state.setup.level, 2);
      cubit.skipLevel();
      expect(cubit.state.career.level, 3);

      // Durante o voo, não pula.
      cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
      expect(cubit.state.phase, FreeKickPhase.flying);
      cubit.skipLevel();
      expect(cubit.state.career.level, 3);
      while (cubit.state.phase == FreeKickPhase.flying) {
        cubit.tick(1 / 30);
      }
      await cubit.next();
      while (cubit.state.phase != FreeKickPhase.over) {
        cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
        while (cubit.state.phase == FreeKickPhase.flying) {
          cubit.tick(1 / 30);
        }
        await cubit.next();
      }
      expect(cubit.state.newRecord, isFalse);
      expect(await GetFreeKickStatsUseCase(prefs)('u'), before);
    });
  });

  group('telas', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('os 9 cenários pintam em 320 px sem erro, com o chute no ar', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final level in [1, 3, 5, 7, 9, 11, 13, 15, 17]) {
        final setup = FreeKickSetup.forLevel(level, 3);
        final scene = FreeKickScene(setup: setup, theme: FreeKickTheme.brand)
          ..clock = 1.3
          ..flightTime = 0.3
          ..goalAt = 1.0;
        await tester.pumpWidget(_app(Scaffold(
          body: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: FreeKickPainter(scene))),
            FreeKickHud(
                career: FreeKickCareer(goals: (level - 1) * 3),
                setup: setup,
                theme: FreeKickTheme.brand,
                onPause: () {}),
          ]),
        )));
        expect(tester.takeException(), isNull, reason: 'fase $level (${FreeKickVenue.forLevel(level).name})');
      }
    });

    testWidgets('a pílula "Fase +1" só aparece com o callback e cabe em 320 px', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final setup = FreeKickSetup.forLevel(7, 3);
      const career = FreeKickCareer(score: 300, goals: 18, kicks: 3, streak: 3);
      Widget hud({VoidCallback? onSkip}) => _app(Scaffold(
            body: FreeKickHud(
                career: career, setup: setup, theme: FreeKickTheme.brand, onPause: () {}, onSkipLevel: onSkip),
          ));
      await tester.pumpWidget(hud());
      expect(find.byKey(const ValueKey('free-kick-skip-level')), findsNothing);
      var taps = 0;
      await tester.pumpWidget(hud(onSkip: () => taps++));
      expect(find.byKey(const ValueKey('free-kick-skip-level')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('free-kick-skip-level')));
      expect(taps, 1);
    });

    testWidgets('sem sessão (não admin), a tela do jogo não mostra o "Fase +1"', (tester) async {
      final prefs = PreferencesService();
      final cubit =
          FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u', seed: 5);
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-skip-level')), findsNothing);
    });

    testWidgets('a tela inicial mostra o recorde guardado', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      await prefs.setFreeKickStats('', const FreeKickStats(best: 1234, bestLevel: 5, goals: 40, games: 6).toJson());
      final cubit = FreeKickHomeCubit(GetFreeKickStatsUseCase(prefs), _NoTeam());
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickHomePage())));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(const ValueKey('free-kick-best')), matching: find.text('1234')),
          findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('free-kick-how')));
      await tester.tap(find.byKey(const ValueKey('free-kick-how')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-how-sheet')), findsOneWidget);
    });

    testWidgets('a tela inicial cabe em 320 px com números grandes', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      await prefs.setFreeKickStats(
          '', const FreeKickStats(best: 1234567, bestLevel: 99, goals: 98765, games: 6).toJson());
      final cubit = FreeKickHomeCubit(GetFreeKickStatsUseCase(prefs), _NoTeam());
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickHomePage())));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('free-kick-open-ranking')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-open-clips')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    Future<FreeKickGameCubit> pumpGame(WidgetTester tester, {double width = 390, double height = 780}) async {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      final cubit = FreeKickGameCubit(
        GetFreeKickStatsUseCase(prefs),
        SaveFreeKickStatsUseCase(prefs),
        uid: 'u1',
        seed: 3,
      );
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(
        value: cubit,
        child: const FreeKickGamePage(immersive: false),
      )));
      await tester.pump();
      return cubit;
    }

    Future<void> kick(WidgetTester tester, FreeKickGameCubit cubit, Offset pull) async {
      final scene = FreeKickScene(setup: cubit.state.setup, theme: const FreeKickGamePage().theme);
      final (ball, _) = FreeKickPainter.ballOnScreen(scene, tester.view.physicalSize)!;
      final gesture = await tester.startGesture(ball);
      for (var i = 1; i <= 6; i++) {
        await gesture.moveTo(ball + pull * (i / 6));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
    }

    Future<void> runFrames(WidgetTester tester, double seconds) async {
      for (var t = 0.0; t < seconds; t += 0.032) {
        await tester.pump(const Duration(milliseconds: 32));
      }
    }

    testWidgets('arrastar e soltar chuta e mostra o resultado; depois vem a próxima', (tester) async {
      final cubit = await pumpGame(tester);
      expect(find.byKey(const ValueKey('free-kick-hint')), findsOneWidget);
      await kick(tester, cubit, const Offset(0, 120));
      expect(cubit.state.phase, FreeKickPhase.flying);
      for (var t = 0.0; t < 4 && cubit.state.phase == FreeKickPhase.flying; t += 0.032) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      expect(cubit.state.career.kicks, 1);
      expect(find.byKey(const ValueKey('free-kick-result')), findsOneWidget);
      // Resultado, replay (se for lance marcante) e a próxima.
      await runFrames(tester, 12);
      expect(cubit.state.phase, FreeKickPhase.aiming);
      expect(cubit.state.kick, 1);
      expect(find.byKey(const ValueKey('free-kick-hint')), findsNothing);
    });

    testWidgets('gol mostra o replay; tocar pula para a próxima', (tester) async {
      final cubit = await pumpGame(tester);
      // Acha um chute que é gol nesta cobrança.
      FreeKickShot? goalShot;
      for (var yaw = -0.36; yaw <= 0.36 && goalShot == null; yaw += 0.01) {
        for (var power = 0.35; power <= 0.75 && goalShot == null; power += 0.03) {
          for (final curve in [-1.0, 0.0, 1.0]) {
            final shot = FreeKickShot(power: power, yaw: yaw, curve: curve);
            if (_fly(cubit.state.setup, shot).outcome == FreeKickOutcome.goal) {
              goalShot = shot;
              break;
            }
          }
        }
      }
      expect(goalShot, isNotNull);
      cubit.shoot(goalShot!);
      await runFrames(tester, 4);
      expect(find.byKey(const ValueKey('free-kick-replay')), findsOneWidget);
      expect(find.text('Toque para pular'), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-score')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('free-kick-field')));
      await runFrames(tester, 0.3);
      expect(find.byKey(const ValueKey('free-kick-replay')), findsNothing);
      expect(cubit.state.phase, FreeKickPhase.aiming);
      expect(cubit.state.kick, 1);
    });

    testWidgets('na barreira não tem replay: vai direto para a próxima', (tester) async {
      final cubit = await pumpGame(tester);
      cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
      var sawReplay = false;
      for (var t = 0.0; t < 6 && cubit.state.kick == 0; t += 0.032) {
        await tester.pump(const Duration(milliseconds: 32));
        if (find.byKey(const ValueKey('free-kick-replay')).evaluate().isNotEmpty) sawReplay = true;
      }
      expect(sawReplay, isFalse);
      expect(cubit.state.kick, 1);
    });

    group('vida extra', () {
      final original = FreeKickAds.watchVideo;
      tearDown(() {
        FreeKickAds.adsOnForTest = null;
        FreeKickAds.watchVideo = original;
      });

      testWidgets('o cartão aparece antes do 1º chute; o vídeo assistido dá o 4º coração', (tester) async {
        FreeKickAds.adsOnForTest = true;
        String? watchedBy;
        FreeKickAds.watchVideo = (uid) async {
          watchedBy = uid;
          return RewardedOutcome.earned;
        };
        final cubit = await pumpGame(tester);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-hint')), findsNothing);
        // Puxar a bola com o cartão na tela não chuta.
        await kick(tester, cubit, const Offset(0, 120));
        expect(cubit.state.phase, FreeKickPhase.aiming);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-watch')));
        await runFrames(tester, 0.3);
        expect(watchedBy, 'u1');
        expect(cubit.state.career.halfLives, 8);
        expect(find.byKey(const ValueKey('free-kick-bonus-life')), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsNothing);
        expect(find.text('+1 vida! Boa sorte nas cobranças.'), findsOneWidget);
      });

      testWidgets('fechar o vídeo antes do fim mantém o cartão; "Jogar sem" libera o chute', (tester) async {
        FreeKickAds.adsOnForTest = true;
        FreeKickAds.watchVideo = (_) async => RewardedOutcome.dismissed;
        final cubit = await pumpGame(tester);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-watch')));
        await runFrames(tester, 0.3);
        expect(cubit.state.career.halfLives, 6);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsOneWidget);
        expect(find.text('Assista até o fim para ganhar a vida.'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
        await runFrames(tester, 0.3);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsNothing);
        expect(find.byKey(const ValueKey('free-kick-hint')), findsOneWidget);
        await kick(tester, cubit, const Offset(0, 120));
        expect(cubit.state.phase, FreeKickPhase.flying);
      });

      testWidgets('vídeo indisponível: segue com 3 vidas', (tester) async {
        FreeKickAds.adsOnForTest = true;
        final cubit = await pumpGame(tester);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-watch')));
        await runFrames(tester, 0.3);
        expect(cubit.state.career.halfLives, 6);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsNothing);
      });

      testWidgets('sem anúncio, sem cartão', (tester) async {
        await pumpGame(tester);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsNothing);
        expect(find.byKey(const ValueKey('free-kick-hint')), findsOneWidget);
      });

      testWidgets('"Jogar de novo" oferece a vida de novo', (tester) async {
        FreeKickAds.adsOnForTest = true;
        final cubit = await pumpGame(tester);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
        await runFrames(tester, 0.3);
        for (var i = 0; i < 3; i++) {
          cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
          await runFrames(tester, 6);
        }
        await runFrames(tester, 1);
        expect(cubit.state.phase, FreeKickPhase.over);
        await tester.tap(find.byKey(const ValueKey('free-kick-again')));
        await runFrames(tester, 1);
        expect(cubit.state.phase, FreeKickPhase.aiming);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsOneWidget);
      });

      testWidgets('320 px sem estouro com o cartão e 4 corações', (tester) async {
        FreeKickAds.adsOnForTest = true;
        FreeKickAds.watchVideo = (_) async => RewardedOutcome.earned;
        await pumpGame(tester, width: 320, height: 568);
        expect(find.byKey(const ValueKey('free-kick-extra-life')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-watch')));
        await runFrames(tester, 0.3);
        expect(find.byKey(const ValueKey('free-kick-bonus-life')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    group('coração no alvo', () {
      /// Semente em que a 2ª cobrança (depois de um erro) tem o coração e um
      /// chute que entra pelo alvo.
      (int, FreeKickShot) heartCase() {
        final (hurt, _) = const FreeKickCareer().apply(FreeKickOutcome.wide);
        for (var base = 0; base < 400; base++) {
          final seed = base + 7919;
          if (!FreeKickLifeHeart.offered(seed: seed, career: hurt)) continue;
          final setup = FreeKickSetup.forLevel(1, seed);
          for (var p = 0.4; p <= 0.8; p += 0.02) {
            for (var yaw = -0.33; yaw <= 0.33; yaw += 0.015) {
              for (final c in [-1.0, -0.5, 0.0, 0.5, 1.0]) {
                final shot = FreeKickShot(power: p, yaw: yaw, curve: c);
                final sim = FreeKickSim(setup, shot)..run();
                if (sim.outcome == FreeKickOutcome.goal && sim.goal!.target) return (base, shot);
              }
            }
          }
        }
        throw StateError('sem caso');
      }

      testWidgets('erro e depois gol no coração: vida de volta com o coração voando', (tester) async {
        final (seed, shot) = heartCase();
        tester.view.physicalSize = const Size(390, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final prefs = PreferencesService();
        final cubit =
            FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u1', seed: seed);
        addTearDown(cubit.close);
        await tester
            .pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
        await tester.pump();
        expect(cubit.state.heart, isFalse);
        cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
        while (cubit.state.kick == 0) {
          await tester.pump(const Duration(milliseconds: 32));
        }
        expect(cubit.state.heart, isTrue);
        expect(cubit.state.career.halfLives, 4);
        cubit.shoot(shot);
        var flew = false;
        for (var t = 0.0; t < 3 && cubit.state.phase != FreeKickPhase.result; t += 0.032) {
          await tester.pump(const Duration(milliseconds: 32));
        }
        for (var t = 0.0; t < 0.5; t += 0.032) {
          await tester.pump(const Duration(milliseconds: 32));
          if (find.byKey(const ValueKey('free-kick-heart-flight')).evaluate().isNotEmpty) flew = true;
        }
        expect(cubit.state.career.halfLives, 6);
        expect(find.text('VIDA DE VOLTA!'), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-bonus-life-chip')), findsOneWidget);
        expect(flew, isTrue);
        await runFrames(tester, 1);
        expect(find.byKey(const ValueKey('free-kick-heart-flight')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    group('segunda chance', () {
      final original = FreeKickAds.watchVideo;
      tearDown(() {
        FreeKickAds.adsOnForTest = null;
        FreeKickAds.watchVideo = original;
      });

      Future<void> loseAll(WidgetTester tester, FreeKickGameCubit cubit) async {
        while (cubit.state.phase != FreeKickPhase.over) {
          cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
          await runFrames(tester, 6);
        }
        await runFrames(tester, 1);
      }

      testWidgets('perdeu tudo: o vídeo continua a mesma partida na mesma fase, uma vez', (tester) async {
        FreeKickAds.adsOnForTest = true;
        FreeKickAds.watchVideo = (_) async => RewardedOutcome.earned;
        final cubit = await pumpGame(tester);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
        await runFrames(tester, 0.3);
        await loseAll(tester, cubit);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsOneWidget);
        final kicks = cubit.state.career.kicks;
        final level = cubit.state.career.level;
        await tester.tap(find.byKey(const ValueKey('free-kick-continue-watch')));
        await runFrames(tester, 1);
        expect(cubit.state.phase, FreeKickPhase.aiming);
        expect(cubit.state.career.halfLives, 6);
        expect(cubit.state.career.kicks, kicks);
        expect(cubit.state.career.level, level);
        expect(find.byKey(const ValueKey('free-kick-final-score')), findsNothing);
        // Perder de novo: fim de verdade, sem o cartão.
        await loseAll(tester, cubit);
        expect(find.byKey(const ValueKey('free-kick-final-score')), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsNothing);
        // A partida conta uma vez só, com todos os chutes.
        final stats = await GetFreeKickStatsUseCase(PreferencesService())('u1');
        expect(stats.games, 1);
      });

      testWidgets('fechou o vídeo antes do fim: a folha volta com o cartão; indisponível: sem', (tester) async {
        FreeKickAds.adsOnForTest = true;
        FreeKickAds.watchVideo = (_) async => RewardedOutcome.dismissed;
        final cubit = await pumpGame(tester);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
        await runFrames(tester, 0.3);
        await loseAll(tester, cubit);
        await tester.tap(find.byKey(const ValueKey('free-kick-continue-watch')));
        await runFrames(tester, 1);
        expect(find.text('Assista até o fim para continuar.'), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsOneWidget);
        FreeKickAds.watchVideo = (_) async => RewardedOutcome.failed;
        await tester.tap(find.byKey(const ValueKey('free-kick-continue-watch')));
        await runFrames(tester, 1);
        expect(cubit.state.phase, FreeKickPhase.over);
        expect(find.byKey(const ValueKey('free-kick-final-score')), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsNothing);
      });

      testWidgets('sem anúncio, sem cartão no fim de jogo', (tester) async {
        final cubit = await pumpGame(tester);
        await loseAll(tester, cubit);
        expect(find.byKey(const ValueKey('free-kick-final-score')), findsOneWidget);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsNothing);
      });

      testWidgets('320 px: a folha com o cartão sem estouro', (tester) async {
        FreeKickAds.adsOnForTest = true;
        final cubit = await pumpGame(tester, width: 320, height: 568);
        await tester.tap(find.byKey(const ValueKey('free-kick-extra-life-skip')));
        await runFrames(tester, 0.3);
        await loseAll(tester, cubit);
        expect(find.byKey(const ValueKey('free-kick-continue')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('puxão curto não chuta', (tester) async {
      final cubit = await pumpGame(tester);
      await kick(tester, cubit, const Offset(0, 10));
      expect(cubit.state.phase, FreeKickPhase.aiming);
    });

    testWidgets('perder as 3 vidas mostra o fim de jogo e grava o recorde', (tester) async {
      final cubit = await pumpGame(tester);
      for (var i = 0; i < 3; i++) {
        // Força mínima: sempre na barreira ou fraco demais.
        cubit.shoot(const FreeKickShot(power: 0.13, yaw: 0));
        await runFrames(tester, 6);
      }
      await runFrames(tester, 1);
      expect(cubit.state.phase, FreeKickPhase.over);
      expect(find.byKey(const ValueKey('free-kick-final-score')), findsOneWidget);
      final stats = await GetFreeKickStatsUseCase(PreferencesService())('u1');
      expect(stats.games, 1);
      await tester.tap(find.byKey(const ValueKey('free-kick-again')));
      await runFrames(tester, 1);
      expect(cubit.state.phase, FreeKickPhase.aiming);
      expect(cubit.state.career.kicks, 0);
    });

    testWidgets('pausar e sair encerra a partida', (tester) async {
      final cubit = await pumpGame(tester);
      await tester.tap(find.byKey(const ValueKey('free-kick-pause')));
      await runFrames(tester, 1);
      expect(find.text('Jogo pausado'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await runFrames(tester, 1);
      expect(find.text('Jogo pausado'), findsNothing);
      expect(cubit.state.phase, FreeKickPhase.aiming);

      // Sair: encerra e fecha a tela (a partida sem chute não conta).
      await tester.tap(find.byKey(const ValueKey('free-kick-pause')));
      await runFrames(tester, 1);
      await tester.tap(find.text('Sair'));
      await runFrames(tester, 1);
      expect(cubit.state.phase, FreeKickPhase.over);
      expect(find.byKey(const ValueKey('free-kick-final-score')), findsNothing);
    });

    testWidgets('320 px sem estouro, com vento e sequência', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      final cubit =
          FreeKickGameCubit(GetFreeKickStatsUseCase(prefs), SaveFreeKickStatsUseCase(prefs), uid: 'u', seed: 5);
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(
        value: cubit,
        child: const FreeKickGamePage(immersive: false),
      )));
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Também durante o replay.
      for (var yaw = -0.36; yaw <= 0.36; yaw += 0.01) {
        for (final curve in [-1.0, 0.0, 1.0]) {
          final shot = FreeKickShot(power: 0.5, yaw: yaw, curve: curve);
          if (_fly(cubit.state.setup, shot).outcome != FreeKickOutcome.goal) continue;
          cubit.shoot(shot);
          for (var t = 0.0; t < 4; t += 0.032) {
            await tester.pump(const Duration(milliseconds: 32));
          }
          expect(find.byKey(const ValueKey('free-kick-replay')), findsOneWidget);
          expect(tester.takeException(), isNull);
          return;
        }
      }
    });
  });
}
