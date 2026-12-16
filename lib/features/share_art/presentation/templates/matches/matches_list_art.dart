import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Lista": os jogos por dia, cada um numa linha (escudo + nome | horário ou
/// placar numa placa | nome + escudo) com a fase/rodada/local embaixo. A linha
/// se ajusta ao espaço; no quadrado e na paisagem com muitos jogos, duas
/// colunas (com as siglas dos times).
class MatchesListArt extends StatelessWidget {
  final MatchesArtLayout layout;

  const MatchesListArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final columns = layout.columns;
    return Align(
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < columns.length; i++) ...[
            if (i > 0) SizedBox(width: 10 * s),
            Expanded(child: _ListColumn(layout, days: columns[i], narrow: columns.length > 1)),
          ],
        ],
      ),
    );
  }
}

class _ListColumn extends StatelessWidget {
  final MatchesArtLayout layout;
  final List<MatchesArtDay> days;
  final bool narrow;

  const _ListColumn(this.layout, {required this.days, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    // Poucos jogos: linhas maiores (até o teto do formato).
    final maxUnit = (layout.story ? 64.0 : (layout.wide ? 34.0 : (layout.square ? 44.0 : 54.0))) * s;
    return LayoutBuilder(builder: (context, box) {
      final units = math.max(layout.unitsOf(days), 1.0);
      final available = box.maxHeight.isFinite ? box.maxHeight : maxUnit * units;
      final unit = math.min(maxUnit, available / units);
      final gap = math.max(2 * s, unit * 0.1);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final day in days) ...[
            MatchesArtDayHeader(layout, day: day, height: math.min(unit * layout.capacity.headerCost, 26 * s)),
            for (final row in day.rows)
              Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: _ListRow(layout, row: row, height: unit - gap, narrow: narrow),
              ),
          ],
        ],
      );
    });
  }
}

class _ListRow extends StatelessWidget {
  final MatchesArtLayout layout;
  final MatchesArtRow row;
  final double height;
  final bool narrow;

  const _ListRow(this.layout, {required this.row, required this.height, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final caption = matchesArtCaption(l10n, row, venue: !narrow);
    final tag = row.isLive || row.status == MatchesArtStatus.waiting ? matchesArtStatusTag(l10n, row) : '';
    final tall = height >= 28 * s;
    final showCaption = tall && (caption.isNotEmpty || tag.isNotEmpty);
    // Linha alta: o mesmo tamanho com ou sem a linha de baixo.
    final main = tall ? height * 0.64 : height;
    final font = math.min(main * 0.42, 17 * s);
    final crest = math.min(main * 0.8, 32 * s);
    // Linha alta: nome longo em duas linhas em vez de cortar.
    final twoLines = !narrow && main >= 30 * s;
    final winner = row.winner;

    Widget name(ArtTeam team, ArtSide side) {
      final dim = winner != null && winner != side;
      final text = narrow ? team.abbreviation : team.name.toUpperCase();
      final style = ArtFonts.textStyle(
        font,
        AppColors.white.withValues(alpha: dim ? 0.6 : 1),
        weight: FontWeight.w800,
        spacing: 0.3 * s,
        height: twoLines ? 0.95 : 1.1,
      );
      final align = side == ArtSide.home ? TextAlign.end : TextAlign.start;
      // Linha alta: nome longo em duas linhas; senão, encolhe um pouco antes de cortar.
      if (twoLines) {
        return Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: align, style: style);
      }
      return MatchesArtFitText(text, textAlign: align, style: style);
    }

    final (plateColor, plateText) = switch (row.status) {
      MatchesArtStatus.live || MatchesArtStatus.halfTime => (matchesArtLiveColor, AppColors.white),
      MatchesArtStatus.finished => (AppColors.black.withValues(alpha: 0.45), AppColors.white),
      MatchesArtStatus.waiting => (AppColors.white.withValues(alpha: 0.22), AppColors.white),
      _ => (layout.colors.accent, AppColors.black),
    };

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 6 * s),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: row.isLive ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(math.min(height * 0.22, 8 * s)),
      ),
      // Borda por cima (não come a altura da linha).
      foregroundDecoration: row.isLive
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(math.min(height * 0.22, 8 * s)),
              border: Border.all(color: matchesArtLiveColor.withValues(alpha: 0.8), width: 1 * s),
            )
          : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: main,
            child: Row(
              children: [
                Expanded(child: name(row.home, ArtSide.home)),
                SizedBox(width: 5 * s),
                ArtTeamCrest(team: row.home, size: crest, color: layout.teamColor(row.home)),
                SizedBox(width: 5 * s),
                Container(
                  constraints: BoxConstraints(minWidth: font * 3.4, maxWidth: font * 4.4),
                  height: main * 0.74,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 5 * s),
                  decoration: BoxDecoration(color: plateColor, borderRadius: BorderRadius.circular(4 * s)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      matchesArtCenter(row),
                      maxLines: 1,
                      style: ArtFonts.displayStyle(font * 1.08, plateText, spacing: 0.5 * s),
                    ),
                  ),
                ),
                SizedBox(width: 5 * s),
                ArtTeamCrest(team: row.away, size: crest, color: layout.teamColor(row.away)),
                SizedBox(width: 5 * s),
                Expanded(child: name(row.away, ArtSide.away)),
              ],
            ),
          ),
          if (showCaption)
            Padding(
              padding: EdgeInsets.only(top: height * 0.02),
              child: Text.rich(
                TextSpan(children: [
                  if (tag.isNotEmpty) ...[
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Container(
                        width: 5 * s,
                        height: 5 * s,
                        margin: EdgeInsets.only(right: 3 * s),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: row.isLive ? matchesArtLiveColor : AppColors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                    TextSpan(
                      text: '$tag${caption.isEmpty ? '' : '   '}',
                      style: TextStyle(
                        color: row.isLive ? matchesArtLiveColor : AppColors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                  TextSpan(text: caption),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: ArtFonts.textStyle(
                  math.min(height * 0.22, 9.5 * s),
                  AppColors.white.withValues(alpha: 0.65),
                  weight: FontWeight.w700,
                  spacing: 0.8 * s,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
