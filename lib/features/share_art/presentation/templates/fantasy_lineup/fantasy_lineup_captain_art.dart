import 'package:flutter/material.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_labels.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Capitão": o capitão grande (foto, braçadeira, nome, time e pontos com o
/// multiplicador) e o resto do time numa faixa embaixo.
class FantasyLineupCaptainArt extends StatelessWidget {
  final FantasyLineupArtArgs args;

  const FantasyLineupCaptainArt(this.args, {super.key});

  Widget _hero(BuildContext context, FantasyLineupArtPlayer captain, double photo) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final ring = args.teamColorOf(captain);
    final points = captain.points;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: photo * 1.25,
          height: photo,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              FantasyLineupArtAvatar(
                name: captain.name,
                photoUrl: captain.photoUrl,
                size: photo,
                ring: ring,
                ringWidth: photo * 0.045,
                colors: args.colors,
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: ArtTeamCrest(team: captain.team, size: photo * 0.3, color: ring),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: FantasyLineupArtArmband(size: photo * 0.3, color: args.colors.accent),
              ),
            ],
          ),
        ),
        SizedBox(height: 8 * s),
        Text(
          captain.name.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: ArtFonts.displayStyle(26 * s, AppColors.white, height: 1.02),
        ),
        Text(
          [
            fantasySlotLabel(l10n, captain.slot),
            captain.team.name,
            '×${FantasyLineupArtData.pointsText(args.data.captainMultiplier)}'
          ].where((t) => t.isNotEmpty).join(' · ').toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ArtFonts.textStyle(12 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1 * s),
        ),
        if (points != null) ...[
          SizedBox(height: 4 * s),
          Text(
            l10n.fantasyArtPoints(FantasyLineupArtData.pointsText(points)).toUpperCase(),
            style: ArtFonts.displayStyle(40 * s, args.colors.accent, height: 1.05).copyWith(
              shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 3 * s))],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final captain = args.data.captain ?? (args.data.players.isEmpty ? null : args.data.players.first);
    final others = [
      for (final p in args.data.players)
        if (!identical(p, captain)) p
    ];
    final strip = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in others)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2 * s),
              child: FantasyLineupArtPlayerBadge(args, player: p, photo: 46 * s),
            ),
        ],
      ),
    );
    final hero = captain == null ? const SizedBox.shrink() : _hero(context, captain, args.story ? 170 : 130);

    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 18 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyLineupArtHeader(args, phraseSize: 22, alignStart: true),
                  SizedBox(height: 6 * s),
                  Expanded(child: Align(alignment: Alignment.bottomLeft, child: strip)),
                  SizedBox(height: 6 * s),
                  FantasyLineupArtFooter(args, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 12 * s),
            SizedBox(
              width: args.size.width * 0.36,
              child: Column(
                children: [
                  Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: hero)),
                  FantasyLineupArtTotal(args, size: 0.9),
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
                FantasyLineupArtHeader(args, phraseSize: args.story ? 40 : (args.square ? 26 : 34)),
                SizedBox(height: 8 * s),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(width: args.size.width - 32 * s, child: hero),
                  ),
                ),
                if (others.isNotEmpty) ...[
                  SizedBox(height: 8 * s),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 8 * s, horizontal: 6 * s),
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14 * s),
                    ),
                    child: strip,
                  ),
                ],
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
