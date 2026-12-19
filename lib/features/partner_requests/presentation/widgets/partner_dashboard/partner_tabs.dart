import 'package:flutter/material.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Abas da área do parceiro.
enum PartnerTab { highlights, posts, waiting }

/// Aba e a contagem dela.
class PartnerTabItem {
  final PartnerTab tab;
  final int count;

  const PartnerTabItem(this.tab, this.count);
}

/// Barra de abas em pílula: Destaques (N) · Publicações (N) · Aguardando (N).
class PartnerTabBar extends StatelessWidget {
  final List<PartnerTabItem> tabs;
  final PartnerTab selected;
  final ValueChanged<PartnerTab> onSelect;

  const PartnerTabBar({super.key, required this.tabs, required this.selected, required this.onSelect});

  static const double height = AppSizes.s48;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s24),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          for (final item in tabs)
            Expanded(
              child: _TabPill(
                key: ValueKey('partner-tab-${item.tab.name}'),
                label: switch (item.tab) {
                  PartnerTab.highlights => l10n.partnerPermHighlights,
                  PartnerTab.posts => l10n.partnerTabPosts,
                  PartnerTab.waiting => l10n.partnerTabWaiting,
                },
                count: item.count,
                selected: item.tab == selected,
                onTap: () => onSelect(item.tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({super.key, required this.label, required this.count, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryDark : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.s20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.label(color: selected ? AppColors.white : AppColors.textSecondary)
                      .copyWith(fontSize: AppSizes.s14),
                ),
                const SizedBox(width: AppSizes.s6),
                Container(
                  constraints: const BoxConstraints(minWidth: AppSizes.s20),
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s1),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.gold : AppColors.greyLight,
                    borderRadius: BorderRadius.circular(AppSizes.s10),
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: AppTypography.label(color: selected ? AppColors.primaryDark : AppColors.textSecondary)
                        .copyWith(fontSize: AppSizes.s12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A barra de abas fixa no topo ao rolar.
class PartnerTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  PartnerTabBarDelegate({required this.child});

  static const double extent = PartnerTabBar.height + AppSizes.s16;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s8),
      child: child,
    );
  }

  @override
  bool shouldRebuild(PartnerTabBarDelegate oldDelegate) => oldDelegate.child != child;
}

/// Fichas do filtro das publicações, lado a lado: Todas · Notícias · Publicidade · Ocultas.
class PartnerPostFilterChips extends StatelessWidget {
  final PartnerPostFilter selected;
  final ValueChanged<PartnerPostFilter> onSelect;

  const PartnerPostFilterChips({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final filter in PartnerPostFilter.values) ...[
          if (filter != PartnerPostFilter.all) const SizedBox(width: AppSizes.s6),
          Expanded(
            child: _FilterChip(
              key: ValueKey('partner-filter-${filter.name}'),
              label: switch (filter) {
                PartnerPostFilter.all => l10n.partnerFilterAll,
                PartnerPostFilter.news => l10n.partnerPermNews,
                PartnerPostFilter.ads => l10n.partnerPermAds,
                PartnerPostFilter.hidden => l10n.partnerFilterHidden,
              },
              selected: filter == selected,
              onTap: () => onSelect(filter),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primary : AppColors.greyLight)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s8),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTypography.label(color: selected ? AppColors.white : AppColors.textSecondary)
                    .copyWith(fontSize: AppSizes.s12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
