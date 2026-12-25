import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';

/// Ponto projetado na tela: posição, pixels por metro naquela profundidade e
/// a profundidade (para ordenar o desenho).
class Projected {
  final double x;
  final double y;
  final double scale;
  final double depth;

  const Projected(this.x, this.y, this.scale, this.depth);
}

/// Câmera em perspectiva atrás da bola, olhando para o gol. [width]/[height]
/// = tamanho da cena em pixels.
class FreeKickCamera {
  final Vec3 eye;
  final Vec3 forward;
  final Vec3 right;
  final Vec3 up;
  final double focal;
  final double centerX;
  final double centerY;

  const FreeKickCamera._(this.eye, this.forward, this.right, this.up, this.focal, this.centerX, this.centerY);

  /// Distância atrás da bola e altura do olho.
  static const double back = 4.0;
  static const double eyeHeight = 1.75;

  /// Ponto para onde olha (meio do gol, um pouco acima do chão).
  static const Vec3 lookAt = Vec3(0, 1.05, 0);

  /// [ball] = posição inicial da bola; [follow] = 0..1, quanto a câmera
  /// avança junto com a bola durante o voo ([ballNow]).
  factory FreeKickCamera.behind(
    Vec3 ball, {
    required double width,
    required double height,
    Vec3? ballNow,
    double follow = 0,
  }) {
    final toGoal = Vec3(-ball.x, 0, -ball.z).normalized;
    var eye = Vec3(ball.x, eyeHeight, ball.z) - toGoal * back;
    if (ballNow != null && follow > 0) {
      final travelled = Vec3(ballNow.x - ball.x, 0, ballNow.z - ball.z);
      eye = eye + travelled * follow;
    }
    return FreeKickCamera._looking(eye, lookAt, width, height, 1);
  }

  factory FreeKickCamera._looking(Vec3 eye, Vec3 target, double width, double height, double zoom) {
    final forward = (target - eye).normalized;
    final right = forward.cross(const Vec3(0, 1, 0)).normalized;
    final up = right.cross(forward).normalized;
    return FreeKickCamera._(eye, forward, right, up, width * 1.9 * zoom, width / 2, height * 0.42);
  }

  /// Zoom máximo do replay.
  static const double replayZoom = 2.4;

  /// Quanto o olho do replay anda junto com a bola (fração do caminho).
  static const double replayFollow = 0.55;

  /// A grua começa a subir esta distância (m) antes da barreira…
  static const double craneRise = 5.0;

  /// …e desce de volta nesta distância depois de passar por ela.
  static const double craneFall = 4.0;

  /// Folga (m) do olho acima do topo da barreira (com o pulo) ao passar.
  static const double craneClearance = 1.0;

  /// Câmera do replay: o mesmo ângulo de trás da bola, mas o olho avança com
  /// a bola, a mira vai nela ([focus], já suavizado pela tela) e o zoom fecha
  /// de ×1 a [replayZoom] conforme ela chega ao gol. [progress] = 0..1 do
  /// caminho da bola até o gol. Com a barreira ([wall] = o centro dela,
  /// [wallTop] = altura da cabeça com o pulo), o olho sobe como uma grua e
  /// passa por cima dela, nunca pelo meio dos jogadores.
  factory FreeKickCamera.replay(
    Vec3 ball, {
    required Vec3 focus,
    required double progress,
    required double width,
    required double height,
    Vec3? wall,
    double wallTop = 0,
  }) {
    final p = clampDouble(progress, 0, 1);
    final eased = p * p * (3 - 2 * p);
    final toGoal = Vec3(-ball.x, 0, -ball.z).normalized;
    final start = Vec3(ball.x, eyeHeight, ball.z) - toGoal * back;
    final travelled = Vec3(focus.x - ball.x, 0, focus.z - ball.z);
    var eye = start + travelled * (replayFollow * eased);
    var y = eyeHeight + (focus.y - eyeHeight) * 0.25 * eased;
    if (wall != null) {
      final raise = craneRaise(Vec3(wall.x - eye.x, 0, wall.z - eye.z).dot(toGoal));
      final crane = math.max(y, wallTop + craneClearance);
      y += (crane - y) * raise;
    }
    eye = Vec3(eye.x, y, eye.z);
    // Mira na bola, com folga para o gol à frente.
    final target = focus.lerp(lookAt, 0.25 * (1 - eased) + 0.1);
    return FreeKickCamera._looking(eye, target, width, height, 1 + (replayZoom - 1) * eased);
  }

  /// 0..1 da subida da grua pela distância [toWall] (m) do olho até a
  /// barreira no sentido do gol: sobe nos [craneRise] m antes, fica no alto
  /// sobre ela e desce nos [craneFall] m depois.
  static double craneRaise(double toWall) {
    double smooth(double t) {
      final k = clampDouble(t, 0, 1);
      return k * k * (3 - 2 * k);
    }

    if (toWall >= 0) return smooth((craneRise - toWall) / craneRise);
    return smooth((craneFall + toWall) / craneFall);
  }

  /// Nulo = atrás da câmera.
  Projected? project(Vec3 p) {
    final d = p - eye;
    final z = d.dot(forward);
    if (z < 0.2) return null;
    final x = d.dot(right);
    final y = d.dot(up);
    final s = focal / z;
    return Projected(centerX + x * s, centerY - y * s, s, z);
  }
}
