import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';

/// Início da partida com o início automático desligado (`inicioManual`).
class MatchStart {
  const MatchStart._();

  /// Início manual ainda pendente: a partida tem o início automático
  /// desligado e o admin/organizador ainda não tocou em "Iniciar" (sem status
  /// marcado nem `inicioEm`). Enquanto isso, não há relógio nem AO VIVO pelo
  /// horário: passado o horário, AGUARDANDO; dia passado, encerrada sem
  /// resultado.
  static bool isManualPending(MatchDTO match) =>
      match.manualStart && match.manualStatus == MatchManualStatus.none && match.startedAt == null;

  /// Espera o admin começar: início manual pendente ou pausada ("Atrasou" →
  /// "Pausar até começar"). O horário não encerra a partida.
  static bool isAwaitingStart(MatchDTO match) =>
      isManualPending(match) || match.manualStatus == MatchManualStatus.waiting;

  /// Data da partida é de um dia já passado (em Brasília); falso sem data.
  static bool isPastDay(MatchDTO match, DateTime now) {
    final kickoff = MatchClock.kickoffOf(match.copyWith(time: '00:00'), now);
    if (kickoff == null) return false;
    final date = kickoff.subtract(MatchTime.brasiliaOffset);
    final today = MatchTime.today(now);
    final days = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    // Data sem ano: janeiro visto em dezembro é do ano que vem (como o card).
    final hasYear = match.date.split('/').length > 2;
    return days < 0 && (hasYear || days >= -180);
  }
}
