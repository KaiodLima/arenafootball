import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_trophy_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy/fantasy_round_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Troféu": palco escuro com o foco dourado e confete, a taça com a foto do
/// campeão no bojo, o nome, "É CAMPEÃO!", os pontos e a competição.
class FantasyChampionTrophyArt extends StatelessWidget {
  final FantasyChampionArgs args;

  const FantasyChampionTrophyArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    final first = data.champions.first;
    final trophySize = (args.story ? 250 : (args.square ? 140 : (args.wide ? 170 : 190))) * s;
    final nameSize = args.story ? 34.0 : (args.square ? 24.0 : (args.wide ? 22.0 : 28.0));
    final names = data.champions.map((c) => c.name).join(' · ');
    final headline = Text(
      data.tied ? l10n.fantasyChampionArtAreChampions : l10n.championArtIsChampion,
      maxLines: 1,
      style: artHeadlineStyle(s, args.story ? 54 : (args.square ? 38 : (args.wide ? 38 : 46)), args.colors.accent),
    );
    final trophy = ArtTrophy(
      size: trophySize,
      gold: args.colors.accent,
      child: FantasyArtPhoto(
        athlete: first,
        size: trophySize * 0.34,
        ring: AppColors.white,
        ringWidth: trophySize * 0.012,
        colors: args.colors,
      ),
    );
    final stage = [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: args.wide ? const Alignment(-0.45, -0.1) : const Alignment(0, -0.2),
            radius: args.wide ? 0.9 : 0.75,
            colors: [
              args.colors.accent.withValues(alpha: 0.28),
              AppColors.transparent,
              AppColors.black.withValues(alpha: 0.6),
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
      ),
      ChampionConfetti(colors: args.colors, scale: s, count: 60),
    ];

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
          ...stage,
          Padding(
            padding: EdgeInsets.fromLTRB(16 * s, 12 * s, 20 * s, 14 * s),
            child: Row(
              children: [
                Expanded(flex: 4, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: trophy))),
                SizedBox(width: 10 * s),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: fitted(
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              artBigName(s, names, nameSize, align: TextAlign.start),
                              headline,
                              SizedBox(height: 6 * s),
                              FantasyChampionPointsPill(args, first),
                              SizedBox(height: 10 * s),
                              FantasyChampionCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 22),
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
        ...stage,
        Padding(
          padding: EdgeInsets.fromLTRB(20 * s, (args.story ? 52 : 18) * s, 20 * s, (args.story ? 30 : 14) * s),
          child: Column(
            children: [
              Expanded(
                child: fitted(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      trophy,
                      SizedBox(height: 6 * s),
                      artBigName(s, names, nameSize),
                      headline,
                      SizedBox(height: 8 * s),
                      FantasyChampionPointsPill(args, first, size: args.story ? 22 : 18),
                      SizedBox(height: 12 * s),
                      FantasyChampionCompetition(args, logoHeight: args.square ? 22 : 28),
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
