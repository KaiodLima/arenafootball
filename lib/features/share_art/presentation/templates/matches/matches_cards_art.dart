import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

/// "Cartões": grade (2 colunas; paisagem 3) de cartões com as metades nas
/// cores dos dois times, os escudos, o placar ou o horário no meio e a data
/// numa pílula.
class MatchesCardsArt extends StatelessWidget {
  final MatchesArtLayout layout;

  const MatchesCardsArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final items = [
      for (final day in layout.data.days)
        for (final row in day.rows) (day, row),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final cols = math.min(layout.capacity.columns, items.length);
    final rows = (items.length / cols).ceil();
    final gap = 8 * s;
    return LayoutBuilder(builder: (context, box) {
      final width = (box.maxWidth - gap * (cols - 1)) / cols;
      // Poucos jogos: cartões maiores (um só ocupa a largura toda).
      final maxHeight =
          cols == 1 ? math.min(width * 0.62, 230 * s) : math.min(width * 0.85, (layout.story ? 165 : 135) * s);
      final height = math.min(maxHeight, (box.maxHeight - gap * (rows - 1)) / rows);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var c = 0; c < cols && r * cols + c < items.length; c++) ...[
                    if (c > 0) SizedBox(width: gap),
                    SizedBox(
                      width: width,
                      height: height,
                      child: _MatchCard(layout, day: items[r * cols + c].$1, row: items[r * cols + c].$2),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _MatchCard extends StatelessWidget {
  final MatchesArtLayout layout;
  final MatchesArtDay day;
  final MatchesArtRow row;

  const _MatchCard(this.layout, {required this.day, required this.row});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final unit = math.min(h, w * 0.62);
      final radius = 10 * s;
      final crest = unit * 0.36;
      final nameFont = math.min(unit * 0.1, 15 * s);
      final centerFont = unit * 0.2;
      final winner = row.winner;
      final tag = matchesArtStatusTag(l10n, row);
      final stage = row.round == null ? '' : matchesArtStageLabel(l10n, row.round!);

      Widget side(ArtTeam team, ArtSide which) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ArtTeamCrest(team: team, size: crest, color: layout.teamColor(team)),
              SizedBox(height: unit * 0.04),
              LayoutBuilder(builder: (context, box) {
                final style = ArtFonts.textStyle(
                  nameFont,
                  AppColors.white.withValues(alpha: winner != null && winner != which ? 0.65 : 1),
                  weight: FontWeight.w800,
                  height: 1,
                ).copyWith(shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.6), blurRadius: 3 * s)]);
                final text = team.name.toUpperCase();
                return Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: style.copyWith(fontSize: _fitWords(text, style, box.maxWidth)),
                );
              }),
            ],
          );

      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: row.isLive ? matchesArtLiveColor : AppColors.white.withValues(alpha: 0.5),
            width: (row.isLive ? 1.6 : 1) * s,
          ),
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 8 * s)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: ArtSplitPainter(
                  home: _halfColor(layout.teamColor(row.home)),
                  away: _halfColor(layout.teamColor(row.away)),
                  wide: true,
                  accent: layout.colors.accent,
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.black.withValues(alpha: 0.1), AppColors.black.withValues(alpha: 0.55)],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(6 * s, unit * 0.06, 6 * s, unit * 0.06),
                child: Column(
                  children: [
                    // Pílula: data (e a fase, se couber).
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 7 * s, vertical: 1.5 * s),
                        decoration: BoxDecoration(
                          color: AppColors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(20 * s),
                        ),
                        child: Text(
                          [matchesArtShortDay(l10n, day.day, day.offset), if (stage.isNotEmpty) stage].join('  ·  '),
                          maxLines: 1,
                          style: ArtFonts.textStyle(math.min(unit * 0.085, 10 * s), layout.colors.accent,
                              weight: FontWeight.w800, spacing: 0.8 * s),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: side(row.home, ArtSide.home)),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6 * s, vertical: 2 * s),
                                decoration: BoxDecoration(
                                  color: row.showsScore ? AppColors.white : layout.colors.accent,
                                  borderRadius: BorderRadius.circular(5 * s),
                                  boxShadow: [
                                    BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 4 * s)
                                  ],
                                ),
                                child: Text(
                                  matchesArtCenter(row),
                                  maxLines: 1,
                                  style: ArtFonts.displayStyle(centerFont, AppColors.black, spacing: 0.5 * s),
                                ),
                              ),
                              if (tag.isNotEmpty) ...[
                                SizedBox(height: unit * 0.04),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 5 * s, vertical: 1 * s),
                                  decoration: BoxDecoration(
                                    color: row.isLive ? matchesArtLiveColor : AppColors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(10 * s),
                                  ),
                                  child: Text(
                                    tag,
                                    maxLines: 1,
                                    style: ArtFonts.textStyle(math.min(unit * 0.075, 9 * s), AppColors.white,
                                        weight: FontWeight.w800, spacing: 0.6 * s),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Expanded(child: side(row.away, ArtSide.away)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Tamanho da fonte em que a palavra mais longa do [text] cabe na largura
/// (nome de uma palavra só não quebra no meio).
double _fitWords(String text, TextStyle style, double maxWidth) {
  var size = style.fontSize ?? 12;
  if (!maxWidth.isFinite || maxWidth <= 0) return size;
  for (final word in text.split(RegExp(r'\s+'))) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (painter.width > maxWidth) size = math.min(size, (style.fontSize ?? 12) * maxWidth / painter.width * 0.98);
    painter.dispose();
  }
  return size;
}

/// Metade do cartão: cor clara (time branco sem secundária) escurece um pouco
/// para o nome branco aparecer.
Color _halfColor(Color color) => isLightColor(color) ? Color.lerp(color, AppColors.black, 0.4)! : color;
