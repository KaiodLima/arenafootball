import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_art.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Tabela": a classificação inteira (Pos · escudo · Time · P · J · V · E · D
/// · SG), com a faixa da zona e o líder destacado. A linha se ajusta ao número
/// de times; no quadrado (mais de 12) e na paisagem (mais de 8), duas colunas
/// só com P · J · SG.
class StandingsTableArt extends StatelessWidget {
  final StandingsArtLayout layout;

  const StandingsTableArt(this.layout, {super.key});

  static const _compact = [StandingsArtColumn.points, StandingsArtColumn.games, StandingsArtColumn.goalDifference];

  Widget _table(BuildContext context) {
    final s = layout.s;
    final rows = layout.data.rows;
    final split = rows.length > (layout.wide ? 8 : (layout.square ? 12 : 99));
    final maxRow = layout.story ? 34.0 : 28.0;
    if (!split) return StandingsArtTable(layout, rows: rows, maxRowHeight: maxRow);
    final half = (rows.length + 1) ~/ 2;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
            child: StandingsArtTable(layout, rows: rows.sublist(0, half), columns: _compact, maxRowHeight: maxRow)),
        SizedBox(width: 8 * s),
        Expanded(child: StandingsArtTable(layout, rows: rows.sublist(half), columns: _compact, maxRowHeight: maxRow)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 16 * s, 14 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.size.width * 0.24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StandingsArtHeader(layout, titleSize: 28, alignStart: true),
                  const Spacer(),
                  StandingsArtLegend(layout, vertical: true),
                  SizedBox(height: 8 * s),
                  StandingsArtFooter(layout, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(child: Align(alignment: Alignment.topCenter, child: _table(context))),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, (layout.story ? 46 : 18) * s, 16 * s, 0),
            child: Column(
              children: [
                StandingsArtHeader(layout, titleSize: layout.square ? 26 : 34),
                SizedBox(height: 10 * s),
                Expanded(child: Align(alignment: Alignment.topCenter, child: _table(context))),
                SizedBox(height: 6 * s),
                StandingsArtLegend(layout),
                SizedBox(height: 6 * s),
              ],
            ),
          ),
        ),
        Container(
          color: AppColors.black.withValues(alpha: 0.3),
          padding: EdgeInsets.fromLTRB(16 * s, 8 * s, 16 * s, (layout.story ? 30 : 10) * s),
          width: double.infinity,
          child: StandingsArtFooter(layout),
        ),
      ],
    );
  }
}
