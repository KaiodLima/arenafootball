import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';

/// Um atleta e o número dele (gols ou assistências) numa competição.
class LeaderEntry extends Equatable {
  final String playerId;
  final int value;

  const LeaderEntry({required this.playerId, required this.value});

  @override
  List<Object?> get props => [playerId, value];
}

/// Os primeiros em gols e em assistências de uma competição (top 3 de cada,
/// pelos números das inscrições). Guardado no cache local.
class ChampionshipLeaders extends Equatable {
  final List<LeaderEntry> goals;
  final List<LeaderEntry> assists;

  const ChampionshipLeaders({this.goals = const [], this.assists = const []});

  factory ChampionshipLeaders.fromCache(Map<String, dynamic> json) {
    List<LeaderEntry> list(Object? raw) => [
          if (raw is List)
            for (final item in raw)
              if (item is Map)
                LeaderEntry(
                  playerId: item['id']?.toString() ?? '',
                  value: item['v'] is num ? (item['v'] as num).toInt() : 0,
                ),
        ];
    return ChampionshipLeaders(goals: list(json['goals']), assists: list(json['assists']));
  }

  Map<String, dynamic> toCache() => {
        'goals': [
          for (final e in goals) {'id': e.playerId, 'v': e.value}
        ],
        'assists': [
          for (final e in assists) {'id': e.playerId, 'v': e.value}
        ],
      };

  /// [playerId] lidera a lista (maior número > 0; empate = todos lideram)?
  static bool leads(List<LeaderEntry> entries, String playerId) {
    if (entries.isEmpty) return false;
    final best = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    if (best <= 0) return false;
    return entries.any((e) => e.playerId == playerId && e.value == best);
  }

  @override
  List<Object?> get props => [goals, assists];
}

/// Tipo do título automático, na ordem em que aparece na estante.
enum AthleteTitleKind { champion, runnerUp, topScorer, topAssists, bestPlayer }

/// Um título que o app comprova: pódio de competição encerrada, artilharia,
/// assistências ou "N× craque da partida" numa temporada.
class AthleteTitle extends Equatable {
  final AthleteTitleKind kind;
  final String season;

  /// Competição (vazio no craque da partida, que é da temporada).
  final String championship;
  final int championshipId;
  final String logoUrl;

  /// Time pelo qual ganhou (nome, cópia).
  final String team;

  /// Gols/assistências na artilharia; vezes eleito no craque.
  final int value;

  /// Escudo e cores (hex) do time: no campeão e no vice, os do pódio da
  /// competição; nos outros, vazios (a arte usa o time do perfil).
  final String crestUrl;
  final String primaryColor;
  final String secondaryColor;

  const AthleteTitle({
    required this.kind,
    required this.season,
    this.championship = '',
    this.championshipId = 0,
    this.logoUrl = '',
    this.team = '',
    this.value = 0,
    this.crestUrl = '',
    this.primaryColor = '',
    this.secondaryColor = '',
  });

  @override
  List<Object?> get props =>
      [kind, season, championship, championshipId, logoUrl, team, value, crestUrl, primaryColor, secondaryColor];
}

/// O que vale para os títulos de uma temporada: o cadastro do atleta nela, as
/// competições da temporada, os líderes das encerradas em que ele marcou e os
/// troféus de craque da partida.
class SeasonTitleInput {
  final String season;
  final PlayerDTO player;
  final List<ChampionshipDTO> championships;
  final Map<int, ChampionshipLeaders> leaders;
  final int bestPlayerAwards;

  const SeasonTitleInput({
    required this.season,
    required this.player,
    this.championships = const [],
    this.leaders = const {},
    this.bestPlayerAwards = 0,
  });
}

/// Resumo da estante: "3 títulos · 2 artilharias · 5× craque".
class AthleteTitleSummary extends Equatable {
  final int titles;
  final int runnerUps;
  final int topScorer;
  final int topAssists;
  final int bestPlayer;

  const AthleteTitleSummary({
    this.titles = 0,
    this.runnerUps = 0,
    this.topScorer = 0,
    this.topAssists = 0,
    this.bestPlayer = 0,
  });

  bool get isEmpty => titles + runnerUps + topScorer + topAssists + bestPlayer == 0;

  @override
  List<Object?> get props => [titles, runnerUps, topScorer, topAssists, bestPlayer];
}

/// Títulos automáticos do atleta (regras puras).
abstract final class AthleteTitles {
  /// Competições encerradas da temporada em que o atleta tem números na
  /// inscrição: as únicas cujos líderes precisam ser lidos.
  static List<ChampionshipDTO> leaderCandidates(PlayerDTO player, List<ChampionshipDTO> championships) => [
        for (final c in championships)
          if (c.closed && _hasNumbers(player, c.championshipId)) c,
      ];

  static bool _hasNumbers(PlayerDTO player, int championshipId) {
    final enrollment = player.enrollmentIn(championshipId);
    return enrollment != null && (enrollment.goals > 0 || enrollment.assists > 0);
  }

  /// Time do atleta na competição: o da inscrição ou, atleta antigo, o principal.
  static String _teamIn(PlayerDTO player, int championshipId) =>
      player.enrollmentIn(championshipId)?.team ?? (player.isLegacy ? player.team : '');

  /// Os títulos de todas as temporadas, da mais recente para a mais antiga;
  /// na temporada, campeão > vice > artilheiro > assistências > craque.
  static List<AthleteTitle> of(List<SeasonTitleInput> seasons) {
    final titles = <AthleteTitle>[];
    for (final input in seasons) {
      final player = input.player;
      for (final c in input.championships) {
        if (!c.closed) continue;
        final id = c.championshipId;
        final logo = c.artLogoUrls.firstOrNull ?? '';
        AthleteTitle titleOf(AthleteTitleKind kind, {int value = 0, ChampionshipPodiumTeam? podium}) => AthleteTitle(
              kind: kind,
              season: input.season,
              championship: c.title,
              championshipId: id,
              logoUrl: logo,
              team: _teamIn(player, id).isEmpty ? (podium?.name ?? '') : _teamIn(player, id),
              value: value,
              crestUrl: podium?.imageUrl ?? '',
              primaryColor: podium?.primaryColor ?? '',
              secondaryColor: podium?.secondaryColor ?? '',
            );
        bool won(ChampionshipPodiumTeam? team) =>
            team != null && player.playsIn(id, teamId: team.teamId, teamName: team.name);
        if (won(c.champion)) {
          titles.add(titleOf(AthleteTitleKind.champion, podium: c.champion));
        } else if (won(c.runnerUp)) {
          titles.add(titleOf(AthleteTitleKind.runnerUp, podium: c.runnerUp));
        }
        final leaders = input.leaders[id];
        final enrollment = player.enrollmentIn(id);
        if (leaders != null && enrollment != null) {
          if (ChampionshipLeaders.leads(leaders.goals, player.id)) {
            titles.add(titleOf(AthleteTitleKind.topScorer, value: enrollment.goals));
          }
          if (ChampionshipLeaders.leads(leaders.assists, player.id)) {
            titles.add(titleOf(AthleteTitleKind.topAssists, value: enrollment.assists));
          }
        }
      }
      if (input.bestPlayerAwards > 0) {
        titles.add(AthleteTitle(
          kind: AthleteTitleKind.bestPlayer,
          season: input.season,
          team: player.team,
          value: input.bestPlayerAwards,
        ));
      }
    }
    titles.sort((a, b) {
      final season = _seasonNumber(b.season).compareTo(_seasonNumber(a.season));
      if (season != 0) return season;
      final kind = a.kind.index.compareTo(b.kind.index);
      if (kind != 0) return kind;
      return a.championship.toLowerCase().compareTo(b.championship.toLowerCase());
    });
    return titles;
  }

  static int _seasonNumber(String season) => int.tryParse(season) ?? 0;

  static AthleteTitleSummary summaryOf(List<AthleteTitle> titles) {
    int count(AthleteTitleKind kind) => titles.where((t) => t.kind == kind).length;
    return AthleteTitleSummary(
      titles: count(AthleteTitleKind.champion),
      runnerUps: count(AthleteTitleKind.runnerUp),
      topScorer: count(AthleteTitleKind.topScorer),
      topAssists: count(AthleteTitleKind.topAssists),
      bestPlayer: titles.where((t) => t.kind == AthleteTitleKind.bestPlayer).fold(0, (total, t) => total + t.value),
    );
  }
}
