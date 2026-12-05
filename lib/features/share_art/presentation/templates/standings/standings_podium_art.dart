import 'package:flutter/material.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_rules.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pódio": os 3 primeiros em degraus (o 1º no centro e mais alto) com
/// escudo, nome e pontos, em ouro, prata e bronze; embaixo, a faixa com os
/// demais classificados (ou do 4º ao 6º).
class StandingsPodiumArt extends StatelessWidget {
  final StandingsArtLayout layout;

  const StandingsPodiumArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final rows = layout.data.rows;
    final order = <StandingsArtRow>[
      if (rows.length > 1) rows[1],
      if (rows.isNotEmpty) rows[0],
      if (rows.length > 2) rows[2],
    ];
    final podium = LayoutBuilder(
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
    final strip = _NextStrip(layout: layout);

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
                  StandingsArtHeader(layout, titleSize: 26, alignStart: true),
                  SizedBox(height: 8 * s),
                  strip,
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(bottom: 14 * s),
                    child: StandingsArtFooter(layout, alignment: MainAxisAlignment.start),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16 * s),
            Expanded(child: podium),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18 * s, (layout.story ? 46 : 20) * s, 18 * s, 0),
            child: Column(
              children: [
                StandingsArtHeader(layout, titleSize: layout.square ? 26 : 34),
                SizedBox(height: 8 * s),
                Expanded(child: podium),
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
              StandingsArtFooter(layout),
            ],
          ),
        ),
      ],
    );
  }
}

/// Uma coluna do pódio: escudo, nome, pontos e o degrau na cor da medalha.
class _Step extends StatelessWidget {
  final StandingsArtLayout layout;
  final StandingsArtRow row;

  const _Step({required this.layout, required this.row});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final first = row.position == 1;
    final medal = layout.medalOf(row.position);
    final tall = layout.story;
    final crest = (first ? (tall ? 104 : (layout.wide ? 60 : 80)) : (tall ? 78 : (layout.wide ? 46 : 60))) * s;
    final stepHeight = switch (row.position) {
          1 => tall ? 150 : (layout.wide ? 56 : (layout.square ? 50 : 86)),
          2 => tall ? 110 : (layout.wide ? 40 : (layout.square ? 36 : 62)),
          _ => tall ? 80 : (layout.wide ? 28 : (layout.square ? 26 : 44)),
        } *
        s;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4 * s),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first) Icon(Icons.workspace_premium_rounded, color: layout.colors.accent, size: 26 * s),
          ArtTeamCrest(team: row.team, size: crest, color: layout.teamColor(row)),
          SizedBox(height: 6 * s),
          Text(
            row.team.name.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.displayStyle((first ? 15 : 12.5) * s, AppColors.white, height: 1.05),
          ),
          SizedBox(height: 2 * s),
          Text(
            l10n.standingsArtPointsValue(row.points),
            style: ArtFonts.displayStyle((first ? 22 : 17) * s, medal),
          ),
          Text(
            '${l10n.standingsColGames} ${row.games}  ·  ${l10n.championshipsStandingsGoalDifference} ${row.goalDifferenceText}',
            maxLines: 1,
            style: ArtFonts.textStyle(8.5 * s, AppColors.white.withValues(alpha: 0.75)),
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
            child: Text(
              '${row.position}º',
              style: ArtFonts.displayStyle((first ? 30 : 24) * s, AppColors.black.withValues(alpha: 0.55)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa embaixo do pódio: os demais classificados ("4º Time · 7 pts"), ou
/// do 4º ao 6º sem regra de classificados além do pódio.
class _NextStrip extends StatelessWidget {
  final StandingsArtLayout layout;

  const _NextStrip({required this.layout});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final rows = layout.data.rows.skip(3).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    final qualified = rows.where((r) => r.zone == GroupZone.qualified).toList();
    final shown = (qualified.isNotEmpty ? qualified : rows).take(3).toList();
    final items = [
      for (final r in shown)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 3 * s,
              height: 12 * s,
              color: r.zone == GroupZone.none ? AppColors.white.withValues(alpha: 0.4) : standingsArtZoneColor(r.zone),
            ),
            SizedBox(width: 4 * s),
            Text('${r.position}º ', style: ArtFonts.displayStyle(10 * s, layout.colors.accent)),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 90 * s),
              child: Text(
                r.team.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.textStyle(9.5 * s, AppColors.white, weight: FontWeight.w800),
              ),
            ),
            Text(
              '  ${l10n.standingsArtPointsValue(r.points)}',
              style: ArtFonts.textStyle(9.5 * s, AppColors.white.withValues(alpha: 0.75)),
            ),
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
            if (i > 0) SizedBox(width: 12 * s),
            items[i],
          ],
        ],
      ),
    );
  }
}
