import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// "Campeão": o escudo gigante apagado sangrando pela borda, confete, o escudo
/// em destaque no aro dourado, "CAMPEÃO" em Anton, o nome do time, a
/// competição (logo + temporada) e o vice discreto.
class ChampionCrestArt extends StatelessWidget {
  final ChampionArtArgs args;

  const ChampionCrestArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final size = args.size;
    final l10n = AppLocalizations.of(context);
    final team = args.data.champion;
    final watermark = (args.wide ? size.height * 1.3 : size.width * 0.95);

    final crestSize = (args.story ? 190 : (args.square ? 108 : (args.wide ? 150 : 150))) * s;
    final headline = Text(
      l10n.championshipChampionTitle,
      maxLines: 1,
      style: championHeadlineStyle(args, args.story ? 74 : (args.square ? 50 : (args.wide ? 50 : 62))),
    );
    final nameSize = args.story ? 34.0 : (args.square ? 26.0 : (args.wide ? 24.0 : 30.0));

    final background = [
      // Sem a imagem do escudo, o desenhado apagado vira só uma letra solta: sem marca d'água.
      if (team.crestUrl.isNotEmpty)
        Positioned(
          right: args.wide ? -watermark * 0.1 : -watermark * 0.3,
          top: args.wide ? -watermark * 0.12 : size.height * 0.2,
          child: Opacity(
            opacity: 0.1,
            child: ArtTeamCrest(team: team, size: watermark, color: ChampionArtCrest.colorOf(team), plain: true),
          ),
        ),
      Positioned.fill(child: ChampionConfetti(colors: args.colors, scale: s)),
    ];

    if (args.wide) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ...background,
          Padding(
            padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 20 * s, 14 * s),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Center(
                    child: FittedBox(fit: BoxFit.scaleDown, child: ChampionArtCrest(team: team, size: crestSize)),
                  ),
                ),
                SizedBox(width: 14 * s),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ChampionArtCompetition(args, alignment: CrossAxisAlignment.start, logoHeight: 26),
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
                                    headline,
                                    championTeamName(args, team.name, nameSize, align: TextAlign.start),
                                    SizedBox(height: 4 * s),
                                    ChampionArtRunnerUp(args, align: TextAlign.start),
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
        ...background,
        Padding(
          padding: EdgeInsets.fromLTRB(20 * s, (args.story ? 46 : 20) * s, 20 * s, (args.story ? 30 : 14) * s),
          child: Column(
            children: [
              ChampionArtCompetition(args, logoHeight: args.square ? 26 : (args.story ? 44 : 34)),
              SizedBox(height: 8 * s),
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
                            ChampionArtCrest(team: team, size: crestSize),
                            SizedBox(height: 12 * s),
                            headline,
                            SizedBox(height: 2 * s),
                            championTeamName(args, team.name, nameSize),
                            SizedBox(height: 6 * s),
                            ChampionArtRunnerUp(args),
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
