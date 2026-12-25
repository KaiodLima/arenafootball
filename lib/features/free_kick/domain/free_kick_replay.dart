import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';

/// Replay em câmera lenta dos lances marcantes: quando passa e a linha do
/// tempo (tempo do replay → tempo do voo). Trechos: a bola parada na marca
/// ([leadIn]), a saída em câmera lenta, o meio mais rápido e o final lento.
class FreeKickReplay {
  /// Duração do voo gravado (do chute até um pouco depois da decisão).
  final double flightEnd;

  /// Fim da saída em câmera lenta (instante do voo).
  final double launchEnd;

  /// Fim do trecho mais rápido (instante do voo).
  final double fastEnd;

  /// Segundos com a bola parada na marca antes do chute.
  final double leadIn;

  FreeKickReplay._(this.flightEnd, this.launchEnd, this.fastEnd, this.leadIn);

  /// Velocidades: a saída e o final lentos, o meio um pouco mais rápido para
  /// não arrastar.
  static const double fastSpeed = 0.6;
  static const double slowSpeed = 0.3;
  static const double fastShare = 0.4;

  /// Quanto do começo do voo toca em câmera lenta (a bola deixando a marca).
  static const double launch = 0.15;

  /// Bola parada na marca antes do chute (padrão do jogo).
  static const double defaultLeadIn = 0.5;

  /// Quanto mostra depois da decisão.
  static const double tail = 0.6;

  /// Defesa "no canto": perto da trave ou do travessão.
  static const double cornerX = 1.2;
  static const double cornerY = 0.6;

  factory FreeKickReplay.of(FreeKickSim sim, {double leadIn = defaultLeadIn}) {
    final decided = sim.decidedAt ?? sim.time;
    final flightEnd = decided + tail;
    final launchEnd = math.min(launch, flightEnd);
    final fastEnd = math.max(launchEnd, decided * fastShare);
    return FreeKickReplay._(flightEnd, launchEnd, fastEnd, math.max(0, leadIn));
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

  /// Fim de cada trecho em tempo de replay.
  double get _launchClock => leadIn + launchEnd / slowSpeed;
  double get _fastClock => _launchClock + (fastEnd - launchEnd) / fastSpeed;

  /// Duração do replay em tempo real.
  double get duration => _fastClock + (flightEnd - fastEnd) / slowSpeed;

  /// Instante do voo para [clock] segundos de replay (0 com a bola parada).
  double flightTimeAt(double clock) {
    if (clock <= leadIn) return 0;
    if (clock <= _launchClock) return clampDouble((clock - leadIn) * slowSpeed, 0, flightEnd);
    if (clock <= _fastClock) return clampDouble(launchEnd + (clock - _launchClock) * fastSpeed, 0, flightEnd);
    return clampDouble(fastEnd + (clock - _fastClock) * slowSpeed, 0, flightEnd);
  }

  bool finishedAt(double clock) => clock >= duration;
}
