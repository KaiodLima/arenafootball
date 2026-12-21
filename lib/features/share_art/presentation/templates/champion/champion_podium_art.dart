import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pódio": o campeão no degrau alto (ouro) e o vice ao lado (prata), com os
/// escudos e os nomes; a competição no alto. Só com vice (sem ele, a arte
/// usa o "Campeão").
class ChampionPodiumArt extends StatelessWidget {
  final ChampionArtArgs args;

  const ChampionPodiumArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final runnerUp = args.data.runnerUp!;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 4,
          child: _Step(args: args, team: runnerUp, first: false, label: l10n.championshipRunnerUpLabel),
        ),
        SizedBox(width: 8 * s),
        Expanded(
          flex: 5,
          child: _Step(args: args, team: args.data.champion, first: true, label: l10n.championshipChampionTitle),
        ),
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
    final confetti = Positioned.fill(child: ChampionConfetti(colors: args.colors, scale: s, count: 34));

    if (args.wide) {
      return Stack(
        fit: StackFit.expand,
        children: [
          confetti,
          Padding(
            padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 20 * s, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: args.size.width * 0.36,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ChampionArtCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 26),
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.only(bottom: 14 * s),
                        child: ChampionArtFooter(args, alignment: MainAxisAlignment.start),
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
          padding: EdgeInsets.fromLTRB(18 * s, (args.story ? 46 : 20) * s, 18 * s, 0),
          child: Column(
            children: [
              ChampionArtCompetition(args, logoHeight: args.square ? 26 : (args.story ? 44 : 34)),
              SizedBox(height: 8 * s),
              Expanded(child: podium),
              Container(
                color: AppColors.black.withValues(alpha: 0.35),
                padding: EdgeInsets.fromLTRB(0, 10 * s, 0, (args.story ? 30 : 12) * s),
                width: double.infinity,
                child: ChampionArtFooter(args),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Uma coluna do pódio: escudo, nome e o degrau com a posição e o rótulo.
class _Step extends StatelessWidget {
  final ChampionArtArgs args;
  final ArtTeam team;
  final bool first;
  final String label;

  const _Step({required this.args, required this.team, required this.first, required this.label});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final medal = first ? championGold : championSilver;
    final tall = args.story;
    final crest = (first ? (tall ? 150 : (args.wide ? 80 : 110)) : (tall ? 96 : (args.wide ? 54 : 72))) * s;
    final stepHeight = (first
            ? (tall ? 170 : (args.wide ? 58 : (args.square ? 54 : 96)))
            : (tall ? 110 : (args.wide ? 36 : (args.square ? 32 : 60)))) *
        s;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (first) Icon(Icons.emoji_events_rounded, color: args.colors.accent, size: 30 * s),
        ChampionArtCrest(team: team, size: crest, ring: medal),
        SizedBox(height: 6 * s),
        championTeamName(args, team.name, first ? 22 : 14),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  first ? '1' : '2',
                  style: ArtFonts.displayStyle((first ? 34 : 24) * s, AppColors.black.withValues(alpha: 0.75)),
                ),
                Text(
                  label.toUpperCase(),
                  style: ArtFonts.textStyle((first ? 12 : 10) * s, AppColors.black.withValues(alpha: 0.75),
                      weight: FontWeight.w800, spacing: 1.4 * s),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
