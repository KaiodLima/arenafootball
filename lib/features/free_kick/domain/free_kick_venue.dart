/// Cenário do jogo, um a cada 2 fases, da várzea até a grande final (só
/// visual: a dificuldade vem da fase).
enum FreeKickVenue {
  /// Fases 1–2: terrão de várzea.
  dirt,

  /// Fases 3–4: terrão com lama.
  dirtMud,

  /// Fases 5–6: terrão com chuva.
  dirtRain,

  /// Fases 7–8: gramado com lama.
  mud,

  /// Fases 9–10.
  sunset,

  /// Fases 11–12.
  rain,

  /// Fases 13–14.
  snow,

  /// Fases 15–16.
  night,

  /// Fase 17 em diante.
  finale;

  /// Quantas fases cada cenário dura.
  static const levelsPerVenue = 2;

  static FreeKickVenue forLevel(int level) => values[((level - 1) ~/ levelsPerVenue).clamp(0, values.length - 1)];
}
