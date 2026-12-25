import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';

/// Coração dentro do alvo dourado: aparece em parte das cobranças quando falta
/// vida, e o gol pelo alvo devolve uma vida inteira (em vez da meia).
class FreeKickLifeHeart {
  const FreeKickLifeHeart._();

  /// Chance de aparecer numa cobrança com vida faltando.
  static const double chance = 1 / 3;

  /// Sorteio fixo pela semente da cobrança (a mesma cobrança, o mesmo
  /// resultado); só com algum coração faltando.
  static bool offered({required int seed, required FreeKickCareer career}) {
    if (career.halfLives >= career.maxHalfLivesNow) return false;
    return math.Random(seed ^ 0x4C1F).nextDouble() < chance;
  }
}
