import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Opacidade da notícia/publicidade oculta no feed (só o autor e o admin a veem).
const double hiddenNewsOpacity = 0.5;

/// Selo "Oculta": publicação com "Exibir" desligado.
class HiddenNewsBadge extends StatelessWidget {
  final bool compact;

  const HiddenNewsBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('hidden-news-badge'),
      padding: EdgeInsets.symmetric(horizontal: compact ? AppSizes.s6 : AppSizes.s8, vertical: AppSizes.s2),
      decoration: BoxDecoration(color: AppColors.textPrimary, borderRadius: BorderRadius.circular(AppSizes.s6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility_off_outlined, size: compact ? AppSizes.s10 : AppSizes.s12, color: AppColors.white),
          const SizedBox(width: AppSizes.s4),
          Text(
            AppLocalizations.of(context).newsHiddenBadge,
            maxLines: 1,
            style: AppTypography.label(color: AppColors.white).copyWith(
              fontSize: compact ? AppSizes.s10 : AppSizes.s12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card do feed oculto: apagado, com o selo "Oculta" no canto (o menu segue).
class HiddenNewsFrame extends StatelessWidget {
  final Widget child;

  const HiddenNewsFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Opacity(opacity: hiddenNewsOpacity, child: child),
        const Positioned(top: AppSizes.s8, left: AppSizes.s8, child: HiddenNewsBadge()),
      ],
    );
  }
}
