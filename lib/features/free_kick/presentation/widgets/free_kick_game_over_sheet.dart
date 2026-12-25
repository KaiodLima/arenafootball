import 'package:flutter/material.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

enum FreeKickOverAction { again, share, exit, continueRun }

/// Fim de jogo: pontos, fase, gols, o recorde e "Jogar de novo".
Future<FreeKickOverAction?> showFreeKickGameOver(
  BuildContext context, {
  required FreeKickGameState state,
  required FreeKickTheme theme,
  bool canContinue = false,
}) {
  return showModalBottomSheet<FreeKickOverAction>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
    ),
    builder: (_) => FreeKickGameOverSheet(state: state, theme: theme, canContinue: canContinue),
  );
}

class FreeKickGameOverSheet extends StatelessWidget {
  final FreeKickGameState state;
  final FreeKickTheme theme;

  /// Segunda chance disponível (sem vidas, ainda não usada e o vídeo não
  /// falhou nesta partida); o cartão ainda depende do `AdsGate`.
  final bool canContinue;

  const FreeKickGameOverSheet({super.key, required this.state, required this.theme, this.canContinue = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final career = state.career;
    final best = state.stats?.best ?? career.score;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s20, AppSizes.s20, AppSizes.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.freeKickOverTitle, textAlign: TextAlign.center, style: AppTypography.title()),
            const SizedBox(height: AppSizes.s12),
            if (canContinue)
              AdsGate(
                builder: (context, config) => FreeKickAds.enabled(config)
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.s12),
                        child: _ContinueCard(
                          level: career.level,
                          onWatch: () => Navigator.pop(context, FreeKickOverAction.continueRun),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.s16, horizontal: AppSizes.s12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.primary, Color.lerp(theme.primary, AppColors.black, 0.45)!],
                ),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Column(
                children: [
                  if (state.newRecord)
                    Container(
                      key: const ValueKey('free-kick-new-record'),
                      margin: const EdgeInsets.only(bottom: AppSizes.s8),
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s4),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(AppSizes.s20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.emoji_events_rounded, size: AppSizes.s16, color: AppColors.textPrimary),
                          const SizedBox(width: AppSizes.s4),
                          Text(
                            l10n.freeKickNewRecord,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: AppSizes.s12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    '${career.score}',
                    key: const ValueKey('free-kick-final-score'),
                    style: ArtFonts.displayStyle(AppSizes.s56, theme.onPrimary),
                  ),
                  Text(
                    l10n.freeKickPoints.toUpperCase(),
                    style: TextStyle(
                      color: theme.onPrimary.withValues(alpha: 0.8),
                      fontSize: AppSizes.s12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.s12),
            Row(
              children: [
                _Stat(label: l10n.freeKickReachedLevel, value: '${career.level}'),
                const SizedBox(width: AppSizes.s8),
                _Stat(label: l10n.freeKickGoals, value: '${career.scored}'),
                const SizedBox(width: AppSizes.s8),
                _Stat(label: l10n.freeKickBest, value: '$best'),
              ],
            ),
            const SizedBox(height: AppSizes.s16),
            ArenaButton.primary(
              key: const ValueKey('free-kick-again'),
              title: l10n.freeKickPlayAgain,
              function: () => Navigator.pop(context, FreeKickOverAction.again),
            ),
            const SizedBox(height: AppSizes.s10),
            ArenaButton.outlined(
              key: const ValueKey('free-kick-share'),
              title: l10n.freeKickShare,
              function: () => Navigator.pop(context, FreeKickOverAction.share),
            ),
            TextButton(
              key: const ValueKey('free-kick-exit'),
              onPressed: () => Navigator.pop(context, FreeKickOverAction.exit),
              child: Text(l10n.freeKickExit, style: AppTypography.label(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s10, horizontal: AppSizes.s6),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: ArtFonts.displayStyle(AppSizes.s24, AppColors.textPrimary)),
            ),
            const SizedBox(height: AppSizes.s2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppSizes.s12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão dourado da segunda chance: assistir a um vídeo e continuar a mesma
/// partida da fase onde parou.
class _ContinueCard extends StatelessWidget {
  final int level;
  final VoidCallback onWatch;

  const _ContinueCard({required this.level, required this.onWatch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('free-kick-continue'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s14, AppSizes.s12, AppSizes.s14),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.replay_circle_filled_rounded, color: AppColors.gold, size: AppSizes.s28),
              const SizedBox(width: AppSizes.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.freeKickContinueTitle.toUpperCase(),
                      style: ArtFonts.displayStyle(AppSizes.s18, AppColors.textPrimary, spacing: 0.5),
                    ),
                    Text(
                      l10n.freeKickContinueBody,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          RewardedAdButtonRow(
            button: ArenaButton.primary(
              key: const ValueKey('free-kick-continue-watch'),
              title: l10n.freeKickContinueWatch(level),
              function: onWatch,
            ),
          ),
        ],
      ),
    );
  }
}
