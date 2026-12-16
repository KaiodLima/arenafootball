import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';

/// Partidas de uma mesma data ("dd/MM"). [date] vazio = sem data válida.
class MatchDay extends Equatable {
  final String date;
  final List<MatchDTO> matches;

  const MatchDay({required this.date, required this.matches});

  @override
  List<Object?> get props => [date, matches];
}

/// Agrupa por data: primeiro hoje e os próximos dias (do mais perto ao mais
/// longe), depois os que já passaram (do mais recente ao mais antigo);
/// dentro do dia, pelo horário. A data é texto "dd/MM" (sem ano): só dá para
/// ordenar por mês/dia dentro da temporada. "Hoje" é o de Brasília ([now] nos
/// testes). Datas vazias ("A definir") ou ilegíveis vão para um grupo sem data,
/// entre os próximos e os já jogados.
List<MatchDay> groupMatchesByDate(List<MatchDTO> matches, {DateTime? now}) {
  final byDate = <String, List<MatchDTO>>{};
  for (final match in matches) {
    final key = _sortKey(match.date) == null ? '' : match.date.trim();
    byDate.putIfAbsent(key, () => []).add(match);
  }

  final today = MatchTime.today(now ?? DateTime.now());
  final todayKey = today.month * 100 + today.day;
  final dates = byDate.keys.toList()
    ..sort((a, b) {
      final ka = _sortKey(a);
      final kb = _sortKey(b);
      // Próximos (0), data a definir (1), já jogados (2).
      int bucket(int? key) => key == null ? 1 : (key >= todayKey ? 0 : 2);
      final byBucket = bucket(ka).compareTo(bucket(kb));
      if (byBucket != 0 || ka == null || kb == null) return byBucket;
      return ka >= todayKey ? ka.compareTo(kb) : kb.compareTo(ka);
    });

  return [
    for (final date in dates)
      MatchDay(
        date: date,
        matches: sortByKickoff(byDate[date]!),
      ),
  ];
}

/// "dd/MM" → mês * 100 + dia; null se inválida.
int? _sortKey(String date) {
  final parts = date.trim().split('/');
  if (parts.length < 2) return null;
  final day = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (day == null || month == null || day < 1 || day > 31 || month < 1 || month > 12) return null;
  return month * 100 + day;
}

/// Partidas de um dia pelo horário (sem horário válido no fim).
List<MatchDTO> sortByKickoff(Iterable<MatchDTO> matches) =>
    [...matches]..sort((a, b) => _minutes(a.time).compareTo(_minutes(b.time)));

/// Dia da partida pela data "dd/MM" (ou "dd/MM/aaaa"), no [year] da
/// temporada quando a data não tem ano; nulo se inválida.
DateTime? matchDateOf(String date, {required int year}) {
  final key = _sortKey(date);
  if (key == null) return null;
  final parts = date.trim().split('/');
  final ownYear = parts.length > 2 ? int.tryParse(parts[2].trim()) : null;
  final result = DateTime(ownYear ?? year, key ~/ 100, key % 100);
  // 31/02 e afins: o DateTime "transborda" para o mês seguinte.
  return result.month == key ~/ 100 ? result : null;
}

/// "HH:mm" → minutos do dia; sem horário válido vai para o fim do dia.
int _minutes(String time) {
  final parts = time.trim().split(':');
  final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
  if (hour == null || minute == null) return 24 * 60;
  return hour * 60 + minute;
}

/// Totais de um recorte de partidas.
class MatchesSummary extends Equatable {
  final int games;
  final int goals;

  const MatchesSummary({required this.games, required this.goals});

  factory MatchesSummary.of(List<MatchDTO> matches) => MatchesSummary(
        games: matches.length,
        goals: matches.fold(0, (sum, match) => sum + match.homeGoals + match.awayGoals),
      );

  /// Gols por jogo (0 sem jogos).
  double get average => games == 0 ? 0 : goals / games;

  @override
  List<Object?> get props => [games, goals];
}
