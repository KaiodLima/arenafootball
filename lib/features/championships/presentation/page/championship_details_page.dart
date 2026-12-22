import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/bottom_banner_ad.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championship_details_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_hero_card.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_rules_launcher.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/prize_podium.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_schedule_export.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_list.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_selection_bar.dart';
import 'package:arena_soccer/features/players/presentation/player_navigation.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/champion_banner.dart';
import 'package:arena_soccer/features/share_art/domain/champion_art_data.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/close_championship_sheet.dart';
import 'package:arena_soccer/utils/components/card_menu_button.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_entry_card.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/championships/data/datasources/championships_datasource.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/team_picker_sheet.dart';

/// Detalhe do campeonato: hero escuro (banner, temporada, título e chips) que
/// recolhe ao rolar, e abas Visão geral · Times · Regulamento. O campeonato já
/// vem carregado da aba; só os times (escudos) são buscados aqui.
class ChampionshipDetailsPage extends StatefulWidget {
  final ChampionshipDTO championship;

  const ChampionshipDetailsPage({super.key, required this.championship});

  @override
  State<ChampionshipDetailsPage> createState() => _ChampionshipDetailsPageState();
}

class _ChampionshipDetailsPageState extends State<ChampionshipDetailsPage> {
  static const double _heroHeight = 300;

  /// A competição na tela (muda ao encerrar/reabrir).
  late ChampionshipDTO _championship = widget.championship;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ChampionshipDetailsCubit>(context).load(widget.championship);
  }

  /// Times da competição para o pódio, com o id da competição quando o
  /// cadastro do time não foi achado (as regras conferem o id do campeão).
  List<TeamDTO> _podiumTeams() {
    final teams = BlocProvider.of<ChampionshipDetailsCubit>(context).state;
    final ids = _championship.teamIds;
    return [
      for (var i = 0; i < teams.length; i++)
        teams[i].id.isEmpty && i < ids.length ? teams[i].copyWith(id: ids[i]) : teams[i],
    ];
  }

  Future<void> _close() async {
    final updated = await closeChampionshipFlow(context, championship: _championship, teams: _podiumTeams());
    if (updated != null && mounted) setState(() => _championship = updated);
  }

  /// Admin: Arena Fantasy deste campeonato (liga/desliga e parâmetros).
  void _openFantasy() => Navigator.pushNamed(context, AppRoutes.fantasySettingsPage, arguments: _championship);

  String get _season => _championship.season.isNotEmpty ? _championship.season : SeasonCollection.currentSeason;

  /// Editar a competição (organizador com os campos travados; admin livre) e
  /// relê ao voltar.
  Future<void> _edit(bool isAdmin) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.championshipFormPage,
      arguments: {'championship': _championship, 'organizer': !isAdmin},
    );
    if (!mounted) return;
    final updated = await BlocProvider.of<ChampionshipDetailsCubit>(context).reloadChampionship(_championship, _season);
    if (updated != null && mounted) setState(() => _championship = updated);
  }

  /// Nova partida já nesta competição (só os times inscritos).
  void _newMatch() =>
      Navigator.pushNamed(context, AppRoutes.registerMatchPage, arguments: {'championship': _championship});

  void _groups() =>
      Navigator.pushNamed(context, AppRoutes.organizerGroupsPage, arguments: {'championship': _championship});

  String _enrollError(AppLocalizations l10n, Failure failure) {
    if (failure is ErrorWithMessage) {
      return failure.code == ChampionshipsDataSource.outsideRegionCode ? l10n.organizerOutsideRegion : failure.message;
    }
    return l10n.teamsLoadError;
  }

  Future<void> _enroll() async {
    final l10n = AppLocalizations.of(context);
    final cubit = BlocProvider.of<ChampionshipDetailsCubit>(context);
    final championship = _championship;
    final candidates = await cubit.candidates(championship);
    if (!mounted) return;
    if (candidates.isLeft) {
      showSnackBar(context: context, message: _enrollError(l10n, candidates.left), isSuccess: false);
      return;
    }
    if (candidates.right.isEmpty) {
      showSnackBar(context: context, message: l10n.organizerEnrollNoCandidates, isSuccess: false);
      return;
    }
    final team = await showTeamPickerSheet(
      context,
      title: l10n.organizerEnrollTeam,
      teams: candidates.right,
      firstRegion: championship.region,
    );
    if (team == null || !mounted) return;
    final response = await cubit.setEnrollment(championship, team, enrolled: true);
    if (!mounted) return;
    response.fold(
      (failure) => showSnackBar(context: context, message: _enrollError(l10n, failure), isSuccess: false),
      (updated) {
        setState(() => _championship = updated);
        showSnackBar(context: context, message: l10n.organizerEnrolled(team.name, updated.title));
      },
    );
  }

  Future<void> _remove(TeamDTO team) async {
    final l10n = AppLocalizations.of(context);
    final cubit = BlocProvider.of<ChampionshipDetailsCubit>(context);
    final championship = _championship;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.organizerRemoveTeamTitle(team.name),
      message: l10n.organizerRemoveTeamMessage(championship.title),
      confirmLabel: l10n.organizerRemoveTeam,
      icon: Icons.person_remove_alt_1_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (!confirmed || !mounted) return;
    final response = await cubit.setEnrollment(championship, team, enrolled: false);
    if (!mounted) return;
    response.fold(
      (failure) => showSnackBar(context: context, message: _enrollError(l10n, failure), isSuccess: false),
      (updated) {
        setState(() => _championship = updated);
        showSnackBar(context: context, message: l10n.organizerRemoved(team.name));
      },
    );
  }

  Future<void> _reopen() async {
    final updated = await reopenChampionshipFlow(context, championship: _championship);
    if (updated != null && mounted) setState(() => _championship = updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final championship = _championship;
    final session = context.watch<SessionCubit>().state;
    final uid = session.user?.id ?? '';
    // Admin ou o organizador da competição.
    final canManage = session.isAdmin || (uid.isNotEmpty && championship.organizerId == uid);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: const BottomBannerAd(),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: _heroHeight,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              surfaceTintColor: AppColors.transparent,
              // O título só aparece na barra quando o hero recolhe.
              title: AnimatedOpacity(
                opacity: innerBoxIsScrolled ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  championship.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18),
                ),
              ),
              actions: [
                if (canManage)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSizes.s8),
                    child: CardMenuButton(
                      key: const ValueKey('championship-manage'),
                      actions: [
                        CardMenuAction(
                          icon: Icons.edit_note_rounded,
                          label: l10n.organizerEditChampionship,
                          onSelected: () => _edit(session.isAdmin),
                        ),
                        if (championship.isOpen)
                          CardMenuAction(
                            icon: Icons.flag_rounded,
                            label: l10n.championshipClose,
                            onSelected: _close,
                          )
                        else
                          CardMenuAction(
                            icon: Icons.lock_open_rounded,
                            label: l10n.championshipReopen,
                            onSelected: _reopen,
                          ),
                        if (session.isAdmin)
                          CardMenuAction(
                            icon: Icons.stadium_rounded,
                            label: l10n.fantasyTitle,
                            onSelected: _openFantasy,
                          ),
                      ],
                    ),
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: _Hero(championship: championship),
              ),
              bottom: TabBar(
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.whiteSoft,
                dividerColor: AppColors.transparent,
                labelStyle: AppTypography.label().copyWith(fontSize: AppSizes.s14),
                tabs: [
                  Tab(text: l10n.championshipTabOverview),
                  Tab(text: l10n.championshipTabMatches),
                  Tab(text: l10n.championshipTabTeams),
                  Tab(text: l10n.championshipTabRules),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _OverviewTab(championship: championship, onGroups: canManage ? _groups : null),
              _MatchesTab(
                championship: championship,
                onNewMatch: canManage && championship.isOpen ? _newMatch : null,
                canSelect: canManage,
              ),
              _TeamsTab(
                championship: championship,
                onEnroll: canManage && championship.isOpen ? _enroll : null,
                onRemove: canManage && championship.isOpen ? _remove : null,
              ),
              _RulesTab(championship: championship),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final ChampionshipDTO championship;

  const _Hero({required this.championship});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ChampionshipHeroBackdrop(imageUrl: championship.imageUrl),
        Positioned(
          left: AppSizes.s16,
          right: AppSizes.s16,
          // Acima da TabBar.
          bottom: kTextTabBarHeight + AppSizes.s16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ChampionshipSeasonBadge(season: championship.season, closed: championship.closed),
              const SizedBox(height: AppSizes.s8),
              Text(
                championship.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(color: AppColors.white).copyWith(fontSize: AppSizes.s24),
              ),
              const SizedBox(height: AppSizes.s10),
              Wrap(spacing: AppSizes.s6, runSpacing: AppSizes.s6, children: championshipInfoChips(l10n, championship)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cartão branco com borda leve, base das seções das abas.
class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(AppSizes.s16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s20, AppSizes.s4, AppSizes.s10),
      child: Text(text, style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final ChampionshipDTO championship;

  /// Quem gerencia: "Formar grupos".
  final VoidCallback? onGroups;

  const _OverviewTab({required this.championship, this.onGroups});

  String get _season => championship.season.isNotEmpty ? championship.season : SeasonCollection.currentSeason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = championship;
    final hasPodium = [c.firstPrize, c.secondPrize, c.thirdPrize].any((p) => p.trim().isNotEmpty);
    final individual = [
      (Icons.sports_soccer_rounded, l10n.championshipFormPrizeTopScorer, c.topScorerPrize),
      (Icons.sports_handball_rounded, l10n.championshipFormPrizeGoalkeeper, c.goalkeeperPrize),
    ].where((p) => p.$3.trim().isNotEmpty).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, safeBottom(context, AppSizes.s32)),
      children: [
        if (c.closed && c.champion != null) ...[
          const SizedBox(height: AppSizes.s16),
          ChampionBanner(
            champion: c.champion!,
            runnerUp: c.runnerUp,
            onShare: () => Navigator.pushNamed(context, AppRoutes.championArtPage,
                arguments: {'data': ChampionArtData.ofChampionship(c)}),
          ),
        ],
        // Arena Fantasy ativo: atalho para montar o time.
        FantasyEntryCard(championship: c),
        if (hasPodium || individual.isNotEmpty) ...[
          _SectionTitle(l10n.championshipFormSectionPrizes),
          if (hasPodium)
            _Card(
              padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s16, AppSizes.s12, 0),
              child: PrizePodium(
                first: c.firstPrize,
                second: c.secondPrize,
                third: c.thirdPrize,
                labels: [l10n.championshipFormPrize1, l10n.championshipFormPrize2, l10n.championshipFormPrize3],
              ),
            ),
          if (individual.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < individual.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSizes.s10),
                  Expanded(
                    child: _Card(
                      padding: const EdgeInsets.all(AppSizes.s12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSizes.s8),
                            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                            child: Icon(individual[i].$1, color: AppColors.primaryDark, size: AppSizes.s18),
                          ),
                          const SizedBox(width: AppSizes.s8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  individual[i].$2,
                                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                                ),
                                Text(
                                  individual[i].$3,
                                  style: AppTypography.body().copyWith(
                                    fontSize: AppSizes.s14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
        if (c.description.trim().isNotEmpty) ...[
          _SectionTitle(l10n.championshipAbout),
          _Card(child: Text(c.description, style: AppTypography.body().copyWith(fontSize: AppSizes.s14, height: 1.4))),
        ],
        const SizedBox(height: AppSizes.s20),
        _ActionCard(
          icon: Icons.table_chart_rounded,
          title: l10n.championshipGroupsAndStandings,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.groupsPage,
            arguments: {'region': c.region, 'season': _season, 'championshipId': c.championshipId},
          ),
        ),
        if (onGroups != null) ...[
          const SizedBox(height: AppSizes.s10),
          _ActionCard(
            key: const Key('championship-form-groups'),
            icon: Icons.grid_view_rounded,
            title: l10n.organizerFormGroups,
            onTap: onGroups!,
          ),
        ],
        const SizedBox(height: AppSizes.s10),
        _ActionCard(
          icon: Icons.sports_soccer_rounded,
          title: l10n.statsShortcut,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.statsRankingPage,
            arguments: {
              'type': StatsRankingType.goals,
              'region': c.region,
              'season': _season,
              'championshipId': c.championshipId,
            },
          ),
        ),
      ],
    );
  }
}

/// Todos os jogos da competição, agrupados por data (a mesma lista de
/// "Todos os jogos" da aba Tabelas). Só começa a ouvir as partidas quando a
/// aba é aberta.
class _MatchesTab extends StatefulWidget {
  final ChampionshipDTO championship;

  /// Quem gerencia, com a competição aberta: "Nova partida".
  final VoidCallback? onNewMatch;

  /// Quem gerencia: o ícone "Selecionar" ("Editar várias").
  final bool canSelect;

  const _MatchesTab({required this.championship, this.onNewMatch, this.canSelect = false});

  @override
  State<_MatchesTab> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<_MatchesTab> {
  String get _season =>
      widget.championship.season.isNotEmpty ? widget.championship.season : SeasonCollection.currentSeason;

  /// Modo seleção da lista ("Editar várias").
  final _selection = MatchSelectionController();

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Já ouvindo (voltou à aba): o cubit ignora o pedido repetido.
    BlocProvider.of<MatchesCubit>(context).watch(
      championshipId: widget.championship.championshipId,
      filter: MatchesFilter.all,
      region: widget.championship.region,
      season: _season,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = _list(l10n);
    final onNewMatch = widget.onNewMatch;
    if (onNewMatch == null) return list;
    // Quem gerencia: "Nova partida" fixo no alto (também com a lista vazia).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, 0),
          child: OutlinedButton.icon(
            key: const Key('championship-new-match'),
            onPressed: onNewMatch,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: Text(l10n.organizerNewMatch),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.primaryDark),
              minimumSize: const Size.fromHeight(AppSizes.s44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.fieldRadius)),
            ),
          ),
        ),
        Expanded(child: list),
      ],
    );
  }

  Widget _list(AppLocalizations l10n) {
    return MatchesList(
      season: _season,
      groupByDate: true,
      selection: _selection,
      header: BlocSelector<MatchesCubit, MatchesState, int>(
        selector: (state) => state is LoadingMatchesState ? -1 : state.visibleMatches.length,
        builder: (context, count) => count <= 0
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                child: Row(
                  children: [
                    const Icon(Icons.sports_soccer_rounded, size: AppSizes.s16, color: AppColors.primaryDark),
                    const SizedBox(width: AppSizes.s6),
                    Text(
                      l10n.groupsGamesCount(count),
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                    ),
                    const Spacer(),
                    // Todos: a tabela de jogos em PDF (as partidas já carregadas).
                    IconButton(
                      key: const ValueKey('championship-matches-export'),
                      tooltip: l10n.matchScheduleExportAction,
                      visualDensity: VisualDensity.compact,
                      color: AppColors.primaryDark,
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      onPressed: () {
                        final state = BlocProvider.of<MatchesCubit>(context).state;
                        showMatchScheduleExport(
                          context,
                          matches: state.visibleMatches,
                          season: _season,
                          region: widget.championship.region,
                          championshipId: widget.championship.championshipId,
                          championshipTitle: widget.championship.title,
                          logoUrl: widget.championship.artLogoUrls.firstOrNull ?? '',
                          teamFilter: state.teamFilter,
                          crests: matchScheduleCrests(state),
                        );
                      },
                    ),
                    // Quem gerencia: "Selecionar" entra no modo seleção sem segurar.
                    if (widget.canSelect)
                      ListenableBuilder(
                        listenable: _selection,
                        builder: (context, _) => _selection.active
                            ? const SizedBox.shrink()
                            : IconButton(
                                key: const ValueKey('championship-matches-select'),
                                tooltip: l10n.matchesSelectAction,
                                visualDensity: VisualDensity.compact,
                                color: AppColors.primaryDark,
                                icon: const Icon(Icons.checklist_rounded),
                                onPressed: _selection.start,
                              ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({super.key, required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: AppColors.greyLight)),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s14),
          child: Row(
            children: [
              Container(
                width: AppSizes.s40,
                height: AppSizes.s40,
                decoration:
                    BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppSizes.s12)),
                child: Icon(icon, color: AppColors.primaryDark),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Text(title, style: AppTypography.body().copyWith(fontWeight: FontWeight.w700)),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamsTab extends StatelessWidget {
  final ChampionshipDTO championship;

  /// Quem gerencia, com a competição aberta: inscrever e tirar time.
  final VoidCallback? onEnroll;
  final ValueChanged<TeamDTO>? onRemove;

  const _TeamsTab({required this.championship, this.onEnroll, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enroll = onEnroll;
    if (championship.teams.isEmpty && enroll == null) {
      return ArenaEmptyState(message: l10n.championshipTeamsEmpty, icon: Icons.shield_outlined);
    }
    return BlocBuilder<ChampionshipDetailsCubit, List<TeamDTO>>(
      builder: (context, teams) {
        final shown = championship.teams.isEmpty ? const <TeamDTO>[] : teams;
        final extra = enroll == null ? 0 : 1;
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s32)),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSizes.s10,
            crossAxisSpacing: AppSizes.s10,
            childAspectRatio: 0.85,
          ),
          itemCount: shown.length + extra,
          itemBuilder: (context, index) {
            if (enroll != null && index == 0) return _EnrollCard(onTap: enroll);
            final team = shown[index - extra];
            return _TeamCard(
              team: team,
              championshipId: championship.championshipId,
              onRemove: onRemove == null ? null : () => onRemove!(team),
            );
          },
        );
      },
    );
  }
}

/// Primeiro cartão da grade de quem gerencia: "Inscrever time".
class _EnrollCard extends StatelessWidget {
  final VoidCallback onTap;

  const _EnrollCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSizes.fieldRadius);
    return Material(
      key: const Key('championship-enroll-team'),
      color: AppColors.primarySoft,
      shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: AppColors.primary)),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.group_add_rounded, color: AppColors.primaryDark, size: AppSizes.s36),
              const SizedBox(height: AppSizes.s8),
              Text(
                l10n.organizerEnrollTeam,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Escudo + nome; tocar abre o elenco (quando o time foi encontrado).
class _TeamCard extends StatelessWidget {
  final TeamDTO team;

  /// Abre o elenco já na sublista desta competição.
  final int championshipId;

  /// Quem gerencia: ⋮ com "Tirar do campeonato".
  final VoidCallback? onRemove;

  const _TeamCard({required this.team, required this.championshipId, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final found = team.id.isNotEmpty;
    final radius = BorderRadius.circular(AppSizes.fieldRadius);
    final card = Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: AppColors.greyLight)),
      child: InkWell(
        borderRadius: radius,
        onTap: found ? () => openTeamRoster(context, {'team': team, 'championshipId': championshipId}) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TeamCrest(imageUrl: team.imageUrl, size: AppSizes.s56),
              const SizedBox(height: AppSizes.s8),
              Text(
                team.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body().copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w600, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
    final remove = onRemove;
    if (remove == null) return card;
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        Positioned.fill(child: card),
        Positioned(
          top: 0,
          right: 0,
          child: CardMenuButton(
            key: Key('championship-team-menu-${team.name}'),
            actions: [
              CardMenuAction(
                icon: Icons.person_remove_alt_1_rounded,
                label: l10n.organizerRemoveTeam,
                onSelected: remove,
                destructive: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RulesTab extends StatelessWidget {
  final ChampionshipDTO championship;

  const _RulesTab({required this.championship});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPdf = championship.rulesUrl.isNotEmpty;
    final summary = championship.rules.trim();
    if (!hasPdf && summary.isEmpty) {
      return ArenaEmptyState(message: l10n.championshipRulesEmpty, icon: Icons.description_outlined);
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s32)),
      children: [
        if (hasPdf)
          _Card(
            padding: const EdgeInsets.all(AppSizes.s20),
            child: Column(
              children: [
                Container(
                  width: AppSizes.s64,
                  height: AppSizes.s64,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.s20),
                  ),
                  child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.danger, size: AppSizes.s36),
                ),
                const SizedBox(height: AppSizes.s12),
                Text(l10n.championshipTabRules, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                if (championship.rulesFileName.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.s4),
                  Text(
                    championship.rulesFileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                  ),
                ],
                const SizedBox(height: AppSizes.s16),
                ArenaButton.primary(
                  title: l10n.championshipRulesOpen,
                  function: () => openChampionshipRules(context, championship),
                ),
              ],
            ),
          ),
        if (summary.isNotEmpty) ...[
          if (hasPdf) const SizedBox(height: AppSizes.s12),
          _Card(child: Text(summary, style: AppTypography.body().copyWith(fontSize: AppSizes.s14, height: 1.45))),
        ],
      ],
    );
  }
}
