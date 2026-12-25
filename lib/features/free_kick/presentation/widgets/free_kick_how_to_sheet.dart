import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Como jogar" no padrão das folhas do app: alça e título com o ✕, os
/// passos do chute numa linha do tempo, pontos e vidas num cartão-lista, o
/// poder "sem barreira" e os botões Entendi / Jogar.
Future<void> showFreeKickHowTo(BuildContext context, {VoidCallback? onPlay}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s16)),
    ),
    builder: (sheetContext) => _HowToSheet(
      onPlay: onPlay == null
          ? null
          : () {
              Navigator.pop(sheetContext);
              onPlay();
            },
    ),
  );
}

class _HowToSheet extends StatelessWidget {
  final VoidCallback? onPlay;

  const _HowToSheet({this.onPlay});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final divider =
        Divider(height: AppSizes.s1, thickness: AppSizes.s1, color: AppColors.greyLight.withValues(alpha: 0.6));
    final steps = [
      (Icons.touch_app_rounded, l10n.freeKickHowStep1Title, l10n.freeKickHowStep1Body),
      (Icons.compare_arrows_rounded, l10n.freeKickHowStep2Title, l10n.freeKickHowStep2Body),
      (Icons.gesture_rounded, l10n.freeKickHowStep3Title, l10n.freeKickHowStep3Body),
      (Icons.trending_flat_rounded, l10n.freeKickHowStep4Title, l10n.freeKickHowStep4Body),
    ];
    final tips = [
      (Icons.gps_fixed_rounded, AppColors.medalGoldDark, l10n.freeKickHowTipTargetTitle, l10n.freeKickHowTipTargetBody),
      (Icons.favorite_rounded, AppColors.danger, l10n.freeKickHowTipHeartTitle, l10n.freeKickHowTipHeartBody),
      (
        Icons.local_fire_department_rounded,
        AppColors.warning,
        l10n.freeKickHowTipStreakTitle,
        l10n.freeKickHowTipStreakBody
      ),
      (Icons.favorite_border_rounded, AppColors.primary, l10n.freeKickHowTipLivesTitle, l10n.freeKickHowTipLivesBody),
      (Icons.landscape_rounded, AppColors.primary, l10n.freeKickHowTipVenueTitle, l10n.freeKickHowTipVenueBody),
    ];
    final understood = ArenaSheetButton(
      label: l10n.tourDone,
      background: onPlay == null ? AppColors.primary : AppColors.primarySoft,
      foreground: onPlay == null ? AppColors.white : AppColors.primaryDark,
      onTap: () => Navigator.pop(context),
    );

    return SafeArea(
      top: false,
      child: Padding(
        key: const ValueKey('free-kick-how-sheet'),
        padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s10, AppSizes.s16, AppSizes.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArenaSheetHeader(title: l10n.freeKickHowTo, onClose: () => Navigator.pop(context)),
            divider,
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: AppSizes.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionLabel(l10n.freeKickHowShotSection),
                    for (var i = 0; i < steps.length; i++)
                      _Appear(
                        index: i,
                        child: _StepRow(
                          number: i + 1,
                          icon: steps[i].$1,
                          title: steps[i].$2,
                          body: steps[i].$3,
                          last: i == steps.length - 1,
                        ),
                      ),
                    const SizedBox(height: AppSizes.s16),
                    _SectionLabel(l10n.freeKickHowScoreSection),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radius),
                        border: Border.all(color: AppColors.greyLight.withValues(alpha: 0.8)),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < tips.length; i++) ...[
                            if (i > 0)
                              Divider(
                                  height: AppSizes.s1,
                                  indent: AppSizes.s64,
                                  color: AppColors.greyLight.withValues(alpha: 0.6)),
                            _TipRow(icon: tips[i].$1, color: tips[i].$2, title: tips[i].$3, body: tips[i].$4),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    _PowerCard(title: l10n.freeKickHowPowerTitle, body: l10n.freeKickHowPower),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            divider,
            const SizedBox(height: AppSizes.s16),
            if (onPlay == null)
              understood
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final play = ArenaSheetButton(
                    key: const ValueKey('free-kick-how-play'),
                    label: l10n.freeKickPlay,
                    background: AppColors.primary,
                    foreground: AppColors.white,
                    onTap: onPlay!,
                  );
                  if (constraints.maxWidth < 300) {
                    return Column(children: [play, const SizedBox(height: AppSizes.s10), understood]);
                  }
                  return Row(
                    children: [
                      Expanded(child: understood),
                      const SizedBox(width: AppSizes.s12),
                      Expanded(child: play),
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

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSizes.s4, bottom: AppSizes.s10),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(letterSpacing: 1),
      ),
    );
  }
}

/// Entrada suave, um passo depois do outro.
class _Appear extends StatelessWidget {
  final int index;
  final Widget child;

  const _Appear({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + 120 * index),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, AppSizes.s16 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}

/// Passo da linha do tempo: número no círculo verde, ligado ao próximo por
/// um fio, e o cartão com o ícone do gesto.
class _StepRow extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String body;
  final bool last;

  const _StepRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.s32,
            child: Column(
              children: [
                Container(
                  width: AppSizes.s32,
                  height: AppSizes.s32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Text(
                    '$number',
                    style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s16),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: AppSizes.s2,
                      margin: const EdgeInsets.symmetric(vertical: AppSizes.s4),
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppSizes.s12),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
                          const SizedBox(height: AppSizes.s4),
                          Text(body, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.s8),
                    Icon(icon, color: AppColors.primary, size: AppSizes.s24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _TipRow({required this.icon, required this.color, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      child: Row(
        children: [
          Container(
            width: AppSizes.s40,
            height: AppSizes.s40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: AppSizes.s22),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
                const SizedBox(height: AppSizes.s2),
                Text(body, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Poder "sem barreira", na cor do raio.
class _PowerCard extends StatelessWidget {
  final String title;
  final String body;

  const _PowerCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('free-kick-how-power'),
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.freeKickPower.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.freeKickPower.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.s40,
            height: AppSizes.s40,
            decoration: const BoxDecoration(color: AppColors.freeKickPower, shape: BoxShape.circle),
            child: const Icon(Icons.bolt_rounded, color: AppColors.white, size: AppSizes.s24),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label(color: AppColors.teamBlue)),
                const SizedBox(height: AppSizes.s2),
                Text(body,
                    style: AppTypography.subtitle(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
