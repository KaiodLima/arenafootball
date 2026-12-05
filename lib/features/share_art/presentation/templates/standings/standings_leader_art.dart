import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Líder": o 1º em destaque nas cores dele (escudo grande, "LÍDER DO GRUPO
/// A", pontos em Anton e J · V · SG) e do 2º ao 6º em linhas compactas, com
/// "+N times" quando há mais.
class StandingsLeaderArt extends StatelessWidget {
  final StandingsArtLayout layout;

  const StandingsLeaderArt(this.layout, {super.key});

  static const int _shown = 5;
  static const _columns = [StandingsArtColumn.points, StandingsArtColumn.games, StandingsArtColumn.goalDifference];

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final rows = layout.data.rows;
    final leader = layout.data.leader;
    final rest = rows.skip(1).take(_shown).toList();
    final hidden = rows.length - 1 - rest.length;
    final more = hidden > 0
        ? Padding(
            padding: EdgeInsets.only(top: 4 * s),
            child: Text(
              l10n.standingsArtMoreTeams(hidden).toUpperCase(),
              style: ArtFonts.textStyle(9 * s, AppColors.white.withValues(alpha: 0.7), spacing: 1 * s),
            ),
          )
        : const SizedBox.shrink();
    final list = Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: StandingsArtTable(layout, rows: rest, columns: _columns, maxRowHeight: layout.story ? 34 : 26),
          ),
        ),
        more,
      ],
    );

    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 16 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.size.width * 0.42,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StandingsArtHeader(layout, titleSize: 22, alignStart: true),
                  SizedBox(height: 8 * s),
                  if (leader != null) Expanded(child: _LeaderHero(layout: layout, row: leader)),
                  SizedBox(height: 8 * s),
                  StandingsArtFooter(layout, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(child: list),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18 * s, (layout.story ? 46 : 18) * s, 18 * s, 6 * s),
            child: Column(
              children: [
                StandingsArtHeader(layout, titleSize: layout.square ? 22 : 28),
                SizedBox(height: 10 * s),
                if (leader != null)
                  SizedBox(
                    height: (layout.story ? 190 : (layout.square ? 100 : 128)) * s,
                    child: _LeaderHero(layout: layout, row: leader),
                  ),
                SizedBox(height: 10 * s),
                Expanded(child: list),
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

/// Cartão do líder nas cores do time: escudo grande, selo, nome e números.
class _LeaderHero extends StatelessWidget {
  final StandingsArtLayout layout;
  final StandingsArtRow row;

  const _LeaderHero({required this.layout, required this.row});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final color = layout.teamColor(row);
    final ink = artOn(color);
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight;
      final crest = (h * 0.62).clamp(30 * s, 120 * s);
      Widget stat(String value, String label) => Padding(
            padding: EdgeInsets.only(right: 10 * s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: ArtFonts.displayStyle(14 * s, ink)),
                Text(label, style: ArtFonts.textStyle(7.5 * s, ink.withValues(alpha: 0.75), spacing: 0.6 * s)),
              ],
            ),
          );
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, AppColors.black, 0.35)!],
          ),
          borderRadius: BorderRadius.circular(14 * s),
          border: Border.all(color: layout.colors.accent, width: 1.5 * s),
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.3), blurRadius: 12 * s)],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Escudo gigante apagado no fundo.
            Positioned(
              right: -crest * 0.3,
              top: -crest * 0.2,
              child: Opacity(
                opacity: 0.12,
                child: ArtTeamCrest(team: row.team, size: crest * 1.6, color: color, plain: true),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(10 * s),
                child: Row(
                  children: [
                    ArtTeamCrest(team: row.team, size: crest, color: color),
                    SizedBox(width: 10 * s),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: math.max(box.maxWidth - crest - 40 * s, 60 * s),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.workspace_premium_rounded, size: 12 * s, color: layout.colors.accent),
                                  SizedBox(width: 3 * s),
                                  Flexible(
                                    child: Text(
                                      l10n
                                          .standingsArtLeaderOf(l10n.championshipsGroupTitle(layout.data.group))
                                          .toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: ArtFonts.textStyle(9 * s, ink, weight: FontWeight.w800, spacing: 1 * s),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2 * s),
                              Text(
                                row.team.name.toUpperCase(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: ArtFonts.displayStyle(20 * s, ink, height: 1.02),
                              ),
                              SizedBox(height: 4 * s),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('${row.points}', style: ArtFonts.displayStyle(30 * s, ink)),
                                    SizedBox(width: 3 * s),
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 4 * s, right: 10 * s),
                                      child: Text(
                                        l10n.standingsArtPoints.toUpperCase(),
                                        style: ArtFonts.textStyle(9 * s, ink, weight: FontWeight.w800),
                                      ),
                                    ),
                                    stat('${row.games}', l10n.standingsColGames),
                                    stat('${row.wins}', l10n.championshipsStandingsWins),
                                    stat(row.goalDifferenceText, l10n.championshipsStandingsGoalDifference),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
