import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';

/// Atleta da vitrine da arte "Vote no craque": quem participou da partida,
/// com a foto, o time (lado) e os gols/assistências nela.
class VoteCallAthlete extends Equatable {
  final String id;
  final String name;
  final String photoUrl;
  final ArtSide side;
  final PlayerPosition? position;
  final int goals;
  final int assists;

  const VoteCallAthlete({
    required this.id,
    required this.name,
    this.photoUrl = '',
    required this.side,
    this.position,
    this.goals = 0,
    this.assists = 0,
  });

  /// "Ângelo Silva" de "Ângelo da Silva Santos" (primeiro + último nome).
  String get shortName {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length <= 2) return parts.join(' ');
    return '${parts.first} ${parts.last}';
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final last = parts.length > 1 ? parts.last[0] : '';
    return (parts.first[0] + last).toUpperCase();
  }

  @override
  List<Object?> get props => [id, name, photoUrl, side, position, goals, assists];
}

/// Dados da arte "Vote no craque" (sem leitura nova): a partida pelo
/// [ResultArtData] (times, escudos, cores, placar, situação e competição), o
/// link da votação e até [maxAthletes] participantes na vitrine.
class VoteCallArtData extends Equatable {
  /// Quantos atletas a arte mostra.
  static const int maxAthletes = 6;

  final ResultArtData match;

  /// Vitrine: os do mandante primeiro, depois os do visitante.
  final List<VoteCallAthlete> athletes;

  /// Quantos participantes podem ser votados (os dois times).
  final int candidates;

  /// `/votacao/<temporada>/<idPartida>` (QR e texto de compartilhar).
  final String link;

  const VoteCallArtData({required this.match, this.athletes = const [], this.candidates = 0, this.link = ''});

  /// A vitrine equilibra os dois times (um de cada, alternando; faltando de
  /// um lado, completa com o outro). Em cada time, quem tem foto primeiro e,
  /// entre eles, os de mais gols + assistências na partida (lista `gols`).
  factory VoteCallArtData.of(
    ResultArtData match, {
    List<PlayerDTO> homePlayers = const [],
    List<PlayerDTO> awayPlayers = const [],
    List<MatchGoal> goals = const [],
    String link = '',
  }) {
    final goalCount = <String, int>{};
    final assistCount = <String, int>{};
    for (final g in goals) {
      if (g.hasScorer) goalCount[g.scorerId] = (goalCount[g.scorerId] ?? 0) + 1;
      if (g.hasAssistant) assistCount[g.assistantId] = (assistCount[g.assistantId] ?? 0) + 1;
    }
    List<VoteCallAthlete> ranked(List<PlayerDTO> players, ArtSide side) {
      final seen = <String>{};
      final list = [
        for (final p in players)
          if (p.name.trim().isNotEmpty && seen.add(p.id.isEmpty ? p.name : p.id))
            VoteCallAthlete(
              id: p.id,
              name: p.name.trim(),
              photoUrl: p.imageUrl.trim(),
              side: side,
              position: PlayerPosition.fromKey(p.position),
              goals: goalCount[p.id] ?? 0,
              assists: assistCount[p.id] ?? 0,
            ),
      ];
      list.sort((a, b) {
        final photo = (b.photoUrl.isNotEmpty ? 1 : 0) - (a.photoUrl.isNotEmpty ? 1 : 0);
        if (photo != 0) return photo;
        final involvement = (b.goals + b.assists) - (a.goals + a.assists);
        if (involvement != 0) return involvement;
        final byGoals = b.goals - a.goals;
        if (byGoals != 0) return byGoals;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      return list;
    }

    final home = ranked(homePlayers, ArtSide.home);
    final away = ranked(awayPlayers, ArtSide.away);
    var takeHome = 0, takeAway = 0;
    while (takeHome + takeAway < maxAthletes && (takeHome < home.length || takeAway < away.length)) {
      // Alterna começando pelo mandante; o lado que acabou cede a vez.
      final homeTurn = takeHome <= takeAway ? takeHome < home.length : takeAway >= away.length;
      if (homeTurn) {
        takeHome++;
      } else {
        takeAway++;
      }
    }
    return VoteCallArtData(
      match: match,
      athletes: [...home.take(takeHome), ...away.take(takeAway)],
      candidates: home.length + away.length,
      link: link,
    );
  }

  /// Participantes que ficaram fora da vitrine ("+8").
  int get others => candidates > athletes.length ? candidates - athletes.length : 0;

  @override
  List<Object?> get props => [match, athletes, candidates, link];
}
