import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';

/// Replay em câmera lenta dos lances marcantes: quando passa e a linha do
/// tempo (tempo do replay → tempo do voo).
class FreeKickReplay {
  /// Duração do voo gravado (do chute até um pouco depois da decisão).
  final double flightEnd;

  /// Fim do trecho mais rápido (começo do voo).
  final double fastEnd;

  FreeKickReplay._(this.flightEnd, this.fastEnd);

  /// Velocidades: o começo do voo um pouco mais rápido para não arrastar.
  static const double fastSpeed = 0.6;
  static const double slowSpeed = 0.3;
  static const double fastShare = 0.4;

  /// Quanto mostra depois da decisão.
  static const double tail = 0.6;

  /// Defesa "no canto": perto da trave ou do travessão.
  static const double cornerX = 1.2;
  static const double cornerY = 0.6;

  factory FreeKickReplay.of(FreeKickSim sim) {
    final decided = sim.decidedAt ?? sim.time;
    return FreeKickReplay._(decided + tail, decided * fastShare);
  }

  /// Gol, trave e defesa apertada (ponta da luva ou no canto).
  static bool shouldPlay(FreeKickSim sim) {
    switch (sim.outcome) {
      case FreeKickOutcome.goal:
      case FreeKickOutcome.post:
        return true;
      case FreeKickOutcome.saved:
        if (sim.nearMiss) return true;
        final spot = sim.saveSpot;
        if (spot == null) return false;
        return spot.x.abs() >= FreeKickField.goalHalfWidth - cornerX || spot.y >= FreeKickField.goalHeight - cornerY;
      default:
        return false;
    }
  }

  /// Duração do replay em tempo real.
  double get duration => fastEnd / fastSpeed + (flightEnd - fastEnd) / slowSpeed;

  /// Instante do voo para [clock] segundos de replay.
  double flightTimeAt(double clock) {
    final fastClock = fastEnd / fastSpeed;
    if (clock <= fastClock) return clampDouble(clock * fastSpeed, 0, flightEnd);
    return clampDouble(fastEnd + (clock - fastClock) * slowSpeed, 0, flightEnd);
  }

  bool finishedAt(double clock) => clock >= duration;
}
