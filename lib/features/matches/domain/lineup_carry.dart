import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';

/// De onde veio a escalação copiada de um lado da súmula (a faixa
/// "Escalação copiada do jogo contra X (dd/mm)").
class CarriedLineup {
  final String matchId;
  final String opponent;

  /// "dd/MM" do jogo de origem.
  final String date;

  const CarriedLineup({required this.matchId, required this.opponent, required this.date});

  @override
  bool operator ==(Object other) =>
      other is CarriedLineup && other.matchId == matchId && other.opponent == opponent && other.date == date;

  @override
  int get hashCode => Object.hash(matchId, opponent, date);
}

/// Escalação vazia na súmula vem da **última confirmada** do mesmo time na
/// mesma competição (regras puras; o cubit aplica como rascunho, sem
/// confirmar).
class LineupCarry {
  LineupCarry._();

  /// Jogo de origem para o [side] de [match] entre [matches]: a mesma
  /// competição (> 0; amistoso não copia), o mesmo time (id, ou nome em doc
  /// antigo) em qualquer lado, escalações confirmadas e válidas, antes da
  /// partida pela data e horário de Brasília; o mais recente. Nulo = nenhum.
  static ({MatchDTO match, MatchSide side})? sourceFor(
    MatchDTO match,
    MatchSide side,
    List<MatchDTO> matches, {
    DateTime? now,
  }) {
    if (match.championshipId <= 0) return null;
    final current = _kickoff(match, now ?? DateTime.now());
    if (current == null) return null;
    final teamId = side == MatchSide.home ? match.homeTeamId : match.awayTeamId;
    final teamName = side == MatchSide.home ? match.homeTeam : match.awayTeam;

    ({MatchDTO match, MatchSide side})? best;
    DateTime? bestAt;
    for (final other in matches) {
      if (other.id == match.id || other.championshipId != match.championshipId) continue;
      if (!MatchReport.lineupConfirmedValid(other)) continue;
      final MatchSide otherSide;
      if (sameTeam(idA: teamId, nameA: teamName, idB: other.homeTeamId, nameB: other.homeTeam)) {
        otherSide = MatchSide.home;
      } else if (sameTeam(idA: teamId, nameA: teamName, idB: other.awayTeamId, nameB: other.awayTeam)) {
        otherSide = MatchSide.away;
      } else {
        continue;
      }
      // Escalação do lado do time precisa ter sido lançada.
      if (other.lineup.of(otherSide).isEmpty) continue;
      final at = _kickoff(other, current);
      if (at == null || !at.isBefore(current)) continue;
      if (bestAt == null || at.isAfter(bestAt)) {
        best = (match: other, side: otherSide);
        bestAt = at;
      }
    }
    return best;
  }

  /// Cópia do [sourceSide] de [source] para o elenco [squad] da partida
  /// atual: titulares e reservas com o número e a vaga, e a formação daquele
  /// lado. Quem não está no elenco fica de fora (a vaga dele fica vazia).
  static ({List<LineupEntry> entries, String? formation}) copy(
    MatchDTO source,
    MatchSide sourceSide,
    List<PlayerDTO> squad,
  ) {
    final names = {for (final p in squad) p.id: p.name};
    final entries = [
      for (final e in source.lineup.of(sourceSide))
        if (names.containsKey(e.playerId))
          LineupEntry(
            playerId: e.playerId,
            playerName: names[e.playerId]!.isEmpty ? e.playerName : names[e.playerId]!,
            starter: e.starter,
            number: e.number,
            slot: e.starter ? e.slot : null,
          ),
    ];
    return (entries: entries, formation: source.formations[sourceSide]);
  }

  /// A faixa da origem: o adversário do time no jogo copiado e o "dd/MM".
  static CarriedLineup describe(MatchDTO source, MatchSide sourceSide) => CarriedLineup(
        matchId: source.id,
        opponent: sourceSide == MatchSide.home ? source.awayTeam : source.homeTeam,
        date: shortDate(source.date),
      );

  /// "dd/MM" de uma data "dd/MM" ou "dd/MM/aaaa".
  static String shortDate(String date) => date.split('/').take(2).map((p) => p.trim()).join('/');

  /// Instante (UTC) da data "dd/MM[/aaaa]" + "HH:mm" de Brasília; sem ano, o
  /// mais perto de [reference]. Sem horário legível = 00:00; sem data, nulo.
  static DateTime? _kickoff(MatchDTO match, DateTime reference) {
    final date = match.date.split('/');
    final day = int.tryParse(date.first.trim());
    final month = date.length > 1 ? int.tryParse(date[1].trim()) : null;
    if (day == null || month == null) return null;
    final explicitYear = date.length > 2 ? int.tryParse(date[2].trim()) : null;
    final time = match.time.split(':');
    final hour = int.tryParse(time.first.trim()) ?? 0;
    final minute = time.length > 1 ? int.tryParse(time[1].trim()) ?? 0 : 0;
    final ref = MatchTime.today(reference);
    var year = explicitYear ?? ref.year;
    if (explicitYear == null) {
      final diff = DateTime.utc(year, month, day).difference(DateTime.utc(ref.year, ref.month, ref.day)).inDays;
      if (diff < -180) year += 1;
      if (diff > 180) year -= 1;
    }
    return MatchTime.instant(year, month, day, hour, minute);
  }
}
