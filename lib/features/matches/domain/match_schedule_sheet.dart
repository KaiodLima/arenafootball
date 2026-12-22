import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';

/// Situação da partida no documento da tabela de jogos.
enum ScheduleStatus { upcoming, waiting, live, halfTime, finished }

/// Uma linha da tabela de jogos.
class ScheduleRow extends Equatable {
  final int number;
  final MatchDTO match;
  final ScheduleStatus status;

  const ScheduleRow({required this.number, required this.match, required this.status});

  /// Placar "2 x 1" de quem já começou; nulo antes do jogo.
  String? get score => status == ScheduleStatus.upcoming || status == ScheduleStatus.waiting
      ? null
      : '${match.homeGoals} x ${match.awayGoals}';

  String get time => match.time.trim().isEmpty ? '--:--' : match.time.trim();
  MatchRound? get round => match.round;
  int? get matchday => match.matchday;

  @override
  List<Object?> get props => [number, match, status];
}

/// Um dia da tabela; [date] nulo = "A definir".
class ScheduleDay extends Equatable {
  final DateTime? date;
  final List<ScheduleRow> rows;

  const ScheduleDay({required this.date, required this.rows});

  @override
  List<Object?> get props => [date, rows];
}

/// Tabela de jogos para o PDF: os dias em ordem cronológica (os sem data no
/// fim), cada um com os jogos pelo horário e numerados em sequência, e o
/// resumo. Só as partidas recebidas (as da tela), sem leitura nova.
class MatchScheduleSheet extends Equatable {
  final List<ScheduleDay> days;
  final int total;
  final int played;
  final int live;
  final int upcoming;
  final int undated;

  const MatchScheduleSheet({
    this.days = const [],
    this.total = 0,
    this.played = 0,
    this.live = 0,
    this.upcoming = 0,
    this.undated = 0,
  });

  /// [year]: ano da temporada para as datas "dd/MM" sem ano.
  factory MatchScheduleSheet.of(List<MatchDTO> matches, {required int year, DateTime? now}) {
    final clock = now ?? DateTime.now();
    final byDay = <DateTime?, List<MatchDTO>>{};
    for (final match in matches) {
      byDay.putIfAbsent(matchDateOf(match.date, year: year), () => []).add(match);
    }
    final keys = byDay.keys.toList()
      ..sort((a, b) {
        if (a == null) return b == null ? 0 : 1;
        if (b == null) return -1;
        return a.compareTo(b);
      });

    var number = 0;
    var played = 0, live = 0, upcoming = 0, undated = 0;
    final days = <ScheduleDay>[];
    for (final key in keys) {
      final rows = <ScheduleRow>[];
      for (final match in sortByKickoff(byDay[key]!)) {
        final status = statusOf(match, clock);
        switch (status) {
          case ScheduleStatus.finished:
            played++;
          case ScheduleStatus.live || ScheduleStatus.halfTime:
            live++;
          case ScheduleStatus.upcoming || ScheduleStatus.waiting:
            if (key == null) {
              undated++;
            } else {
              upcoming++;
            }
        }
        rows.add(ScheduleRow(number: ++number, match: match, status: status));
      }
      days.add(ScheduleDay(date: key, rows: rows));
    }
    return MatchScheduleSheet(
      days: days,
      total: number,
      played: played,
      live: live,
      upcoming: upcoming,
      undated: undated,
    );
  }

  /// A mesma regra do card da partida (`MatchCardStatus`).
  static ScheduleStatus statusOf(MatchDTO match, DateTime now) {
    final status = MatchCardStatus.of(match, now);
    if (status.finished) return ScheduleStatus.finished;
    if (status.halfTime) return ScheduleStatus.halfTime;
    if (status.live) return ScheduleStatus.live;
    if (status.waiting) return ScheduleStatus.waiting;
    return status.upcoming ? ScheduleStatus.upcoming : ScheduleStatus.finished;
  }

  /// "tabela_de_jogos_copa_verde.pdf".
  static String fileName(String title) {
    final slug = foldForSearch(title.trim()).replaceAll(RegExp('[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
    return slug.isEmpty ? 'tabela_de_jogos.pdf' : 'tabela_de_jogos_$slug.pdf';
  }

  @override
  List<Object?> get props => [days, total, played, live, upcoming, undated];
}
