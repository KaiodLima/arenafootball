import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';
import 'package:arena_soccer/features/news/presentation/widgets/live_match_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/live_scores_bar.dart';
import 'package:arena_soccer/features/news/domain/live_score_strip.dart';
import 'package:arena_soccer/features/ads/domain/feed_ad_layout.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/feed_native_ad.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_feed_card.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_card_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_feed_card.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_parts.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_round_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/champion_art_data.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_feed_cubit.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_feed_state.dart';
import 'package:arena_soccer/features/news/presentation/widgets/ad_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/goal_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/hidden_news_badge.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/open_news_contact.dart';
import 'package:arena_soccer/features/news/presentation/widgets/result_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/vote_call_card.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/features/players/presentation/player_navigation.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_picker_sheet.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/utils/components/card_menu_button.dart';
import 'package:arena_soccer/features/news/presentation/widgets/republish_news_action.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/features/news/presentation/widgets/champion_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/fantasy_round_card.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_promo_card_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_promo_card.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_cubit.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';

/// Aba Início da home: feed de notícias da região selecionada.
/// [header] entra no topo da lista e rola junto (ex.: destaques).
/// O [NewsFeedCubit] vive na rota da home: a aba é recriada (key) ao trocar
/// de aba ou de região, mas só a troca de região reabre a consulta.
class NewsTab extends StatefulWidget {
  final Widget? header;

  const NewsTab({super.key, this.header});

  @override
  State<NewsTab> createState() => _NewsTabState();
}

class _NewsTabState extends State<NewsTab> {
  /// Distância (px) do fim da lista em que a próxima página é pedida.
  static const double _loadMoreThreshold = 600;

  /// Espaço no topo da lista (antes do 1º item).
  static const double _listTopPadding = AppSizes.s20;

  /// Muda a cada "puxar para atualizar" (os destaques reabrem a consulta).
  int _refreshToken = 0;

  /// Faixa de placares: uma chave por card
  /// ao vivo construído, a rolagem em que o fim de cada um chega ao topo e
  /// se a faixa está à mostra.
  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _liveKeys = {};
  final Map<String, double> _livePassedAt = {};
  bool _showLiveBar = false;

  Future<void> _refresh() {
    setState(() => _refreshToken++);
    return BlocProvider.of<NewsFeedCubit>(context).refresh();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Mede depois do quadro (cards novos ou rolagem rápida que pulou a medição).
  void _measureAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _updateLiveBar(_scroll.offset);
    });
  }

  @override
  void initState() {
    super.initState();
    final region = BlocProvider.of<RegionCubit>(context).state.selectedRegion;
    BlocProvider.of<NewsFeedCubit>(context).watch(region: region);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical || notification.depth != 0) return false;
    if (notification.metrics.extentAfter < _loadMoreThreshold) {
      BlocProvider.of<NewsFeedCubit>(context).loadMore();
    }
    _updateLiveBar(notification.metrics.pixels);
    return false;
  }

  /// Mede os cards ao vivo pela posição deles na lista (`layoutOffset` do
  /// item, que vale também para o item mantido fora da tela): à vista (fora
  /// da área da faixa) ou já passado. O que saiu da árvore vale pela rolagem
  /// guardada.
  void _updateLiveBar(double offset) {
    if (!_scroll.hasClients) return;
    final viewport = _scroll.position.viewportDimension;
    final matches = LiveScoreStrip.matchesOf(BlocProvider.of<NewsFeedCubit>(context).state.news);
    final ids = {for (final news in matches) news.id};
    var anyVisible = false;
    for (final id in ids) {
      final item = _listItemOf(_liveKeys[id]?.currentContext?.findRenderObject());
      final start = (item?.parentData as SliverMultiBoxAdaptorParentData?)?.layoutOffset;
      if (item == null || start == null || !item.hasSize) continue;
      // Posição do card na rolagem (o padding do topo da lista vem antes).
      final top = start + _listTopPadding;
      final bottom = top + item.size.height;
      _livePassedAt[id] = bottom - LiveScoresBar.height;
      if (bottom - offset > LiveScoresBar.height && top - offset < viewport) anyVisible = true;
    }
    final show = LiveScoreStrip.visible(
      hasMatches: ids.isNotEmpty,
      offset: offset,
      passedAt: [
        for (final entry in _livePassedAt.entries)
          if (ids.contains(entry.key)) entry.value,
      ],
      anyCardVisible: anyVisible,
    );
    if (show != _showLiveBar) setState(() => _showLiveBar = show);
  }

  /// O item da lista (filho direto da `SliverList`) que contém [object].
  static RenderBox? _listItemOf(RenderObject? object) {
    var current = object;
    while (current != null && current.parentData is! SliverMultiBoxAdaptorParentData) {
      current = current.parent;
    }
    return current is RenderBox ? current : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = context.watch<SessionCubit>().state.isAdmin;
    // Parceiro: edita/apaga só o que publicou.
    final partner = context.watch<PartnerCubit>().state;
    final header = widget.header;

    // Login, logout ou modo do admin: o oculto/teste muda de quem vê; o
    // cubit reabre a escuta (o `HiddenContent` já foi configurado).
    return BlocListener<SessionCubit, SessionState>(
      listenWhen: (previous, current) => previous.user?.id != current.user?.id || previous.viewMode != current.viewMode,
      listener: (context, _) => BlocProvider.of<NewsFeedCubit>(context)
          .watch(region: BlocProvider.of<RegionCubit>(context).state.selectedRegion),
      child: BlocConsumer<NewsFeedCubit, NewsFeedState>(
        listener: (context, state) {
          // Com o feed vazio o erro já aparece na tela; aqui só o de ação
          // (ex.: falha ao excluir ou ao buscar mais notícias).
          if (state is ErrorNewsFeedState && state.news.isNotEmpty) {
            showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
          }
        },
        builder: (context, state) {
          final Widget? placeholder;
          if (state is LoadingNewsFeedState && state.news.isEmpty) {
            placeholder = const Padding(
              padding: EdgeInsets.only(top: AppSizes.s48),
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            );
          } else if (state is ErrorNewsFeedState && state.news.isEmpty) {
            placeholder = ArenaEmptyState.error(message: l10n.newsLoadError);
          } else if (state.news.isEmpty) {
            placeholder = ArenaEmptyState(message: l10n.newsEmpty, icon: Icons.article_outlined);
          } else {
            placeholder = null;
          }

          return AdsGate(
            builder: (context, adsConfig) {
              // Anúncio nativo intercalado (quem vê anúncio), nunca encostado
              // em publicidade de parceiro nem no card ao vivo.
              final slots = placeholder == null && adsConfig != null
                  ? feedAdLayout(
                      sensitive: [for (final item in state.news) item.isAd || item.isLive],
                      interval: adsConfig.feedInterval,
                    )
                  : null;

              // Itens: cabeçalho (opcional), placeholder ou notícias (e
              // anúncios), e o indicador de "carregando mais" no fim.
              final headerCount = header != null ? 1 : 0;
              final bodyCount = placeholder != null ? 1 : (slots?.length ?? state.news.length);
              final footerCount = state.loadingMore ? 1 : 0;

              final liveMatches = LiveScoreStrip.matchesOf(state.news);
              final showBar = _showLiveBar && liveMatches.isNotEmpty;
              if (liveMatches.isNotEmpty) _measureAfterFrame();

              final feed = RefreshSignal(
                token: _refreshToken,
                child: ArenaRefresh(
                  onRefresh: _refresh,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: ListView.builder(
                      controller: _scroll,
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      // Espaço no fim para o FAB do admin não cobrir o último card.
                      padding: const EdgeInsets.fromLTRB(AppSizes.s16, _listTopPadding, AppSizes.s16, AppSizes.s100),
                      itemCount: headerCount + bodyCount + footerCount,
                      itemBuilder: (context, index) {
                        if (index < headerCount) return header!;
                        final bodyIndex = index - headerCount;
                        if (bodyIndex >= bodyCount) return const _LoadingMoreIndicator();
                        if (placeholder != null) return placeholder;
                        final slot = slots?[bodyIndex];
                        if (slot != null && slot.isAd) return FeedNativeAd(key: ValueKey('feed-ad-${slot.adIndex}'));
                        final news = state.news[slot?.newsIndex ?? bodyIndex];
                        final item =
                            _NewsItem(news: news, isAdmin: isAdmin, canManage: isAdmin || partner.owns(news.authorId));
                        if (!news.isLive) return item;
                        return KeyedSubtree(key: _liveKeys.putIfAbsent(news.id, GlobalKey.new), child: item);
                      },
                    ),
                  ),
                ),
              );

              // Rolou para além dos cards ao vivo: o placar fica fixo no topo.
              return Stack(
                children: [
                  feed,
                  Positioned(
                    top: AppSizes.s8,
                    left: AppSizes.s16,
                    right: AppSizes.s16,
                    child: IgnorePointer(
                      ignoring: !showBar,
                      child: AnimatedSlide(
                        offset: showBar ? Offset.zero : const Offset(0, -1.2),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        child: AnimatedOpacity(
                          opacity: showBar ? 1 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: liveMatches.isEmpty
                              ? const SizedBox.shrink()
                              : LiveScoresBar(
                                  key: const ValueKey('feed-live-bar'),
                                  matches: liveMatches,
                                  onTap: (news) => _openMatchOf(context, news),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Indicador pequeno no fim da lista enquanto a próxima página chega.
class _LoadingMoreIndicator extends StatelessWidget {
  const _LoadingMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.s16),
      child: Center(
        child: SizedBox(
          width: AppSizes.s24,
          height: AppSizes.s24,
          child: CircularProgressIndicator(strokeWidth: AppSizes.s2, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _NewsItem extends StatelessWidget {
  final NewsDTO news;
  final bool isAdmin;

  /// Mostra editar/apagar: admin, ou o parceiro que publicou.
  final bool canManage;

  const _NewsItem({required this.news, required this.isAdmin, required this.canManage});

  Future<void> _openLink() async {
    final uri = Uri.tryParse(news.link);
    if (uri != null) await launchUrl(uri);
  }

  Widget? _adminMenu(BuildContext context, {required bool onImage, required bool canEdit}) {
    if (!canManage) return null;
    final l10n = AppLocalizations.of(context);
    return CardMenuButton(
      onImage: onImage,
      actions: [
        if (canEdit)
          CardMenuAction(
            icon: Icons.edit_outlined,
            label: l10n.commonEdit,
            onSelected: () => Navigator.pushNamed(
              context,
              news.isAd ? AppRoutes.publishAdPage : AppRoutes.registerNewsPage,
              arguments: {'news': news},
            ),
          ),
        // Notícia comum/publicidade: o admin republica (volta ao topo).
        if (isAdmin && canEdit)
          republishNewsMenuAction(context, news, BlocProvider.of<NewsFeedCubit>(context).republish),
        // Card na região errada: o admin move (qualquer tipo de card).
        if (isAdmin)
          CardMenuAction(
            icon: Icons.swap_horiz_rounded,
            label: l10n.newsMoveRegion,
            onSelected: () => _moveRegion(context),
          ),
        CardMenuAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.commonDelete,
          destructive: true,
          onSelected: () => _confirmDelete(context),
        ),
      ],
    );
  }

  /// Partida dos cards automáticos (resultado e votação), montada do card.
  MatchDTO _matchOfCard() => _matchOf(news);

  /// Card "Vote no craque": votar (aberta) ou ver o eleito (encerrada).
  void _openVoting(BuildContext context) {
    Navigator.pushNamed(
      context,
      news.votingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
      // As telas de votação exigem a temporada: sem ela no card, a atual.
      arguments: {
        'match': _matchOfCard(),
        'season': news.season.isEmpty ? SeasonCollection.currentSeason : news.season
      },
    );
  }

  /// Detalhe da competição do card de campeão: a da aba Campeonatos (já
  /// carregada) ou, sem ela, montada do card.
  /// Card do Fantasy: a escalação do campeonato (o carregado na aba, senão o
  /// mínimo gravado no card).
  void _openFantasy(BuildContext context) {
    final loaded = BlocProvider.of<ChampionshipsCubit>(context)
        .state
        .championships
        .where((c) => c.id == news.championshipDocId)
        .firstOrNull;
    final championship = loaded ??
        ChampionshipDTO(
          id: news.championshipDocId,
          championshipId: news.championshipId ?? 0,
          title: news.championshipTitle,
          imageUrl: news.imageUrl,
          region: news.region,
          season: news.season,
        );
    Navigator.pushNamed(context, AppRoutes.fantasyLineupPage, arguments: championship);
  }

  void _openChampionship(BuildContext context) {
    final loaded = BlocProvider.of<ChampionshipsCubit>(context)
        .state
        .championships
        .where((c) => c.id == news.championshipDocId || c.championshipId == news.championshipId)
        .firstOrNull;
    final championship = loaded ??
        ChampionshipDTO(
          id: news.championshipDocId,
          championshipId: news.championshipId ?? 0,
          title: news.championshipTitle,
          imageUrl: news.imageUrl,
          region: news.region,
          season: news.season,
          closed: true,
          champion: ChampionshipPodiumTeam(
            teamId: news.homeTeamId,
            name: news.homeTeam,
            imageUrl: news.homeCrest,
            primaryColor: news.homeColor,
          ),
          runnerUp: news.awayTeam.isEmpty
              ? null
              : ChampionshipPodiumTeam(teamId: news.awayTeamId, name: news.awayTeam, imageUrl: news.awayCrest),
        );
    Navigator.pushNamed(context, AppRoutes.championshipDetailsPage, arguments: {'championship': championship});
  }

  /// Detalhes da partida do card de resultado (o stream completa os dados).
  void _openMatch(BuildContext context) => _openMatchOf(context, news);

  /// "Mudar região": escolhe a região (busca) e confirma; o push já enviado
  /// não volta. O card ao vivo segue a partida: avisa para corrigi-la também.
  Future<void> _moveRegion(BuildContext context) async {
    final cubit = BlocProvider.of<NewsFeedCubit>(context);
    final regions = BlocProvider.of<RegionCubit>(context).state;
    final l10n = AppLocalizations.of(context);
    final picked = await showRegionPicker(
      context,
      regions: regions.regions,
      selected: news.region,
      recent: regions.recentRegions,
    );
    if (picked == null || picked == news.region || !context.mounted) return;
    final message = l10n.newsMoveRegionMessage(picked);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.newsMoveRegionTitle(picked),
      message: news.isLive ? '$message\n\n${l10n.newsMoveRegionLiveNote}' : message,
      confirmLabel: l10n.newsMoveRegion,
      icon: Icons.swap_horiz_rounded,
    );
    if (!confirmed) return;
    final moved = await cubit.moveRegion(news.id, picked);
    if (moved && context.mounted) showSnackBar(context: context, message: l10n.newsMovedRegion(picked));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = BlocProvider.of<NewsFeedCubit>(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.newsDeleteConfirm,
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await cubit.delete(news.id);
  }

  /// Tela do atleta, na temporada gravada no card (os jogadores são por
  /// temporada).
  void _openAthlete(BuildContext context, String playerId, String name) {
    openAthlete(
      context,
      {'playerId': playerId, 'season': news.season.isEmpty ? null : news.season, 'name': name},
    );
  }

  /// Evento de votação: menu do admin com editar no formulário do evento.
  Widget? _eventMenu(BuildContext context) {
    if (!isAdmin) return null;
    final l10n = AppLocalizations.of(context);
    return CardMenuButton(
      onImage: true,
      actions: [
        CardMenuAction(
          icon: Icons.edit_outlined,
          label: l10n.commonEdit,
          onSelected: () => Navigator.pushNamed(context, AppRoutes.eventPollFormPage, arguments: {'news': news}),
        ),
        CardMenuAction(
          icon: Icons.swap_horiz_rounded,
          label: l10n.newsMoveRegion,
          onSelected: () => _moveRegion(context),
        ),
        CardMenuAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.commonDelete,
          destructive: true,
          onSelected: () => _confirmDelete(context),
        ),
      ],
    );
  }

  /// Card do Desafio de Falta: menu do admin com editar e excluir (vale para
  /// todas as regiões, sem "Mudar região").
  Widget? _freeKickMenu(BuildContext context) {
    if (!isAdmin) return null;
    final l10n = AppLocalizations.of(context);
    return CardMenuButton(
      onImage: true,
      actions: [
        CardMenuAction(
          icon: Icons.edit_outlined,
          label: l10n.commonEdit,
          onSelected: () => Navigator.pushNamed(context, AppRoutes.freeKickPromoFormPage, arguments: {'news': news}),
        ),
        CardMenuAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.commonDelete,
          destructive: true,
          onSelected: () => _confirmDelete(context),
        ),
      ],
    );
  }

  /// Card do Desafio de Falta: o recorde de quem está vendo (do aparelho).
  Widget _freeKickCard(BuildContext context) {
    final userId = context.read<SessionCubit>().state.user?.id ?? '';
    return BlocProvider<FreeKickPromoCardCubit>(
      key: ValueKey('free-kick-promo-cubit-${news.id}-$userId'),
      create: (_) => FreeKickPromoCardCubit(sl())..load(userId),
      child: BlocBuilder<FreeKickPromoCardCubit, FreeKickStats?>(
        builder: (context, stats) => FreeKickPromoCard(
          title: news.title,
          text: news.description,
          stats: stats,
          trailing: _freeKickMenu(context),
          onTap: () => Navigator.pushNamed(context, AppRoutes.freeKickPage),
        ),
      ),
    );
  }

  /// Evento com inscrição: menu do admin com editar, inscritos, região e excluir.
  Widget? _registrationMenu(BuildContext context) {
    if (!isAdmin) return null;
    final l10n = AppLocalizations.of(context);
    return CardMenuButton(
      onImage: true,
      actions: [
        CardMenuAction(
          icon: Icons.edit_outlined,
          label: l10n.commonEdit,
          onSelected: () => Navigator.pushNamed(context, AppRoutes.registrationEditorPage, arguments: {'news': news}),
        ),
        CardMenuAction(
          icon: Icons.groups_outlined,
          label: l10n.registrationAdminTitle,
          onSelected: () => Navigator.pushNamed(context, AppRoutes.registrationAdminPage, arguments: {'news': news}),
        ),
        CardMenuAction(
          icon: Icons.swap_horiz_rounded,
          label: l10n.newsMoveRegion,
          onSelected: () => _moveRegion(context),
        ),
        CardMenuAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.commonDelete,
          destructive: true,
          onSelected: () => _confirmDelete(context),
        ),
      ],
    );
  }

  /// Card de inscrição: vagas e a inscrição da conta ao vivo (cubit do card).
  Widget _registrationCard(BuildContext context) {
    final userId = context.read<SessionCubit>().state.user?.id;
    return BlocProvider<RegistrationCardCubit>(
      key: ValueKey('registration-card-cubit-${news.id}-$userId'),
      create: (_) => RegistrationCardCubit(sl())..start(eventId: news.id, userId: userId),
      child: BlocBuilder<RegistrationCardCubit, RegistrationCardState>(
        builder: (context, state) => RegistrationFeedCard(
          news: news,
          tally: state.tally,
          entry: state.entry,
          trailing: _registrationMenu(context),
          onShare: () => shareRegistration(context, news),
          onTap: () => Navigator.pushNamed(context, AppRoutes.registrationPage, arguments: {'news': news}),
        ),
      ),
    );
  }

  /// Notícia comum/publicidade oculta (só o autor e o admin veem): apagada e
  /// com o selo "Oculta". Card de partida de teste (só o admin vê): o selo
  /// "TESTE" por cima.
  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    if (news.isHiddenPost) return HiddenNewsFrame(child: card);
    if (!news.isTest) return card;
    return Stack(
      children: [
        card,
        const Positioned(top: AppSizes.s8, left: AppSizes.s8, child: MatchTestBadge()),
      ],
    );
  }

  Widget _card(BuildContext context) {
    if (news.isRegistration) return _registrationCard(context);
    if (news.isFreeKickPromo) return _freeKickCard(context);
    if (news.isEvent) {
      return EventPollFeedCard(
        news: news,
        trailing: _eventMenu(context),
        onTap: () => Navigator.pushNamed(context, AppRoutes.eventPollPage, arguments: {'news': news}),
      );
    }
    if (news.isGoal) {
      return GoalCard(
        news: news,
        trailing: _adminMenu(context, onImage: false, canEdit: false),
        // Admin: lança o próximo gol do mesmo jogo partindo deste placar.
        onTap: isAdmin
            ? () => Navigator.pushNamed(context, AppRoutes.goalNotificationPage, arguments: {'news': news})
            : null,
        onScorerTap: news.hasScorer ? () => _openAthlete(context, news.scorerId, news.scorerName) : null,
        onAssistantTap: news.hasAssistant ? () => _openAthlete(context, news.assistantId, news.assistantName) : null,
      );
    }
    if (news.isLive) {
      return LiveMatchCard(
        news: news,
        trailing: _adminMenu(context, onImage: true, canEdit: false),
        onTap: news.matchId.isEmpty ? null : () => _openMatch(context),
        onPlayerTap: (id, name) => _openAthlete(context, id, name),
      );
    }
    if (news.isVoteCall) {
      return VoteCallCard(
        news: news,
        trailing: _adminMenu(context, onImage: true, canEdit: false),
        onTap: news.matchId.isEmpty ? null : () => _openVoting(context),
      );
    }
    if (news.isFantasyRound) {
      return FantasyRoundCard(
        news: news,
        trailing: _adminMenu(context, onImage: true, canEdit: false),
        onTap: news.championshipDocId.isEmpty ? null : () => _openFantasy(context),
        onAthleteTap: (athlete) => _openAthlete(context, athlete.id, athlete.name),
        // Arte dos craques para as redes, com o link que leva ao Fantasy do campeonato.
        onShare: news.fantasyAthletes.isEmpty
            ? null
            : () => Navigator.pushNamed(context, AppRoutes.fantasyRoundArtPage,
                arguments: {'data': FantasyRoundArtData.of(news)}),
      );
    }
    if (news.isChampion) {
      return ChampionCard(
        news: news,
        trailing: _adminMenu(context, onImage: true, canEdit: false),
        onTap: () => _openChampionship(context),
        // Arte do campeão para as redes (link do próprio card).
        onShare: news.homeTeam.trim().isEmpty
            ? null
            : () => Navigator.pushNamed(context, AppRoutes.championArtPage,
                arguments: {'data': ChampionArtData.ofNews(news)}),
      );
    }
    if (news.isResult) {
      return ResultCard(
        news: news,
        trailing: _adminMenu(context, onImage: true, canEdit: false),
        onTap: news.matchId.isEmpty ? null : () => _openMatch(context),
      );
    }
    if (news.isAd) {
      return AdCard(
        news: news,
        onTap: news.link.isNotEmpty ? _openLink : null,
        onContact: news.hasContact ? () => openNewsContact(context, news) : null,
        trailing: _adminMenu(context, onImage: true, canEdit: true),
      );
    }
    return NewsCard(
      news: news,
      onTap: () => Navigator.pushNamed(context, AppRoutes.newsDetailsPage, arguments: {'news': news}),
      onContact: news.hasContact ? () => openNewsContact(context, news) : null,
      trailing: _adminMenu(context, onImage: true, canEdit: true),
    );
  }
}

/// Partida mínima montada do card (id, times, placar, competição).
MatchDTO _matchOf(NewsDTO news) => MatchDTO(
      id: news.matchId,
      homeTeam: news.homeTeam,
      awayTeam: news.awayTeam,
      homeTeamId: news.homeTeamId,
      awayTeamId: news.awayTeamId,
      homeGoals: int.tryParse(news.homeGoals) ?? 0,
      awayGoals: int.tryParse(news.awayGoals) ?? 0,
      championshipId: news.championshipId ?? 0,
      isVotingOpen: news.votingOpen,
    );

/// Detalhe da partida do card (card ao vivo, resultado e a faixa de placares).
void _openMatchOf(BuildContext context, NewsDTO news) {
  Navigator.pushNamed(
    context,
    AppRoutes.matchDetailsPage,
    arguments: {
      'match': _matchOf(news),
      'season': news.season.isEmpty ? null : news.season,
      'homeCrest': news.homeCrest.isEmpty ? null : news.homeCrest,
      'awayCrest': news.awayCrest.isEmpty ? null : news.awayCrest,
      'homeColor': colorFromHex(news.homeColor),
      'awayColor': colorFromHex(news.awayColor),
      'championshipLabel': news.championshipTitle.isEmpty ? null : news.championshipTitle,
    },
  );
}
