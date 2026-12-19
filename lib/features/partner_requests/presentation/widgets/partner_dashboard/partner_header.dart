import 'package:flutter/material.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_quota_strip.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Cabeçalho da área do parceiro: faixa verde-escura continuando a AppBar com
/// o aperto de mão dourado, o nome, a região, o selo "Parceiro aprovado" e as
/// vagas de hoje. [bottomSpace] deixa lugar para os atalhos que sobem sobre ele.
class PartnerHeader extends StatelessWidget {
  final String name;
  final String region;
  final List<PartnerQuota> quotas;
  final double bottomSpace;

  const PartnerHeader({
    super.key,
    required this.name,
    required this.region,
    required this.quotas,
    this.bottomSpace = AppSizes.s20,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('partner-header'),
      padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, bottomSpace),
      decoration: const BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppSizes.radiusLarge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.s56,
                height: AppSizes.s56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.medalGoldLight, AppColors.medalGoldDark],
                  ),
                ),
                child: const Icon(Icons.handshake_rounded, color: AppColors.primaryDark, size: AppSizes.s28),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(color: AppColors.white),
                    ),
                    const SizedBox(height: AppSizes.s6),
                    Wrap(
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.place_outlined, size: AppSizes.s14, color: AppColors.whiteSoft),
                            const SizedBox(width: AppSizes.s2),
                            Flexible(
                              child: Text(
                                region,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.subtitle(color: AppColors.whiteSoft)
                                    .copyWith(fontSize: AppSizes.s12),
                              ),
                            ),
                          ],
                        ),
                        _ApprovedBadge(label: l10n.partnerApprovedBadge),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s16),
          if (quotas.isEmpty)
            Text(
              l10n.partnerNothingAllowed,
              style: AppTypography.subtitle(color: AppColors.whiteSoft),
            )
          else ...[
            Text(
              l10n.partnerQuotaTitle.toUpperCase(),
              style: AppTypography.label(color: AppColors.whiteSoft).copyWith(
                fontSize: AppSizes.s12,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: AppSizes.s8),
            PartnerQuotaStrip(quotas: quotas),
          ],
        ],
      ),
    );
  }
}

class _ApprovedBadge extends StatelessWidget {
  final String label;

  const _ApprovedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSizes.s20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded, size: AppSizes.s12, color: AppColors.gold),
          const SizedBox(width: AppSizes.s4),
          Text(
            label,
            style: AppTypography.label(color: AppColors.medalGoldLight).copyWith(fontSize: AppSizes.s10),
          ),
        ],
      ),
    );
  }
}
