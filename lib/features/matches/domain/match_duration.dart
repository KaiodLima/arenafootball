/// Duração da partida em minutos: limites, passo do −/+ e os atalhos.
class MatchDuration {
  MatchDuration._();

  static const int min = 10;
  static const int max = 180;
  static const int stepSize = 5;

  /// Atalhos (pílulas); qualquer outro valor vale pelo −/+.
  static const List<int> presets = [40, 50, 60, 70, 80, 90, 120];

  static int clamp(int minutes) => minutes.clamp(min, max);

  /// [value] ± um passo, indo para o múltiplo de 5 vizinho (93 + = 95,
  /// 93 − = 90), dentro dos limites.
  static int step(int value, int delta) {
    final next = delta > 0 ? (value ~/ stepSize + 1) * stepSize : ((value + stepSize - 1) ~/ stepSize - 1) * stepSize;
    return clamp(next);
  }
}
