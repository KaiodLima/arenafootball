import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';

/// Poder "Sem barreira": um raio dentro do alvo dourado em parte das
/// cobranças; o gol pelo alvo guarda o poder, que tira a barreira de uma
/// cobrança (tiro livre só contra o goleiro).
class FreeKickPowerUp {
  const FreeKickPowerUp._();

  /// Chance de aparecer numa cobrança.
  static const double chance = 1 / 5;

  /// Quantos poderes cabem guardados.
  static const int maxPowers = 2;

  /// Sorteio fixo pela semente da cobrança; nunca com o coração na mesma
  /// cobrança (ele tem prioridade) nem com os poderes cheios.
  static bool offered({required int seed, required FreeKickCareer career, required bool heart}) {
    if (heart || career.powers >= maxPowers) return false;
    return math.Random(seed ^ 0x51DE).nextDouble() < chance;
  }
}
