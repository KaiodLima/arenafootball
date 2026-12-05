import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/album_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Líder": o 1º em destaque (foto grande, selo MAIOR COLECIONADOR/COMPLETO, nome
/// e as coladas em destaque) e os seguintes em linhas embaixo (até o 5º).
class AlbumRankingLeaderArt extends StatelessWidget {
  final AlbumRankingArtArgs args;

  const AlbumRankingLeaderArt(this.args, {super.key});

  Widget _hero(BuildContext context, AlbumRankingArtRow? best, double photo, double nameSize, double pointsSize,
      {bool start = false}) {
    if (best == null) return const SizedBox.shrink();
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final subtitle = albumRankingArtSubtitle(l10n, best);
    final medal = args.medalOf(best.position) ?? args.colors.accent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: start ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(Icons.emoji_events_rounded, color: args.colors.accent, size: 30 * s),
        SizedBox(height: 2 * s),
        AlbumRankingArtAvatar(
          name: best.name,
          photoUrl: best.photoUrl,
          size: photo * s,
          ring: medal,
          ringWidth: 4 * s,
          colors: args.colors,
        ),
        SizedBox(height: 8 * s),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 2 * s),
          decoration: BoxDecoration(color: medal, borderRadius: BorderRadius.circular(20 * s)),
          child: Text(
            best.complete ? l10n.albumRankingArtComplete : l10n.albumRankingArtLeader,
            style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
          ),
        ),
        SizedBox(height: 4 * s),
        Text(
          best.name.toUpperCase(),
          textAlign: start ? TextAlign.start : TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: ArtFonts.displayStyle(nameSize * s, AppColors.white, height: 1.02),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(11 * s, AppColors.white.withValues(alpha: 0.8)),
          ),
        Text(
          albumRankingArtCount(l10n, args.data, best.collected),
          style: ArtFonts.displayStyle(pointsSize * s, args.colors.accent, height: 1.1).copyWith(
            shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 3 * s))],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final rows = args.data.rows;
    final best = rows.isEmpty ? null : rows.first;
    final others = rows.skip(1).take(args.square ? 3 : 4).toList();

    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 18 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: args.size.width * 0.36,
              child: Column(
                children: [
                  AlbumRankingArtHeader(args, titleSize: 18),
                  SizedBox(height: 4 * s),
                  Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: _hero(context, best, 76, 18, 30))),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.center,
                      child: AlbumRankingArtList(args, rows: others, maxRowHeight: 34),
                    ),
                  ),
                  SizedBox(height: 6 * s),
                  AlbumRankingArtFooter(args, alignment: MainAxisAlignment.start),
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
                AlbumRankingArtHeader(args, titleSize: args.square ? 22 : 28),
                SizedBox(height: 6 * s),
                Expanded(
                  flex: 6,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: args.size.width - 32 * s,
                      child: _hero(context, best, args.story ? 160 : 112, args.story ? 30 : 24, args.story ? 60 : 44),
                    ),
                  ),
                ),
                if (others.isNotEmpty) ...[
                  SizedBox(height: 8 * s),
                  Expanded(
                    flex: args.square ? 4 : 5,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: AlbumRankingArtList(args, rows: others, maxRowHeight: args.story ? 48 : 36),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        AlbumRankingArtFooterBand(args),
      ],
    );
  }
}
