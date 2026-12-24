import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/app_version/presentation/app_update_checker.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/widgets/organizer_teams_tab.dart';
import 'package:arena_soccer/features/album/presentation/widgets/open_album.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_floating_badge.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievements_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/unlock_celebration_dialog.dart';
import 'package:arena_soccer/core/services/push_target.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/core/services/deep_link_service.dart';
import 'package:arena_soccer/core/services/push_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/auth/presentation/page/choose_team_page.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championships_tab.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlights_carousel.dart';
import 'package:arena_soccer/features/home/presentation/bloc/home_cubit.dart';
import 'package:arena_soccer/features/home/presentation/bloc/home_state.dart';
import 'package:arena_soccer/features/home/presentation/widgets/admin_publish_sheet.dart';
import 'package:arena_soccer/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_tab.dart';
import 'package:arena_soccer/features/home/presentation/widgets/home_drawer.dart';
import 'package:arena_soccer/features/home/presentation/home_mode.dart';
import 'package:arena_soccer/features/home/presentation/widgets/home_header.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_tab.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_tab.dart';
import 'package:arena_soccer/features/notifications/presentation/widgets/push_topics_listener.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/players/presentation/player_navigation.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_cubit.dart';
import 'package:arena_soccer/features/teams/presentation/widgets/teams_tab.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/features/fantasy/domain/usecases/fantasy_config_usecases.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/utils/components/tour/welcome_sheet.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_config_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/section_header.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/features/home/presentation/widgets/logout_flow.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_floating_badge.dart';

/// Casca da home: header escuro (saudação + região), folha clara com a aba
/// selecionada, barra de navegação inferior e, para o admin, o botão "Publicar".
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // Âncoras dos tours (home e menu).
  final _tourRegion = GlobalKey();
  final _tourSeason = GlobalKey();
  final _tourMenu = GlobalKey();
  final _tourTabs = GlobalKey();
  final _tourAlbum = GlobalKey();
  final _tourProfile = GlobalKey();
  final _drawerTour = HomeDrawerTourKeys();
  late final HomeCubit _homeCubit;
  StreamSubscription<PushTarget>? _pushTabs;
  StreamSubscription<DeepLinkTarget>? _deepLinks;

  @override
  void initState() {
    super.initState();
    _homeCubit = BlocProvider.of<HomeCubit>(context);
    final user = BlocProvider.of<SessionCubit>(context).state.user;
    if (user != null) _homeCubit.loadFavoriteTeam(user.favoriteTeam, teamId: user.favoriteTeamId);
    // Conta admin (também no modo jogador: ao voltar, as contagens já estão lá).
    if (user != null && user.isAdmin) _homeCubit.watchPendingPlayerRequests();

    // Push: pede a permissão (Android 13+) e abre a aba da notificação tocada.
    final push = sl<PushService>();
    push.requestPermission();
    PushTopicsListener.syncNow(context);
    _openPushTab(push.takePending());
    _pushTabs = push.targets.listen(_openPushTab);

    // Links compartilhados: o que abriu o app e os que chegam com ele aberto.
    final deepLinks = sl<DeepLinkService>();
    _openDeepLink(deepLinks.takePending());
    _deepLinks = deepLinks.targets.listen(_openDeepLink);

    WidgetsBinding.instance.addPostFrameCallback((_) => _startTours());
  }

  /// Primeiro login: a boas-vindas e, se aceitar, o tour da home; depois
  /// (ou sem login) o tour da home na 1ª visita.
  Future<void> _startTours() async {
    // Aviso de atualização antes das boas-vindas e das dicas (obrigatório = trava aqui).
    if (sl.isRegistered<AppUpdateChecker>()) {
      final checker = sl<AppUpdateChecker>()..start();
      await checker.check(context);
      if (!mounted) return;
    }
    final tours = sl<TourService>();
    final user = BlocProvider.of<SessionCubit>(context).state.user;
    if (user != null && !await tours.isSeen(TourIds.welcome)) {
      await tours.markSeen(TourIds.welcome);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      final start = await showWelcomeSheet(
        context,
        name: user.name.trim().split(' ').first,
        crestUrl: _homeCubit.state.favoriteTeamImage,
      );
      if (!start) {
        await tours.markSeen(TourIds.home);
        return;
      }
    }
    if (!mounted) return;
    final homeSeen = await tours.isSeen(TourIds.home);
    if (!mounted) return;
    await tours.show(context, TourIds.home, () => _homeSteps(AppLocalizations.of(context)));
    if (!mounted || user == null) return;
    // Quem viu o tour da home agora já conheceu a aba Perfil pelo passo das abas.
    if (!homeSeen) return tours.markSeen(TourIds.profileTab);
    final l10n = AppLocalizations.of(context);
    await tours.show(
      context,
      TourIds.profileTab,
      () => [
        TourStep(
          target: _tourProfile,
          icon: Icons.person_rounded,
          title: l10n.tourProfileTabTitle,
          body: l10n.tourProfileTabBody,
          shape: TourShape.circle,
        ),
      ],
    );
  }

  List<TourStep> _homeSteps(AppLocalizations l10n) => [
        TourStep(
            target: _tourRegion,
            icon: Icons.location_on_rounded,
            title: l10n.tourHomeRegionTitle,
            body: l10n.tourHomeRegionBody),
        TourStep(
            target: _tourTabs,
            icon: Icons.explore_rounded,
            title: l10n.tourHomeTabsTitle,
            body: l10n.tourHomeTabsBody,
            padding: 0),
        TourStep(
          target: _tourMenu,
          icon: Icons.menu_rounded,
          title: l10n.tourHomeMenuTitle,
          body: l10n.tourHomeMenuBody,
          shape: TourShape.circle,
        ),
        TourStep(
          target: _tourAlbum,
          icon: Icons.collections_bookmark_rounded,
          title: l10n.tourHomeAlbumTitle,
          body: l10n.tourHomeAlbumBody,
        ),
      ];

  /// 1ª vez que abre o menu: o tour dele (quando o menu termina de abrir).
  /// Já visto, o das novidades do menu (carteirinha, torcidas, indicação).
  Future<void> _onDrawerChanged(bool open) async {
    if (!open) return;
    final l10n = AppLocalizations.of(context);
    final tours = sl<TourService>();
    final loggedIn = BlocProvider.of<SessionCubit>(context).state.user != null;
    if (await tours.isSeen(TourIds.drawer)) {
      // Um tour por abertura: novidades, depois o Fantasy. Convidado não tem
      // carteirinha nem indicação: as novidades ficam para depois do login
      // (senão o tour seria gasto só com a guerra das torcidas).
      final newsPending = loggedIn && !await tours.isSeen(TourIds.drawerNews);
      if (!mounted) return;
      if (!newsPending) {
        // Sem o atalho (Fantasy desligado na região), o tour não conta como visto.
        return tours.show(
          context,
          TourIds.drawerFantasy,
          () => [
            TourStep(
                target: _drawerTour.fantasy,
                icon: Icons.stadium_rounded,
                title: l10n.tourDrawerFantasyTitle,
                body: l10n.tourDrawerFantasyBody,
                padding: 2),
          ],
          delay: const Duration(milliseconds: 400),
        );
      }
      return tours.show(
        context,
        TourIds.drawerNews,
        () => [
          TourStep(
              target: _drawerTour.fanCard,
              icon: Icons.badge_rounded,
              title: l10n.tourDrawerFanCardTitle,
              body: l10n.tourDrawerFanCardBody,
              padding: 2),
          TourStep(
              target: _drawerTour.fanRanking,
              icon: Icons.groups_rounded,
              title: l10n.tourDrawerFanRankingTitle,
              body: l10n.tourDrawerFanRankingBody,
              padding: 2),
          TourStep(
              target: _drawerTour.referral,
              icon: Icons.card_giftcard_rounded,
              title: l10n.tourDrawerReferralTitle,
              body: l10n.tourDrawerReferralBody,
              padding: 2),
        ],
        delay: const Duration(milliseconds: 400),
      );
    }
    if (!mounted) return;
    await tours.show(
      context,
      TourIds.drawer,
      () => [
        TourStep(
            target: _drawerTour.header,
            icon: Icons.badge_rounded,
            title: l10n.tourDrawerProfileTitle,
            body: l10n.tourDrawerProfileBody,
            padding: 0),
        TourStep(
            target: _drawerTour.predictions,
            icon: Icons.scoreboard_rounded,
            title: l10n.tourDrawerPredictionsTitle,
            body: l10n.tourDrawerPredictionsBody,
            padding: 2),
        TourStep(
            target: _drawerTour.achievements,
            icon: Icons.military_tech_rounded,
            title: l10n.tourDrawerAchievementsTitle,
            body: l10n.tourDrawerAchievementsBody,
            padding: 2),
        TourStep(
            target: _drawerTour.player,
            icon: Icons.sports_soccer_rounded,
            title: l10n.tourDrawerPlayerTitle,
            body: l10n.tourDrawerPlayerBody,
            padding: 2),
      ],
      delay: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _pushTabs?.cancel();
    _deepLinks?.cancel();
    super.dispose();
  }

  /// `aba` do payload: "tabelas" abre a aba de partidas; "solicitacoes" o
  /// painel de pedidos de jogador (admin); "sou_jogador" a situação do pedido
  /// do usuário; o resto, o feed.
  void _openPushTab(PushTarget? target) {
    if (target == null) return;
    if (target.hasScreen) {
      _openPushScreen(target);
      return;
    }
    final tab = target.tab;
    final session = BlocProvider.of<SessionCubit>(context).state;
    final user = session.user;
    // Painéis só fora do modo jogador (no modo, abre como para um jogador).
    final admin = session.isAdmin;
    if (tab == 'album' && user != null) {
      // Vários álbuns ativos: a folha de escolha (um só = direto).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openAlbum(context);
      });
      return;
    }
    final route = switch (tab) {
      'solicitacoes' when user != null && admin => AppRoutes.playerRequestsPanelPage,
      'sou_jogador' when user != null => AppRoutes.playerRequestPage,
      'solicitacoes_time' when user != null && admin => AppRoutes.teamRequestsPanelPage,
      'meu_time' when user != null => AppRoutes.teamRequestPage,
      'solicitacoes_parceiro' when user != null && admin => AppRoutes.partnerRequestsPanelPage,
      'parceiro' when user != null => AppRoutes.partnerRequestPage,
      'solicitacoes_organizador' when user != null && admin => AppRoutes.organizerRequestsPanelPage,
      'organizador' when user != null => AppRoutes.organizerRequestPage,
      'noticias_pendentes' when user != null && admin => AppRoutes.partnerRequestsPanelPage,
      'conquistas' when user != null => AppRoutes.achievementsPage,
      'indicacao' when user != null => AppRoutes.referralPage,
      _ => null,
    };
    if (route != null) {
      // Pode vir do initState (push que abriu o app): navega depois do frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushNamed(context, route);
      });
      return;
    }
    _homeCubit.selectTab(tab == 'tabelas' ? HomeTab.tables : HomeTab.news);
  }

  /// Push com tela: a notícia, ou a partida (detalhes) / a votação dela (votar
  /// se aberta, o eleito se encerrada). Partida não encontrada: a aba.
  Future<void> _openPushScreen(PushTarget target) async {
    // Pode vir do initState (push que abriu o app): navega depois do frame.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (target.screen == PushTarget.newsScreen) {
      Navigator.pushNamed(context, AppRoutes.newsDetailsPage, arguments: {'newsId': target.id});
      return;
    }
    if (target.screen == PushTarget.achievementScreen) {
      await _openAchievement(target.id);
      return;
    }
    if (target.screen == PushTarget.highlightScreen) {
      await _openHighlight(target.id, fresh: true);
      return;
    }
    if (target.screen == PushTarget.albumScreen) {
      if (BlocProvider.of<SessionCubit>(context).state.user != null) await openAlbum(context, eventId: target.id);
      return;
    }
    final season = target.season.isEmpty ? SeasonCollection.currentSeason : target.season;
    final match = await _homeCubit.findMatch(target.id, season: season);
    if (!mounted) return;
    if (match == null) {
      _openPushTab(PushTarget(tab: target.tab));
      return;
    }
    if (target.screen == PushTarget.votingScreen) {
      Navigator.pushNamed(
        context,
        match.isVotingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
        arguments: {'match': match, 'season': season},
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.matchDetailsPage,
      // Temporada nula = a corrente (como os outros acessos à tela).
      arguments: {'match': match, 'season': season == SeasonCollection.currentSeason ? null : season},
    );
  }

  /// Push de conquista: "Minhas conquistas" e a comemoração dela. A ainda não
  /// vista o `AchievementsSync` comemora sozinho; a já vista (ex.: comemorada
  /// em outro aparelho) comemora aqui. Catálogo ainda carregando: espera até 5 s.
  Future<void> _openAchievement(String id) async {
    final achievements = BlocProvider.of<AchievementsCubit>(context);
    unawaited(Navigator.pushNamed(context, AppRoutes.achievementsPage));
    var state = achievements.state;
    if (state.catalog.isEmpty) {
      try {
        state = await achievements.stream.firstWhere((s) => s.catalog.isNotEmpty).timeout(const Duration(seconds: 5));
      } catch (_) {
        return;
      }
    }
    if (!mounted || state.unlocks[id]?.seen != true) return;
    final achievement = state.catalog.where((a) => a.id == id).firstOrNull;
    final navigatorContext = AppSession.navigatorKey.currentContext;
    if (achievement != null && navigatorContext != null && navigatorContext.mounted) {
      await showUnlockCelebration(navigatorContext, achievement);
    }
  }

  /// Abre o destino do link (notícia, atleta ou destaque); `/app` fica na
  /// home. Pode vir do initState: navega depois do frame.
  void _openDeepLink(DeepLinkTarget? target) {
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (target) {
        case NewsLinkTarget(:final id):
          Navigator.pushNamed(context, AppRoutes.newsDetailsPage, arguments: {'newsId': id});
        case AthleteLinkTarget(:final season, :final id):
          // Temporada nula = a corrente (como os outros acessos à tela).
          openAthlete(context, {'playerId': id, 'season': season == SeasonCollection.currentSeason ? null : season});
        case HighlightLinkTarget(:final id):
          _openHighlight(id);
        case InviteLinkTarget(:final code):
          // Sem login, o convite não tem onde ficar; desligado pelo admin, só o aviso.
          if (BlocProvider.of<SessionCubit>(context).state.user == null) break;
          if (!BlocProvider.of<ReferralConfigCubit>(context).state.enabled) {
            showSnackBar(context: context, message: AppLocalizations.of(context).referralPaused, isSuccess: false);
            break;
          }
          Navigator.pushNamed(context, AppRoutes.referralPage, arguments: {'code': code});
        case VoteLinkTarget(:final season, :final matchId):
          _openMatchLink(season, matchId, voting: true);
        case MatchLinkTarget(:final season, :final matchId):
          _openMatchLink(season, matchId, voting: false);
        case LiveLinkTarget(:final season, :final matchId):
          _openMatchLink(season, matchId, voting: false, stream: true);
        case PoolLinkTarget():
          Navigator.pushNamed(context, AppRoutes.predictionRankingPage);
        case NowLinkTarget(:final regionId):
          // QR fixo da região: o que está acontecendo agora nela.
          Navigator.pushNamed(context, AppRoutes.nowPage, arguments: {'regionId': regionId});
        case AlbumLinkTarget():
          // Álbum desligado (ou sem conta): só o aviso; vários = a folha de escolha.
          openAlbum(context);
        case FantasyLinkTarget(:final championshipDocId):
          _openFantasyLink(championshipDocId);
        case AppLinkTarget():
          break;
      }
    });
  }

  /// Link `/fantasy/<id>` (arte dos "Craques da rodada"): uma leitura do
  /// Fantasy e a escalação dele (convidado também abre: lá tem o "Entrar");
  /// desligado ou apagado = o aviso.
  Future<void> _openFantasyLink(String championshipDocId) async {
    final response = await sl<GetFantasyConfigUseCase>()(championshipDocId);
    if (!mounted) return;
    final config = response.fold((_) => null, (value) => value);
    if (config == null || !config.active) {
      showSnackBar(context: context, message: AppLocalizations.of(context).deepLinkFantasyClosed, isSuccess: false);
      return;
    }
    Navigator.pushNamed(context, AppRoutes.fantasyLineupPage, arguments: config.toChampionship());
  }

  /// QR/link da votação ou da partida: votar no craque (aberta) ou o eleito
  /// (fechada); a partida, nos detalhes. Partida apagada: o aviso.
  /// [stream]: link `/aovivo/…`, o detalhe já com a folha da transmissão.
  Future<void> _openMatchLink(String season, String matchId, {required bool voting, bool stream = false}) async {
    final match = await _homeCubit.findMatch(matchId, season: season);
    if (!mounted) return;
    if (match == null) {
      showSnackBar(context: context, message: AppLocalizations.of(context).deepLinkMatchNotFound, isSuccess: false);
      return;
    }
    if (voting) {
      Navigator.pushNamed(
        context,
        match.isVotingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
        arguments: {'match': match, 'season': season},
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.matchDetailsPage,
      arguments: {
        'match': match,
        'season': season == SeasonCollection.currentSeason ? null : season,
        if (stream) 'openStream': true,
      },
    );
  }

  Future<void> _openHighlight(String id, {bool fresh = false}) async {
    final response = await _homeCubit.findHighlight(id, fresh: fresh);
    if (!mounted) return;
    final highlight = response.isRight ? response.right : null;
    if (highlight == null) {
      final l10n = AppLocalizations.of(context);
      showSnackBar(
        context: context,
        message: response.isLeft ? response.left.toString() : l10n.deepLinkHighlightNotFound,
        isSuccess: false,
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.highlightDetailsPage, arguments: {'highlight': highlight});
  }

  /// Escolha do time pelo menu (quem pulou a etapa no cadastro). Na volta,
  /// carrega o escudo do time escolhido no header e no menu.
  Future<void> _chooseTeam() async {
    await Navigator.pushNamed(context, AppRoutes.chooseTeamPage, arguments: const ChooseTeamArgs(canGoBack: true));
    if (!mounted) return;
    final user = BlocProvider.of<SessionCubit>(context).state.user;
    if (user != null && user.hasFavoriteTeam) {
      _homeCubit.loadFavoriteTeam(user.favoriteTeam, teamId: user.favoriteTeamId);
    }
  }

  /// Confirmação, "Saindo da conta…" e o aviso no login.
  Future<void> _logout() async {
    final session = BlocProvider.of<SessionCubit>(context);
    final navigator = Navigator.of(context);
    await runLogoutFlow(
      context,
      signOut: session.signOut,
      onSignedOut: () => navigator.pushNamedAndRemoveUntil(AppRoutes.loginPage, (_) => false),
    );
  }

  /// Modo atual da home (toggle do topo).
  HomeMode _modeOf(SessionState session, OrganizerModeState organizer) => session.inFanMode
      ? HomeMode.fan
      : session.inPartnerMode
          ? HomeMode.partner
          : session.inPlayerMode
              ? HomeMode.player
              : (organizer.active ? HomeMode.organizer : HomeMode.standard);

  /// Toque no toggle: admin → organizador → jogador → parceiro → torcedor →
  /// admin; organizador
  /// comum: torcedor ↔ organizador.
  Future<void> _cycleMode() async {
    final sessionCubit = BlocProvider.of<SessionCubit>(context);
    final organizerCubit = BlocProvider.of<OrganizerModeCubit>(context);
    final session = sessionCubit.state;
    final current = _modeOf(session, organizerCubit.state);
    final next = nextHomeMode(
      current,
      isAccountAdmin: session.isAccountAdmin,
      isOrganizer: organizerCubit.state.isOrganizer,
    );
    if (next == current) return;
    if (current == HomeMode.organizer) await organizerCubit.toggle();
    if (next == HomeMode.organizer && !organizerCubit.state.active) await organizerCubit.toggle();
    await sessionCubit.setViewMode(switch (next) {
      HomeMode.player => AdminViewMode.player,
      HomeMode.partner => AdminViewMode.partner,
      HomeMode.fan => AdminViewMode.fan,
      _ => AdminViewMode.admin,
    });
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    showSnackBar(
      context: context,
      message: switch (next) {
        HomeMode.organizer => l10n.organizerModeOrganizer,
        HomeMode.player => l10n.homeModePlayer,
        HomeMode.partner => l10n.homeModePartner,
        HomeMode.fan => l10n.homeModeFan,
        HomeMode.standard => session.isAccountAdmin ? l10n.homeModeAdmin : l10n.organizerModeFan,
      },
      durationSeconds: 2,
    );
  }

  /// "Sair" da faixa do modo jogador/parceiro/torcedor: volta ao modo admin.
  Future<void> _exitPlayerMode() async {
    await BlocProvider.of<SessionCubit>(context).setViewMode(AdminViewMode.admin);
    if (!mounted) return;
    showSnackBar(context: context, message: AppLocalizations.of(context).homeModeAdmin, durationSeconds: 2);
  }

  Widget _tabContent(HomeTab tab, RegionState region, AppLocalizations l10n, OrganizerModeState organizer) {
    // Modo organizador: campeonatos, times e tabelas só dos campeonatos da conta
    // (a aba Home continua a da região).
    if (organizer.active && tab != HomeTab.news && tab != HomeTab.profile) {
      final key = ValueKey('org-${tab.name}');
      final championships = organizer.championships;
      switch (tab) {
        case HomeTab.championships:
          return ChampionshipsTab(key: key, championships: championships);
        case HomeTab.teams:
          return OrganizerTeamsTab(key: key, championships: championships);
        case HomeTab.tables:
          return MatchesTab(key: key, organizerChampionships: championships);
        case HomeTab.news:
        case HomeTab.profile:
          break;
      }
    }
    if (tab == HomeTab.profile) return const ProfileTab(key: ValueKey('profile'));
    final key = ValueKey('${tab.name}-${region.selectedRegion}-${region.selectedSeason}');
    switch (tab) {
      case HomeTab.news:
        return NewsTab(
          key: key,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HighlightsCarousel(),
              SectionHeader(title: l10n.homeLatestNews),
            ],
          ),
        );
      case HomeTab.championships:
        return ChampionshipsTab(key: key);
      case HomeTab.teams:
        return TeamsTab(key: key);
      case HomeTab.tables:
        return MatchesTab(key: key);
      case HomeTab.profile:
        return const ProfileTab(key: ValueKey('profile'));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Papéis da conta no menu: jogador aprovado e dono/treinador de time.
    final myPlayer = context.watch<MyPlayerCubit>().state;
    final ownedTeam = context.watch<OwnedTeamCubit>().state;
    final partner = context.watch<PartnerCubit>().state;
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final region = context.watch<RegionCubit>().state;
    final organizer = context.watch<OrganizerModeCubit>().state;
    final baseTheme = Theme.of(context);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, home) {
        // Times e tabelas dependem da temporada; notícias e campeonatos, só da região.
        final showSeason = home.tab == HomeTab.teams || home.tab == HomeTab.tables;
        // No modo organizador, só a aba Home depende da região.
        // A aba Perfil não depende de região nem de temporada.
        final showRegion = home.tab != HomeTab.profile && (!organizer.active || home.tab == HomeTab.news);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          // Modo organizador: a home inteira na paleta azul (troca animada).
          child: AnimatedTheme(
            data: organizer.active ? ArenaPalette.organizerTheme(baseTheme) : baseTheme,
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.background,
              onDrawerChanged: _onDrawerChanged,
              drawer: HomeDrawer(
                user: session.user,
                favoriteTeamImage: home.favoriteTeamImage,
                pendingPlayerRequests: home.pendingPlayerRequests,
                pendingTeamRequests: home.pendingTeamRequests,
                pendingPartnerRequests: home.pendingPartnerRequests + home.pendingPartnerNews,
                playerTeam: myPlayer.teamName,
                playerId: myPlayer.playerId,
                playerSeason: myPlayer.season,
                playerPhotoUrl: myPlayer.player?.imageUrl,
                onOpenPlayerProfile: () => _homeCubit.selectTab(HomeTab.profile),
                ownedTeam: ownedTeam.teamName,
                isPartner: partner.isPartner,
                onChooseTeam: _chooseTeam,
                onLogout: _logout,
                tourKeys: _drawerTour,
              ),
              // Selo flutuante do álbum de figurinhas por cima (só com o evento ativo).
              body: Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        HomeHeader(
                          user: session.user,
                          region: region.selectedRegion,
                          favoriteTeamImage: home.favoriteTeamImage,
                          showSeason: showSeason,
                          showRegion: showRegion,
                          showModeToggle: organizer.isOrganizer || session.isAccountAdmin,
                          organizerMode: organizer.active,
                          mode: _modeOf(session, organizer),
                          showPlayerMode: session.isAccountAdmin,
                          onToggleMode: _cycleMode,
                          onExitPlayerMode: _exitPlayerMode,
                          onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
                          menuKey: _tourMenu,
                          regionKey: _tourRegion,
                          seasonKey: _tourSeason,
                        ),
                        Expanded(
                          // A folha clara sobe sobre o header (cantos arredondados por cima do
                          // gradiente) e cresce o mesmo tanto, para continuar encostada na barra.
                          child: LayoutBuilder(
                            builder: (context, constraints) => OverflowBox(
                              alignment: Alignment.topCenter,
                              maxHeight: constraints.maxHeight + AppSizes.sheetOverlap,
                              child: Transform.translate(
                                offset: const Offset(0, -AppSizes.sheetOverlap),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 250),
                                    child: _tabContent(home.tab, region, l10n, organizer),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(child: AlbumFloatingBadge(tourKey: _tourAlbum)),
                  // Arena Fantasy (embaixo à direita; o do álbum fica à esquerda).
                  const Positioned.fill(child: FantasyFloatingBadge()),
                ],
              ),
              bottomNavigationBar: KeyedSubtree(
                key: _tourTabs,
                child: HomeBottomBar(
                  selected: home.tab,
                  onSelected: _homeCubit.selectTab,
                  organizerMode: organizer.active,
                  profileKey: _tourProfile,
                  // Mesma foto do menu: a do atleta, senão a da conta.
                  profilePhotoUrl: session.user == null
                      ? ''
                      : (myPlayer.playerId != null && (myPlayer.player?.imageUrl ?? '').trim().isNotEmpty)
                          ? myPlayer.player!.imageUrl
                          : session.user!.photoUrl,
                ),
              ),
              // Admin: todos os cadastros; parceiro: só o que ele pode publicar.
              floatingActionButton: session.isAdmin || partner.permissions.canPublish && partner.isPartner
                  ? FloatingActionButton(
                      tooltip: l10n.homePublishTitle,
                      onPressed: () => session.isAdmin
                          ? AdminPublishSheet.show(context)
                          : AdminPublishSheet.showPartner(context, partner.permissions),
                      child: const Icon(Icons.add_rounded),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
