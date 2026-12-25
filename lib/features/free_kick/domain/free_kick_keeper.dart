import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';

/// Ponto no plano da linha do goleiro (x = largura, y = altura).
class P2 {
  final double x;
  final double y;

  const P2(this.x, this.y);

  P2 operator +(P2 o) => P2(x + o.x, y + o.y);
  P2 operator -(P2 o) => P2(x - o.x, y - o.y);
  P2 operator *(double k) => P2(x * k, y * k);

  double get length => math.sqrt(x * x + y * y);

  P2 get normalized {
    final l = length;
    return l == 0 ? const P2(0, 1) : P2(x / l, y / l);
  }

  /// Perpendicular (90° no sentido anti-horário).
  P2 get perp => P2(-y, x);

  P2 lerp(P2 o, double t) => P2(x + (o.x - x) * t, y + (o.y - y) * t);

  @override
  String toString() => 'P2(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)})';
}

/// Parte do goleiro que tocou a bola.
enum KeeperPart { body, arm, glove }

/// Toque da bola no goleiro: a parte e a folga (negativa = encostou).
class KeeperContact {
  final KeeperPart part;
  final double clearance;

  /// Ponto do corpo mais perto da bola (para a direção da espalmada).
  final P2 nearest;

  const KeeperContact(this.part, this.clearance, this.nearest);

  bool get touching => clearance <= 0;
}

/// Pose do goleiro num instante: o esqueleto que é **desenhado e usado na
/// colisão** (a mesma geometria nos dois).
class KeeperPose {
  final P2 feet;
  final P2 hip;
  final P2 shoulder;
  final P2 head;
  final P2 headTop;
  final P2 gloveA;
  final P2 gloveB;

  /// 0 = em pé, 1 = mergulho completo (corpo deitado).
  final double dive;

  const KeeperPose({
    required this.feet,
    required this.hip,
    required this.shoulder,
    required this.head,
    required this.headTop,
    required this.gloveA,
    required this.gloveB,
    required this.dive,
  });

  P2 get gloves => gloveA.lerp(gloveB, 0.5);
}

/// Goleiro: espera o tempo de reação, lê o chute **sem o efeito e sem o
/// vento** (por isso a curva engana) com um erro da cobrança e mergulha com
/// um corpo rígido: os pés andam/impulsionam até [maxShift] e o corpo gira
/// para levar as luvas ao ponto lido, sem passar do comprimento do corpo.
class FreeKickKeeper {
  final FreeKickSetup setup;

  /// Ponto lido (x, y) na linha do goleiro.
  final double targetX;
  final double targetY;

  late final _Final _final = _solve();

  FreeKickKeeper._(this.setup, this.targetX, this.targetY);

  /// Medidas do corpo (m), a partir dos pés, com os braços esticados.
  static const double bodyLength = 2.25;
  static const double hipAt = 0.95;
  static const double shoulderAt = 1.5;
  static const double headAt = 1.7;
  static const double headTopAt = 1.86;
  static const double minLength = 0.9;

  /// Raios das formas (colisão e desenho).
  static const double torsoRadius = 0.24;
  static const double armRadius = 0.1;
  static const double gloveRadius = 0.14;
  static const double headRadius = 0.13;

  /// Quanto os pés andam/impulsionam e o quanto saem do chão.
  static const double maxShift = 1.4;
  static const double maxLift = 0.5;

  /// Luvas uma ao lado da outra no mergulho; abertas em pé.
  static const double diveGloveSpread = 0.11;
  static const double readyGloveSpread = 0.55;

  /// Alcance máximo das luvas a partir dos pés em pé.
  static double get maxReach => bodyLength + maxShift;

  static const double groundFeet = 0.05;

  /// [predicted] = onde a bola cruzaria a linha do goleiro sem efeito nem
  /// vento (calculado pela física).
  factory FreeKickKeeper.read(FreeKickSetup setup, Vec3 predicted) {
    final tx = clampDouble(
      predicted.x + setup.keeperError,
      -FreeKickField.goalHalfWidth - 0.3,
      FreeKickField.goalHalfWidth + 0.3,
    );
    final ty = clampDouble(predicted.y, 0.2, FreeKickField.goalHeight + 0.1);
    return FreeKickKeeper._(setup, tx, ty);
  }

  P2 get _startFeet => P2(setup.keeperStartX, groundFeet);

  /// Pose de prontidão antes do chute.
  static KeeperPose standing(FreeKickSetup setup) => _pose(P2(setup.keeperStartX, groundFeet), 0, bodyLength, 0);

  _Final _solve() {
    final start = _startFeet;
    final target = P2(targetX, targetY);
    final toTarget = target - start;
    final dist = toTarget.length;
    var feet = start;
    if (dist > bodyLength) {
      final shift = toTarget.normalized * math.min(dist - bodyLength, maxShift);
      feet = start + P2(shift.x, math.min(shift.y, maxLift));
    }
    final reach = target - feet;
    final length = clampDouble(reach.length, minLength, bodyLength);
    final angle = math.atan2(reach.x, reach.y);
    return _Final(feet, angle, length);
  }

  /// Distância que as luvas percorrem (da prontidão ao ponto final).
  double get _travel {
    final ready = _pose(_startFeet, 0, bodyLength, 0).gloves;
    final f = _final;
    final end = _pose(f.feet, f.angle, f.length, 1).gloves;
    return math.max(0.3, (end - ready).length);
  }

  /// Pose [t] segundos depois do chute.
  KeeperPose poseAt(double t) {
    final moving = math.max(0.0, t - setup.keeperReaction);
    final progress = clampDouble(moving * setup.keeperSpeed / _travel, 0, 1);
    final eased = 1 - (1 - progress) * (1 - progress);
    final f = _final;
    return _pose(
      _startFeet.lerp(f.feet, eased),
      f.angle * eased,
      bodyLength + (f.length - bodyLength) * eased,
      eased,
    );
  }

  /// Esqueleto pelos pés, o ângulo do corpo (0 = em pé), o comprimento até
  /// as luvas e o quanto os braços já esticaram ([stretch]).
  static KeeperPose _pose(P2 feet, double angle, double length, double stretch) {
    final up = P2(math.sin(angle), math.cos(angle));
    final side = up.perp;
    final k = length / bodyLength;
    P2 along(double d) => feet + up * (d * k);
    final shoulder = along(shoulderAt);
    // Em pé: luvas abertas na altura do peito; no mergulho: esticadas.
    final readyA = along(1.3) + side * readyGloveSpread;
    final readyB = along(1.3) - side * readyGloveSpread;
    final tip = feet + up * length;
    final diveA = tip + side * diveGloveSpread;
    final diveB = tip - side * diveGloveSpread;
    return KeeperPose(
      feet: feet,
      hip: along(hipAt),
      shoulder: shoulder,
      head: along(headAt),
      headTop: along(headTopAt),
      gloveA: readyA.lerp(diveA, stretch),
      gloveB: readyB.lerp(diveB, stretch),
      dive: stretch * math.min(1, angle.abs() / (math.pi / 3)),
    );
  }

  static P2 _nearestOnSegment(P2 a, P2 b, P2 p) {
    final ab = b - a;
    final len2 = ab.x * ab.x + ab.y * ab.y;
    final t = len2 == 0 ? 0.0 : clampDouble(((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / len2, 0, 1);
    return a + ab * t;
  }

  /// A forma do goleiro mais perto da bola em (x, y) e a folga até ela (já
  /// descontado o raio da bola). Folga ≤ 0 = tocou.
  static KeeperContact contact(KeeperPose pose, double x, double y) {
    final ball = P2(x, y);
    KeeperContact best = const KeeperContact(KeeperPart.body, double.infinity, P2(0, 0));
    void test(KeeperPart part, P2 nearest, double radius) {
      final clearance = (ball - nearest).length - radius - FreeKickField.ballRadius;
      if (clearance < best.clearance) best = KeeperContact(part, clearance, nearest);
    }

    test(KeeperPart.body, _nearestOnSegment(pose.feet, pose.headTop, ball), torsoRadius);
    test(KeeperPart.arm, _nearestOnSegment(pose.shoulder, pose.gloveA, ball), armRadius);
    test(KeeperPart.arm, _nearestOnSegment(pose.shoulder, pose.gloveB, ball), armRadius);
    test(KeeperPart.glove, pose.gloveA, gloveRadius);
    test(KeeperPart.glove, pose.gloveB, gloveRadius);
    return best;
  }

  /// Encaixa: bola fraca entre as duas luvas.
  static bool catches(KeeperPose pose, double x, double y, double speed) {
    if (speed >= 21) return false;
    return (P2(x, y) - pose.gloves).length <= gloveRadius + FreeKickField.ballRadius + 0.05;
  }
}

class _Final {
  final P2 feet;
  final double angle;
  final double length;

  const _Final(this.feet, this.angle, this.length);
}
