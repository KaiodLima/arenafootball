import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/bottom_banner_ad.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/page_title_bar.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/league_group.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/league_priority.dart';
import 'package:arena_soccer/features/global_results/domain/results_view.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_state.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/country_picker_sheet.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/featured_matches_strip.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_sheet.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_share.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/league_card.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_search_field.dart';
import 'package:arena_soccer/utils/components/arena_segmented_pill.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Resultados de jogos pelo mundo (web scraping do soccerstats.com): no topo
/// escuro, o seletor de dia, o resumo do dia e a faixa "Em destaque"; depois
/// busca + filtros (país, ao vivo) e as ligas em cards (favoritas, principais
/// e as outras; recolhem). O jogo abre o detalhe. Puxar recarrega o dia.
class GlobalResultsPage extends StatefulWidget {
  const GlobalResultsPage({super.key});

  @override
  State<GlobalResultsPage> createState() => _GlobalResultsPageState();
}

class _GlobalResultsPageState extends State<GlobalResultsPage> {
  late final GlobalResultsCubit _cubit;
  final _tourSummary = GlobalKey();
  final _tourCountry = GlobalKey();
  final _tourStar = GlobalKey();
  final _tourMatch = GlobalKey();
  bool _tourRequested = false;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<GlobalResultsCubit>(context);
    _cubit.load(ResultsDay.today);
  }

  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    TourService.request(
      context,
      TourIds.globalResults,
      () => [
        TourStep(
          target: _tourSummary,
          icon: Icons.public_rounded,
          title: l10n.tourGlobalResultsSummaryTitle,
          body: l10n.tourGlobalResultsSummaryBody,
        ),
        TourStep(
          target: _tourCountry,
          icon: Icons.flag_rounded,
          title: l10n.tourGlobalResultsCountryTitle,
          body: l10n.tourGlobalResultsCountryBody,
        ),
        TourStep(
          target: _tourStar,
          icon: Icons.star_rounded,
          title: l10n.tourGlobalResultsFavoriteTitle,
          body: l10n.tourGlobalResultsFavoriteBody,
          shape: TourShape.circle,
        ),
        TourStep(
          target: _tourMatch,
          icon: Icons.insights_rounded,
          title: l10n.tourGlobalResultsMatchTitle,
          body: l10n.tourGlobalResultsMatchBody,
        ),
      ],
    );
  }

  void _openMatch(GlobalMatch match) => showGlobalMatchSheet(context, match: match, day: _cubit.state.day);

  bool get _portuguese => Localizations.localeOf(context).languageCode == 'pt';

  Future<void> _matchMenu(GlobalMatch match) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s8),
              child: Text(
                '${match.homeTeam} x ${match.awayTeam}',
                textAlign: TextAlign.center,
                style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.insights_rounded, color: AppColors.primaryDark),
              title: Text(l10n.globalResultsViewDetails),
              onTap: () => Navigator.pop(sheetContext, 'details'),
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded, color: AppColors.primaryDark),
              title: Text(l10n.globalResultsShare),
              onTap: () => Navigator.pop(sheetContext, 'share'),
            ),
            const SizedBox(height: AppSizes.s8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'details') _openMatch(match);
    if (action == 'share') await shareGlobalMatch(l10n, match, day: _cubit.state.day, portuguese: _portuguese);
  }

  Future<void> _toggleFavorite(String league) async {
    final l10n = AppLocalizations.of(context);
    final name = splitLeague(league).name;
    final added = await _cubit.toggleFavorite(league);
    if (!mounted) return;
    showSnackBar(
      context: context,
      message: added ? l10n.globalResultsFavoriteAdded(name) : l10n.globalResultsFavoriteRemoved(name),
    );
  }

  Future<void> _pickCountry(ResultsView view) async {
    final country = await showCountryPickerSheet(context, countries: view.countries, selected: _cubit.state.country);
    if (country != null) _cubit.setCountry(country);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageTitleBar(title: l10n.globalResultsTitle, subtitle: l10n.globalResultsSubtitle),
      bottomNavigationBar: const BottomBannerAd(),
      body: BlocBuilder<GlobalResultsCubit, GlobalResultsState>(
        builder: (context, state) {
          final view = state.view(portuguese: _portuguese);
          final loading = state is LoadingGlobalResultsState;
          final hasMatches = !loading && state.matches.isNotEmpty;
          final showLive = state.day == ResultsDay.today && state.liveCount > 0;
          if (hasMatches && view.groups.isNotEmpty) _requestTour();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _cubit.refresh,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    day: state.day,
                    onChanged: _cubit.load,
                    summaryKey: _tourSummary,
                    summary: hasMatches ? view.summary : null,
                    featured: hasMatches && !view.filtered ? view.featured : const [],
                    onFeaturedTap: _openMatch,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s12),
                    child: Column(
                      children: [
                        ArenaSearchField(hint: l10n.globalResultsSearchHint, onChanged: _cubit.setQuery),
                        if (hasMatches) ...[
                          const SizedBox(height: AppSizes.s10),
                          Row(
                            children: [
                              Flexible(
                                child: _CountryChip(
                                  key: _tourCountry,
                                  country: state.country,
                                  flagUrl: _flagOf(view, state.country),
                                  onTap: () => _pickCountry(view),
                                  onClear: () => _cubit.setCountry(''),
                                ),
                              ),
                              if (showLive) ...[
                                const SizedBox(width: AppSizes.s8),
                                _LiveChip(
                                  label: l10n.globalResultsLiveFilter(state.liveCount),
                                  selected: state.liveOnly,
                                  onTap: _cubit.toggleLive,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  )
                else if (state is ErrorGlobalResultsState && state.matches.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ArenaEmptyState.error(message: state.blocked ? l10n.globalResultsBlocked : state.errorMessage),
                        ArenaButton.outlined(
                          title: l10n.commonTryAgain,
                          width: AppSizes.s200,
                          function: () => _cubit.load(state.day),
                        ),
                      ],
                    ),
                  )
                else if (view.groups.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ArenaEmptyState(message: l10n.globalResultsNoMatches, icon: Icons.sports_soccer_outlined),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, safeBottom(context, AppSizes.s32)),
                    sliver: _LeagueList(
                      view: view,
                      state: state,
                      starKey: _tourStar,
                      firstMatchKey: _tourMatch,
                      onToggleFavorite: _toggleFavorite,
                      onToggleCollapsed: (league, collapsed) => _cubit.toggleCollapsed(league, collapsedNow: collapsed),
                      onMatchTap: _openMatch,
                      onMatchLongPress: _matchMenu,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _flagOf(ResultsView view, String country) {
    for (final item in view.countries) {
      if (item.country == country) return item.flagUrl;
    }
    return '';
  }
}

/// As ligas por bloco (Suas ligas · Principais ligas · Outras ligas), cada
/// bloco com o título.
class _LeagueList extends StatelessWidget {
  final ResultsView view;
  final GlobalResultsState state;
  final GlobalKey starKey;
  final GlobalKey firstMatchKey;
  final ValueChanged<String> onToggleFavorite;
  final void Function(String league, bool collapsed) onToggleCollapsed;
  final ValueChanged<GlobalMatch> onMatchTap;
  final ValueChanged<GlobalMatch> onMatchLongPress;

  const _LeagueList({
    required this.view,
    required this.state,
    required this.starKey,
    required this.firstMatchKey,
    required this.onToggleFavorite,
    required this.onToggleCollapsed,
    required this.onMatchTap,
    required this.onMatchLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <Object>[];
    for (final section in view.sections) {
      // Com um bloco só e sem favoritas, o título não acrescenta nada.
      if (view.sections.length > 1 || section.kind == ResultsSectionKind.favorites) items.add(section.kind);
      items.addAll(section.groups);
    }
    final first = view.groups.first.league;

    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is ResultsSectionKind) {
          final (icon, label) = switch (item) {
            ResultsSectionKind.favorites => (Icons.star_rounded, l10n.globalResultsSectionFavorites),
            ResultsSectionKind.top => (Icons.emoji_events_rounded, l10n.globalResultsSectionTop),
            ResultsSectionKind.others => (Icons.public_rounded, l10n.globalResultsSectionOthers),
          };
          return Padding(
            padding: EdgeInsets.fromLTRB(AppSizes.s4, index == 0 ? 0 : AppSizes.s8, AppSizes.s4, AppSizes.s8),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AppSizes.s16,
                  color: item == ResultsSectionKind.favorites ? AppColors.gold : AppColors.primaryDark,
                ),
                const SizedBox(width: AppSizes.s6),
                Text(
                  label.toUpperCase(),
                  style: AppTypography.label(color: AppColors.textSecondary)
                      .copyWith(fontSize: AppSizes.s12, letterSpacing: 0.8),
                ),
              ],
            ),
          );
        }
        final group = item as LeagueGroup;
        final league = group.league;
        final collapsed = view.isCollapsed(league, collapsed: state.collapsed, expanded: state.expanded);
        return LeagueCard(
          key: ValueKey(league),
          group: group,
          favorite: state.favorites.contains(league),
          collapsed: collapsed,
          starKey: league == first ? starKey : null,
          firstMatchKey: league == first ? firstMatchKey : null,
          onToggleFavorite: () => onToggleFavorite(league),
          onToggleCollapsed: () => onToggleCollapsed(league, collapsed),
          onMatchTap: onMatchTap,
          onMatchLongPress: onMatchLongPress,
        );
      },
    );
  }
}

/// Topo escuro: seletor Ontem | Hoje | Amanhã, o resumo do dia, a faixa
/// "Em destaque" e a borda arredondada da folha clara que vem embaixo.
class _Header extends StatelessWidget {
  final ResultsDay day;
  final ValueChanged<ResultsDay> onChanged;
  final GlobalKey summaryKey;
  final DaySummary? summary;
  final List<GlobalMatch> featured;
  final ValueChanged<GlobalMatch> onFeaturedTap;

  const _Header({
    required this.day,
    required this.onChanged,
    required this.summaryKey,
    required this.summary,
    required this.featured,
    required this.onFeaturedTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: AppColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, AppSizes.s16),
            child: ArenaSegmentedPill(
              segments: [
                ArenaSegment(label: l10n.globalResultsYesterday),
                ArenaSegment(label: l10n.globalResultsToday),
                ArenaSegment(label: l10n.globalResultsTomorrow),
              ],
              selectedIndex: ResultsDay.values.indexOf(day),
              onChanged: (index) {
                final selected = ResultsDay.values[index];
                if (selected != day) onChanged(selected);
              },
            ),
          ),
          if (summary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
              child: DaySummaryBar(key: summaryKey, summary: summary!),
            ),
          if (featured.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.s20),
              child: FeaturedMatchesStrip(matches: featured, onTap: onFeaturedTap),
            ),
          Container(
            height: AppSizes.sheetOverlap,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ficha do país: "País" abre a folha; com um país, a bandeira, o nome e o
/// "x" para limpar.
class _CountryChip extends StatelessWidget {
  final String country;
  final String flagUrl;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _CountryChip({
    super.key,
    required this.country,
    required this.flagUrl,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = country.isNotEmpty;
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    final foreground = selected ? AppColors.white : AppColors.primaryDark;

    return Material(
      key: const ValueKey('globalresults-country'),
      color: selected ? AppColors.primaryDark : AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primaryDark : AppColors.greyLight)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppSizes.s14, AppSizes.s10, selected ? AppSizes.s4 : AppSizes.s14, AppSizes.s10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                LeagueFlag(url: flagUrl, width: AppSizes.s18)
              else
                Icon(Icons.flag_outlined, size: AppSizes.s18, color: foreground),
              const SizedBox(width: AppSizes.s6),
              Flexible(
                child: Text(
                  selected ? countryLabel(country, portuguese: portuguese) : l10n.globalResultsCountry,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: foreground).copyWith(fontSize: AppSizes.s14),
                ),
              ),
              if (selected)
                InkWell(
                  key: const ValueKey('globalresults-country-clear'),
                  customBorder: const CircleBorder(),
                  onTap: onClear,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.s6),
                    child: Icon(Icons.close_rounded, size: AppSizes.s18, color: AppColors.white),
                  ),
                )
              else ...[
                const SizedBox(width: AppSizes.s2),
                Icon(Icons.expand_more_rounded, size: AppSizes.s18, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip "● Ao vivo (5)": liga/desliga o filtro de jogos em andamento.
class _LiveChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LiveChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.white : AppColors.danger;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.danger : AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.danger : AppColors.greyLight)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s14, vertical: AppSizes.s10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSizes.s8,
                  height: AppSizes.s8,
                  decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSizes.s6),
                Text(label, style: AppTypography.label(color: foreground).copyWith(fontSize: AppSizes.s14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
