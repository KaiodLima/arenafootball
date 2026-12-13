import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/championship_order.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_state.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_hero_card.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_list_row.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_rules_launcher.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/utils/components/section_header.dart';
import 'package:arena_soccer/utils/components/shortcut_tile.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

/// Aba de campeonatos da home: os campeonatos da temporada num carrossel de
/// destaque (com atalhos para grupos, artilharia e regulamento do que está na
/// tela) e os anteriores da região numa lista compacta. A home recria a aba (key) quando a região muda.
/// O [ChampionshipsCubit] é o da home (compartilhado com a aba de tabelas):
/// voltar à aba na mesma região não reabre a consulta.
///
/// Com [championships] (modo organizador: os campeonatos da conta), mostra
/// essa lista e não consulta a região.
class ChampionshipsTab extends StatefulWidget {
  final List<ChampionshipDTO>? championships;

  const ChampionshipsTab({super.key, this.championships});

  @override
  State<ChampionshipsTab> createState() => _ChampionshipsTabState();
}

class _ChampionshipsTabState extends State<ChampionshipsTab> {
  @override
  void initState() {
    super.initState();
    if (widget.championships != null) return;
    final region = BlocProvider.of<RegionCubit>(context).state.selectedRegion;
    BlocProvider.of<ChampionshipsCubit>(context).watch(region: region);
  }

  @override
  Widget build(BuildContext context) => _ChampionshipsList(fixed: widget.championships);
}

class _ChampionshipsList extends StatefulWidget {
  /// Lista dada (modo organizador); nula = a do [ChampionshipsCubit].
  final List<ChampionshipDTO>? fixed;

  const _ChampionshipsList({this.fixed});

  @override
  State<_ChampionshipsList> createState() => _ChampionshipsListState();
}

class _ChampionshipsListState extends State<_ChampionshipsList> {
  final _pageController = PageController();
  int _page = 0;
  final _heroKey = GlobalKey();
  final _shortcutsKey = GlobalKey();
  bool _tourRequested = false;

  /// Tour da aba na 1ª visita (com o campeonato na tela).
  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      sl<TourService>().show(
          context,
          TourIds.championships,
          () => [
                TourStep(
                    target: _heroKey,
                    icon: Icons.emoji_events_rounded,
                    title: l10n.tourChampionshipsTitle,
                    body: l10n.tourChampionshipsBody),
                TourStep(
                    target: _shortcutsKey,
                    icon: Icons.apps_rounded,
                    title: l10n.tourChampionshipsShortcutsTitle,
                    body: l10n.tourChampionshipsShortcutsBody),
              ]);
    });
  }

  /// Ordem do carrossel da última montagem: mudou (ex.: uma competição
  /// encerrou) = volta para a 1ª página, para não ficar presa no índice.
  String _order = '';

  void _resetPageIfOrderChanged(List<ChampionshipDTO> featured) {
    final order = featured.map((c) => c.id).join('|');
    if (order == _order) return;
    final first = _order.isEmpty;
    _order = order;
    if (first || _page == 0) return;
    _page = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) _pageController.jumpToPage(0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openDetails(ChampionshipDTO championship) => Navigator.pushNamed(
        context,
        AppRoutes.championshipDetailsPage,
        arguments: {'championship': championship},
      );

  /// "Puxar para atualizar": reabre a consulta dos campeonatos (no modo
  /// organizador, os dele).
  Future<void> _refresh() => widget.fixed != null
      ? BlocProvider.of<OrganizerModeCubit>(context).refresh()
      : BlocProvider.of<ChampionshipsCubit>(context).refresh();

  @override
  Widget build(BuildContext context) => ArenaRefresh(onRefresh: _refresh, child: _body(context));

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fixed = widget.fixed;
    if (fixed != null) {
      // Modo organizador: em destaque, os da temporada atual.
      if (fixed.isEmpty) {
        return RefreshableFill(
          child: ArenaEmptyState(message: l10n.organizerNoChampionships, icon: Icons.emoji_events_outlined),
        );
      }
      return _content(fixed, SeasonCollection.currentSeason, l10n);
    }
    final selectedSeason = BlocProvider.of<RegionCubit>(context).state.selectedSeason;

    return BlocBuilder<ChampionshipsCubit, ChampionshipsState>(
      builder: (context, state) {
        if (state is LoadingChampionshipsState && state.championships.isEmpty) {
          return RefreshableFill(
            child: Center(child: CircularProgressIndicator(color: ArenaPalette.of(context).primary)),
          );
        }
        if (state is ErrorChampionshipsState && state.championships.isEmpty) {
          return RefreshableFill(child: ArenaEmptyState.error(message: l10n.championshipsLoadError));
        }
        if (state.championships.isEmpty) {
          return RefreshableFill(
            child: ArenaEmptyState(message: l10n.championshipsEmpty, icon: Icons.emoji_events_outlined),
          );
        }
        return _content(state.championships, selectedSeason, l10n);
      },
    );
  }

  Widget _content(List<ChampionshipDTO> championships, String selectedSeason, AppLocalizations l10n) {
    // Destaque: todos os da temporada escolhida num carrossel, os em andamento
    // primeiro e os encerrados no fim; sem nenhum, o mais recente. O resto em "Anteriores".
    final sorted = [...championships]..sort((a, b) => b.season.compareTo(a.season));
    final featured = featuredChampionships(championships, selectedSeason);
    final featuredIds = featured.map((c) => c.id).toSet();
    _resetPageIfOrderChanged(featured);
    final previous = sorted.where((c) => !featuredIds.contains(c.id)).toList();
    final current = featured[_page.clamp(0, featured.length - 1)];
    _requestTour();

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, AppSizes.s100),
      children: [
        LayoutBuilder(
          key: _heroKey,
          builder: (context, constraints) => SizedBox(
            // Mesma proporção do card (4:3).
            height: constraints.maxWidth * 3 / 4,
            child: PageView.builder(
              controller: _pageController,
              itemCount: featured.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.symmetric(horizontal: featured.length > 1 ? AppSizes.s4 : 0),
                child: ChampionshipHeroCard(
                  championship: featured[index],
                  onTap: () => _openDetails(featured[index]),
                ),
              ),
            ),
          ),
        ),
        if (featured.length > 1) ...[
          const SizedBox(height: AppSizes.s10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < featured.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                  width: i == _page ? AppSizes.s20 : AppSizes.s8,
                  height: AppSizes.s8,
                  decoration: BoxDecoration(
                    color: i == _page ? ArenaPalette.of(context).primary : AppColors.greyLight,
                    borderRadius: BorderRadius.circular(AppSizes.s4),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSizes.s16),
        KeyedSubtree(key: _shortcutsKey, child: _Shortcuts(championship: current)),
        if (previous.isNotEmpty) ...[
          const SizedBox(height: AppSizes.s20),
          SectionHeader(title: l10n.championshipsPrevious),
          for (final championship in previous)
            ChampionshipListRow(championship: championship, onTap: () => _openDetails(championship)),
        ],
      ],
    );
  }
}

/// Grupos, artilharia e (se houver) o regulamento do campeonato em destaque.
class _Shortcuts extends StatelessWidget {
  final ChampionshipDTO championship;

  const _Shortcuts({required this.championship});

  String get _season => championship.season.isNotEmpty ? championship.season : SeasonCollection.currentSeason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShortcutTile(
          title: l10n.matchesGroups,
          icon: Icons.groups_rounded,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.groupsPage,
            arguments: {
              'region': championship.region,
              'season': _season,
              'championshipId': championship.championshipId
            },
          ),
        ),
        ShortcutTile(
          title: l10n.statsShortcut,
          icon: Icons.sports_soccer_rounded,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.statsRankingPage,
            arguments: {'type': StatsRankingType.goals, 'region': championship.region, 'season': _season},
          ),
        ),
        if (championship.rulesUrl.isNotEmpty)
          ShortcutTile(
            title: l10n.championshipTabRules,
            icon: Icons.picture_as_pdf_rounded,
            onTap: () => openChampionshipRules(context, championship),
          ),
      ],
    );
  }
}
