import 'package:flutter/material.dart';
import 'package:arena_soccer/features/news/data/dtos/fantasy_news_athlete.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy/fantasy_round_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pódio": o(s) campeão(ões) e os seguintes da classificação geral em
/// degraus (o 1º no centro e mais alto), com foto, nome e pontos; ouro,
/// prata e bronze pela colocação.
class FantasyChampionPodiumArt extends StatelessWidget {
  final FantasyChampionArgs args;

  const FantasyChampionPodiumArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final top = args.data.podium;
    // Ordem no pódio: 2º, 1º, 3º.
    final order = <FantasyNewsAthlete>[
      if (top.length > 1) top[1],
      if (top.isNotEmpty) top[0],
      if (top.length > 2) top[2],
    ];
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final athlete in order)
          Expanded(child: _Step(args: args, athlete: athlete, first: identical(athlete, top.first))),
      ],
    );
    final podium = LayoutBuilder(
      builder: (context, box) => Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: box.maxWidth, child: row),
        ),
      ),
    );
    final title = Text(
      args.data.tied ? l10n.fantasyChampionsTitle : l10n.fantasyChampionTitle,
      textAlign: args.wide ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      style: artHeadlineStyle(s, args.wide ? 22 : (args.square ? 24 : 28), args.colors.accent),
    );
    final confetti = Positioned.fill(child: ChampionConfetti(colors: args.colors, scale: s, count: 34));

    if (args.wide) {
      return Stack(
        fit: StackFit.expand,
        children: [
          confetti,
          Padding(
            padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 20 * s, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: args.size.width * 0.36,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FantasyChampionCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 22),
                      SizedBox(height: 8 * s),
                      title,
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.only(bottom: 14 * s),
                        child: FantasyChampionFooter(args, alignment: MainAxisAlignment.start),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 14 * s),
                Expanded(child: podium),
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
          padding: EdgeInsets.fromLTRB(18 * s, (args.story ? 46 : 18) * s, 18 * s, 0),
          child: Column(
            children: [
              FantasyChampionCompetition(args, logoHeight: args.square ? 22 : (args.story ? 40 : 28)),
              SizedBox(height: 8 * s),
              title,
              SizedBox(height: 8 * s),
              Expanded(child: podium),
              Container(
                color: AppColors.black.withValues(alpha: 0.35),
                padding: EdgeInsets.fromLTRB(0, 10 * s, 0, (args.story ? 30 : 12) * s),
                width: double.infinity,
                child: FantasyChampionFooter(args),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Uma coluna do pódio: foto, nome, pontos e o degrau.
class _Step extends StatelessWidget {
  final FantasyChampionArgs args;
  final FantasyNewsAthlete athlete;
  final bool first;

  const _Step({required this.args, required this.athlete, required this.first});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final medal = args.medalOf(athlete);
    final tall = args.story;
    final photo = (first ? (tall ? 110 : (args.wide ? 66 : 86)) : (tall ? 82 : (args.wide ? 50 : 64))) * s;
    final stepHeight = switch (athlete.rank) {
          1 => tall ? 150 : (args.wide ? 56 : (args.square ? 46 : 86)),
          2 => tall ? 110 : (args.wide ? 40 : (args.square ? 32 : 62)),
          _ => tall ? 80 : (args.wide ? 28 : (args.square ? 24 : 44)),
        } *
        s;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4 * s),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (athlete.rank == 1) Icon(Icons.workspace_premium_rounded, color: args.colors.accent, size: 28 * s),
          FantasyArtPhoto(athlete: athlete, size: photo, ring: medal, ringWidth: 3 * s, colors: args.colors),
          SizedBox(height: 6 * s),
          artBigName(s, athlete.name, first ? 15 : 12.5, maxLines: 2),
          SizedBox(height: 2 * s),
          Text(fantasyChampionPoints(l10n, athlete), style: ArtFonts.displayStyle((first ? 20 : 16) * s, medal)),
          SizedBox(height: 6 * s),
          Container(
            height: stepHeight,
            width: double.infinity,
            alignment: Alignment.topCenter,
            padding: EdgeInsets.only(top: 6 * s),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [medal, Color.lerp(medal, AppColors.black, 0.45)!],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(6 * s)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${athlete.rank}',
                style: ArtFonts.displayStyle((first ? 34 : 26) * s, AppColors.black.withValues(alpha: 0.75)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
