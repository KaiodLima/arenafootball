import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';

/// Alvo dourado de bônus num canto do gol (plano do gol, z = 0).
class FreeKickTarget {
  final double x;
  final double y;
  final double radius;

  const FreeKickTarget({required this.x, required this.y, this.radius = 0.5});

  /// A bola (no plano do gol) acertou o alvo.
  bool hits(double bx, double by) {
    final dx = bx - x;
    final dy = by - y;
    return dx * dx + dy * dy <= radius * radius;
  }
}

/// Uma cobrança de falta: onde está a bola, a barreira, o vento, o goleiro e
/// o alvo. Gerada por [FreeKickSetup.forLevel] a partir da fase e de uma
/// semente (a mesma semente dá a mesma cobrança).
class FreeKickSetup {
  final int level;
  final int seed;

  /// Posição inicial da bola (no chão).
  final Vec3 ball;

  /// Centro da barreira (no chão) e a direção dela (perpendicular à linha
  /// bola → ponto que ela cobre, no plano do chão).
  final Vec3 wallCenter;
  final Vec3 wallAcross;

  /// Direção bola → barreira (normalizada, no chão).
  final Vec3 wallForward;

  /// Deslocamento de cada jogador da barreira ao longo de [wallAcross].
  final List<double> wallOffsets;

  /// Altura da barreira em pé e o pulo extra (0 = não pula).
  final double wallHeight;
  final double wallJump;

  /// Aceleração lateral do vento (m/s²; positivo = para a direita).
  final double wind;

  /// Goleiro: onde começa (x), tempo de reação (s), velocidade do mergulho
  /// (m/s) e o erro da leitura (m) — com sinal, da semente.
  final double keeperStartX;
  final double keeperReaction;
  final double keeperSpeed;
  final double keeperError;

  final FreeKickTarget target;

  const FreeKickSetup({
    required this.level,
    required this.seed,
    required this.ball,
    required this.wallCenter,
    required this.wallAcross,
    required this.wallForward,
    required this.wallOffsets,
    required this.wallHeight,
    required this.wallJump,
    required this.wind,
    required this.keeperStartX,
    required this.keeperReaction,
    required this.keeperSpeed,
    required this.keeperError,
    required this.target,
  });

  /// Sem barreira (o poder "tiro livre"): a mesma cobrança só contra o goleiro.
  bool get hasWall => wallOffsets.isNotEmpty;

  FreeKickSetup withoutWall() => FreeKickSetup(
        level: level,
        seed: seed,
        ball: ball,
        wallCenter: wallCenter,
        wallAcross: wallAcross,
        wallForward: wallForward,
        wallOffsets: const [],
        wallHeight: wallHeight,
        wallJump: wallJump,
        wind: wind,
        keeperStartX: keeperStartX,
        keeperReaction: keeperReaction,
        keeperSpeed: keeperSpeed,
        keeperError: keeperError,
        target: target,
      );

  /// Meia largura de cada jogador da barreira (ombro a ombro).
  static const double wallPlayerHalfWidth = 0.26;

  /// Duração do pulo da barreira (s).
  static const double wallJumpDuration = 0.7;

  /// Altura da barreira [t] segundos depois do chute.
  double wallHeightAt(double t) => wallHeight + wallLiftAt(t);

  /// Quanto os pés da barreira saem do chão [t] segundos depois do chute (o
  /// vão por onde passa a rasteira).
  double wallLiftAt(double t) {
    if (wallJump <= 0 || t <= 0 || t >= wallJumpDuration) return 0;
    return wallJump * math.sin(math.pi * t / wallJumpDuration);
  }

  /// Vento em km/h só para mostrar (escala da aceleração).
  int get windKmh => (wind.abs() * 9).round();

  /// Distância da bola até o centro do gol, em metros inteiros.
  int get distance => math.sqrt(ball.x * ball.x + ball.z * ball.z).round();

  /// Faixa de dificuldade da fase: 0 (1–3), 1 (4–6), 2 (7–9), 3 (10+).
  static int tierOf(int level) => level <= 3 ? 0 : (level <= 6 ? 1 : (level <= 9 ? 2 : 3));

  factory FreeKickSetup.forLevel(int level, int seed) {
    final rnd = math.Random(seed);
    final tier = tierOf(level);
    double between(double a, double b) => a + rnd.nextDouble() * (b - a);

    const minDist = [18.0, 20.0, 22.0, 24.0];
    const maxDist = [22.0, 26.0, 29.0, 31.0];
    const maxSide = [5.0, 9.0, 12.0, 14.0];
    const wallCounts = [3, 4, 5, 5];
    const jumps = [0.0, 0.3, 0.4, 0.45];
    const maxWind = [0.0, 1.5, 2.5, 3.0];

    final z = between(minDist[tier], maxDist[tier]);
    final x = between(-maxSide[tier], maxSide[tier]);
    final ball = Vec3(x, FreeKickField.ballRadius, z);

    // A barreira cobre o lado da trave mais perto da bola; o goleiro fica do
    // outro lado, como numa falta de verdade.
    final side = x.abs() < 1.5 ? 0.0 : x.sign;
    final covered = Vec3(side * 1.8, 0, 0);
    final toCovered = Vec3(covered.x - ball.x, 0, covered.z - ball.z).normalized;
    final wallCenter = Vec3(ball.x, 0, ball.z) + toCovered * FreeKickField.wallDistance;
    final across = Vec3(-toCovered.z, 0, toCovered.x).normalized;
    final count = wallCounts[tier] + (level >= 12 ? 1 : 0);
    final offsets = [
      for (var i = 0; i < count; i++) (i - (count - 1) / 2) * FreeKickSetup.wallPlayerHalfWidth * 2.05,
    ];

    final steps = (level - 1).clamp(0, 9);
    final reaction = math.max(0.18, 0.45 - 0.03 * steps);
    final speed = math.min(7.5, 4.6 + 0.32 * steps);
    final errorBase = math.max(0.15, 0.55 - 0.045 * steps);
    final error = errorBase * (rnd.nextBool() ? 1 : -1) * between(0.5, 1.0);

    final windAbs = maxWind[tier] == 0 ? 0.0 : between(0.4, maxWind[tier]);
    final wind = windAbs * (rnd.nextBool() ? 1 : -1);

    final targetSide = rnd.nextBool() ? 1.0 : -1.0;
    // A partir da faixa 2 o alvo pode cair num canto de baixo.
    final low = tier >= 2 && rnd.nextDouble() < 0.3;
    final target = FreeKickTarget(
      x: targetSide * (FreeKickField.goalHalfWidth - 0.55),
      y: low ? 0.5 : FreeKickField.goalHeight - 0.5,
    );

    return FreeKickSetup(
      level: level,
      seed: seed,
      ball: ball,
      wallCenter: wallCenter,
      wallAcross: across,
      wallForward: toCovered,
      wallOffsets: offsets,
      wallHeight: 1.82,
      wallJump: jumps[tier],
      wind: wind,
      keeperStartX: -side * 0.6,
      keeperReaction: reaction,
      keeperSpeed: speed,
      keeperError: error,
      target: target,
    );
  }
}
