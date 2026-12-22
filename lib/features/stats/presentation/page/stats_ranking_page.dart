import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/bottom_banner_ad.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_picker.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/page_title_bar.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/stats/domain/ranking_entry.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/features/stats/presentation/bloc/stats_ranking_cubit.dart';
import 'package:arena_soccer/features/stats/presentation/bloc/stats_ranking_state.dart';
import 'package:arena_soccer/features/stats/presentation/widgets/ranking_list.dart';
import 'package:arena_soccer/features/stats/presentation/widgets/ranking_podium.dart';
import 'package:arena_soccer/features/stats/presentation/widgets/ranking_type_switch.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';

/// Ranking de artilharia ou de assistências: pódio dos 3 primeiros no topo
/// escuro e os demais num card. [type] é o quesito inicial; o seletor troca
/// na própria tela. Sem [region]/[season], usa a região e a temporada
/// selecionadas no [RegionCubit].
class StatsRankingPage extends StatefulWidget {
  final StatsRankingType type;
  final String? region;
  final String? season;

  /// Abre já no ranking da competição (nula = geral).
  final int? championshipId;

  const StatsRankingPage({super.key, required this.type, this.region, this.season, this.championshipId});

  @override
  State<StatsRankingPage> createState() => _StatsRankingPageState();
}

class _StatsRankingPageState extends State<StatsRankingPage> {
  late final String _region;
  late final String _season;

  @override
  void initState() {
    super.initState();
    final selected = BlocProvider.of<RegionCubit>(context).state;
    _region = widget.region ?? selected.selectedRegion;
    _season = widget.season ?? selected.selectedSeason;
    BlocProvider.of<StatsRankingCubit>(context)
        .open(type: widget.type, region: _region, season: _season, championshipId: widget.championshipId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<SessionCubit>().state.user;
    bool isFavorite(RankingEntry entry) => user?.isFavorite(id: entry.player.teamId, name: entry.player.team) ?? false;

    return BlocBuilder<StatsRankingCubit, StatsRankingState>(
      builder: (context, state) {
        final isGoals = state.type == StatsRankingType.goals;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PageTitleBar(
            title: isGoals ? l10n.matchesTopScorers : l10n.matchesAssists,
            subtitle: l10n.groupsSubtitle(_region, _season),
            actions: [
              IconButton(
                key: const Key('stats-share-art'),
                tooltip: l10n.statsArtAction,
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: state is LoadingStatsRankingState || !state.entries.any((e) => e.value > 0)
                    ? null
                    : () => _openArt(state),
              ),
            ],
          ),
          bottomNavigationBar: const BottomBannerAd(),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(
                  state: state,
                  isFavorite: isFavorite,
                  onTypeChanged: BlocProvider.of<StatsRankingCubit>(context).setType,
                  onChampionshipChanged: BlocProvider.of<StatsRankingCubit>(context).setChampionship,
                ),
              ),
              ..._body(state, l10n, isGoals, isFavorite),
            ],
          ),
        );
      },
    );
  }

  /// Arte do ranking que está na tela (sem leitura nova).
  void _openArt(StatsRankingState state) {
    final championship = state.championships.where((c) => c.championshipId == state.championshipId).firstOrNull;
    Navigator.of(context).pushNamed(
      AppRoutes.statsArtPage,
      arguments: StatsArtArgs(
        type: state.type,
        region: _region,
        season: _season,
        entries: state.entries,
        crests: state.crests,
        championship: championship?.title ?? '',
        logoUrls: championship?.artLogoUrls ?? const [],
      ),
    );
  }

  List<Widget> _body(
    StatsRankingState state,
    AppLocalizations l10n,
    bool isGoals,
    bool Function(RankingEntry) isFavorite,
  ) {
    Widget fill(Widget child) => SliverFillRemaining(hasScrollBody: false, child: child);

    if (state is LoadingStatsRankingState && state.entries.isEmpty) {
      return [fill(const Center(child: CircularProgressIndicator(color: AppColors.primary)))];
    }
    if (state is ErrorStatsRankingState && state.entries.isEmpty) {
      return [fill(ArenaEmptyState.error(message: l10n.statsLoadError))];
    }
    if (state.entries.isEmpty) {
      return [
        fill(ArenaEmptyState(
          message: isGoals ? l10n.statsEmptyGoals : l10n.statsEmptyAssists,
          icon: isGoals ? Icons.sports_soccer_rounded : Icons.assistant_rounded,
        )),
      ];
    }
    final rest = state.rest;
    if (rest.isEmpty) return const [SliverToBoxAdapter(child: SizedBox(height: AppSizes.s24))];
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, safeBottom(context, AppSizes.s24)),
        sliver: SliverToBoxAdapter(
          child: RankingList(entries: rest, type: state.type, crestOf: state.crestOf, isFavorite: isFavorite),
        ),
      ),
    ];
  }
}

/// Topo escuro: seletor de quesito, pódio e a borda arredondada da folha
/// clara que vem embaixo.
class _Header extends StatelessWidget {
  final StatsRankingState state;
  final bool Function(RankingEntry) isFavorite;
  final ValueChanged<StatsRankingType> onTypeChanged;
  final ValueChanged<int?> onChampionshipChanged;

  const _Header({
    required this.state,
    required this.isFavorite,
    required this.onTypeChanged,
    required this.onChampionshipChanged,
  });

  @override
  Widget build(BuildContext context) {
    final podium = state.podium;

    return ColoredBox(
      color: AppColors.primaryDark,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, AppSizes.s20),
            child: RankingTypeSwitch(selected: state.type, onChanged: onTypeChanged),
          ),
          // Geral ou uma competição da região: campo que abre a lista com busca.
          if (state.championships.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
              child: Builder(builder: (context) {
                final l10n = AppLocalizations.of(context);
                final selected = state.championships.where((c) => c.championshipId == state.championshipId).firstOrNull;
                return ChampionshipSelectTile(
                  label: l10n.matchesChampionshipFilter,
                  championship: selected,
                  noneLabel: l10n.statsGeneral,
                  noneIcon: Icons.leaderboard_rounded,
                  onTap: () async {
                    final picked = await showChampionshipPickerSheet(
                      context,
                      championships: state.championships,
                      selectedId: state.championshipId,
                      noneLabel: l10n.statsGeneral,
                      noneIcon: Icons.leaderboard_rounded,
                    );
                    if (picked != null) onChampionshipChanged(picked.id);
                  },
                );
              }),
            ),
          if (podium.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: RankingPodium(podium: podium, type: state.type, crestOf: state.crestOf, isFavorite: isFavorite),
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
