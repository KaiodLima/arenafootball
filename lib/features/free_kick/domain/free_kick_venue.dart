import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';

/// Cenário do estádio, um por faixa de dificuldade (só visual).
enum FreeKickVenue {
  /// Fases 1–3.
  sunset,

  /// Fases 4–6.
  night,

  /// Fases 7–9.
  rain,

  /// Fase 10 em diante.
  finale;

  static FreeKickVenue forLevel(int level) => values[FreeKickSetup.tierOf(level).clamp(0, values.length - 1)];
}
