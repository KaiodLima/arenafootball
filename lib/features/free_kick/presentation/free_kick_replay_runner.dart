import 'dart:math' as math;
import 'dart:ui';

import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_replay.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';

/// Toca o replay em câmera lenta: a mesma cobrança simulada de novo (física
/// de passo fixo = o mesmo voo), com a câmera que segue a bola. Usado no jogo
/// e no player dos lances salvos.
class FreeKickReplayRunner {
  FreeKickReplay? _replay;
  FreeKickSim? _sim;
  double _clock = 0;
  Vec3 _focus = Vec3.zero;

  bool get running => _replay != null;

  /// Segundos de replay já tocados.
  double get clock => _clock;

  /// Começa pelo voo já decidido [finished] (a duração vem dele), com a bola
  /// parada na marca por [leadIn] segundos antes do chute.
  void start(FreeKickSim finished, FreeKickScene scene, {double leadIn = FreeKickReplay.defaultLeadIn}) {
    _replay = FreeKickReplay.of(finished, leadIn: leadIn);
    _sim = FreeKickSim(finished.setup, finished.shot);
    _clock = 0;
    _focus = finished.setup.ball;
    scene.goalAt = null;
  }

  /// Começa por uma cobrança guardada (o lance salvo).
  void startShot(FreeKickSetup setup, FreeKickShot shot, FreeKickScene scene,
          {double leadIn = FreeKickReplay.defaultLeadIn}) =>
      start(FreeKickSim(setup, shot)..run(), scene, leadIn: leadIn);

  /// Avança [dt] segundos; devolve `true` quando o replay termina.
  bool step(double dt, FreeKickScene scene, Size size) {
    final replay = _replay;
    final sim = _sim;
    if (replay == null || sim == null) return true;
    _clock += dt;
    final target = replay.flightTimeAt(_clock);
    if (target > sim.time) sim.advance(target - sim.time);
    for (final event in sim.drainEvents()) {
      if (event == FreeKickEvent.goal || event == FreeKickEvent.net) scene.goalAt ??= scene.clock;
    }
    // Mira suavizada: sem tranco quando a bola bate e muda de rumo.
    _focus = _focus.lerp(sim.position, 1 - math.exp(-10 * dt));
    final start = sim.setup.ball.z;
    final progress = start <= 0 ? 1.0 : (start - _focus.z) / start;
    scene
      ..ball = sim.position
      ..rotation = sim.rotation
      ..trail = List.of(sim.trail)
      ..keeper = sim.keeperPose
      ..flightTime = sim.time
      ..cameraOverride = FreeKickCamera.replay(
        sim.setup.ball,
        focus: _focus,
        progress: progress,
        width: size.width,
        height: size.height,
        wall: sim.setup.hasWall ? sim.setup.wallCenter : null,
        wallTop: sim.setup.wallHeight + sim.setup.wallJump,
      );
    if (sim.goal case final goal?) {
      scene
        ..goalX = goal.x
        ..goalY = goal.y
        ..targetGoal = goal.target;
    }
    return replay.finishedAt(_clock);
  }

  void stop(FreeKickScene scene) {
    _replay = null;
    _sim = null;
    scene.cameraOverride = null;
  }
}
