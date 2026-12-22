import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_art.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Tabela": o top 10 em linhas (posição, foto, nome, time e o número), o
/// líder dourado. Quadrado e paisagem com muitos atletas = duas colunas.
class StatsTableArt extends StatelessWidget {
  final StatsArtLayout layout;

  const StatsTableArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final rows = layout.data.rows;
    final twoColumns = (layout.square && rows.length > 6) || (layout.wide && rows.length > 5);
    final half = (rows.length / 2).ceil();
    final maxRow = layout.story ? 54.0 : (layout.square ? 34.0 : 38.0);
    final Widget list = twoColumns
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: StatsArtLines(layout, rows: rows.take(half).toList(), maxRowHeight: maxRow)),
              SizedBox(width: 6 * s),
              Expanded(child: StatsArtLines(layout, rows: rows.skip(half).toList(), maxRowHeight: maxRow)),
            ],
          )
        : StatsArtLines(layout, rows: rows, maxRowHeight: maxRow);

    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 16 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.size.width * 0.26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatsArtHeader(layout, titleSize: 20, alignStart: true),
                  const Spacer(),
                  StatsArtFooter(layout, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 12 * s),
            Expanded(child: Align(alignment: Alignment.topCenter, child: list)),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, (layout.story ? 46 : 16) * s, 16 * s, 8 * s),
            child: Column(
              children: [
                StatsArtHeader(layout, titleSize: layout.square ? 22 : 28),
                SizedBox(height: 10 * s),
                Expanded(child: Align(alignment: Alignment.topCenter, child: list)),
              ],
            ),
          ),
        ),
        Container(
          color: AppColors.black.withValues(alpha: 0.3),
          padding: EdgeInsets.fromLTRB(16 * s, 8 * s, 16 * s, (layout.story ? 30 : 10) * s),
          width: double.infinity,
          child: StatsArtFooter(layout),
        ),
      ],
    );
  }
}
