import 'package:flutter/material.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

enum FreeKickOverAction { again, share, ranking, exit, continueRun }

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
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s16)),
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
    final divider =
        Divider(height: AppSizes.s1, thickness: AppSizes.s1, color: AppColors.greyLight.withValues(alpha: 0.6));
    void close(FreeKickOverAction action) => Navigator.pop(context, action);
    final share = ArenaSheetButton(
      key: const ValueKey('free-kick-share'),
      label: l10n.freeKickShare,
      background: AppColors.primarySoft,
      foreground: AppColors.primaryDark,
      onTap: () => close(FreeKickOverAction.share),
    );
    final ranking = ArenaSheetButton(
      key: const ValueKey('free-kick-over-ranking'),
      label: l10n.freeKickOverRanking,
      background: AppColors.primarySoft,
      foreground: AppColors.primaryDark,
      onTap: () => close(FreeKickOverAction.ranking),
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s10, AppSizes.s16, AppSizes.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArenaSheetHeader(
              title: l10n.freeKickOverTitle,
              showHandle: false,
              closeKey: const ValueKey('free-kick-exit'),
              onClose: () => close(FreeKickOverAction.exit),
            ),
            divider,
            const SizedBox(height: AppSizes.s16),
            _ScoreCard(
              score: career.score,
              level: career.level,
              goals: career.scored,
              best: best,
              newRecord: state.newRecord,
            ),
            if (canContinue)
              AdsGate(
                builder: (context, config) => FreeKickAds.enabled(config)
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSizes.s12),
                        child: _ContinueCard(
                          level: career.level,
                          onWatch: () => close(FreeKickOverAction.continueRun),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            const SizedBox(height: AppSizes.s20),
            divider,
            const SizedBox(height: AppSizes.s16),
            ArenaSheetButton(
              key: const ValueKey('free-kick-again'),
              label: l10n.freeKickPlayAgain,
              background: AppColors.primary,
              foreground: AppColors.white,
              onTap: () => close(FreeKickOverAction.again),
            ),
            const SizedBox(height: AppSizes.s10),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 300) {
                  return Column(children: [share, const SizedBox(height: AppSizes.s10), ranking]);
                }
                return Row(
                  children: [
                    Expanded(child: share),
                    const SizedBox(width: AppSizes.s12),
                    Expanded(child: ranking),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Placar no verde da marca: recorde, pontos e as pílulas Fase · Gols · Recorde.
class _ScoreCard extends StatelessWidget {
  final int score;
  final int level;
  final int goals;
  final int best;
  final bool newRecord;

  const _ScoreCard({
    required this.score,
    required this.level,
    required this.goals,
    required this.best,
    required this.newRecord,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = ArenaPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s16, AppSizes.s12, AppSizes.s12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          if (newRecord)
            Container(
              key: const ValueKey('free-kick-new-record'),
              margin: const EdgeInsets.only(bottom: AppSizes.s8),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s4),
              decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppSizes.s20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, size: AppSizes.s16, color: AppColors.textPrimary),
                  const SizedBox(width: AppSizes.s4),
                  Text(
                    l10n.freeKickNewRecord,
                    style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                  ),
                ],
              ),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$score',
              key: const ValueKey('free-kick-final-score'),
              style: ArtFonts.displayStyle(AppSizes.s56, AppColors.white),
            ),
          ),
          Text(
            l10n.freeKickPoints.toUpperCase(),
            style: AppTypography.label(color: AppColors.white.withValues(alpha: 0.8))
                .copyWith(fontSize: AppSizes.s12, letterSpacing: 1.2),
          ),
          const SizedBox(height: AppSizes.s14),
          Row(
            children: [
              _StatPill(label: l10n.freeKickReachedLevel, value: '$level'),
              const SizedBox(width: AppSizes.s8),
              _StatPill(label: l10n.freeKickGoals, value: '$goals'),
              const SizedBox(width: AppSizes.s8),
              _StatPill(label: l10n.freeKickBest, value: '$best', highlight: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pílula do placar, como as da tela inicial (o recorde em dourado).
class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatPill({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final ink = highlight ? AppColors.textPrimary : AppColors.white;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s8, horizontal: AppSizes.s6),
        decoration: BoxDecoration(
          color: highlight ? AppColors.gold : AppColors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSizes.s14),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: ArtFonts.displayStyle(AppSizes.s24, ink)),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: AppSizes.s12, color: ink.withValues(alpha: highlight ? 1 : 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Segunda chance: assistir a um vídeo e continuar a mesma partida da fase
/// onde parou. Linha branca com borda dourada e o botão dourado com o ⓘ.
class _ContinueCard extends StatelessWidget {
  final int level;
  final VoidCallback onWatch;

  const _ContinueCard({required this.level, required this.onWatch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('free-kick-continue'),
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s12, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.s44,
                height: AppSizes.s44,
                decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.18), shape: BoxShape.circle),
                child: const Icon(Icons.replay_rounded, color: AppColors.medalGoldDark, size: AppSizes.s24),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.freeKickContinueTitle,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                    const SizedBox(height: AppSizes.s2),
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
            button: ArenaSheetButton(
              key: const ValueKey('free-kick-continue-watch'),
              label: l10n.freeKickContinueWatch(level),
              background: AppColors.gold,
              foreground: AppColors.textPrimary,
              onTap: onWatch,
            ),
          ),
        ],
      ),
    );
  }
}
