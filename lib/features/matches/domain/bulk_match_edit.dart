import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';

/// O que muda numa partida da edição em lote: só os campos não nulos.
/// [matchday] 0 = apagar a rodada; [manualStart] falso = apagar o
/// `inicioManual` (início automático ligado).
class BulkMatchChange {
  final String? date;
  final String? time;
  final int? durationMinutes;
  final String? venue;
  final int? matchday;
  final bool? manualStart;

  const BulkMatchChange({
    this.date,
    this.time,
    this.durationMinutes,
    this.venue,
    this.matchday,
    this.manualStart,
  });

  bool get isEmpty =>
      date == null &&
      time == null &&
      durationMinutes == null &&
      venue == null &&
      matchday == null &&
      manualStart == null;

  @override
  bool operator ==(Object other) =>
      other is BulkMatchChange &&
      other.date == date &&
      other.time == time &&
      other.durationMinutes == durationMinutes &&
      other.venue == venue &&
      other.matchday == matchday &&
      other.manualStart == manualStart;

  @override
  int get hashCode => Object.hash(date, time, durationMinutes, venue, matchday, manualStart);

  @override
  String toString() =>
      'BulkMatchChange(date: $date, time: $time, duration: $durationMinutes, venue: $venue, matchday: $matchday, '
      'manualStart: $manualStart)';
}

/// "Editar várias partidas": os campos escolhidos na folha, iguais para
/// todas as selecionadas. Nulo = não mexer naquele campo.
///
/// [date]: "dd/MM/aaaa" (cada partida grava no formato dela: com ano só se
/// ela já tinha ano) ou vazia = a definir. [time] vazio = a definir.
/// [matchday] 0 = sem rodada. [manualStart] true = início automático desligado.
class BulkMatchEdit {
  final String? date;
  final String? time;
  final int? durationMinutes;
  final String? venue;
  final int? matchday;
  final bool? manualStart;

  const BulkMatchEdit({
    this.date,
    this.time,
    this.durationMinutes,
    this.venue,
    this.matchday,
    this.manualStart,
  });

  bool get isEmpty =>
      date == null &&
      time == null &&
      durationMinutes == null &&
      venue == null &&
      matchday == null &&
      manualStart == null;

  /// "dd/MM/aaaa" de [day] (o valor de [date] na folha).
  static String formatDay(DateTime day) => '${_two(day.day)}/${_two(day.month)}/${day.year}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// A data no formato de [match]: com ano se ela tinha ano; sem data
  /// (a definir) segue o cadastro novo, "dd/MM".
  static String dateFor(MatchDTO match, String date) {
    if (date.isEmpty) return '';
    final parts = date.split('/');
    if (parts.length < 3) return date;
    final withYear = match.date.split('/').length > 2;
    return withYear ? date : '${parts[0]}/${parts[1]}';
  }

  /// Só o que muda em [match] (vazio = nada muda). A rodada não vale em
  /// amistoso.
  BulkMatchChange fieldsFor(MatchDTO match) {
    final newDate = date == null ? null : dateFor(match, date!.trim());
    final newTime = time?.trim();
    final newVenue = venue?.trim();
    final friendly = match.championshipId <= 0;
    final newMatchday = matchday;
    return BulkMatchChange(
      date: newDate != null && newDate != match.date ? newDate : null,
      time: newTime != null && newTime != match.time ? newTime : null,
      durationMinutes: durationMinutes != null && durationMinutes != match.durationMinutes ? durationMinutes : null,
      venue: newVenue != null && newVenue != match.venue ? newVenue : null,
      matchday: friendly || newMatchday == null || (match.matchday ?? 0) == newMatchday ? null : newMatchday,
      manualStart: manualStart != null && manualStart != match.manualStart ? manualStart : null,
    );
  }

  /// A rodada só aparece quando todas as partidas são de competição.
  static bool matchdayApplies(Iterable<MatchDTO> matches) =>
      matches.isNotEmpty && matches.every((m) => m.championshipId > 0);

  /// Mudanças por id, só das partidas em que algo muda.
  Map<String, BulkMatchChange> applicable(Iterable<MatchDTO> matches) => {
        for (final match in matches)
          if (!fieldsFor(match).isEmpty) match.id: fieldsFor(match),
      };

  /// Quantas já começaram ou terminaram (ao vivo, jogada, encerrada): o aviso
  /// de que mudar data/horário mexe no relógio, na votação e no bolão.
  static int startedCount(Iterable<MatchDTO> matches, DateTime now) => matches.where((match) {
        final status = MatchCardStatus.of(match, now);
        return !status.upcoming && !status.waiting;
      }).length;
}
