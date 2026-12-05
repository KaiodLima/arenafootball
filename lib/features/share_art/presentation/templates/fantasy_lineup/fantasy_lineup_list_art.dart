import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_labels.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_ranking_widgets.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Lista": um atleta por linha (selo da vaga, foto, nome, time e pontos), o
/// capitão destacado e o total embaixo.
class FantasyLineupListArt extends StatelessWidget {
  final FantasyLineupArtArgs args;

  const FantasyLineupListArt(this.args, {super.key});

  Widget _list() => LayoutBuilder(
        builder: (context, box) {
          final players = args.data.players;
          if (players.isEmpty) return const SizedBox.shrink();
          final max = (args.story ? 60 : 46) * args.s;
          final h = math.min(max, box.maxHeight / players.length);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final p in players) SizedBox(height: h, child: _Row(args: args, player: p, height: h)),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 18 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: args.size.width * 0.36,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyLineupArtHeader(args, phraseSize: 24, alignStart: true),
                  SizedBox(height: 8 * s),
                  FantasyLineupArtTotal(args, size: 0.9),
                  const Spacer(),
                  FantasyLineupArtFooter(args, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(child: Align(alignment: Alignment.center, child: _list())),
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
                FantasyLineupArtHeader(args, phraseSize: args.story ? 40 : (args.square ? 26 : 34)),
                SizedBox(height: 12 * s),
                Expanded(child: Align(alignment: Alignment.center, child: _list())),
                if (args.data.hasPoints) ...[
                  SizedBox(height: 8 * s),
                  FantasyLineupArtTotal(args),
                ],
              ],
            ),
          ),
        ),
        FantasyLineupArtFooterBand(args),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final FantasyLineupArtArgs args;
  final FantasyLineupArtPlayer player;
  final double height;

  const _Row({required this.args, required this.player, required this.height});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final h = height;
    final accent = args.colors.accent;
    final ring = args.teamColorOf(player);
    final points = player.points;
    final tile = Padding(
      padding: EdgeInsets.symmetric(vertical: h * 0.07),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: h * 0.18),
        decoration: BoxDecoration(
          color: player.captain ? accent.withValues(alpha: 0.2) : AppColors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(h * 0.22),
          border: Border.all(
            color: player.captain ? accent : AppColors.white.withValues(alpha: 0.12),
            width: math.max(0.8, h * 0.025),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: h * 0.95,
              padding: EdgeInsets.symmetric(vertical: h * 0.04),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fantasySlotColor(player.slot),
                borderRadius: BorderRadius.circular(h * 0.12),
              ),
              child: Text(
                fantasySlotLabel(l10n, player.slot),
                style: ArtFonts.textStyle(h * 0.22, AppColors.white, weight: FontWeight.w800),
              ),
            ),
            SizedBox(width: h * 0.2),
            FantasyLineupArtAvatar(
              name: player.name,
              photoUrl: player.photoUrl,
              size: h * 0.72,
              ring: ring,
              ringWidth: math.max(1, h * 0.04),
              colors: args.colors,
            ),
            SizedBox(width: h * 0.2),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ArtFonts.displayStyle(h * 0.32, AppColors.white, height: 1.1),
                  ),
                  if (player.team.name.isNotEmpty)
                    Text(
                      player.team.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ArtFonts.textStyle(h * 0.2, AppColors.white.withValues(alpha: 0.75)),
                    ),
                ],
              ),
            ),
            if (player.captain) ...[
              SizedBox(width: h * 0.12),
              FantasyLineupArtArmband(size: h * 0.42, color: accent),
            ],
            SizedBox(width: h * 0.14),
            ArtTeamCrest(team: player.team, size: h * 0.5, color: ring),
            if (points != null) ...[
              SizedBox(width: h * 0.16),
              Text(
                l10n.fantasyArtPoints(FantasyLineupArtData.pointsText(points)),
                style: ArtFonts.displayStyle(h * 0.34, points < 0 ? AppColors.danger : accent),
              ),
            ],
          ],
        ),
      ),
    );
    // Coluna estreita (paisagem): a linha encolhe inteira em vez de cortar.
    final minWidth = h * 7.5;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= minWidth
          ? tile
          : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(width: minWidth, height: h, child: tile),
            ),
    );
  }
}
