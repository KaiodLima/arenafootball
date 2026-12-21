import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Troféu": palco escuro com o foco dourado e confete, a taça dourada com o
/// escudo do campeão nela, "É CAMPEÃO!", o nome do time e a competição.
class ChampionTrophyArt extends StatelessWidget {
  final ChampionArtArgs args;

  const ChampionTrophyArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final team = args.data.champion;
    final trophySize = (args.story ? 250 : (args.square ? 150 : (args.wide ? 170 : 200))) * s;
    final nameSize = args.story ? 36.0 : (args.square ? 26.0 : (args.wide ? 24.0 : 30.0));
    final headline = Text(
      l10n.championArtIsChampion,
      maxLines: 1,
      style: championHeadlineStyle(args, args.story ? 58 : (args.square ? 40 : (args.wide ? 40 : 48))),
    );

    final stage = [
      // Palco: escurece as bordas e acende o foco dourado atrás da taça.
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

    final trophy = _Trophy(args: args, size: trophySize);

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
                        child: LayoutBuilder(
                          builder: (context, box) => Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: box.maxWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    championTeamName(args, team.name, nameSize, align: TextAlign.start),
                                    headline,
                                    SizedBox(height: 10 * s),
                                    ChampionArtCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 26),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ChampionArtFooter(args, alignment: MainAxisAlignment.start),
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
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: box.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            trophy,
                            SizedBox(height: 6 * s),
                            championTeamName(args, team.name, nameSize),
                            headline,
                            SizedBox(height: 12 * s),
                            ChampionArtCompetition(args, logoHeight: args.square ? 24 : 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8 * s),
              ChampionArtFooter(args),
            ],
          ),
        ),
      ],
    );
  }
}

/// A taça dourada (com brilho) e o escudo do campeão no bojo.
class _Trophy extends StatelessWidget {
  final ChampionArtArgs args;
  final double size;

  const _Trophy({required this.args, required this.size});

  @override
  Widget build(BuildContext context) => ArtTrophy(
        size: size,
        gold: args.colors.accent,
        child: ChampionArtCrest(team: args.data.champion, size: size * 0.34),
      );
}

/// Taça dourada com brilho e o [child] no bojo (escudo, foto), ~1/3 do tamanho.
class ArtTrophy extends StatelessWidget {
  final double size;
  final Color gold;
  final Widget child;

  const ArtTrophy({super.key, required this.size, required this.gold, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(gold, AppColors.white, 0.55)!,
                gold,
                Color.lerp(gold, AppColors.black, 0.4)!,
              ],
              stops: const [0, 0.45, 1],
            ).createShader(rect),
            child: Icon(
              Icons.emoji_events_rounded,
              size: size,
              shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.5), blurRadius: size * 0.08)],
            ),
          ),
          Align(alignment: const Alignment(0, -0.36), child: child),
        ],
      ),
    );
  }
}
