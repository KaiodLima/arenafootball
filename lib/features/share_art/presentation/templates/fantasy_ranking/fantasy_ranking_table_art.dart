import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_ranking/fantasy_ranking_art.dart';

/// "Tabela": o top 10 em linhas (posição, foto, nome, barra e pontos), com a
/// conta destacada. Na paisagem (estreita), o top 6.
class FantasyRankingTableArt extends StatelessWidget {
  final FantasyRankingArtArgs args;

  const FantasyRankingTableArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final rows = args.data.rows;
    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 16 * s, 14 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: args.size.width * 0.26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyRankingArtHeader(args, titleSize: 24, alignStart: true),
                  const Spacer(),
                  FantasyRankingArtFooter(args, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: FantasyRankingArtList(args, rows: rows.take(6).toList(), maxRowHeight: 34),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, args.topPadding, 16 * s, 8 * s),
            child: Column(
              children: [
                FantasyRankingArtHeader(args, titleSize: args.square ? 24 : 32),
                SizedBox(height: 10 * s),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FantasyRankingArtList(args, rows: rows, maxRowHeight: args.story ? 50 : 40),
                  ),
                ),
              ],
            ),
          ),
        ),
        FantasyRankingArtFooterBand(args),
      ],
    );
  }
}
