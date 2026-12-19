import 'package:flutter/material.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Atalhos de publicar: um botão grande por vaga liberada (Notícia, Destaque,
/// Publicidade). Destaque/publicidade sem vaga ficam apagados e o toque chama
/// [onFull] (avisa o limite); a notícia cheia segue para a aprovação do admin.
class PartnerPublishActions extends StatelessWidget {
  final List<PartnerQuota> quotas;
  final ValueChanged<PartnerQuotaKind> onPublish;
  final ValueChanged<PartnerQuotaKind> onFull;

  const PartnerPublishActions({super.key, required this.quotas, required this.onPublish, required this.onFull});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < quotas.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSizes.s8),
          Expanded(
            child: _PublishButton(
              quota: quotas[i],
              onTap: () => quotas[i].blocksPublishing ? onFull(quotas[i].kind) : onPublish(quotas[i].kind),
            ),
          ),
        ],
      ],
    );
  }
}

class _PublishButton extends StatelessWidget {
  final PartnerQuota quota;
  final VoidCallback onTap;

  const _PublishButton({required this.quota, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blocked = quota.blocksPublishing;
    final viaApproval = quota.full && !blocked;
    final (IconData icon, String label) = switch (quota.kind) {
      PartnerQuotaKind.news => (Icons.article_rounded, l10n.homePublishNews),
      PartnerQuotaKind.highlights => (Icons.star_rounded, l10n.homePublishHighlight),
      PartnerQuotaKind.ads => (Icons.campaign_rounded, l10n.partnerNewsKindAd),
    };
    final hint = blocked
        ? l10n.partnerPublishFull
        : viaApproval
            ? l10n.partnerPublishViaApproval
            : l10n.homePublishTitle;

    return Material(
      key: ValueKey('partner-publish-${quota.kind.name}'),
      color: AppColors.surface,
      elevation: 3,
      shadowColor: AppColors.shadow,
      borderRadius: BorderRadius.circular(AppSizes.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s16),
        onTap: onTap,
        child: Opacity(
          opacity: blocked ? 0.5 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4, vertical: AppSizes.s12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: AppSizes.s44,
                      height: AppSizes.s44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: blocked
                            ? null
                            : const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.primary, AppColors.primaryDark],
                              ),
                        color: blocked ? AppColors.greyLight : null,
                      ),
                      child: Icon(icon,
                          color: blocked ? AppColors.textSecondary : AppColors.white, size: AppSizes.s22),
                    ),
                    Positioned(
                      right: -AppSizes.s4,
                      bottom: -AppSizes.s2,
                      child: Container(
                        width: AppSizes.s20,
                        height: AppSizes.s20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: blocked ? AppColors.grey : AppColors.gold,
                          border: Border.all(color: AppColors.surface, width: AppSizes.s2),
                        ),
                        child: Icon(
                          blocked ? Icons.block_rounded : Icons.add_rounded,
                          size: AppSizes.s12,
                          color: blocked ? AppColors.white : AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.s8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textPrimary),
                ),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle(
                    color: viaApproval ? AppColors.medalGoldDark : AppColors.textSecondary,
                  ).copyWith(fontSize: AppSizes.s12, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
