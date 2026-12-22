import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pódio": os 3 primeiros em degraus (o 1º no centro e mais alto) com a
/// foto no aro da medalha, nome, time e o número; embaixo, a faixa com os
/// dois seguintes. Empates ficam na mesma altura.
class StatsPodiumArt extends StatelessWidget {
  final StatsArtLayout layout;

  const StatsPodiumArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final podium = layout.data.podium;
    final order = <StatsArtRow>[
      if (podium.length > 1) podium[1],
      if (podium.isNotEmpty) podium[0],
      if (podium.length > 2) podium[2],
    ];
    final headline = Text(
      statsArtLeaderTitle(l10n, layout.data).toUpperCase(),
      textAlign: layout.wide ? TextAlign.start : TextAlign.center,
      maxLines: 1,
      style: artHeadlineStyle(s, layout.wide ? 16 : (layout.story ? 24 : 18), layout.colors.accent),
    );
    final steps = LayoutBuilder(
      builder: (context, box) => Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: box.maxWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [for (final row in order) Expanded(child: _Step(layout: layout, row: row))],
            ),
          ),
        ),
      ),
    );
    final strip = _NextStrip(layout: layout, rows: layout.data.after(podium.length).take(2).toList());

    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 20 * s, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.size.width * 0.32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatsArtHeader(layout, titleSize: 22, alignStart: true),
                  SizedBox(height: 8 * s),
                  FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: headline),
                  SizedBox(height: 6 * s),
                  strip,
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(bottom: 14 * s),
                    child: StatsArtFooter(layout, alignment: MainAxisAlignment.start),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16 * s),
            Expanded(child: steps),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18 * s, (layout.story ? 46 : 18) * s, 18 * s, 0),
            child: Column(
              children: [
                StatsArtHeader(layout, titleSize: layout.square ? 22 : 28),
                SizedBox(height: 6 * s),
                FittedBox(fit: BoxFit.scaleDown, child: headline),
                SizedBox(height: 4 * s),
                Expanded(child: steps),
              ],
            ),
          ),
        ),
        Container(
          color: AppColors.black.withValues(alpha: 0.35),
          padding: EdgeInsets.fromLTRB(16 * s, 10 * s, 16 * s, (layout.story ? 30 : 10) * s),
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              strip,
              SizedBox(height: 8 * s),
              StatsArtFooter(layout),
            ],
          ),
        ),
      ],
    );
  }
}

/// Uma coluna do pódio: foto, nome, time, número e o degrau da medalha.
class _Step extends StatelessWidget {
  final StatsArtLayout layout;
  final StatsArtRow row;

  const _Step({required this.layout, required this.row});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final first = row.position == 1;
    final medal = layout.medalOf(row.position);
    final tall = layout.story;
    final photo = (first ? (tall ? 120 : (layout.wide ? 62 : 84)) : (tall ? 90 : (layout.wide ? 48 : 64))) * s;
    final stepHeight = switch (row.position) {
          1 => tall ? 140 : (layout.wide ? 50 : (layout.square ? 44 : 78)),
          2 => tall ? 100 : (layout.wide ? 36 : (layout.square ? 32 : 56)),
          _ => tall ? 72 : (layout.wide ? 26 : (layout.square ? 22 : 40)),
        } *
        s;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4 * s),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first) Icon(Icons.workspace_premium_rounded, color: layout.colors.accent, size: 24 * s),
          StatsArtPhoto(layout: layout, row: row, size: photo, ring: medal, ringWidth: 3),
          SizedBox(height: 6 * s),
          artBigName(s, row.name, first ? 15 : 12.5, maxLines: 2),
          SizedBox(height: 2 * s),
          StatsArtTeamLine(layout: layout, row: row, size: 8 * s, center: true),
          SizedBox(height: 2 * s),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${row.value}', style: ArtFonts.displayStyle((first ? 30 : 22) * s, medal)),
                SizedBox(width: 3 * s),
                Padding(
                  padding: EdgeInsets.only(bottom: 4 * s),
                  child: Text(
                    statsArtUnit(l10n, layout.data, row.value).toUpperCase(),
                    style: ArtFonts.textStyle(9 * s, AppColors.white, weight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(8 * s)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${row.position}º',
                style: ArtFonts.displayStyle((first ? 28 : 22) * s, AppColors.black.withValues(alpha: 0.55)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa com os seguintes ao pódio ("4º FULANO · 5").
class _NextStrip extends StatelessWidget {
  final StatsArtLayout layout;
  final List<StatsArtRow> rows;

  const _NextStrip({required this.layout, required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final s = layout.s;
    final items = [
      for (final r in rows)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${r.position}º ', style: ArtFonts.displayStyle(11 * s, layout.colors.accent)),
            ArtTeamCrest(team: r.team, size: 13 * s, color: layout.teamColor(r)),
            SizedBox(width: 4 * s),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 110 * s),
              child: Text(
                r.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.textStyle(10 * s, AppColors.white, weight: FontWeight.w800),
              ),
            ),
            Text('  ${r.value}', style: ArtFonts.displayStyle(11 * s, AppColors.white)),
          ],
        ),
    ];
    if (layout.wide) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: EdgeInsets.only(bottom: 3 * s),
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: item),
            ),
        ],
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: 14 * s),
            items[i],
          ],
        ],
      ),
    );
  }
}
