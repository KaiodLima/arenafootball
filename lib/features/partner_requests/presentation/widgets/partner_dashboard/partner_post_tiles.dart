import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/utils/relative_time.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/news/presentation/widgets/hidden_news_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Publicação do parceiro na aba "Publicações": miniatura, título, ficha
/// Notícia/Publicidade, data e o selo "Oculta"; editar, apagar e o toque abre
/// o detalhe.
class PartnerNewsTile extends StatelessWidget {
  final NewsDTO news;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PartnerNewsTile({super.key, required this.news, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final image = news.imageUrl.isNotEmpty ? news.imageUrl : (news.images.isEmpty ? '' : news.images.first);
    return ListTile(
      contentPadding: const EdgeInsets.only(left: AppSizes.s12, right: AppSizes.s4),
      onTap: () => Navigator.pushNamed(context, AppRoutes.newsDetailsPage, arguments: {'news': news}),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.s10),
        child: SizedBox(
          width: AppSizes.s52,
          height: AppSizes.s52,
          child: Opacity(
            opacity: news.isVisible ? 1 : hiddenNewsOpacity,
            child: image.isEmpty
                ? Container(
                    color: AppColors.primarySoft,
                    child: Icon(
                      news.isAd ? Icons.campaign_outlined : Icons.article_outlined,
                      color: AppColors.primaryDark,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(color: AppColors.greyLight),
                  ),
          ),
        ),
      ),
      title: Text(
        news.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body().copyWith(fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: AppSizes.s4),
        child: Wrap(
          spacing: AppSizes.s6,
          runSpacing: AppSizes.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _KindChip(label: news.isAd ? l10n.partnerNewsKindAd : l10n.partnerNewsKindNews, ad: news.isAd),
            if (news.date != null)
              Text(RelativeTime.format(news.date!, l10n),
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            if (!news.isVisible) const HiddenNewsBadge(compact: true),
          ],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.commonEdit,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: l10n.commonDelete,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Ficha do tipo da publicação (Notícia verde, Publicidade dourada).
class _KindChip extends StatelessWidget {
  final String label;
  final bool ad;

  const _KindChip({required this.label, required this.ad});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
      decoration: BoxDecoration(
        color: ad ? AppColors.gold.withValues(alpha: 0.2) : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSizes.s6),
      ),
      child: Text(
        label,
        style: AppTypography.label(color: ad ? AppColors.medalGoldDark : AppColors.primaryDark)
            .copyWith(fontSize: AppSizes.s10),
      ),
    );
  }
}

/// Notícia esperando o admin (ou rejeitada, com o motivo); apagar.
class PartnerPendingTile extends StatelessWidget {
  final PendingNewsDTO pending;
  final VoidCallback onDelete;

  const PartnerPendingTile({super.key, required this.pending, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final waiting = pending.isPending;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: AppSizes.s12, right: AppSizes.s4),
      leading: Container(
        width: AppSizes.s40,
        height: AppSizes.s40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: waiting ? AppColors.primarySoft : AppColors.danger.withValues(alpha: 0.1),
        ),
        child: Icon(
          waiting ? Icons.hourglass_top_rounded : Icons.block_rounded,
          size: AppSizes.s20,
          color: waiting ? AppColors.primaryDark : AppColors.danger,
        ),
      ),
      title: Text(
        pending.news.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body().copyWith(fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        waiting
            ? l10n.partnerPendingNewsWaiting
            : pending.reason.isEmpty
                ? l10n.partnerPendingNewsRejected
                : l10n.playerRequestReason(pending.reason),
        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12, color: waiting ? null : AppColors.danger),
      ),
      trailing: IconButton(
        tooltip: l10n.commonDelete,
        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
        onPressed: onDelete,
      ),
    );
  }
}

/// Destaque sem dono: marcar "é meu" pede o vínculo (o admin confirma).
class PartnerClaimTile extends StatelessWidget {
  final HighlightDTO highlight;
  final bool claimed;
  final VoidCallback onTap;

  const PartnerClaimTile({super.key, required this.highlight, required this.claimed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: HighlightRing(imageUrl: highlight.imageUrl, size: AppSizes.s48),
      title: Text(highlight.title, style: AppTypography.body()),
      subtitle: claimed
          ? Text(l10n.partnerClaimPending, style: AppTypography.subtitle().copyWith(color: AppColors.primaryDark))
          : null,
      trailing: Checkbox(value: claimed, activeColor: AppColors.primary, onChanged: (_) => onTap()),
    );
  }
}
