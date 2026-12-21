import 'package:flutter/material.dart';
import 'package:arena_soccer/features/news/data/dtos/fantasy_news_athlete.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_champion_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_round_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy/fantasy_round_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_podium_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_trophy_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Arte do campeão do Arena Fantasy (cartão "Campeão do Arena Fantasy" da aba
// Geral do ranking). Mesma superfície de tamanho fixo das outras artes, o
// fundo e as paletas fixas da arte do evento e as peças da arte do campeão
// da competição (confete, taça, títulos).

/// Modelos da arte do campeão do Fantasy.
enum FantasyChampionArtTemplate { champion, trophy, podium }

/// Paletas fixas (o campeão é um participante, não um time).
const List<ArtPalette> fantasyChampionArtPalettes = eventArtPalettes;

/// A arte no [template] e no [format] pedidos.
class FantasyChampionArt extends StatelessWidget {
  final FantasyChampionArtData data;
  final FantasyChampionArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const FantasyChampionArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    required this.colors,
    this.showQr = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final args = FantasyChampionArgs(
      data: data,
      format: format,
      colors: colors,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventArtBackground(EventArtArgs(
              data: const EventResultArtData(eventId: '', title: ''),
              format: format,
              colors: colors,
            )),
            switch (template) {
              FantasyChampionArtTemplate.champion => FantasyChampionHeroArt(args),
              FantasyChampionArtTemplate.trophy => FantasyChampionTrophyArt(args),
              // Sem ninguém além dos campeões não há pódio: vira o "Campeão".
              FantasyChampionArtTemplate.podium =>
                data.hasPodium ? FantasyChampionPodiumArt(args) : FantasyChampionHeroArt(args),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class FantasyChampionArgs {
  final FantasyChampionArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const FantasyChampionArgs({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Ouro, prata e bronze pela colocação.
  Color medalOf(FantasyNewsAthlete athlete) => eventMedalColors[(athlete.rank - 1).clamp(0, 2)];
}

/// "25 PTS".
String fantasyChampionPoints(AppLocalizations l10n, FantasyNewsAthlete athlete) =>
    l10n.fantasyArtPoints(FantasyRoundArtData.pointsText(athlete.points)).toUpperCase();

/// Selo "ARENA FANTASY", logo(s) + competição e a temporada.
class FantasyChampionCompetition extends StatelessWidget {
  final FantasyChampionArgs args;
  final CrossAxisAlignment alignment;
  final double logoHeight;

  const FantasyChampionCompetition(this.args,
      {super.key, this.alignment = CrossAxisAlignment.center, this.logoHeight = 30});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    final align = alignment == CrossAxisAlignment.start ? TextAlign.start : TextAlign.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        // Encolhe em vez de estourar (coluna estreita da paisagem).
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
            decoration: BoxDecoration(color: args.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sports_soccer_rounded, size: 11 * s, color: AppColors.black),
                SizedBox(width: 4 * s),
                Text(
                  l10n.fantasyChampionArtSeal,
                  style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 8 * s),
        if (data.logos.isNotEmpty) ...[
          ArtChampionshipLogos(urls: data.logos, height: logoHeight * s),
          SizedBox(height: 6 * s),
        ],
        if (data.championship.isNotEmpty)
          Text(
            data.championship.toUpperCase(),
            textAlign: align,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(14 * s, AppColors.white, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        if (data.season.isNotEmpty)
          Text(
            l10n.championCardSeason(data.season).toUpperCase(),
            textAlign: align,
            style: ArtFonts.textStyle(10.5 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1.6 * s),
          ),
      ],
    );
  }
}

/// Pílula dourada dos pontos.
class FantasyChampionPointsPill extends StatelessWidget {
  final FantasyChampionArgs args;
  final FantasyNewsAthlete athlete;
  final double size;

  const FantasyChampionPointsPill(this.args, this.athlete, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 3 * s),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20 * s),
        border: Border.all(color: args.colors.accent, width: 1.2 * s),
      ),
      child: Text(
        fantasyChampionPoints(AppLocalizations.of(context), athlete),
        style: ArtFonts.displayStyle(size * s, args.colors.accent, spacing: 0.6 * s),
      ),
    );
  }
}

/// "ENTRE 120 PARTICIPANTES" (sem o número, nada).
class FantasyChampionParticipants extends StatelessWidget {
  final FantasyChampionArgs args;
  final TextAlign align;

  const FantasyChampionParticipants(this.args, {super.key, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final n = args.data.participants;
    if (n <= 0) return const SizedBox.shrink();
    return Text(
      AppLocalizations.of(context).fantasyChampionArtParticipants(n).toUpperCase(),
      textAlign: align,
      style: ArtFonts.textStyle(10.5 * args.s, AppColors.white.withValues(alpha: 0.75),
          weight: FontWeight.w700, spacing: 1.2 * args.s),
    );
  }
}

/// Rodapé: "Monte seu time grátis…" e a marca (com o QR do Fantasy).
class FantasyChampionFooter extends StatelessWidget {
  final FantasyChampionArgs args;
  final MainAxisAlignment alignment;

  const FantasyChampionFooter(this.args, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment == MainAxisAlignment.center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppLocalizations.of(context).fantasyArtCta.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.textStyle(11 * s, AppColors.white, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ),
        SizedBox(height: 6 * s),
        ArtBranding(color: AppColors.white, scale: s, qrData: args.qr, alignment: alignment),
      ],
    );
  }
}

/// As fotos dos campeões no aro dourado (empate = lado a lado, menores).
class FantasyChampionPhotos extends StatelessWidget {
  final FantasyChampionArgs args;
  final double size;

  const FantasyChampionPhotos(this.args, {super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final champions = args.data.champions;
    final each = champions.length == 1 ? size : size * (champions.length == 2 ? 0.72 : 0.58);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < champions.length; i++) ...[
          if (i > 0) SizedBox(width: 10 * args.s),
          FantasyArtPhoto(
            athlete: champions[i],
            size: each,
            ring: args.colors.accent,
            ringWidth: each * 0.035,
            colors: args.colors,
          ),
        ],
      ],
    );
  }
}

/// "Campeão": coroa, a foto grande no aro dourado (empate = lado a lado),
/// "CAMPEÃO DO ARENA FANTASY", o nome, os pontos, a competição e os
/// participantes, com confete.
class FantasyChampionHeroArt extends StatelessWidget {
  final FantasyChampionArgs args;

  const FantasyChampionHeroArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    final first = data.champions.first;
    final photo = (args.story ? 200 : (args.square ? 120 : (args.wide ? 150 : 160))) * s;
    final headlineSize = args.story ? 40.0 : (args.square ? 28.0 : (args.wide ? 28.0 : 34.0));
    final nameSize = args.story ? 34.0 : (args.square ? 24.0 : (args.wide ? 22.0 : 28.0));
    final names = data.champions.map((c) => c.name).join(' · ');
    final headline = Text(
      data.tied ? l10n.fantasyChampionsTitle : l10n.fantasyChampionTitle,
      textAlign: args.wide ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      style: artHeadlineStyle(s, headlineSize, args.colors.accent),
    );
    final photos = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.workspace_premium_rounded, color: args.colors.accent, size: 34 * s),
        FantasyChampionPhotos(args, size: photo),
      ],
    );
    final confetti = Positioned.fill(child: ChampionConfetti(colors: args.colors, scale: s));

    Widget fitted(Widget child, {Alignment alignment = Alignment.center}) => LayoutBuilder(
          builder: (context, box) => Align(
            alignment: alignment,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: alignment,
              child: SizedBox(width: box.maxWidth, child: child),
            ),
          ),
        );

    if (args.wide) {
      return Stack(
        fit: StackFit.expand,
        children: [
          confetti,
          Padding(
            padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 20 * s, 14 * s),
            child: Row(
              children: [
                Expanded(flex: 4, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: photos))),
                SizedBox(width: 14 * s),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FantasyChampionCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 22),
                      Expanded(
                        child: fitted(
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              headline,
                              SizedBox(height: 2 * s),
                              artBigName(s, names, nameSize, align: TextAlign.start),
                              SizedBox(height: 6 * s),
                              FantasyChampionPointsPill(args, first),
                              SizedBox(height: 4 * s),
                              FantasyChampionParticipants(args, align: TextAlign.start),
                            ],
                          ),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                      FantasyChampionFooter(args, alignment: MainAxisAlignment.start),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        confetti,
        Padding(
          padding: EdgeInsets.fromLTRB(20 * s, (args.story ? 46 : 18) * s, 20 * s, (args.story ? 30 : 14) * s),
          child: Column(
            children: [
              FantasyChampionCompetition(args, logoHeight: args.square ? 22 : (args.story ? 40 : 30)),
              SizedBox(height: 6 * s),
              Expanded(
                child: fitted(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      photos,
                      SizedBox(height: 10 * s),
                      headline,
                      SizedBox(height: 4 * s),
                      artBigName(s, names, nameSize),
                      SizedBox(height: 8 * s),
                      FantasyChampionPointsPill(args, first, size: args.story ? 22 : 18),
                      SizedBox(height: 6 * s),
                      FantasyChampionParticipants(args),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8 * s),
              FantasyChampionFooter(args),
            ],
          ),
        ),
      ],
    );
  }
}
