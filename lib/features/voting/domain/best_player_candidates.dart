import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';

/// Quem pode ser o craque pelo lado [side] (a mesma regra da votação): o
/// elenco do time na competição da partida e, com escalação na súmula, só quem
/// participou ([MatchReport.participants]).
List<PlayerDTO> bestPlayerCandidates(List<PlayerDTO> squad, MatchDTO match, MatchSide side) {
  final home = side == MatchSide.home;
  final teamId = home ? match.homeTeamId : match.awayTeamId;
  final teamName = home ? match.homeTeam : match.awayTeam;
  final inChampionship = match.championshipId <= 0
      ? squad
      : squad.where((p) => p.playsIn(match.championshipId, teamId: teamId, teamName: teamName)).toList();
  final participants = MatchReport.participants(match, side);
  return participants == null ? inChampionship : inChampionship.where((p) => participants.contains(p.id)).toList();
}

/// Votos válidos de [player] no [ranking] (pelo nome, no time [teamId]; voto
/// antigo sem o id do time conta pelo nome).
int votesOfPlayer(List<VoteTally> ranking, PlayerDTO player, {required String teamId}) {
  final name = player.name.trim().toLowerCase();
  var votes = 0;
  for (final tally in ranking) {
    if (tally.playerName.trim().toLowerCase() != name) continue;
    if (tally.teamId.isNotEmpty && teamId.isNotEmpty && tally.teamId != teamId) continue;
    votes += tally.votes;
  }
  return votes;
}
