import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// Fundo do painel (preto de telão).
const Color _panel = Color(0xFF07090B);

/// "Painel": telão de estádio, painel escuro de LED com uma faixa por dia e,
/// por jogo, os times e o horário ou o placar em dígitos acesos (AO VIVO em
/// vermelho). Coluna estreita usa as siglas dos times.
class MatchesBoardArt extends StatelessWidget {
  final MatchesArtLayout layout;

  const MatchesBoardArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final columns = layout.columns;
    return LayoutBuilder(builder: (context, box) {
      final narrow = columns.length > 1 || box.maxWidth < 240 * s;
      // O painel abraça os jogos (sem sobra escura embaixo) e fica no meio.
      return Align(
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: Color.lerp(_panel, layout.colors.deep, 0.25),
            borderRadius: BorderRadius.circular(10 * s),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.18), width: 2 * s),
            boxShadow: [
              BoxShadow(color: AppColors.black.withValues(alpha: 0.5), blurRadius: 14 * s, offset: Offset(0, 4 * s)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8 * s),
            child: CustomPaint(
              painter: _LedDotsPainter(spacing: 3.2 * s, color: AppColors.white.withValues(alpha: 0.045)),
              child: Padding(
                padding: EdgeInsets.all(8 * s),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < columns.length; i++) ...[
                        if (i > 0)
                          Container(
                            width: 1 * s,
                            margin: EdgeInsets.symmetric(horizontal: 7 * s),
                            color: AppColors.white.withValues(alpha: 0.12),
                          ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: _BoardColumn(layout,
                                days: columns[i], narrow: narrow, maxHeight: box.maxHeight - 20 * s),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _BoardColumn extends StatelessWidget {
  final MatchesArtLayout layout;
  final List<MatchesArtDay> days;
  final bool narrow;

  /// Altura que o painel tem para os jogos.
  final double maxHeight;

  const _BoardColumn(this.layout, {required this.days, required this.narrow, required this.maxHeight});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    // Poucos jogos: linhas maiores (até o teto do formato).
    final maxUnit = (layout.story ? 58.0 : (layout.wide ? 30.0 : (layout.square ? 40.0 : 48.0))) * s;
    final units = math.max(layout.unitsOf(days), 1.0);
    final unit = math.min(maxUnit, maxHeight / units);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final day in days) ...[
          _DayBand(layout, day: day, height: math.min(unit * layout.capacity.headerCost, 22 * s)),
          for (var i = 0; i < day.rows.length; i++)
            _BoardRow(layout, row: day.rows[i], height: unit, narrow: narrow, last: i == day.rows.length - 1),
        ],
      ],
    );
  }
}

class _DayBand extends StatelessWidget {
  final MatchesArtLayout layout;
  final MatchesArtDay day;
  final double height;

  const _DayBand(this.layout, {required this.day, required this.height});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final amber = layout.colors.accent;
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 6 * s),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(3 * s),
      ),
      child: Text(
        matchesArtDayLabel(AppLocalizations.of(context), day),
        maxLines: 1,
        style: ArtFonts.displayStyle((height * 0.6).clamp(7 * s, 13 * s), amber, spacing: 1.6 * s).copyWith(
          shadows: [Shadow(color: amber.withValues(alpha: 0.7), blurRadius: 6 * s)],
        ),
      ),
    );
  }
}

class _BoardRow extends StatelessWidget {
  final MatchesArtLayout layout;
  final MatchesArtRow row;
  final double height;
  final bool narrow;
  final bool last;

  const _BoardRow(this.layout, {required this.row, required this.height, required this.narrow, required this.last});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final font = math.min(height * 0.42, (narrow ? 14 : 15.5) * s);
    final crest = math.min(height * 0.66, (narrow ? 22 : 26) * s);
    final winner = row.winner;
    final digitColor = switch (row.status) {
      MatchesArtStatus.live || MatchesArtStatus.halfTime => matchesArtLiveColor,
      MatchesArtStatus.finished => AppColors.white,
      MatchesArtStatus.waiting => AppColors.white.withValues(alpha: 0.6),
      _ => layout.colors.accent,
    };
    List<Shadow> glow(Color c) => [Shadow(color: c.withValues(alpha: 0.75), blurRadius: 6 * s)];

    Widget name(ArtTeam team, ArtSide side) {
      final dim = winner != null && winner != side;
      final color = dim ? AppColors.white.withValues(alpha: 0.45) : AppColors.white;
      // Telão: a casa encostada no escudo da esquerda, a visitante no da direita.
      return MatchesArtFitText(
        narrow ? team.abbreviation : team.name.toUpperCase(),
        textAlign: side == ArtSide.home ? TextAlign.start : TextAlign.end,
        style: ArtFonts.displayStyle(font, color, spacing: 0.6 * s).copyWith(shadows: dim ? null : glow(color)),
      );
    }

    return Container(
      height: height,
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: AppColors.white.withValues(alpha: 0.08), width: 1 * s)),
      ),
      child: Row(
        children: [
          ArtTeamCrest(team: row.home, size: crest, color: layout.teamColor(row.home)),
          SizedBox(width: 5 * s),
          Expanded(child: name(row.home, ArtSide.home)),
          SizedBox(width: 6 * s),
          Container(
            constraints: BoxConstraints(minWidth: font * 3.5, maxWidth: font * 4.5),
            padding: EdgeInsets.symmetric(horizontal: 4 * s, vertical: 1 * s),
            decoration: BoxDecoration(
              color: AppColors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(3 * s),
              border: Border.all(color: digitColor.withValues(alpha: 0.35), width: 0.8 * s),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    matchesArtCenter(row),
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: ArtFonts.displayStyle(font * 1.1, digitColor, spacing: 1.2 * s)
                        .copyWith(shadows: glow(digitColor)),
                  ),
                  if (row.isLive && height >= 26 * s)
                    Text(
                      matchesArtStatusTag(AppLocalizations.of(context), row),
                      maxLines: 1,
                      style: ArtFonts.textStyle(font * 0.45, matchesArtLiveColor,
                          weight: FontWeight.w800, spacing: 0.6 * s),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: 6 * s),
          Expanded(child: name(row.away, ArtSide.away)),
          SizedBox(width: 5 * s),
          ArtTeamCrest(team: row.away, size: crest, color: layout.teamColor(row.away)),
        ],
      ),
    );
  }
}

/// Pontinhos de LED apagados no fundo do painel.
class _LedDotsPainter extends CustomPainter {
  final double spacing;
  final Color color;

  const _LedDotsPainter({required this.spacing, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), spacing * 0.28, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LedDotsPainter old) => old.spacing != spacing || old.color != color;
}
