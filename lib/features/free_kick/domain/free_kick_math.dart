import 'dart:math' as math;

/// Vetor 3D do mundo do jogo, em metros: x = largura do campo (direita
/// positiva olhando para o gol), y = altura, z = distância até a linha do gol
/// (o gol fica em z = 0 e a bola começa em z > 0).
class Vec3 {
  final double x;
  final double y;
  final double z;

  const Vec3(this.x, this.y, this.z);

  static const zero = Vec3(0, 0, 0);

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) => Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  double get length => math.sqrt(x * x + y * y + z * z);

  Vec3 get normalized {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }

  /// Ponto entre este e [o] (t = 0 → este, 1 → o).
  Vec3 lerp(Vec3 o, double t) => this + (o - this) * t;

  @override
  String toString() => 'Vec3(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, ${z.toStringAsFixed(2)})';
}

/// Ponto 2D da tela (o domínio não depende do Flutter).
class DragPoint {
  final double x;
  final double y;

  const DragPoint(this.x, this.y);
}

/// Medidas fixas do campo e da bola.
abstract final class FreeKickField {
  /// Meia largura do gol (7,32 m) e altura do travessão.
  static const double goalHalfWidth = 3.66;
  static const double goalHeight = 2.44;

  /// Raio da trave/travessão.
  static const double postRadius = 0.06;

  static const double ballRadius = 0.11;

  /// Distância regulamentar da barreira.
  static const double wallDistance = 9.15;

  /// Profundidade da rede (para a bola "entrar" no desenho).
  static const double netDepth = 1.6;

  /// Linha onde o goleiro fica (um pouco à frente da linha do gol).
  static const double keeperLine = 0.45;
}

double clampDouble(double v, double min, double max) => v < min ? min : (v > max ? max : v);
