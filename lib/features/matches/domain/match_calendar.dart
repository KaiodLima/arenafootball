import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';

/// Situação de um dia no calendário da aba Tabelas (cor da bolinha).
enum CalendarDayKind { live, upcoming, finished }

/// Partidas por dia para o modo calendário da aba Tabelas. A data gravada é
/// "dd/MM" (sem ano): o ano é o da temporada ([yearOf]). Datas inválidas
/// ficam de fora.
class MatchCalendar {
  final Map<DateTime, List<MatchDTO>> byDay;

  const MatchCalendar._(this.byDay);

  /// Ano da temporada ("2025"); sem número, o ano de hoje (Brasília).
  static int yearOf(String season, DateTime now) => int.tryParse(season.trim()) ?? MatchTime.today(now).year;

  factory MatchCalendar.of(List<MatchDTO> matches, {required int year}) {
    final byDay = <DateTime, List<MatchDTO>>{};
    for (final match in matches) {
      final day = matchDateOf(match.date, year: year);
      if (day != null) byDay.putIfAbsent(day, () => []).add(match);
    }
    return MatchCalendar._({for (final entry in byDay.entries) entry.key: sortByKickoff(entry.value)});
  }

  /// Partidas do dia, pelo horário.
  List<MatchDTO> on(DateTime day) => byDay[DateTime(day.year, day.month, day.day)] ?? const [];

  /// Situação do dia: algum ao vivo > algum ainda por jogar > todos jogados.
  CalendarDayKind? kindOf(DateTime day,
      {required bool Function(MatchDTO) isLive, required bool Function(MatchDTO) isUpcoming}) {
    final matches = on(day);
    if (matches.isEmpty) return null;
    if (matches.any(isLive)) return CalendarDayKind.live;
    if (matches.any(isUpcoming)) return CalendarDayKind.upcoming;
    return CalendarDayKind.finished;
  }

  /// O jogo da cédula do dia: o ao vivo, senão o próximo a jogar, senão o
  /// primeiro do dia (pelo horário); nulo = sem jogo.
  MatchDTO? featuredOn(DateTime day,
      {required bool Function(MatchDTO) isLive, required bool Function(MatchDTO) isUpcoming}) {
    final matches = on(day);
    if (matches.isEmpty) return null;
    return matches.where(isLive).firstOrNull ?? matches.where(isUpcoming).firstOrNull ?? matches.first;
  }

  /// Dia que abre selecionado: hoje se é do ano da temporada; senão o
  /// primeiro dia com jogo (sem jogos, 1º de janeiro do ano).
  DateTime initialDay({required int year, required DateTime now}) {
    final today = MatchTime.today(now);
    if (today.year == year) return DateTime(today.year, today.month, today.day);
    final days = byDay.keys.toList()..sort();
    return days.isNotEmpty ? days.first : DateTime(year);
  }
}
