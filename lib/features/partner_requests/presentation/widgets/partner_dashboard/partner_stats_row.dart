import 'package:flutter/material.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Desempenho: fichas com os números do que já está carregado (destaques no
/// ar, publicações dos últimos 30 dias e o que espera o admin).
class PartnerStatsRow extends StatelessWidget {
  final PartnerStats stats;

  const PartnerStatsRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s4, 0, AppSizes.s4, AppSizes.s8),
          child: Text(
            l10n.partnerStatsTitle.toUpperCase(),
            style: AppTypography.label(color: AppColors.textSecondary).copyWith(
              fontSize: AppSizes.s12,
              letterSpacing: 1.1,
            ),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  key: const ValueKey('partner-stat-onair'),
                  icon: Icons.star_rounded,
                  accent: AppColors.gold,
                  value: '${stats.highlightsOnAir}',
                  suffix: l10n.partnerStatsOfTotal(stats.highlightsTotal),
                  label: l10n.partnerStatsOnAir,
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: _StatTile(
                  key: const ValueKey('partner-stat-posts'),
                  icon: Icons.article_rounded,
                  accent: AppColors.primary,
                  value: '${stats.recentPosts}',
                  label: l10n.partnerStatsPosts,
                  hint: l10n.partnerStatsHidden(stats.hiddenPosts),
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: _StatTile(
                  key: const ValueKey('partner-stat-waiting'),
                  icon: Icons.hourglass_top_rounded,
                  accent: AppColors.primaryMedium,
                  value: '${stats.waiting}',
                  label: l10n.partnerStatsWaiting,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String value;
  final String? suffix;
  final String label;
  final String? hint;

  const _StatTile({
    super.key,
    required this.icon,
    required this.accent,
    required this.value,
    this.suffix,
    required this.label,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.s28,
            height: AppSizes.s28,
            decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: Icon(icon, size: AppSizes.s16, color: accent == AppColors.gold ? AppColors.medalGoldDark : accent),
          ),
          const SizedBox(height: AppSizes.s8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: AppTypography.title().copyWith(fontSize: AppSizes.s24)),
                if (suffix != null) ...[
                  const SizedBox(width: AppSizes.s4),
                  Text(suffix!, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSizes.s2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.subtitle(color: AppColors.textPrimary)
                .copyWith(fontSize: AppSizes.s12, height: 1.25, fontWeight: FontWeight.w600),
          ),
          if (hint != null)
            Text(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s10, height: 1.3),
            ),
        ],
      ),
    );
  }
}
