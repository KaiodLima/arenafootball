import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';

/// Marca de um dia no calendário da data da partida.
class MatchDayMark extends Equatable {
  /// Jogos já cadastrados no dia (na lista carregada).
  final int games;

  /// Um dos times escolhidos já joga no dia.
  final bool clash;

  const MatchDayMark({this.games = 0, this.clash = false});

  @override
  List<Object?> get props => [games, clash];
}

/// Time escolhido no formulário (id e nome; um dos dois pode faltar).
typedef PickedTeam = ({String id, String name});

/// Regras puras do seletor de data da partida (campo + folha).
class MatchDatePicker {
  MatchDatePicker._();

  /// Dia de [date] ("dd/MM" sem ano = o ano mais perto de [today]; ou
  /// "dd/MM/aaaa"); nulo se não der para ler.
  static DateTime? dayOf(String date, DateTime today) {
    final parts = date.trim().split('/');
    if (parts.length < 2) return null;
    final day = int.tryParse(parts[0].trim());
    final month = int.tryParse(parts[1].trim());
    if (day == null || month == null || month < 1 || month > 12 || day < 1 || day > 31) return null;
    final year = parts.length > 2 ? int.tryParse(parts[2].trim()) : null;
    DateTime build(int y) => DateTime(y, month, day);
    var result = build(year ?? today.year);
    if (result.month != month) return null;
    if (year == null) {
      final diff = result.difference(today).inDays;
      if (diff < -180) result = build(today.year + 1);
      if (diff > 185) result = build(today.year - 1);
    }
    return result;
  }

  /// Dia sem hora (meia-noite local).
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Dias de [day] contados a partir de [today] (negativo = passado).
  static int offsetOf(DateTime day, DateTime today) =>
      DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  /// Semanas do mês (domingo a sábado); nulo = dia de outro mês.
  static List<List<DateTime?>> monthGrid(int year, int month) {
    final first = DateTime(year, month);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leading = first.weekday % 7; // domingo = 0
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++) DateTime(year, month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }

  /// Atalhos: hoje, amanhã, este sábado e domingo e o próximo sábado (sem repetir).
  static List<DateTime> shortcuts(DateTime today) {
    final base = dateOnly(today);
    DateTime plus(int days) => DateTime(base.year, base.month, base.day + days);
    final saturday = plus((DateTime.saturday - base.weekday) % 7);
    final sunday = plus((DateTime.sunday - base.weekday) % 7);
    final nextSaturday = DateTime(saturday.year, saturday.month, saturday.day + 7);
    final result = <DateTime>[];
    for (final day in [base, plus(1), saturday, sunday, nextSaturday]) {
      if (!result.contains(day)) result.add(day);
    }
    return result;
  }

  /// Marcas por dia: quantos jogos e se um dos times [home]/[away] já joga.
  static Map<DateTime, MatchDayMark> marks(
    List<MatchDTO> matches, {
    required DateTime today,
    PickedTeam? home,
    PickedTeam? away,
  }) {
    bool plays(MatchDTO m, PickedTeam? team) {
      if (team == null || (team.id.isEmpty && team.name.isEmpty)) return false;
      return sameTeam(idA: team.id, nameA: team.name, idB: m.homeTeamId, nameB: m.homeTeam) ||
          sameTeam(idA: team.id, nameA: team.name, idB: m.awayTeamId, nameB: m.awayTeam);
    }

    final result = <DateTime, MatchDayMark>{};
    for (final match in matches) {
      final day = dayOf(match.date, today);
      if (day == null) continue;
      final current = result[day] ?? const MatchDayMark();
      result[day] = MatchDayMark(
        games: current.games + 1,
        clash: current.clash || plays(match, home) || plays(match, away),
      );
    }
    return result;
  }
}
