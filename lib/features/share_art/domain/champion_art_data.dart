import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// Dados da arte do campeão (sem leitura: vêm do card "Campeão" do feed ou do
/// campeonato encerrado já carregado). O link é o do card de campeão.
class ChampionArtData extends Equatable {
  final ArtTeam champion;

  /// Vice; nulo = sem vice (o "Pódio" vira o "Campeão").
  final ArtTeam? runnerUp;
  final String championship;

  /// Logos da competição (as `logosArte` ou o `urlImagem`; vazias = só o nome).
  final List<String> logos;
  final String season;

  /// `/noticia/campeao_<idDocCampeonato>` (QR e texto); vazio = sem link.
  final String link;

  const ChampionArtData({
    required this.champion,
    this.runnerUp,
    this.championship = '',
    this.logos = const [],
    this.season = '',
    this.link = '',
  });

  /// Do card de campeão (campeão em `time_casa`, vice em `time_fora`).
  factory ChampionArtData.ofNews(NewsDTO news) => ChampionArtData(
        champion: ArtTeam(name: news.homeTeam, crestUrl: news.homeCrest, primaryColor: news.homeColor),
        runnerUp: news.awayTeam.trim().isEmpty ? null : ArtTeam(name: news.awayTeam, crestUrl: news.awayCrest),
        championship: news.championshipTitle,
        logos: [if (news.imageUrl.isNotEmpty) news.imageUrl],
        season: news.season,
        link: news.id.isEmpty ? '' : newsLink(news.id),
      );

  /// Do campeonato encerrado (banner do detalhe); nulo sem campeão.
  static ChampionArtData? ofChampionship(ChampionshipDTO c) {
    final champion = c.champion;
    if (champion == null) return null;
    final runnerUp = c.runnerUp;
    return ChampionArtData(
      champion: _team(champion),
      runnerUp: runnerUp == null ? null : _team(runnerUp),
      championship: c.title,
      logos: c.artLogoUrls,
      season: c.season,
      link: c.id.isEmpty ? '' : newsLink('campeao_${c.id}'),
    );
  }

  static ArtTeam _team(ChampionshipPodiumTeam t) => ArtTeam(
        name: t.name,
        crestUrl: t.imageUrl,
        primaryColor: t.primaryColor,
        secondaryColor: t.secondaryColor,
      );

  /// Cor do campeão para o fundo (cor clara usa a secundária escura; sem cor, a marca).
  Color get championColor => ArtTheme.teamColor(champion, AppColors.primaryMedium);

  /// Tema da paleta "Times": só o campeão (o fundo escurece para o próprio tom).
  ArtTheme get theme {
    final color = championColor;
    return ArtTheme(
      brandDark: AppColors.primaryDark,
      brand: AppColors.primary,
      accent: AppColors.gold,
      home: color,
      away: Color.lerp(color, AppColors.black, 0.35)!,
    );
  }

  @override
  List<Object?> get props => [champion, runnerUp, championship, logos, season, link];
}
