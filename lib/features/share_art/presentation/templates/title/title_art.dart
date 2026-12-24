import 'package:flutter/material.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/title_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_medal_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_poster_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_trophy_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes de comemoração dos títulos do atleta (aba Títulos do perfil). Mesma
// superfície de tamanho fixo das outras artes: medidas proporcionais ao
// formato, fontes das artes.

/// Modelos da arte do título.
enum TitleArtTemplate {
  trophy,
  poster,
  medal;

  /// Usa o atleta recortado (sem fundo) quando há recorte.
  bool get supportsCutout => this != TitleArtTemplate.poster;
}

/// A arte do título no [template] e no [format] pedidos.
class TitleArt extends StatelessWidget {
  final TitleArtData data;
  final TitleArtTemplate template;
  final ArtFormat format;
  final bool showQr;
  final ArtPalette palette;

  const TitleArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    this.showQr = false,
    this.palette = ArtPalette.teams,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final args = TitleArtArgs.of(
      data: data,
      format: format,
      palette: palette,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
      texts: TitleArtTexts.of(AppLocalizations.of(context), data),
    );
    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: switch (template) {
          TitleArtTemplate.trophy => TitleTrophyArt(args),
          TitleArtTemplate.poster => TitlePosterArt(args),
          TitleArtTemplate.medal => TitleMedalArt(args),
        },
      ),
    );
  }
}

/// O que os modelos do título recebem.
class TitleArtArgs {
  final TitleArtData data;
  final ArtFormat format;
  final ArtColors colors;

  /// Cor do time (fundo, fita); sem cor, um tom da marca.
  final Color teamColor;

  /// 2ª cor do time (a fita da medalha); sem ela, um tom da 1ª.
  final Color teamSecond;

  /// Metal do título: ouro, ou prata no vice (claro → escuro).
  final Color metalLight;
  final Color metal;
  final Color metalDark;
  final String? qr;
  final TitleArtTexts texts;

  const TitleArtArgs({
    required this.data,
    required this.format,
    required this.colors,
    required this.teamColor,
    required this.teamSecond,
    required this.metalLight,
    required this.metal,
    required this.metalDark,
    required this.qr,
    required this.texts,
    this.teamsPalette = true,
  });

  /// Paleta "Times" (as cores do time); as outras são fixas.
  final bool teamsPalette;

  factory TitleArtArgs.of({
    required TitleArtData data,
    required ArtFormat format,
    required ArtPalette palette,
    required String? qr,
    required TitleArtTexts texts,
  }) {
    final theme = ArtTheme.of(data.team, data.team);
    final colors = palette.resolve(theme);
    final teams = palette == ArtPalette.teams;
    final teamColor = teams ? theme.home : colors.base;
    final second = ArtTheme.teamColor(
      ArtTeam(name: data.team.name, primaryColor: data.team.secondaryColor),
      Color.lerp(teamColor, AppColors.white, 0.75)!,
    );
    final silver = data.silver;
    return TitleArtArgs(
      data: data,
      format: format,
      colors: colors,
      teamColor: teamColor,
      teamSecond: teams && !ArtTheme.similar(second, teamColor) ? second : colors.accent,
      metalLight: silver ? const Color(0xFFF4F6F8) : const Color(0xFFFFE9A3),
      metal: silver ? AppColors.medalSilverLight : AppColors.medalGoldLight,
      metalDark: silver ? AppColors.medalSilverDark : AppColors.medalGoldDark,
      qr: qr,
      texts: texts,
      teamsPalette: teams,
    );
  }

  Size get size => format.logicalSize;
  bool get wide => format.shape == ArtShape.wide;
  bool get square => format.shape == ArtShape.square;
  bool get story => format == ArtFormat.story;

  /// Escala dos textos (360 de largura = 1).
  double get s => wide ? 0.6 : (square ? 0.86 : 1);

  /// Fundo escuro: a cor do time bem escura (paleta "Times"), senão o da paleta.
  Color get ground => teamsPalette ? Color.lerp(teamColor, AppColors.black, 0.62)! : colors.deep;

  /// Ouro mais encorpado da taça (o claro some no brilho).
  Color get trophyGold => Color.lerp(metal, metalDark, 0.35)!;

  /// Confete na paleta da arte, com o metal no lugar do destaque.
  ArtColors get confetti => ArtColors(base: colors.base, deep: colors.deep, accent: metal, accent2: AppColors.white);
}

/// Textos da arte do título.
class TitleArtTexts {
  /// "CAMPEÃO!", "ARTILHEIRO"...
  final String headline;

  /// "CAMPEÃO", "ARTILHEIRO"... (selo curto).
  final String label;

  /// "12 GOLS", "8 ASSISTÊNCIAS", "5× ELEITO"; vazio no campeão/vice.
  final String numbers;

  /// "TEMPORADA 2025".
  final String season;

  final String championship;
  final String team;

  const TitleArtTexts({
    required this.headline,
    required this.label,
    required this.numbers,
    required this.season,
    required this.championship,
    required this.team,
  });

  factory TitleArtTexts.of(AppLocalizations l10n, TitleArtData data) {
    final n = data.value;
    return TitleArtTexts(
      headline: switch (data.kind) {
        AthleteTitleKind.champion => l10n.titleArtHeadlineChampion,
        AthleteTitleKind.runnerUp => l10n.titleArtHeadlineRunnerUp,
        AthleteTitleKind.topScorer => l10n.titleArtHeadlineTopScorer,
        AthleteTitleKind.topAssists => l10n.titleArtHeadlineTopAssists,
        AthleteTitleKind.bestPlayer => l10n.titleArtHeadlineBestPlayer,
      },
      label: switch (data.kind) {
        AthleteTitleKind.champion => l10n.titleChampion,
        AthleteTitleKind.runnerUp => l10n.titleRunnerUp,
        AthleteTitleKind.topScorer => l10n.titleTopScorer,
        AthleteTitleKind.topAssists => l10n.titleTopAssists,
        AthleteTitleKind.bestPlayer => l10n.titleBestPlayerLabel,
      }
          .toUpperCase(),
      numbers: n <= 0
          ? ''
          : switch (data.kind) {
              AthleteTitleKind.topScorer => l10n.titleArtGoals(n),
              AthleteTitleKind.topAssists => l10n.titleArtAssists(n),
              AthleteTitleKind.bestPlayer => l10n.titleArtTimes(n),
              _ => '',
            },
      season: l10n.titleArtSeason(data.season),
      championship: data.championship.trim().toUpperCase(),
      team: data.team.name.trim().toUpperCase(),
    );
  }
}

/// Texto para compartilhar com a arte: o título, a competição/temporada e o
/// link do atleta.
String titleShareText(AppLocalizations l10n, TitleArtData data) {
  final title = switch (data.kind) {
    AthleteTitleKind.champion => l10n.titleChampion,
    AthleteTitleKind.runnerUp => l10n.titleRunnerUp,
    AthleteTitleKind.topScorer => l10n.titleTopScorer,
    AthleteTitleKind.topAssists => l10n.titleTopAssists,
    AthleteTitleKind.bestPlayer => l10n.titleBestPlayerLabel,
  };
  final detail = [
    if (data.championship.trim().isNotEmpty) data.championship.trim(),
    l10n.titleSeason(data.season),
  ].join(' · ');
  final emoji = data.kind == AthleteTitleKind.runnerUp ? '🥈' : '🏆';
  return '$emoji ${l10n.titleArtShareText(title, detail, data.link)}';
}
