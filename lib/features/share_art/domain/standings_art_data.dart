import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_rules.dart';
import 'package:arena_soccer/features/championships/data/dtos/standing_dto.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';

/// O que a tela de classificação passa para a arte (sem leitura nova).
class StandingsArtArgs {
  final String group;
  final String region;
  final String season;
  final List<StandingDTO> standings;
  final GroupRules rules;

  /// `fk_campeonato` do grupo (0 = grupo antigo, sem campeonato).
  final int championshipId;

  const StandingsArtArgs({
    required this.group,
    required this.region,
    required this.season,
    required this.standings,
    this.rules = GroupRules.standard,
    this.championshipId = 0,
  });
}

/// Uma linha da tabela da arte.
class StandingsArtRow extends Equatable {
  final int position;
  final String teamId;
  final ArtTeam team;
  final int points;
  final int games;
  final int wins;
  final int draws;
  final int losses;
  final int goalDifference;
  final GroupZone zone;

  const StandingsArtRow({
    required this.position,
    this.teamId = '',
    required this.team,
    this.points = 0,
    this.games = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalDifference = 0,
    this.zone = GroupZone.none,
  });

  /// "+3", "0", "-2".
  String get goalDifferenceText => goalDifference > 0 ? '+$goalDifference' : '$goalDifference';

  StandingsArtRow withColors(String primary, String secondary) => StandingsArtRow(
        position: position,
        teamId: teamId,
        team: ArtTeam(name: team.name, crestUrl: team.crestUrl, primaryColor: primary, secondaryColor: secondary),
        points: points,
        games: games,
        wins: wins,
        draws: draws,
        losses: losses,
        goalDifference: goalDifference,
        zone: zone,
      );

  @override
  List<Object?> get props => [position, teamId, team, points, games, wins, draws, losses, goalDifference, zone];
}

/// Dados da arte da classificação de um grupo: as linhas na ordem da tela,
/// as faixas das regras, o campeonato (título e logos, se houver) e o link
/// do app para o QR (não há link público da classificação).
class StandingsArtData extends Equatable {
  final String group;
  final String region;
  final String season;
  final String championship;
  final List<String> logoUrls;
  final List<StandingsArtRow> rows;

  /// Faixas ativas neste grupo, na ordem da legenda.
  final List<GroupZone> zones;

  /// Nome da próxima fase (legenda dos classificados); vazio = genérico.
  final String nextPhase;
  final String link;

  const StandingsArtData({
    required this.group,
    this.region = '',
    this.season = '',
    this.championship = '',
    this.logoUrls = const [],
    this.rows = const [],
    this.zones = const [],
    this.nextPhase = '',
    this.link = appLink,
  });

  factory StandingsArtData.of(StandingsArtArgs args) {
    final total = args.standings.length;
    final active = args.rules.zonesIn(total);
    return StandingsArtData(
      group: args.group,
      region: args.region,
      season: args.season,
      rows: [
        for (var i = 0; i < total; i++)
          StandingsArtRow(
            position: i + 1,
            teamId: args.standings[i].teamId,
            team: ArtTeam(name: args.standings[i].teamName, crestUrl: args.standings[i].imageUrl),
            points: args.standings[i].points,
            games: args.standings[i].games,
            wins: args.standings[i].wins,
            draws: args.standings[i].draws,
            losses: args.standings[i].losses,
            goalDifference: args.standings[i].goalDifference,
            zone: args.rules.zoneOf(i + 1, total),
          ),
      ],
      zones: [
        for (final zone in [GroupZone.qualified, GroupZone.playoff, GroupZone.eliminated])
          if (active.contains(zone)) zone,
      ],
      nextPhase: args.rules.nextPhase,
    );
  }

  StandingsArtRow? get leader => rows.isEmpty ? null : rows.first;

  /// Com o campeonato do grupo (título e logos das artes).
  StandingsArtData withChampionship(String title, List<String> logos) => StandingsArtData(
        group: group,
        region: region,
        season: season,
        championship: title,
        logoUrls: logos,
        rows: rows,
        zones: zones,
        nextPhase: nextPhase,
        link: link,
      );

  /// Com as cores dos times ({id ou nome: (primária, secundária)}); quem não
  /// está no mapa fica como estava.
  StandingsArtData withTeamColors(Map<String, (String, String)> colors) => StandingsArtData(
        group: group,
        region: region,
        season: season,
        championship: championship,
        logoUrls: logoUrls,
        rows: [
          for (final row in rows)
            if ((colors[row.teamId] ?? colors[row.team.name]) case final c?) row.withColors(c.$1, c.$2) else row,
        ],
        zones: zones,
        nextPhase: nextPhase,
        link: link,
      );

  @override
  List<Object?> get props => [group, region, season, championship, logoUrls, rows, zones, nextPhase, link];
}
