import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_expiry_actions.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Precisa de atenção": destaques vencidos/vencendo (com o vídeo do prazo,
/// `HighlightExpiryActions`) e notícias rejeitadas. O toque leva à aba certa.
class PartnerAttentionCard extends StatelessWidget {
  final List<PartnerAttention> items;
  final int more;
  final ValueChanged<PartnerAttention> onOpen;

  const PartnerAttentionCard({super.key, required this.items, required this.more, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = items.length + more;
    return Container(
      key: const ValueKey('partner-attention'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s12, offset: Offset(0, AppSizes.s4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, AppSizes.s12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.gold.withValues(alpha: 0.22), AppColors.gold.withValues(alpha: 0.06)],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.s32,
                  height: AppSizes.s32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [AppColors.medalGoldLight, AppColors.medalGoldDark]),
                  ),
                  child: const Icon(Icons.notifications_active_rounded, size: AppSizes.s18, color: AppColors.white),
                ),
                const SizedBox(width: AppSizes.s10),
                Expanded(
                  child: Text(
                    l10n.partnerAttentionTitle,
                    style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                  decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(AppSizes.s10)),
                  child: Text(
                    '$total',
                    style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: AppSizes.s1, indent: AppSizes.s16, endIndent: AppSizes.s16),
            _AttentionItem(item: items[i], onTap: () => onOpen(items[i])),
          ],
          if (more > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s12),
              child: Text(
                l10n.partnerAttentionMore(more),
                key: const ValueKey('partner-attention-more'),
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ),
        ],
      ),
    );
  }
}

class _AttentionItem extends StatelessWidget {
  final PartnerAttention item;
  final VoidCallback onTap;

  const _AttentionItem({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final highlight = item.highlight;
    final (String title, String line, Color color) = switch (item.kind) {
      PartnerAttentionKind.expired => (highlight!.title, l10n.partnerAttentionExpired(item.videosLeft), AppColors.danger),
      PartnerAttentionKind.expiring => (
          highlight!.title,
          l10n.partnerAttentionExpiring(
            item.until == null ? '' : DateFormat('EEE, dd/MM', locale).format(item.until!.toLocal()),
            item.daysLeft,
          ),
          AppColors.medalGoldDark,
        ),
      PartnerAttentionKind.rejected => (item.pending!.news.title, l10n.partnerAttentionRejected, AppColors.danger),
    };
    final reason = item.pending?.reason ?? '';

    return Padding(
      key: ValueKey('partner-attention-${item.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s8, AppSizes.s8),
              child: Row(
                children: [
                  if (highlight != null)
                    Opacity(
                      opacity: item.kind == PartnerAttentionKind.expired ? 0.5 : 1,
                      child: HighlightRing(imageUrl: highlight.imageUrl, size: AppSizes.s44),
                    )
                  else
                    Container(
                      width: AppSizes.s44,
                      height: AppSizes.s44,
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.block_rounded, color: AppColors.danger, size: AppSizes.s22),
                    ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: AppSizes.s2),
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.subtitle(color: color)
                              .copyWith(fontSize: AppSizes.s12, height: 1.3, fontWeight: FontWeight.w600),
                        ),
                        if (reason.isNotEmpty)
                          Text(
                            l10n.playerRequestReason(reason),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12, height: 1.3),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          // Prazo: o vídeo do "+1 dia"/reativar (só o dono de verdade; some na prévia).
          if (highlight != null)
            HighlightExpiryActions(
              key: ValueKey('expiry-${highlight.id}'),
              highlight: highlight,
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
            ),
        ],
      ),
    );
  }
}
