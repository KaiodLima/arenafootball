import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_ranking/fantasy_ranking_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Minha posição": a conta em destaque ("ESTOU EM 4º na rodada 3", de N
/// participantes, os pontos e quem ela persegue) e o top 3 embaixo.
class FantasyRankingMineArt extends StatelessWidget {
  final FantasyRankingArtArgs args;

  const FantasyRankingMineArt(this.args, {super.key});

  Widget _hero(BuildContext context, FantasyRankingArtMine mine, {bool start = false}) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final accent = args.colors.accent;
    final medal = args.medalOf(mine.position) ?? accent;
    final where = args.data.kind == FantasyRankingArtKind.overall
        ? l10n.fantasyRankingArtMineOverall
        : l10n.fantasyRankingArtMineRound(args.data.round);
    final align = start ? TextAlign.start : TextAlign.center;
    final chase = mine.leads
        ? l10n.fantasyRankingArtMineLeads
        : l10n.fantasyRankingArtMineChase(FantasyRankingArtData.pointsText(mine.chaseGap), mine.chaseName);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: start ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        FantasyRankingArtAvatar(
          name: mine.name,
          photoUrl: mine.photoUrl,
          size: 96 * s,
          ring: medal,
          ringWidth: 4 * s,
          colors: args.colors,
        ),
        if (mine.name.isNotEmpty) ...[
          SizedBox(height: 6 * s),
          Text(
            mine.name.toUpperCase(),
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.displayStyle(18 * s, AppColors.white),
          ),
        ],
        SizedBox(height: 6 * s),
        Text(
          l10n.fantasyRankingArtMineHeadline.toUpperCase(),
          textAlign: align,
          style: ArtFonts.textStyle(16 * s, AppColors.white, weight: FontWeight.w800, spacing: 2 * s),
        ),
        Text(
          '${mine.position}º',
          textAlign: align,
          style: ArtFonts.displayStyle(104 * s, medal, height: 1.12).copyWith(
            shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.45), offset: Offset(0, 4 * s))],
          ),
        ),
        Text(
          [where, if (args.data.participants > 0) l10n.fantasyRankingArtMineOf(args.data.participants)]
              .join(' ')
              .toUpperCase(),
          textAlign: align,
          style: ArtFonts.textStyle(14 * s, AppColors.white, weight: FontWeight.w800, spacing: 1 * s),
        ),
        SizedBox(height: 6 * s),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 4 * s),
          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(24 * s)),
          child: Text(
            fantasyRankingArtPoints(l10n, mine.points).toUpperCase(),
            style: ArtFonts.displayStyle(24 * s, AppColors.black),
          ),
        ),
        SizedBox(height: 6 * s),
        Text(
          chase.toUpperCase(),
          textAlign: align,
          maxLines: 2,
          style: ArtFonts.textStyle(12 * s, AppColors.white.withValues(alpha: 0.85), weight: FontWeight.w800),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final mine = args.data.mine;
    if (mine == null) return const SizedBox.shrink();
    final top = args.data.rows.take(3).toList();

    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 18 * s, 14 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: args.size.width * 0.4, child: _hero(context, mine)),
              ),
            ),
            SizedBox(width: 16 * s),
            SizedBox(
              width: args.size.width * 0.4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyRankingArtHeader(args, titleSize: 20, alignStart: true),
                  SizedBox(height: 8 * s),
                  Expanded(child: FantasyRankingArtList(args, rows: top, maxRowHeight: 34)),
                  FantasyRankingArtFooter(args, alignment: MainAxisAlignment.start),
                ],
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
                FantasyRankingArtHeader(args, titleSize: args.square ? 20 : 24),
                SizedBox(height: 6 * s),
                Expanded(
                  flex: 7,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(width: args.size.width - 32 * s, child: _hero(context, mine)),
                  ),
                ),
                if (top.isNotEmpty) ...[
                  SizedBox(height: 8 * s),
                  Expanded(
                    flex: args.square ? 3 : 3,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: FantasyRankingArtList(args, rows: top, maxRowHeight: args.story ? 46 : 34),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        FantasyRankingArtFooterBand(args),
      ],
    );
  }
}
