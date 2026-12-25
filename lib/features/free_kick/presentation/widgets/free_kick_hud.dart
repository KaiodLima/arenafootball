import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Placar do topo: pausa, pontos, fase, vidas, sequência e as condições da
/// cobrança (distância e vento).
class FreeKickHud extends StatelessWidget {
  final FreeKickCareer career;
  final FreeKickSetup setup;
  final FreeKickTheme theme;
  final VoidCallback onPause;

  /// Marca as vidas na tela (destino do coração que voa do alvo).
  final GlobalKey? livesKey;

  /// "Fase +1" do admin (nulo = sem o botão).
  final VoidCallback? onSkipLevel;

  /// Poderes "sem barreira" guardados e o toque para usar (nulo = sem botão).
  final int powers;
  final VoidCallback? onUsePower;

  /// Poder usado nesta cobrança: a ficha "Tiro livre".
  final bool noWall;

  const FreeKickHud({
    super.key,
    required this.career,
    required this.setup,
    required this.theme,
    required this.onPause,
    this.livesKey,
    this.onSkipLevel,
    this.powers = 0,
    this.onUsePower,
    this.noWall = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s8, AppSizes.s12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _RoundButton(
                key: const ValueKey('free-kick-pause'),
                icon: Icons.pause_rounded,
                tooltip: l10n.freeKickPause,
                onTap: onPause,
              ),
              const SizedBox(width: AppSizes.s10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                    border: Border.all(color: theme.primary.withValues(alpha: 0.9), width: 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          alignment: Alignment.centerLeft,
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${career.score}',
                            key: const ValueKey('free-kick-score'),
                            style: ArtFonts.displayStyle(AppSizes.s28, AppColors.white),
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (career.streak > 0)
                                Container(
                                  key: const ValueKey('free-kick-streak'),
                                  margin: const EdgeInsets.only(right: AppSizes.s8),
                                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold,
                                    borderRadius: BorderRadius.circular(AppSizes.s20),
                                  ),
                                  child: Text(
                                    'x${_mult(career.multiplier)}',
                                    style: ArtFonts.displayStyle(AppSizes.s14, AppColors.textPrimary),
                                  ),
                                ),
                              Text(
                                l10n.freeKickLevel(career.level),
                                style: ArtFonts.displayStyle(AppSizes.s16, AppColors.gold, spacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.s10),
              KeyedSubtree(
                key: livesKey,
                child: _Lives(halfLives: career.halfLives, maxHalfLives: career.maxHalfLivesNow),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSizes.s8,
            runSpacing: AppSizes.s6,
            children: [
              _Chip(icon: Icons.straighten_rounded, text: l10n.freeKickDistance(setup.distance)),
              if (setup.windKmh > 0)
                _Chip(
                  key: const ValueKey('free-kick-wind'),
                  icon: setup.wind > 0 ? Icons.east_rounded : Icons.west_rounded,
                  text: l10n.freeKickWind(setup.windKmh),
                ),
              if (noWall)
                _Chip(
                  key: const ValueKey('free-kick-power-active'),
                  icon: Icons.bolt_rounded,
                  text: l10n.freeKickPowerActive,
                  color: AppColors.freeKickPower,
                )
              else if (onUsePower != null && powers > 0)
                Tooltip(
                  message: l10n.freeKickPowerUse,
                  child: Material(
                    color: AppColors.transparent,
                    child: InkWell(
                      key: const ValueKey('free-kick-power'),
                      borderRadius: BorderRadius.circular(AppSizes.s20),
                      onTap: onUsePower,
                      child: _Chip(
                        icon: Icons.bolt_rounded,
                        text: l10n.freeKickPowerButton,
                        color: AppColors.freeKickPower,
                        badge: powers,
                      ),
                    ),
                  ),
                ),
              if (onSkipLevel != null)
                Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    key: const ValueKey('free-kick-skip-level'),
                    borderRadius: BorderRadius.circular(AppSizes.s20),
                    onTap: onSkipLevel,
                    child: _Chip(icon: Icons.skip_next_rounded, text: l10n.freeKickSkipLevel, highlight: true),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _mult(double m) =>
      m == m.roundToDouble() ? m.toStringAsFixed(0) : m.toStringAsFixed(1).replaceAll('.', ',');
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({super.key, required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.black.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: AppSizes.s44,
            height: AppSizes.s44,
            child: Icon(icon, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

/// Três corações (meias vidas contam).
class _Lives extends StatelessWidget {
  final int halfLives;

  /// Teto da partida: com a vida extra do vídeo, um 4º coração dourado.
  final int maxHalfLives;

  const _Lives({required this.halfLives, required this.maxHalfLives});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('free-kick-lives'),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s8),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < maxHalfLives ~/ 2; i++)
            Icon(
              halfLives >= (i + 1) * 2
                  ? Icons.favorite_rounded
                  : (halfLives == i * 2 + 1 ? Icons.heart_broken_rounded : Icons.favorite_border_rounded),
              key: i >= FreeKickCareer.maxHalfLives ~/ 2 ? const ValueKey('free-kick-bonus-life') : null,
              size: AppSizes.s20,
              color: halfLives > i * 2
                  ? (i >= FreeKickCareer.maxHalfLives ~/ 2 ? AppColors.gold : AppColors.danger)
                  : AppColors.whiteMuted,
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;

  /// Borda dourada (o botão do admin).
  final bool highlight;

  /// Borda e ícone nessa cor (o poder).
  final Color? color;

  /// Selo com a quantidade (os poderes guardados).
  final int? badge;

  const _Chip({super.key, required this.icon, required this.text, this.highlight = false, this.color, this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(AppSizes.s20),
        border: highlight
            ? Border.all(color: AppColors.gold)
            : (color != null ? Border.all(color: color!, width: 1.5) : null),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.s16, color: color ?? AppColors.white),
          const SizedBox(width: AppSizes.s4),
          Text(text,
              style: const TextStyle(color: AppColors.white, fontSize: AppSizes.s12, fontWeight: FontWeight.w600)),
          if (badge case final count?) ...[
            const SizedBox(width: AppSizes.s6),
            Container(
              key: const ValueKey('free-kick-power-count'),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6),
              decoration: BoxDecoration(
                color: color ?? AppColors.gold,
                borderRadius: BorderRadius.circular(AppSizes.s20),
              ),
              child: Text(
                '$count',
                style: const TextStyle(color: AppColors.black, fontSize: AppSizes.s12, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Texto grande do resultado ("GOLAÇO!", "DEFENDEU!"...) com os pontos e os
/// bônus, entrando com um "pulo".
class FreeKickResultBanner extends StatelessWidget {
  final FreeKickKickResult result;

  const FreeKickResultBanner({super.key, required this.result});

  static String labelOf(AppLocalizations l10n, FreeKickKickResult result) => switch (result.outcome) {
        FreeKickOutcome.goal when result.lifeRecovered => l10n.freeKickResultLife,
        FreeKickOutcome.goal when result.targetHit => l10n.freeKickResultTarget,
        FreeKickOutcome.goal when result.woodworkGoal => l10n.freeKickResultWoodworkGoal,
        FreeKickOutcome.goal => l10n.freeKickResultGoal,
        FreeKickOutcome.saved => l10n.freeKickResultSaved,
        FreeKickOutcome.wall => l10n.freeKickResultWall,
        FreeKickOutcome.post => l10n.freeKickResultPost,
        FreeKickOutcome.wide => l10n.freeKickResultWide,
        FreeKickOutcome.over => l10n.freeKickResultOver,
        FreeKickOutcome.short => l10n.freeKickResultShort,
      };

  static String venueLabel(AppLocalizations l10n, FreeKickVenue venue) => switch (venue) {
        FreeKickVenue.sunset => l10n.freeKickVenueSunset,
        FreeKickVenue.night => l10n.freeKickVenueNight,
        FreeKickVenue.rain => l10n.freeKickVenueRain,
        FreeKickVenue.dirt => l10n.freeKickVenueDirt,
        FreeKickVenue.dirtMud => l10n.freeKickVenueDirtMud,
        FreeKickVenue.dirtRain => l10n.freeKickVenueDirtRain,
        FreeKickVenue.mud => l10n.freeKickVenueMud,
        FreeKickVenue.snow => l10n.freeKickVenueSnow,
        FreeKickVenue.finale => l10n.freeKickVenueFinal,
      };

  static IconData venueIcon(FreeKickVenue venue) => switch (venue) {
        FreeKickVenue.sunset => Icons.wb_twilight_rounded,
        FreeKickVenue.night => Icons.nightlight_round,
        FreeKickVenue.rain => Icons.water_drop_rounded,
        FreeKickVenue.dirt => Icons.grass_rounded,
        FreeKickVenue.dirtMud => Icons.water_rounded,
        FreeKickVenue.dirtRain => Icons.thunderstorm_rounded,
        FreeKickVenue.mud => Icons.water_rounded,
        FreeKickVenue.snow => Icons.ac_unit_rounded,
        FreeKickVenue.finale => Icons.emoji_events_rounded,
      };

  static String bonusLabel(AppLocalizations l10n, FreeKickBonus bonus) => switch (bonus) {
        FreeKickBonus.target => l10n.freeKickBonusTarget,
        FreeKickBonus.corner => l10n.freeKickBonusCorner,
        FreeKickBonus.curve => l10n.freeKickBonusCurve,
        FreeKickBonus.noChance => l10n.freeKickBonusNoChance,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = result.isGoal;
    final color = goal ? AppColors.gold : AppColors.white;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(scale: 0.4 + 0.6 * t, child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              labelOf(l10n, result),
              key: const ValueKey('free-kick-result'),
              textAlign: TextAlign.center,
              style: ArtFonts.displayStyle(AppSizes.s56, color).copyWith(
                shadows: const [Shadow(color: AppColors.black, blurRadius: 12, offset: Offset(0, 3))],
              ),
            ),
          ),
          if (goal) ...[
            Text(
              '+${result.points}',
              style: ArtFonts.displayStyle(AppSizes.s36, AppColors.white).copyWith(
                shadows: const [Shadow(color: AppColors.black, blurRadius: 10)],
              ),
            ),
            const SizedBox(height: AppSizes.s6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSizes.s6,
              runSpacing: AppSizes.s6,
              children: [
                for (final bonus in result.bonuses)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(AppSizes.s20),
                    ),
                    child: Text(
                      '${bonusLabel(l10n, bonus)} +${bonus.points}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppSizes.s12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (result.powerEarned)
                  Container(
                    key: const ValueKey('free-kick-power-earned'),
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
                    decoration: BoxDecoration(
                      color: AppColors.freeKickPower,
                      borderRadius: BorderRadius.circular(AppSizes.s20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt_rounded, color: AppColors.black, size: AppSizes.s14),
                        const SizedBox(width: AppSizes.s4),
                        Text(
                          l10n.freeKickPowerEarned,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: AppSizes.s12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (result.lifeRecovered)
                  Container(
                    key: const ValueKey('free-kick-bonus-life-chip'),
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(AppSizes.s20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite_rounded, color: AppColors.white, size: AppSizes.s14),
                        const SizedBox(width: AppSizes.s4),
                        Text(
                          l10n.freeKickBonusLife,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: AppSizes.s12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (result.levelUp) ...[
              const SizedBox(height: AppSizes.s8),
              Text(
                l10n.freeKickLevelUp,
                key: const ValueKey('free-kick-level-up'),
                style: ArtFonts.displayStyle(AppSizes.s24, AppColors.success).copyWith(
                  shadows: const [Shadow(color: AppColors.black, blurRadius: 10)],
                ),
              ),
            ],
            if (result.newVenue case final venue?) ...[
              const SizedBox(height: AppSizes.s8),
              Container(
                key: const ValueKey('free-kick-new-venue'),
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppSizes.s20),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(venueIcon(venue), color: AppColors.gold, size: AppSizes.s16),
                    const SizedBox(width: AppSizes.s6),
                    Flexible(
                      child: Text(
                        l10n.freeKickNewVenue(venueLabel(l10n, venue)),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: AppSizes.s12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
