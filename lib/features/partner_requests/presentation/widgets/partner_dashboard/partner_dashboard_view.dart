import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_attention_card.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_header.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_highlight_tile.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_post_tiles.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_publish_actions.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_stats_row.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_tabs.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_preview_notice.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Área do parceiro aprovado: painel (cabeçalho com as vagas de hoje, atalhos
/// de publicar, "Precisa de atenção" e desempenho) + abas fixas ao rolar
/// (Destaques · Publicações · Aguardando). Só apresenta o estado do
/// `PartnerRequestCubit`; as ações chegam pelos callbacks da página.
class PartnerDashboardView extends StatefulWidget {
  final PartnerRequestState state;

  /// Modo parceiro do admin (parceiro simulado, só visualização).
  final bool preview;
  final Future<void> Function(String route, {Object? arguments}) onPublish;
  final ValueChanged<HighlightDTO> onDeleteHighlight;
  final ValueChanged<String> onToggleLink;
  final ValueChanged<PendingNewsDTO> onDeletePending;
  final ValueChanged<NewsDTO> onEditNews;
  final ValueChanged<NewsDTO> onDeleteNews;

  /// Relógio (testes e prévias); nulo = agora.
  final DateTime? now;

  const PartnerDashboardView({
    super.key,
    required this.state,
    this.preview = false,
    required this.onPublish,
    required this.onDeleteHighlight,
    required this.onToggleLink,
    required this.onDeletePending,
    required this.onEditNews,
    required this.onDeleteNews,
    this.now,
  });

  @override
  State<PartnerDashboardView> createState() => _PartnerDashboardViewState();
}

class _PartnerDashboardViewState extends State<PartnerDashboardView> {
  /// Logo antes das abas: o toque no "Precisa de atenção" rola até aqui.
  final _tabsAnchor = GlobalKey();
  PartnerTab _tab = PartnerTab.highlights;
  PartnerPostFilter _filter = PartnerPostFilter.all;

  static const _publishOverlap = AppSizes.s24;

  void _publishKind(PartnerQuotaKind kind) => widget.onPublish(switch (kind) {
        PartnerQuotaKind.news => AppRoutes.registerNewsPage,
        PartnerQuotaKind.highlights => AppRoutes.registerHighlightPage,
        PartnerQuotaKind.ads => AppRoutes.publishAdPage,
      });

  void _warnFull(PartnerQuotaKind kind) {
    final l10n = AppLocalizations.of(context);
    showSnackBar(
      context: context,
      message: kind == PartnerQuotaKind.highlights ? l10n.partnerHighlightLimit : l10n.partnerAdLimit,
      isSuccess: false,
    );
  }

  void _openAttention(PartnerAttention item) {
    setState(() => _tab = item.isHighlight ? PartnerTab.highlights : PartnerTab.waiting);
    final anchor = _tabsAnchor.currentContext;
    if (anchor != null) {
      Scrollable.ensureVisible(anchor, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final partner = state.request!;
    final permissions = partner.permissions;
    final dashboard = PartnerDashboard.of(
      permissions: permissions,
      slots: state.slots,
      highlights: state.highlights,
      posts: state.myNews,
      pending: state.pendingNews,
      config: HighlightConfigCubit.of(context),
      now: widget.now ?? DateTime.now(),
    );
    final tabs = [
      PartnerTabItem(PartnerTab.highlights, state.highlights.length),
      PartnerTabItem(PartnerTab.posts, state.myNews.length),
      if (state.pendingNews.isNotEmpty) PartnerTabItem(PartnerTab.waiting, state.pendingNews.length),
    ];
    // A aba "Aguardando" some quando esvazia.
    final tab = tabs.any((t) => t.tab == _tab) ? _tab : PartnerTab.highlights;
    final hasActions = dashboard.quotas.isNotEmpty;

    return CustomScrollView(
      key: const ValueKey('partner-dashboard'),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PartnerHeader(
                name: widget.preview && partner.name.isEmpty ? l10n.partnerPreviewName : partner.name,
                region: partner.region,
                quotas: dashboard.quotas,
                bottomSpace: hasActions ? AppSizes.s20 + _publishOverlap : AppSizes.s20,
              ),
              if (hasActions)
                Transform.translate(
                  offset: const Offset(0, -_publishOverlap),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                    child: PartnerPublishActions(
                      quotas: dashboard.quotas,
                      onPublish: _publishKind,
                      onFull: _warnFull,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(AppSizes.s16, hasActions ? 0 : AppSizes.s16, AppSizes.s16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.preview) ...[
                      const PartnerPreviewNotice(),
                      const SizedBox(height: AppSizes.s16),
                    ],
                    if (dashboard.attention.isNotEmpty) ...[
                      PartnerAttentionCard(
                        items: dashboard.attention,
                        more: dashboard.moreAttention,
                        onOpen: _openAttention,
                      ),
                      const SizedBox(height: AppSizes.s20),
                    ],
                    PartnerStatsRow(stats: dashboard.stats),
                    const SizedBox(height: AppSizes.s8),
                  ],
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(key: _tabsAnchor, height: 0)),
        SliverPersistentHeader(
          pinned: true,
          delegate: PartnerTabBarDelegate(
            child: PartnerTabBar(tabs: tabs, selected: tab, onSelect: (t) => setState(() => _tab = t)),
          ),
        ),
        ...switch (tab) {
          PartnerTab.highlights => _highlightSlivers(dashboard, l10n),
          PartnerTab.posts => _postSlivers(l10n),
          PartnerTab.waiting => _waitingSlivers(),
        },
        SliverToBoxAdapter(child: SizedBox(height: safeBottom(context, AppSizes.s24))),
      ],
    );
  }

  List<Widget> _highlightSlivers(PartnerDashboard dashboard, AppLocalizations l10n) {
    final state = widget.state;
    final permissions = state.request!.permissions;
    final full = dashboard.quotas.any((q) => q.kind == PartnerQuotaKind.highlights && q.full);
    return [
      if (dashboard.highlights.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
            child: _EmptyCard(
              key: const ValueKey('partner-highlights-empty'),
              icon: Icons.star_outline_rounded,
              message: l10n.partnerNoHighlights,
              action: permissions.canHighlightsNow && !full ? l10n.partnerCreateHighlight : null,
              onAction: () => _publishKind(PartnerQuotaKind.highlights),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSizes.s12,
              crossAxisSpacing: AppSizes.s12,
              mainAxisExtent: partnerHighlightTileHeight,
            ),
            delegate: SliverChildBuilderDelegate(
              childCount: dashboard.highlights.length,
              (context, index) {
                final highlight = dashboard.highlights[index];
                return PartnerHighlightTile(
                  key: ValueKey('partner-highlight-${highlight.id}'),
                  highlight: highlight,
                  status: dashboard.statuses[highlight.id]!,
                  onOpen: () => Navigator.pushNamed(
                    context,
                    AppRoutes.highlightDetailsPage,
                    arguments: {'highlight': highlight},
                  ),
                  onEdit: () => widget.onPublish(AppRoutes.registerHighlightPage, arguments: {'highlight': highlight}),
                  onDelete: () => widget.onDeleteHighlight(highlight),
                );
              },
            ),
          ),
        ),
      if (state.unlinkedHighlights.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, 0),
            child: FormSection(
              key: const ValueKey('partner-unlinked'),
              title: l10n.partnerUnlinkedTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.partnerClaimHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  for (final highlight in state.unlinkedHighlights)
                    PartnerClaimTile(
                      highlight: highlight,
                      claimed: state.request!.claimedHighlightIds.contains(highlight.id),
                      onTap: () => widget.onToggleLink(highlight.id),
                    ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _postSlivers(AppLocalizations l10n) {
    final state = widget.state;
    final permissions = state.request!.permissions;
    if (state.myNews.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
            child: _EmptyCard(
              key: const ValueKey('partner-posts-empty'),
              icon: Icons.article_outlined,
              message: l10n.partnerMyNewsEmpty,
              action: permissions.canNews ? l10n.partnerPublishNewsAction : null,
              onAction: () => _publishKind(PartnerQuotaKind.news),
            ),
          ),
        ),
      ];
    }
    final posts = _filter.apply(state.myNews);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, AppSizes.s12),
          child: PartnerPostFilterChips(selected: _filter, onSelect: (f) => setState(() => _filter = f)),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
          child: posts.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.s24),
                  child: Text(
                    l10n.partnerFilterEmpty,
                    key: const ValueKey('partner-filter-empty'),
                    textAlign: TextAlign.center,
                    style: AppTypography.subtitle(),
                  ),
                )
              : _ListCard(
                  children: [
                    for (final news in posts)
                      PartnerNewsTile(
                        key: ValueKey('my-news-${news.id}'),
                        news: news,
                        onEdit: () => widget.onEditNews(news),
                        onDelete: () => widget.onDeleteNews(news),
                      ),
                  ],
                ),
        ),
      ),
    ];
  }

  List<Widget> _waitingSlivers() {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
          child: _ListCard(
            children: [
              for (final pending in widget.state.pendingNews)
                PartnerPendingTile(
                  key: ValueKey('partner-pending-${pending.id}'),
                  pending: pending,
                  onDelete: () => widget.onDeletePending(pending),
                ),
            ],
          ),
        ),
      ),
    ];
  }
}

/// Lista num cartão branco, com divisórias.
class _ListCard extends StatelessWidget {
  final List<Widget> children;

  const _ListCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: AppSizes.s1, indent: AppSizes.s12, endIndent: AppSizes.s12),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Estado vazio da aba com o atalho de publicar (sem permissão, só a mensagem).
class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? action;
  final VoidCallback onAction;

  const _EmptyCard({super.key, required this.icon, required this.message, this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        children: [
          ArenaEmptyState(message: message, icon: icon),
          if (action != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s32),
              child: ArenaButton.outlined(title: action, function: onAction),
            ),
        ],
      ),
    );
  }
}
