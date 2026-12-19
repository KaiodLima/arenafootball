import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Ícone "ⓘ" ao lado de todo botão de vídeo premiado: o toque explica por que
/// há vídeos (ajudam a manter o app gratuito). Nada abre sozinho.
class RewardedAdInfoButton extends StatelessWidget {
  /// Cor do ícone; no fundo escuro (cartão da troca), use uma clara.
  final Color color;

  const RewardedAdInfoButton({super.key = const ValueKey('rewarded-ad-info'), this.color = AppColors.textSecondary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.rewardedInfoTooltip,
      visualDensity: VisualDensity.compact,
      onPressed: () => showRewardedAdInfo(context),
      icon: Icon(
        Icons.info_outline_rounded,
        size: AppSizes.s20,
        color: color,
        semanticLabel: l10n.rewardedInfoTooltip,
      ),
    );
  }
}

/// O botão de vídeo com o "ⓘ" no fim da linha. [expand] = o botão ocupa o
/// resto da linha (botão largo); falso = mantém a largura dele.
class RewardedAdButtonRow extends StatelessWidget {
  final Widget button;
  final Color iconColor;
  final bool expand;

  const RewardedAdButtonRow({
    super.key,
    required this.button,
    this.iconColor = AppColors.textSecondary,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (expand) Expanded(child: button) else Flexible(child: button),
        const SizedBox(width: AppSizes.s4),
        RewardedAdInfoButton(color: iconColor),
      ],
    );
  }
}

/// Folha "Por que vídeos?" no padrão de aviso do app.
Future<void> showRewardedAdInfo(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showArenaNotice(
    context,
    title: l10n.rewardedInfoTitle,
    message: l10n.rewardedInfoBody,
    icon: Icons.favorite_rounded,
    confirmLabel: l10n.tourDone,
    content: Column(
      key: const ValueKey('rewarded-ad-info-sheet'),
      children: [
        _InfoItem(icon: Icons.touch_app_rounded, text: l10n.rewardedInfoChoice),
        _InfoItem(icon: Icons.play_circle_outline_rounded, text: l10n.rewardedInfoWatchAll),
        _InfoItem(icon: Icons.today_rounded, text: l10n.rewardedInfoDailyLimit),
      ],
    ),
  );
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s6),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.s20, color: AppColors.primary),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
            ),
          ),
        ],
      ),
    );
  }
}
