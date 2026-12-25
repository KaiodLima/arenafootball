import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';

/// O chute, tirado do gesto de estilingue: tocar na bola e arrastar para
/// trás. O tamanho do arrasto dá a força (e a altura: mais força, bola mais
/// alta), o lado para onde se puxa dá a mira (ao contrário) e o "arco" do
/// caminho do dedo dá o efeito.
class FreeKickShot {
  /// 0..1 (tamanho do arrasto em relação ao máximo).
  final double power;

  /// Desvio horizontal da mira em relação à linha bola → centro do gol, em
  /// radianos (positivo = para a direita).
  final double yaw;

  /// −1..1: efeito (positivo = a bola curva para a direita).
  final double curve;

  /// Falta rasteira (deslizar da bola em direção ao gol): sai rente à grama.
  final bool low;

  const FreeKickShot({required this.power, required this.yaw, this.curve = 0, this.low = false});

  /// Arrasto mínimo (fração do máximo) para valer como chute.
  static const double minPower = 0.12;

  /// Mira: quanto do ângulo do arrasto vira desvio da bola e o limite.
  static const double aimFactor = 0.32;
  static const double maxYaw = 0.36;

  /// Arco do dedo (desvio / tamanho) que dá o efeito máximo.
  static const double fullCurveBend = 0.28;

  /// Velocidade e ângulo de subida pela força.
  static const double minSpeed = 15;
  static const double maxSpeed = 27;
  static const double minElevationDeg = 10;
  static const double maxElevationDeg = 27;

  /// Rotação (1/s) no efeito máximo: aceleração lateral = spin × velocidade.
  static const double maxSpin = 0.22;

  double get speed => minSpeed + (maxSpeed - minSpeed) * power;

  double get elevation => low ? 0 : (minElevationDeg + (maxElevationDeg - minElevationDeg) * power) * math.pi / 180;

  /// Rente ao chão a curva é menor: metade do efeito.
  double get spin => curve * maxSpin * (low ? 0.5 : 1);

  /// Efeito forte o bastante para o bônus "curva".
  bool get strongCurve => curve.abs() >= 0.55;

  /// Gesto → chute. [path] = os pontos do dedo desde o toque na bola (tela,
  /// y para baixo, o gol para cima); [maxLength] = arrasto da força máxima.
  /// Curto demais = nulo (não chuta).
  static FreeKickShot? fromDrag(List<DragPoint> path, double maxLength) {
    if (path.length < 2 || maxLength <= 0) return null;
    final start = path.first;
    final end = path.last;
    final px = end.x - start.x;
    final py = end.y - start.y;
    final length = math.sqrt(px * px + py * py);
    final power = clampDouble(length / maxLength, 0, 1);
    if (power < minPower) return null;

    // Dedo terminando acima da bola (em direção ao gol) = falta rasteira, que
    // vai para o mesmo lado do dedo. No estilingue o chute vai ao contrário
    // do puxão: puxar para baixo e à esquerda manda a bola para cima e à
    // direita.
    final low = py < 0;
    final angle = clampDouble(low ? math.atan2(px, -py) : math.atan2(-px, py), -math.pi / 3, math.pi / 3);
    final yaw = clampDouble(angle * aimFactor, -maxYaw, maxYaw);

    // Maior desvio do caminho em relação à reta do puxão (com sinal).
    var deviation = 0.0;
    for (final q in path) {
      final d = (px * (q.y - start.y) - py * (q.x - start.x)) / length;
      if (d.abs() > deviation.abs()) deviation = d;
    }
    final curve = clampDouble(-deviation / (length * fullCurveBend), -1, 1);
    return FreeKickShot(power: power, yaw: yaw, curve: curve, low: low);
  }

  /// Velocidade inicial no mundo para a cobrança [setup].
  Vec3 velocity(FreeKickSetup setup) {
    final toGoal = Vec3(-setup.ball.x, 0, -setup.ball.z).normalized;
    final right = Vec3(-toGoal.z, 0, toGoal.x);
    final ground = toGoal * math.cos(yaw) + right * math.sin(yaw);
    return ground * (math.cos(elevation) * speed) + Vec3(0, math.sin(elevation) * speed, 0);
  }
}
