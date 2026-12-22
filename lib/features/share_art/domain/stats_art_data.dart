import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/stats/domain/ranking_entry.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';

/// O que a tela de artilharia/assistências passa para a arte (sem leitura nova).
class StatsArtArgs {
  final StatsRankingType type;
  final String region;
  final String season;
  final List<RankingEntry> entries;

  /// Escudos por nome do time.
  final Map<String, String> crests;

  /// Competição escolhida (vazio = ranking geral) e as logos dela.
  final String championship;
  final List<String> logoUrls;

  const StatsArtArgs({
    required this.type,
    required this.region,
    required this.season,
    required this.entries,
    this.crests = const {},
    this.championship = '',
    this.logoUrls = const [],
  });
}

/// Um atleta na arte.
class StatsArtRow extends Equatable {
  final int position;
  final String name;
  final String teamId;
  final ArtTeam team;
  final int value;
  final String photoUrl;

  /// Recorte sem fundo já guardado e válido (vazio = usa a foto).
  final String cutoutUrl;

  /// Chave da `PlayerPosition` (goleiro, zagueiro...); vazio = sem posição.
  final String positionKey;

  const StatsArtRow({
    required this.position,
    required this.name,
    this.teamId = '',
    required this.team,
    required this.value,
    this.photoUrl = '',
    this.cutoutUrl = '',
    this.positionKey = '',
  });

  /// Iniciais da foto substituta ("JS" de "João Silva").
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }

  StatsArtRow withColors(String primary, String secondary) => StatsArtRow(
        position: position,
        name: name,
        teamId: teamId,
        team: ArtTeam(name: team.name, crestUrl: team.crestUrl, primaryColor: primary, secondaryColor: secondary),
        value: value,
        photoUrl: photoUrl,
        cutoutUrl: cutoutUrl,
        positionKey: positionKey,
      );

  @override
  List<Object?> get props => [position, name, teamId, team, value, photoUrl, cutoutUrl, positionKey];
}

/// Dados da arte da artilharia (ou das assistências): o top 10 na ordem da
/// tela, os líderes (empate no 1º, até 3), a competição (ou o Geral) e o
/// link do app para o QR (não há link público do ranking).
class StatsArtData extends Equatable {
  static const int maxRows = 10;
  static const int maxLeaders = 3;

  final StatsRankingType type;
  final String region;
  final String season;
  final String championship;
  final List<String> logoUrls;
  final List<StatsArtRow> rows;
  final String link;

  const StatsArtData({
    required this.type,
    this.region = '',
    this.season = '',
    this.championship = '',
    this.logoUrls = const [],
    this.rows = const [],
    this.link = appLink,
  });

  factory StatsArtData.of(StatsArtArgs args) => StatsArtData(
        type: args.type,
        region: args.region,
        season: args.season,
        championship: args.championship,
        logoUrls: args.logoUrls.where((u) => u.isNotEmpty).toList(),
        rows: [
          for (final e in args.entries.where((e) => e.value > 0).take(maxRows))
            StatsArtRow(
              position: e.position,
              name: e.player.name,
              teamId: e.player.teamId,
              team: ArtTeam(name: e.player.team, crestUrl: args.crests[e.player.team] ?? ''),
              value: e.value,
              photoUrl: e.player.imageUrl,
              cutoutUrl: e.player.hasValidCutout ? e.player.cutoutUrl : '',
              positionKey: e.player.position,
            ),
        ],
      );

  bool get isGoals => type == StatsRankingType.goals;
  bool get isEmpty => rows.isEmpty;
  bool get isGeneral => championship.isEmpty;

  /// Todos em 1º (empate), até [maxLeaders].
  List<StatsArtRow> get leaders => rows.where((r) => r.position == 1).take(maxLeaders).toList();
  bool get tied => leaders.length > 1;

  /// Linhas com posição de pódio (1º a 3º, empates inclusos, até 3).
  List<StatsArtRow> get podium => rows.take(3).where((r) => r.position <= 3).toList();

  /// Quem vem depois dos [count] primeiros.
  List<StatsArtRow> after(int count) => rows.skip(count).toList();

  /// Com as cores dos times ({id ou nome: (primária, secundária)}).
  StatsArtData withTeamColors(Map<String, (String, String)> colors) => StatsArtData(
        type: type,
        region: region,
        season: season,
        championship: championship,
        logoUrls: logoUrls,
        rows: [
          for (final row in rows)
            if ((colors[row.teamId] ?? colors[row.team.name]) case final c?) row.withColors(c.$1, c.$2) else row,
        ],
        link: link,
      );

  @override
  List<Object?> get props => [type, region, season, championship, logoUrls, rows, link];
}
