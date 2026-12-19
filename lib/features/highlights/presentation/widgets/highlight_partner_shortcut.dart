import 'package:flutter/material.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// 1º círculo do carrossel de destaques, só para o parceiro aprovado: atalho
/// para a "Área do parceiro" (criar destaques, prazo e vídeos). Mesmo tamanho
/// do [HighlightAvatar]; com destaques vencidos, o selo vermelho com a
/// contagem ([expiredCount]).
class HighlightPartnerShortcut extends StatelessWidget {
  final int expiredCount;
  final VoidCallback? onTap;

  const HighlightPartnerShortcut({super.key, this.expiredCount = 0, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const size = AppSizes.storySize;
    const ringWidth = size * 0.05;
    final label = expiredCount > 0
        ? '${l10n.partnerShortcutSemantics}. ${l10n.partnerShortcutExpired(expiredCount)}'
        : l10n.partnerShortcutSemantics;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: AppSizes.storySize + AppSizes.s12,
          child: Column(
            children: [
              SizedBox(
                width: size,
                height: size,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Anel todo dourado: se destaca dos destaques comuns.
                    Container(
                      width: size,
                      height: size,
                      padding: const EdgeInsets.all(ringWidth),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [AppColors.medalGoldLight, AppColors.gold, AppColors.medalGoldDark],
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(ringWidth * 0.66),
                        decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                        child: Container(
                          decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.15), shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: const Icon(Icons.handshake_rounded, color: AppColors.medalGoldDark, size: AppSizes.s28),
                        ),
                      ),
                    ),
                    // "+": criar destaque pela área.
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: AppSizes.s20,
                        height: AppSizes.s20,
                        decoration: BoxDecoration(
                          color: AppColors.medalGoldDark,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surface, width: AppSizes.s2),
                        ),
                        child: const Icon(Icons.add_rounded, color: AppColors.white, size: AppSizes.s14),
                      ),
                    ),
                    if (expiredCount > 0)
                      Positioned(
                        right: -AppSizes.s2,
                        top: -AppSizes.s2,
                        child: Container(
                          key: const ValueKey('highlights-partner-shortcut-badge'),
                          constraints: const BoxConstraints(minWidth: AppSizes.s20, minHeight: AppSizes.s20),
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(AppSizes.s10),
                            border: Border.all(color: AppColors.surface, width: AppSizes.s2),
                          ),
                          child: Text(
                            expiredCount > 9 ? '9+' : '$expiredCount',
                            style: AppTypography.subtitle(color: AppColors.white).copyWith(fontSize: AppSizes.s10),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s6),
              Text(
                l10n.partnerMenuApproved,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: highlightLabelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
