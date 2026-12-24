import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/athlete_showcase_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/page/athlete_showcase_edit_page.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/athlete_profile_header.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_tab.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/titles_tab.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/players/presentation/player_match_stats.dart';
import 'package:arena_soccer/features/players/presentation/widgets/recent_matches_chart.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/core/utils/relative_time.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_profile_cubit.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_profile_state.dart';
import 'package:arena_soccer/features/players/presentation/player_navigation.dart';
import 'package:arena_soccer/features/players/presentation/widgets/athlete_share_card.dart';
import 'package:arena_soccer/features/players/presentation/widgets/count_stepper.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_photo_dialog.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_cubit.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/booking_icon.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_hero_background.dart';
import 'package:arena_soccer/utils/components/share_image_frame.dart';
import 'package:arena_soccer/utils/components/share_image_sheet.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/features/players/presentation/widgets/link_player_sheet.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/domain/player_claim_args.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';

/// Tela do atleta: foto, nome e time no topo; gols e assistências com a
/// posição nos rankings da região; os cards de gol em que participou. O
/// admin edita foto, nome e números (grava na hora).
class PlayerProfilePage extends StatefulWidget {
  final String playerId;

  /// Temporada dos jogadores (nulo = a corrente).
  final String? season;

  /// Mostrado no topo enquanto o jogador carrega.
  final String? name;

  /// Já conhecido (ex.: vindo do elenco): aparece na hora.
  final PlayerDTO? initial;

  /// Abre o seletor de foto assim que o próprio atleta carregar ("Trocar
  /// foto" do pedido aprovado).
  final bool openPhotoPicker;

  /// Embutida na aba Perfil da home: sem Scaffold nem AppBar (o cabeçalho da
  /// home fica em cima); compartilhar e vincular vão para a capa.
  final bool embedded;

  /// Faixa opcional acima do cabeçalho do atleta (a conta, na aba Perfil).
  final Widget? top;

  const PlayerProfilePage({
    super.key,
    required this.playerId,
    this.season,
    this.name,
    this.initial,
    this.openPhotoPicker = false,
    this.embedded = false,
    this.top,
  });

  @override
  State<PlayerProfilePage> createState() => _PlayerProfilePageState();
}

class _PlayerProfilePageState extends State<PlayerProfilePage> {
  late final _cubit = BlocProvider.of<PlayerProfileCubit>(context);

  /// O seletor pedido pela rota já abriu (só uma vez).
  bool _pickerOpened = false;

  final _tourClaim = GlobalKey();
  bool _tourRequested = false;

  late final _showcase = BlocProvider.of<AthleteShowcaseCubit>(context);
  final _tourShowcase = GlobalKey();
  bool _showcaseTourRequested = false;

  /// Vitrine pela conta do atleta e títulos pelo que a tela já carregou.
  void _syncShowcase(PlayerProfileState state) {
    final player = state.player;
    if (player == null) return;
    _showcase.follow(player.userId);
    _showcase.loadTitles(
      player: player,
      season: widget.season ?? SeasonCollection.currentSeason,
      history: state.history,
      awards: state.awards.length,
    );
  }

  /// Tour da vitrine: só para o dono, uma vez.
  void _requestShowcaseTour(AppLocalizations l10n) {
    if (_showcaseTourRequested) return;
    _showcaseTourRequested = true;
    TourService.request(
      context,
      TourIds.athleteShowcase,
      () => [
        TourStep(
          target: _tourShowcase,
          icon: Icons.auto_awesome_rounded,
          title: l10n.tourShowcaseTitle,
          body: l10n.tourShowcaseBody,
        ),
      ],
    );
  }

  /// "Editar vitrine": o dono edita tudo; o admin, sem enviar fotos.
  void _editShowcase(PlayerDTO player, {required bool owner}) {
    Navigator.pushNamed(
      context,
      AppRoutes.athleteShowcaseEditPage,
      arguments: ShowcaseEditArgs(
        showcase: _showcase.state.showcase ?? ShowcaseDTO(userId: player.userId),
        asAdmin: !owner,
      ),
    );
  }

  /// Tour do "É você?": só quando o cartão aparece (sem ele, não gasta o tour).
  void _requestTour(AppLocalizations l10n) {
    if (_tourRequested) return;
    _tourRequested = true;
    TourService.request(
      context,
      TourIds.playerClaim,
      () => [
        TourStep(
          target: _tourClaim,
          icon: Icons.person_search_rounded,
          title: l10n.tourPlayerClaimTitle,
          body: l10n.tourPlayerClaimBody,
        ),
      ],
    );
  }

  /// O próprio atleta troca a foto: escolhe, confirma e grava só a foto.
  Future<void> _pickOwnPhoto(AppLocalizations l10n) async {
    if (_cubit.state.saving) return;
    final file = await PlayerPhotoDialog.show(context, player: _cubit.state.player);
    if (file == null || !mounted) return;
    await _cubit.changeOwnPhoto(file);
    if (!mounted || _cubit.state is ErrorPlayerProfileState) return;
    showSnackBar(context: context, message: l10n.playerPhotoUpdated);
  }

  @override
  void initState() {
    super.initState();
    _cubit.watch(
      playerId: widget.playerId,
      season: widget.season,
      initial: widget.initial,
      seasons: BlocProvider.of<RegionCubit>(context).state.seasons,
    );
    _syncShowcase(_cubit.state);
  }

  /// Card do atleta com as estatísticas (o texto vira a legenda).
  void _share(PlayerProfileState state, AppLocalizations l10n) {
    final player = state.player;
    if (player == null) return;
    final slug = player.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    showShareImageSheet(
      context,
      title: l10n.athleteShareTitle,
      fileName: 'atleta_$slug',
      preview: ShareImageFrame(
        date: DateTime.now(),
        card: AthleteShareCard(
          player: player,
          // Time só se o jogador ainda está nele.
          team: player.team.isEmpty ? null : state.team,
          season: widget.season ?? BlocProvider.of<RegionCubit>(context).state.selectedSeason,
          goalsRank: state.goalsRank,
          assistsRank: state.assistsRank,
          // Gols + assistências (os números do card), com ou sem card no feed.
          participations: player.goalParticipations,
        ),
      ),
      shareText: '${l10n.athleteShareText(player.name, player.team, player.goals, player.assists)}\n'
          '${athleteLink(widget.season ?? SeasonCollection.currentSeason, player.id)}',
    );
  }

  /// "Sou eu": abre o "Sou jogador" com este atleta já marcado.
  void _claim(PlayerProfileState state) {
    final player = state.player!;
    final enrollment = player.enrollments
        .where((e) => sameTeam(idA: e.teamId, nameA: e.team, idB: player.teamId, nameB: player.team))
        .firstOrNull;
    final region = state.team?.region ?? '';
    Navigator.pushNamed(
      context,
      AppRoutes.playerRequestPage,
      arguments: PlayerClaimArgs(
        playerId: player.id,
        team: player.team,
        teamId: player.teamId,
        region: region.isNotEmpty ? region : BlocProvider.of<RegionCubit>(context).state.selectedRegion,
        championshipId: enrollment?.championshipId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final isAdmin = session.isAdmin;
    final uid = session.user?.id ?? '';
    final ownedTeam = context.watch<OwnedTeamCubit>().state;
    final myPlayer = context.watch<MyPlayerCubit>().state;

    return BlocListener<PlayerProfileCubit, PlayerProfileState>(
      listenWhen: (previous, current) =>
          previous.player != current.player || previous.history != current.history || previous.awards != current.awards,
      listener: (_, state) => _syncShowcase(state),
      child: BlocConsumer<PlayerProfileCubit, PlayerProfileState>(
        listenWhen: (_, current) =>
            (current is ErrorPlayerProfileState && current.player != null) ||
            current is DeletedPlayerProfileState ||
            current is RemovedFromSquadPlayerProfileState ||
            current is EnrollmentRemovedPlayerProfileState,
        listener: (context, state) {
          if (state is EnrollmentRemovedPlayerProfileState) {
            showSnackBar(context: context, message: l10n.athleteEnrollmentRemoved(state.name));
            return;
          }
          if (state is RemovedFromSquadPlayerProfileState) {
            showSnackBar(context: context, message: l10n.athleteRemoved(state.name, state.teamName));
            return;
          }
          if (state is DeletedPlayerProfileState) {
            showSnackBar(context: context, message: l10n.athleteDeleted(state.name, state.teamName));
            Navigator.pop(context);
            return;
          }
          showSnackBar(context: context, message: (state as ErrorPlayerProfileState).errorMessage, isSuccess: false);
        },
        builder: (context, state) {
          final player = state.player;
          final editor = player != null &&
              (isAdmin ||
                  ownedTeam.owns(id: player.teamId, name: player.team) ||
                  player.enrollments.any((e) => ownedTeam.owns(id: e.teamId, name: e.team)));
          // O atleta da conta troca a própria foto (quem já é editor tem o editor completo).
          final self = player != null && !editor && uid.isNotEmpty && player.userId == uid;
          // "É você?": conta sem atleta vendo um atleta sem conta da temporada atual.
          final pending = myPlayer.request?.status == PlayerRequestStatus.pending &&
              myPlayer.request?.claimedPlayerId == player?.id;
          final canClaim = player != null &&
              !editor &&
              uid.isNotEmpty &&
              !session.isAccountAdmin &&
              myPlayer.player == null &&
              !pending &&
              player.userId.isEmpty &&
              player.team.trim().isNotEmpty &&
              (widget.season == null || widget.season == SeasonCollection.currentSeason);
          if (canClaim) _requestTour(l10n);
          // Vitrine: o dono da conta do atleta, e o admin para corrigir.
          final showcaseOwner = player != null && uid.isNotEmpty && player.userId == uid;
          final canEditShowcase = player != null && player.userId.isNotEmpty && (showcaseOwner || isAdmin);
          if (showcaseOwner) _requestShowcaseTour(l10n);
          if (self && widget.openPhotoPicker && !_pickerOpened) {
            _pickerOpened = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => _pickOwnPhoto(l10n));
          }

          void linkTeam() => showLinkTeamForPlayer(
                context,
                player: player!,
                region: BlocProvider.of<RegionCubit>(context).state.selectedRegion,
                season: widget.season ?? SeasonCollection.currentSeason,
              );
          final embedded = widget.embedded;
          final body = switch (state) {
            _ when state.notFound => ArenaEmptyState(message: l10n.athleteNotFound, icon: Icons.person_off_outlined),
            ErrorPlayerProfileState() when player == null => ArenaEmptyState.error(message: l10n.athleteLoadError),
            _ when player == null => _Loading(name: widget.name),
            // O dono do time edita os jogadores do próprio elenco, como o admin.
            _ => BlocBuilder<AthleteShowcaseCubit, AthleteShowcaseState>(
                builder: (context, showcase) => _Content(
                  state: state,
                  player: player,
                  isAdmin: editor,
                  accountAdmin: isAdmin,
                  onChangeOwnPhoto: self ? () => _pickOwnPhoto(l10n) : null,
                  onClaim: canClaim ? () => _claim(state) : null,
                  claimKey: _tourClaim,
                  season: widget.season,
                  showcase: showcase,
                  showcaseOwner: showcaseOwner,
                  onEditShowcase: canEditShowcase ? () => _editShowcase(player, owner: showcaseOwner) : null,
                  editShowcaseKey: _tourShowcase,
                  // Arte de comemoração dos títulos: só o próprio atleta.
                  onShareTitle: showcaseOwner
                      ? (title) => Navigator.pushNamed(context, AppRoutes.titleArtPage, arguments: {
                            'title': title,
                            'player': player,
                            'team': state.team,
                            'season': widget.season ?? BlocProvider.of<RegionCubit>(context).state.selectedSeason,
                          })
                      : null,
                  top: widget.top,
                  headerActions: [
                    if (embedded && isAdmin)
                      AthleteHeaderAction(
                        key: const ValueKey('athlete-link-team'),
                        icon: Icons.group_add_rounded,
                        tooltip: l10n.linkPlayerToTeamMenu,
                        onPressed: linkTeam,
                      ),
                    if (embedded)
                      AthleteHeaderAction(
                        key: const ValueKey('athlete-share'),
                        icon: Icons.share_rounded,
                        tooltip: l10n.athleteShare,
                        onPressed: () => _share(state, l10n),
                      ),
                  ],
                ),
              ),
          };
          if (embedded) return ColoredBox(color: AppColors.background, child: body);

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              elevation: 0,
              title: Text(l10n.athleteTitle),
              actions: [
                // Admin: vincula o atleta (com ou sem conta) a um time/competição.
                if (player != null && isAdmin)
                  IconButton(
                    key: const ValueKey('athlete-link-team'),
                    tooltip: l10n.linkPlayerToTeamMenu,
                    icon: const Icon(Icons.group_add_rounded),
                    onPressed: linkTeam,
                  ),
                if (player != null)
                  IconButton(
                    tooltip: l10n.athleteShare,
                    onPressed: () => _share(state, l10n),
                    icon: const Icon(Icons.share_rounded),
                  ),
              ],
            ),
            body: body,
          );
        },
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  final String? name;

  const _Loading({this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HeroBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(radius: AppSizes.s60, backgroundColor: AppColors.whiteMuted),
              if (name != null) ...[
                const SizedBox(height: AppSizes.s12),
                Text(name!, style: AppTypography.display(color: AppColors.white).copyWith(fontSize: AppSizes.s24)),
              ],
            ],
          ),
        ),
        const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.primary))),
      ],
    );
  }
}

/// Faixa verde-escura do topo.
class _HeroBox extends StatelessWidget {
  final Widget child;

  const _HeroBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppSizes.s24)),
        child: ArenaHeroBackground(
          watermarkFactor: 0.6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, AppSizes.s24),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final PlayerProfileState state;
  final PlayerDTO player;
  final bool isAdmin;
  final String? season;

  /// O próprio atleta: troca só a foto.
  final VoidCallback? onChangeOwnPhoto;

  /// "É você?": pedir o vínculo pelo "Sou jogador".
  final VoidCallback? onClaim;

  /// Alvo do tour no cartão "É você?".
  final Key? claimKey;

  /// Vitrine e títulos do atleta.
  final AthleteShowcaseState showcase;

  /// Quem vê é o dono da conta do atleta.
  final bool showcaseOwner;

  /// Admin geral (não o dono do time): remove o vínculo com competição
  /// excluída.
  final bool accountAdmin;

  /// Dono ou admin: "Editar vitrine".
  final VoidCallback? onEditShowcase;
  final Key? editShowcaseKey;

  /// "Compartilhar" de cada título automático (só o próprio atleta).
  final ValueChanged<AthleteTitle>? onShareTitle;

  /// Faixa acima do cabeçalho e ações sobre a capa (perfil embutido).
  final Widget? top;
  final List<AthleteHeaderAction> headerActions;

  const _Content({
    required this.state,
    required this.player,
    required this.isAdmin,
    required this.season,
    required this.showcase,
    this.showcaseOwner = false,
    this.accountAdmin = false,
    this.onChangeOwnPhoto,
    this.onClaim,
    this.claimKey,
    this.onEditShowcase,
    this.editShowcaseKey,
    this.onShareTitle,
    this.top,
    this.headerActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final declared = showcase.showcase?.titles ?? const <DeclaredTitle>[];
    final titles = showcase.summary.titles + declared.where((t) => t.placement == DeclaredPlacement.champion).length;
    Widget tab(Widget child) => Builder(
          builder: (context) => ListView(
            padding: EdgeInsets.only(bottom: safeBottom(context, AppSizes.s32)),
            children: [child],
          ),
        );

    return DefaultTabController(
      length: 3,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          if (top != null) SliverToBoxAdapter(child: top),
          SliverToBoxAdapter(
            child: AthleteProfileHeader(
              actions: headerActions,
              player: player,
              team: state.team,
              showcase: showcase.showcase,
              titles: titles,
              saving: state.saving,
              onChangeOwnPhoto: onChangeOwnPhoto,
              onEditShowcase: onEditShowcase,
              editKey: editShowcaseKey,
            ),
          ),
          if (onClaim != null) SliverToBoxAdapter(child: _ClaimCallout(key: claimKey, player: player, onTap: onClaim!)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _ProfileTabsDelegate(
              TabBar(
                key: const ValueKey('athlete-tabs'),
                labelColor: AppColors.primaryDark,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: AppTypography.label().copyWith(fontSize: AppSizes.s14),
                tabs: [
                  Tab(text: l10n.athleteTabShowcase),
                  Tab(text: l10n.athleteTabTitles),
                  Tab(text: l10n.athleteTabNumbers),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          children: [
            tab(ShowcaseTabContent(
              showcase: showcase.showcase,
              loaded: showcase.loaded,
              hasAccount: player.userId.isNotEmpty,
              owner: showcaseOwner,
              playerName: player.name,
              onEdit: onEditShowcase,
            )),
            tab(TitlesTabContent(
              titles: showcase.titles,
              loaded: showcase.titlesLoaded,
              declared: declared,
              owner: showcaseOwner,
              onShareTitle: onShareTitle,
            )),
            tab(_NumbersTab(
                state: state, player: player, isAdmin: isAdmin, accountAdmin: accountAdmin, season: season)),
          ],
        ),
      ),
    );
  }
}

/// TabBar fixa no topo enquanto as abas rolam.
class _ProfileTabsDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _ProfileTabsDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Material(color: AppColors.background, elevation: overlapsContent ? 1 : 0, child: tabBar);

  @override
  bool shouldRebuild(_ProfileTabsDelegate oldDelegate) => oldDelegate.tabBar != tabBar;
}

/// Aba "Números": o conteúdo de antes (gols/assistências com o ranking, onde
/// joga, últimas partidas, troféus, histórico, editor e participações).
class _NumbersTab extends StatelessWidget {
  final PlayerProfileState state;
  final PlayerDTO player;
  final bool isAdmin;
  final String? season;

  /// Admin geral: vê a inscrição de competição excluída e a remove.
  final bool accountAdmin;

  const _NumbersTab({
    required this.state,
    required this.player,
    required this.isAdmin,
    required this.season,
    this.accountAdmin = false,
  });

  /// Admin geral: confirma e remove o vínculo com a competição excluída.
  Future<void> _removeDeleted(BuildContext context, PlayerEnrollment enrollment) async {
    final l10n = AppLocalizations.of(context);
    final cubit = BlocProvider.of<PlayerProfileCubit>(context);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.athleteEnrollmentRemoveTitle,
      message: l10n.athleteEnrollmentRemoveMessage(player.name, enrollment.goals, enrollment.assists),
      confirmLabel: l10n.athleteEnrollmentRemove,
      icon: Icons.link_off_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await cubit.removeDeletedEnrollment(enrollment.championshipId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Competição excluída: só o admin geral vê (para remover o vínculo).
    final enrollments = [
      for (final e in player.enrollments)
        if (accountAdmin || !state.isOrphanEnrollment(e.championshipId)) e,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, 0),
          child: Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.sports_soccer_rounded,
                  label: l10n.playersSummaryGoals,
                  value: player.goals,
                  rank: state.goalsRank == null ? l10n.athleteNoRank : l10n.athleteRankGoals(state.goalsRank!),
                ),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: _StatCard(
                  icon: Icons.assistant_rounded,
                  label: l10n.playersSummaryAssists,
                  value: player.assists,
                  rank: state.assistsRank == null ? l10n.athleteNoRank : l10n.athleteRankAssists(state.assistsRank!),
                ),
              ),
            ],
          ),
        ),
        if (enrollments.isNotEmpty ||
            player.friendlyGoals > 0 ||
            player.friendlyAssists > 0 ||
            player.unassignedGoals > 0 ||
            player.unassignedAssists > 0) ...[
          _SectionLabel(l10n.athletePlaysFor),
          for (final enrollment in enrollments)
            _EnrollmentTile(
              state: state,
              enrollment: enrollment,
              onRemoveDeleted: accountAdmin && state.isOrphanEnrollment(enrollment.championshipId)
                  ? () => _removeDeleted(context, enrollment)
                  : null,
            ),
          // Só no Geral (gols antigos, antes das competições): os números fecham.
          if (player.unassignedGoals > 0 || player.unassignedAssists > 0)
            ArenaCard(
              margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
              padding: const EdgeInsets.all(AppSizes.s12),
              child: Row(
                children: [
                  Container(
                    width: AppSizes.s40,
                    height: AppSizes.s40,
                    decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                    child: const Icon(Icons.history_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.athleteStatsUnassigned, style: AppTypography.label(color: AppColors.textPrimary)),
                        Text(
                          l10n.athleteStatsUnassignedHint,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.athleteEnrollmentStats(player.unassignedGoals, player.unassignedAssists),
                    style: AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s12),
                  ),
                ],
              ),
            ),
          // Amistosos: contagem à parte, fora do Geral.
          if (player.friendlyGoals > 0 || player.friendlyAssists > 0)
            ArenaCard(
              margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
              padding: const EdgeInsets.all(AppSizes.s12),
              child: Row(
                children: [
                  Container(
                    width: AppSizes.s40,
                    height: AppSizes.s40,
                    decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: const Icon(Icons.handshake_outlined, color: AppColors.primaryDark, size: AppSizes.s20),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Text(l10n.athleteStatsFriendly, style: AppTypography.label(color: AppColors.textPrimary)),
                  ),
                  Text(
                    l10n.athleteEnrollmentStats(player.friendlyGoals, player.friendlyAssists),
                    style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                  ),
                ],
              ),
            ),
        ],
        _AthleteExtras(state: state, player: player, season: season),
        if (isAdmin) _AdminEditor(player: player, saving: state.saving, state: state),
        _SectionLabel(l10n.athleteParticipations),
        if (state.participations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20, vertical: AppSizes.s8),
            child: Text(l10n.athleteNoParticipations, style: AppTypography.subtitle()),
          )
        else
          for (final card in state.participations) _ParticipationTile(card: card, playerId: player.id),
      ],
    );
  }
}

/// Número grande com a posição no ranking embaixo.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final String rank;

  const _StatCard({required this.icon, required this.label, required this.value, required this.rank});

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s14, horizontal: AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizes.s16, color: AppColors.primary),
              const SizedBox(width: AppSizes.s6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s4),
          Text('$value', style: AppTypography.display().copyWith(fontSize: AppSizes.s32)),
          Text(
            rank,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
          ),
        ],
      ),
    );
  }
}

/// Edição do admin: foto, nome e os números (cada toque grava).
/// Uma inscrição: escudo, time, competição e os números dela; abre o elenco
/// do time já na competição.
class _EnrollmentTile extends StatelessWidget {
  final PlayerProfileState state;
  final PlayerEnrollment enrollment;

  /// Competição excluída (só o admin geral recebe): selo e "Remover vínculo".
  final VoidCallback? onRemoveDeleted;

  const _EnrollmentTile({required this.state, required this.enrollment, this.onRemoveDeleted});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final team = state.teamOf(teamId: enrollment.teamId, name: enrollment.team);
    final title = state.championshipTitle(enrollment.championshipId);
    final deleted = onRemoveDeleted != null;
    return ArenaCard(
      margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
      padding: const EdgeInsets.all(AppSizes.s12),
      onTap: team == null || deleted
          ? null
          : () => openTeamRoster(context, {'team': team, 'championshipId': enrollment.championshipId}),
      child: Row(
        children: [
          TeamCrest(imageUrl: team?.imageUrl, size: AppSizes.s40),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(enrollment.team, style: AppTypography.label(color: AppColors.textPrimary)),
                if (deleted)
                  Container(
                    margin: const EdgeInsets.only(top: AppSizes.s2),
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSizes.s6),
                    ),
                    child: Text(
                      l10n.athleteChampionshipDeleted,
                      style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s10),
                    ),
                  )
                else
                  Text(
                    title.isEmpty ? l10n.athleteChampionshipFallback(enrollment.championshipId) : title,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                  ),
              ],
            ),
          ),
          Text(
            l10n.athleteEnrollmentStats(enrollment.goals, enrollment.assists),
            style: AppTypography.label(color: deleted ? AppColors.textSecondary : AppColors.primaryDark)
                .copyWith(fontSize: AppSizes.s12),
          ),
          if (deleted)
            IconButton(
              key: ValueKey('enrollment-remove-${enrollment.championshipId}'),
              tooltip: l10n.athleteEnrollmentRemove,
              onPressed: state.saving ? null : onRemoveDeleted,
              icon: const Icon(Icons.link_off_rounded, color: AppColors.danger),
            )
          else if (team != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _AdminEditor extends StatefulWidget {
  final PlayerDTO player;
  final bool saving;
  final PlayerProfileState state;

  const _AdminEditor({required this.player, required this.saving, required this.state});

  @override
  State<_AdminEditor> createState() => _AdminEditorState();
}

class _AdminEditorState extends State<_AdminEditor> {
  late final _nameController = TextEditingController(text: widget.player.name);

  /// Competição dos ajustes (nula = Geral; [PlayerDTO.friendlyId] = amistosos).
  int? _championshipId;

  PlayerEnrollment? get _enrollment {
    final id = _championshipId;
    return id == null || id == PlayerDTO.friendlyId ? null : widget.player.enrollmentIn(id);
  }

  @override
  void didUpdateWidget(covariant _AdminEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nome mudou fora daqui (ex.: salvo) e o campo não está sendo editado.
    if (oldWidget.player.name != widget.player.name && _nameController.text == oldWidget.player.name) {
      _nameController.text = widget.player.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _rename(AppLocalizations l10n) async {
    final value = _nameController.text.trim();
    if (value.length < 3) {
      showSnackBar(context: context, message: l10n.playersNameRequired, isSuccess: false);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == widget.player.name) return;
    await BlocProvider.of<PlayerProfileCubit>(context).rename(value);
  }

  /// Com conta vinculada, só tira do elenco (mantém os números); sem conta,
  /// exclui o jogador.
  Future<void> _confirmRemoval(AppLocalizations l10n) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final player = widget.player;
    final linked = player.userId.isNotEmpty;
    final enrollment = _enrollment;
    final team = enrollment?.team ?? player.team;
    final confirmed = await showArenaConfirm(
      context,
      title: linked ? l10n.athleteRemoveTitle(player.name) : l10n.athleteDeleteTitle(player.name),
      message: linked ? l10n.athleteRemoveMessage(player.name, team) : l10n.athleteDeleteMessage(player.name, team),
      confirmLabel: linked ? l10n.athleteRemoveFromSquad : l10n.commonDelete,
      icon: linked ? Icons.person_remove_outlined : Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (!confirmed || !mounted) return;
    final cubit = BlocProvider.of<PlayerProfileCubit>(context);
    linked ? await cubit.removeFromSquad(championshipId: enrollment?.championshipId) : await cubit.delete();
  }

  /// Atribui os números "Sem competição" a uma competição do atleta ou aos
  /// amistosos.
  Future<void> _assignUnassigned() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final cubit = BlocProvider.of<PlayerProfileCubit>(context);
    final choice = await showModalBottomSheet<({int championshipId, int goals, int assists})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AssignSheet(player: widget.player, state: widget.state),
    );
    if (choice == null || !mounted) return;
    await cubit.assignUnassigned(championshipId: choice.championshipId, goals: choice.goals, assists: choice.assists);
  }

  Future<void> _pickPhoto() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final cubit = BlocProvider.of<PlayerProfileCubit>(context);
    final file = await PlayerPhotoDialog.show(context, player: widget.player);
    FocusManager.instance.primaryFocus?.unfocus();
    if (file != null) await cubit.changePhoto(file);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = BlocProvider.of<PlayerProfileCubit>(context);
    final player = widget.player;
    final enrollment = _enrollment;
    final friendly = _championshipId == PlayerDTO.friendlyId;
    final championshipId = friendly ? PlayerDTO.friendlyId : enrollment?.championshipId;
    // Com inscrições, o Geral é a soma das competições: só mostra.
    final canAdjust = championshipId != null || player.isLegacy;
    final goals = friendly ? player.friendlyGoals : enrollment?.goals ?? player.goals;
    final assists = friendly ? player.friendlyAssists : enrollment?.assists ?? player.assists;
    final hint = friendly
        ? l10n.athleteStatsFriendlyHint
        : championshipId != null
            ? l10n.athleteStatsChampionshipHint
            : player.isLegacy
                ? l10n.athleteStatsTotalHint
                : l10n.athleteStatsTotalSumHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(l10n.athleteEdit),
        ArenaCard(
          margin: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _rename(l10n),
                decoration: InputDecoration(
                  labelText: l10n.playersEditName,
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: l10n.playersSaveName,
                    onPressed: widget.saving ? null : () => _rename(l10n),
                    icon: const Icon(Icons.check_rounded, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s16),
              ...[
                Wrap(
                  spacing: AppSizes.s8,
                  runSpacing: AppSizes.s8,
                  children: [
                    ArenaChoiceChip(
                      label: l10n.athleteStatsTotal,
                      selected: championshipId == null,
                      onTap: () => setState(() => _championshipId = null),
                    ),
                    for (final e in player.enrollments)
                      ArenaChoiceChip(
                        label: widget.state.championshipTitle(e.championshipId).isEmpty
                            ? l10n.athleteChampionshipFallback(e.championshipId)
                            : widget.state.championshipTitle(e.championshipId),
                        selected: championshipId == e.championshipId,
                        onTap: () => setState(() => _championshipId = e.championshipId),
                      ),
                    ArenaChoiceChip(
                      label: l10n.athleteStatsFriendly,
                      selected: friendly,
                      onTap: () => setState(() => _championshipId = PlayerDTO.friendlyId),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.s6),
                Text(
                  hint,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
                if (championshipId == null && (player.unassignedGoals > 0 || player.unassignedAssists > 0)) ...[
                  const SizedBox(height: AppSizes.s8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s4, AppSizes.s4),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppSizes.s12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.athleteUnassignedSummary(player.unassignedGoals, player.unassignedAssists),
                            style: AppTypography.body(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.saving ? null : _assignUnassigned,
                          child: Text(l10n.athleteAssign),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.s12),
              ],
              CountStepper(
                icon: Icons.sports_soccer_rounded,
                label: l10n.playersSummaryGoals,
                value: goals,
                max: 999,
                enabled: canAdjust,
                onIncrement: () => cubit.adjustGoals(1, championshipId: championshipId),
                onDecrement: () => cubit.adjustGoals(-1, championshipId: championshipId),
              ),
              const SizedBox(height: AppSizes.s12),
              CountStepper(
                icon: Icons.assistant_rounded,
                label: l10n.playersSummaryAssists,
                value: assists,
                max: 999,
                enabled: canAdjust,
                onIncrement: () => cubit.adjustAssists(1, championshipId: championshipId),
                onDecrement: () => cubit.adjustAssists(-1, championshipId: championshipId),
              ),
              const SizedBox(height: AppSizes.s12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: widget.saving ? null : _pickPhoto,
                  icon: const Icon(Icons.photo_camera_outlined, size: AppSizes.s18),
                  label: Text(l10n.playersChangePhoto),
                ),
              ),
              // Vinculado e já sem time: não há o que remover.
              if (player.userId.isEmpty || player.team.isNotEmpty) ...[
                const Divider(height: AppSizes.s24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: widget.saving ? null : () => _confirmRemoval(l10n),
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    icon: const Icon(Icons.person_remove_outlined, size: AppSizes.s18),
                    label: Text(player.userId.isEmpty ? l10n.athleteDelete : l10n.athleteRemoveFromSquad),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Últimas partidas (gráfico), troféus de craque e histórico por temporada.
class _AthleteExtras extends StatelessWidget {
  final PlayerProfileState state;
  final PlayerDTO player;

  /// Temporada da tela (nula = a atual).
  final String? season;

  const _AthleteExtras({required this.state, required this.player, required this.season});

  void _openMatch(BuildContext context, MatchDTO match) {
    Navigator.pushNamed(context, AppRoutes.matchDetailsPage, arguments: {'match': match, 'season': season});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = PlayerMatchStats.lastMatches(state.regionMatches, player, now: DateTime.now());
    final current = season ?? SeasonCollection.currentSeason;
    // Cartões das súmulas, nas partidas que a tela já carregou.
    final bookings = MatchReport.bookingsOf(state.regionMatches, player.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stats.isNotEmpty) ...[
          _SectionLabel(l10n.athleteRecentMatches),
          ArenaCard(
            margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
            padding: const EdgeInsets.all(AppSizes.s16),
            child: RecentMatchesChart(stats: stats, onTap: (s) => _openMatch(context, s.match)),
          ),
        ],
        if (bookings.yellow + bookings.red > 0)
          ArenaCard(
            margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s12),
            child: Row(
              children: [
                Text(l10n.athleteBookings, style: AppTypography.label(color: AppColors.textPrimary)),
                const Spacer(),
                const BookingIcon(type: BookingType.yellow),
                const SizedBox(width: AppSizes.s6),
                Text('${bookings.yellow}', style: AppTypography.label(color: AppColors.textPrimary)),
                const SizedBox(width: AppSizes.s16),
                const BookingIcon(type: BookingType.red),
                const SizedBox(width: AppSizes.s6),
                Text('${bookings.red}', style: AppTypography.label(color: AppColors.textPrimary)),
              ],
            ),
          ),
        if (state.awards.isNotEmpty) ...[
          _SectionLabel(l10n.athleteAwardsTitle(state.awards.length)),
          for (final match in state.awards)
            ArenaCard(
              margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
              padding: EdgeInsets.zero,
              child: ListTile(
                onTap: () => _openMatch(context, match),
                leading: const Icon(Icons.emoji_events_rounded, color: AppColors.googleYellow, size: AppSizes.s30),
                title: Text('${match.homeTeam} ${match.homeGoals} × ${match.awayGoals} ${match.awayTeam}',
                    style: AppTypography.label(color: AppColors.textPrimary)),
                subtitle: Text(
                  [l10n.athleteAwardLabel, if (match.date.isNotEmpty) match.date].join(' · '),
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              ),
            ),
        ],
        if (state.history.length > 1 || (state.history.isNotEmpty && state.history.first.season != current)) ...[
          _SectionLabel(l10n.athleteHistory),
          for (final row in state.history)
            ArenaCard(
              margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
              padding: EdgeInsets.zero,
              child: ListTile(
                onTap: row.season == current
                    ? null
                    : () => openAthlete(context, {
                          'playerId': row.player.id,
                          'season': row.season == SeasonCollection.currentSeason ? null : row.season,
                          'name': row.player.name,
                        }),
                leading: CircleAvatar(
                  backgroundColor: row.season == current ? AppColors.primary : AppColors.primarySoft,
                  child: Text(
                    row.season.length > 2 ? row.season.substring(row.season.length - 2) : row.season,
                    style: AppTypography.label(color: row.season == current ? AppColors.white : AppColors.primaryDark),
                  ),
                ),
                title: Text(l10n.athleteHistorySeason(row.season, row.player.team),
                    style: AppTypography.label(color: AppColors.textPrimary)),
                subtitle: Text(
                  l10n.athleteHistoryStats(row.player.goals, row.player.assists, row.awards),
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
                trailing: row.season == current
                    ? null
                    : const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              ),
            ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s24, AppSizes.s20, AppSizes.s8),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s12, letterSpacing: 1),
      ),
    );
  }
}

/// Um card de gol do feed: ⚽ (marcou) ou ✦ (deu o passe), o placar e quando.
class _ParticipationTile extends StatelessWidget {
  final NewsDTO card;
  final String playerId;

  const _ParticipationTile({required this.card, required this.playerId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scored = card.scorerId == playerId;
    final date = card.date;

    return ArenaCard(
      margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      child: Row(
        children: [
          Tooltip(
            message: scored ? l10n.athleteScored : l10n.athleteAssisted,
            child: Container(
              width: AppSizes.s36,
              height: AppSizes.s36,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Icon(
                scored ? Icons.sports_soccer_rounded : Icons.assistant_rounded,
                size: AppSizes.s18,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${card.homeTeam} ${card.homeGoals} × ${card.awayGoals} ${card.awayTeam}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                ),
                const SizedBox(height: AppSizes.s2),
                Text(
                  scored ? l10n.athleteScored : l10n.athleteAssisted,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
          if (date != null)
            Text(RelativeTime.format(date, l10n), style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
        ],
      ),
    );
  }
}

/// Destino e quantidade dos números "Sem competição": uma competição do
/// atleta ou os amistosos.
class _AssignSheet extends StatefulWidget {
  final PlayerDTO player;
  final PlayerProfileState state;

  const _AssignSheet({required this.player, required this.state});

  @override
  State<_AssignSheet> createState() => _AssignSheetState();
}

class _AssignSheetState extends State<_AssignSheet> {
  late int _target =
      widget.player.enrollments.isEmpty ? PlayerDTO.friendlyId : widget.player.enrollments.first.championshipId;
  late int _goals = widget.player.unassignedGoals;
  late int _assists = widget.player.unassignedAssists;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final player = widget.player;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.athleteAssignTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
            const SizedBox(height: AppSizes.s12),
            Wrap(
              spacing: AppSizes.s8,
              runSpacing: AppSizes.s8,
              children: [
                for (final e in player.enrollments)
                  ArenaChoiceChip(
                    label: widget.state.championshipTitle(e.championshipId).isEmpty
                        ? l10n.athleteChampionshipFallback(e.championshipId)
                        : widget.state.championshipTitle(e.championshipId),
                    selected: _target == e.championshipId,
                    onTap: () => setState(() => _target = e.championshipId),
                  ),
                ArenaChoiceChip(
                  label: l10n.athleteStatsFriendly,
                  selected: _target == PlayerDTO.friendlyId,
                  onTap: () => setState(() => _target = PlayerDTO.friendlyId),
                ),
              ],
            ),
            if (player.enrollments.isEmpty) ...[
              const SizedBox(height: AppSizes.s8),
              Text(l10n.athleteAssignNoEnrollment, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
            const SizedBox(height: AppSizes.s16),
            if (player.unassignedGoals > 0) ...[
              CountStepper(
                icon: Icons.sports_soccer_rounded,
                label: l10n.playersSummaryGoals,
                value: _goals,
                max: player.unassignedGoals,
                onIncrement: () => setState(() => _goals = (_goals + 1).clamp(0, player.unassignedGoals)),
                onDecrement: () => setState(() => _goals = (_goals - 1).clamp(0, player.unassignedGoals)),
              ),
              const SizedBox(height: AppSizes.s12),
            ],
            if (player.unassignedAssists > 0) ...[
              CountStepper(
                icon: Icons.assistant_rounded,
                label: l10n.playersSummaryAssists,
                value: _assists,
                max: player.unassignedAssists,
                onIncrement: () => setState(() => _assists = (_assists + 1).clamp(0, player.unassignedAssists)),
                onDecrement: () => setState(() => _assists = (_assists - 1).clamp(0, player.unassignedAssists)),
              ),
              const SizedBox(height: AppSizes.s12),
            ],
            ArenaButton.primary(
              title: l10n.athleteAssign,
              function: _goals == 0 && _assists == 0
                  ? null
                  : () => Navigator.pop(context, (championshipId: _target, goals: _goals, assists: _assists)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "É você, Fulano?": a conta sem atleta pede o vínculo deste cadastro.
class _ClaimCallout extends StatelessWidget {
  final PlayerDTO player;
  final VoidCallback onTap;

  const _ClaimCallout({super.key, required this.player, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstName = player.name.trim().split(RegExp(r'\s+')).first;
    return ArenaCard(
      margin: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, 0),
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.s40,
                height: AppSizes.s40,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(Icons.front_hand_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.athleteClaimTitle(firstName),
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                    const SizedBox(height: AppSizes.s2),
                    Text(l10n.athleteClaimHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          ArenaButton.outlined(
            key: const ValueKey('athlete-claim'),
            title: l10n.athleteClaimAction,
            function: onTap,
          ),
        ],
      ),
    );
  }
}
