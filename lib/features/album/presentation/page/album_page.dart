import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/rewarded_pack.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_trade.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_event_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_cards.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_points_widgets.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_ranking.dart';
import 'package:arena_soccer/features/share_art/domain/album_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_trade_widgets.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_visuals.dart';
import 'package:arena_soccer/features/album/presentation/widgets/pack_opening_dialog.dart';
import 'package:arena_soccer/features/album/presentation/widgets/pack_waiting_sheet.dart';
import 'package:arena_soccer/features/album/presentation/widgets/sticker_card.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_config_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';

/// Cor do time da figurinha (selo e faixa); sem cor (e no álbum por
/// campeonato), o verde do app.
Color albumAccentOf(AlbumState state, String teamId) =>
    colorFromHex(state.teams[teamId]?.primaryColor ?? '') ?? AppColors.primary;

/// 2ª cor da página: a do time; no álbum por campeonato, o verde escuro.
Color? albumSecondaryOf(AlbumState state, String teamId) => state.event?.isChampionship == true
    ? AppColors.primaryDark
    : colorFromHex(state.teams[teamId]?.secondaryColor ?? '');

/// Escudo da página: o do time ou, no álbum por campeonato, a logo dele.
String albumCrestOf(AlbumState state, String teamId) =>
    state.event?.isChampionship == true ? state.event!.championshipLogo : state.teams[teamId]?.imageUrl ?? '';

/// Cores e escudo do time (ou do campeonato) para desenhar a figurinha.
StickerStyle albumStyleOf(AlbumState state, String teamId) {
  return StickerStyle(
    accent: albumAccentOf(state, teamId),
    secondary: albumSecondaryOf(state, teamId),
    crestUrl: albumCrestOf(state, teamId),
  );
}

/// Capa do álbum (no estilo dos álbuns digitais): o herói com o anel de
/// progresso, o pacotinho do dia, o índice dos times (cada um abre as páginas)
/// e a aba das repetidas.
class StickerAlbumPage extends StatefulWidget {
  /// Álbum de um evento encerrado (aberto por "Minhas conquistas"): só
  /// leitura, sem pacotinho nem troca.
  final AlbumEventDTO? archivedEvent;

  /// Álbum ativo escolhido (`openAlbum`). Nulo = o único ativo, se houver.
  final AlbumEventDTO? event;

  const StickerAlbumPage({super.key, this.archivedEvent, this.event});

  @override
  State<StickerAlbumPage> createState() => _StickerAlbumPageState();
}

class _StickerAlbumPageState extends State<StickerAlbumPage> {
  late final AlbumCubit _cubit;

  /// Álbuns ativos (nulo no modo só leitura).
  AlbumEventCubit? _eventCubit;

  bool get _archive => widget.archivedEvent != null;

  /// Arte de divulgação do álbum (admin), com as cores de cada página.
  void _openPromoArt(AlbumState state, AlbumEventDTO event) {
    final data = AlbumPromoArtData.of(
      event: event,
      stickers: state.stickers,
      styleOf: (teamId) {
        final style = albumStyleOf(state, teamId);
        return AlbumPromoStyle(accent: style.accent, second: style.second, crestUrl: style.crestUrl);
      },
    );
    Navigator.pushNamed(context, AppRoutes.albumPromoArtPage, arguments: data);
  }

  /// Configurações do álbum (admin): o editor já no evento aberto. Na volta,
  /// a capa pega o evento atualizado dos álbuns ativos (desligado = fica).
  Future<void> _openSettings(AlbumEventDTO event) async {
    await Navigator.pushNamed(context, AppRoutes.manageAlbumPage, arguments: event);
    if (!mounted) return;
    final fresh = _eventCubit?.state.events.where((e) => e.id == event.id).firstOrNull;
    if (fresh != null) _cubit.updateEvent(fresh);
  }

  _CoverTab _tab = _CoverTab.teams;
  final _tourPack = GlobalKey();
  final _tourFirstTeam = GlobalKey();
  final _tourTabs = GlobalKey();
  bool _tourRequested = false;

  /// Troca de repetidas: as marcadas (nulo = fora do modo de seleção).
  Set<String>? _trade;

  void _togglePick(String id, int size) {
    final picked = _trade;
    if (picked == null) return;
    if (picked.contains(id)) {
      setState(() => picked.remove(id));
    } else if (picked.length < size) {
      setState(() => picked.add(id));
    } else {
      showSnackBar(context: context, message: AppLocalizations.of(context).albumTradeFull(size), isSuccess: false);
    }
  }

  /// Confirma e troca as marcadas (na ordem do álbum).
  Future<void> _confirmTrade(AlbumState state) async {
    final picked = _trade;
    final event = state.event;
    if (picked == null || event == null || picked.length != event.tradeSize) return;
    final l10n = AppLocalizations.of(context);
    final ok = await showArenaConfirm(
      context,
      title: l10n.albumTradeConfirmTitle(picked.length),
      message: l10n.albumTradeConfirmBody,
      confirmLabel: l10n.albumTradeAction,
      icon: Icons.swap_horiz_rounded,
    );
    if (!ok || !mounted) return;
    final ids = [
      for (final s in state.stickers)
        if (picked.contains(s.id)) s.id,
    ];
    setState(() => _trade = null);
    await _cubit.tradeDuplicates(ids);
  }

  /// Texto da troca recusada pelo servidor.
  String _refusalText(AppLocalizations l10n, String refusal) => switch (refusal) {
        'limite_dia' => l10n.albumTradeRefusedLimit,
        'desligada' => l10n.albumTradeRefusedOff,
        _ => l10n.albumTradeRefused,
      };

  /// Texto do resgate com pontos recusado pelo servidor.
  String _redeemRefusalText(AppLocalizations l10n, String refusal) => switch (refusal) {
        'saldo' => l10n.albumRedeemRefusedBalance,
        'ja_tem' => l10n.albumRedeemRefusedOwned,
        'desligado' || 'evento' => l10n.albumRedeemRefusedOff,
        _ => l10n.albumRedeemRefused,
      };

  /// "Escolher figurinha": a folha das que faltam e, escolhida, o pedido com a espera.
  /// Último estado do vídeo de pontos já avisado (o aviso sai uma vez).
  VideoRewardStatus _pointsVideoSeen = VideoRewardStatus.idle;

  /// Resultado do vídeo de pontos: snackbar e volta ao normal.
  void _onPointsVideo(AppLocalizations l10n, AlbumState state) {
    final status = state.pointsVideoStatus;
    if (status == _pointsVideoSeen) return;
    _pointsVideoSeen = status;
    final message = switch (status) {
      VideoRewardStatus.granted => l10n.albumPointsVideoGranted(state.event?.pointsPerVideo ?? 0),
      VideoRewardStatus.slow => l10n.albumPointsVideoSlow,
      VideoRewardStatus.incomplete => l10n.albumPointsVideoIncomplete,
      VideoRewardStatus.failed => l10n.albumVideoFailed,
      _ => null,
    };
    if (message == null) return;
    showSnackBar(context: context, message: message, isSuccess: status == VideoRewardStatus.granted);
    _cubit.clearPointsVideoStatus();
  }

  /// Vídeo de pontos disponível agora (anúncios, config e vídeos do dia).
  VoidCallback? _pointsVideoAction(AlbumState state, AdsConfigDTO? ads) {
    final points = state.points;
    if (ads == null || points == null || !points.canEarnByVideo) return null;
    final left = pointsVideosLeftToday(referral: state.referral, config: ads, now: DateTime.now());
    return left > 0 ? _cubit.watchPointsVideo : null;
  }

  Future<void> _chooseRedeem(AlbumState state, {VoidCallback? onWatchVideo}) async {
    final points = state.points;
    if (points == null) return;
    await showRedeemStickerSheet(
      context,
      points: points,
      stickers: state.stickers,
      onWatchVideo: state.pointsVideoStatus.busy ? null : onWatchVideo,
      styleOf: (sticker) => albumStyleOf(state, sticker.teamId),
      onRedeem: (sticker) {
        _cubit.redeem(sticker);
        showRedeemWaiting(context, _cubit);
      },
    );
  }

  /// Tour do álbum na 1ª visita (com a capa carregada).
  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      sl<TourService>().show(
          context,
          TourIds.album,
          () => [
                TourStep(
                    target: _tourPack,
                    icon: Icons.card_giftcard_rounded,
                    title: l10n.tourAlbumPackTitle,
                    body: l10n.tourAlbumPackBody),
                TourStep(
                    target: _tourFirstTeam,
                    icon: Icons.menu_book_rounded,
                    title: l10n.tourAlbumPagesTitle,
                    body: l10n.tourAlbumPagesBody),
                TourStep(
                    target: _tourTabs,
                    icon: Icons.emoji_events_rounded,
                    title: l10n.tourAlbumTabsTitle,
                    body: l10n.tourAlbumTabsBody),
              ]);
    });
  }

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<AlbumCubit>(context);
    final user = BlocProvider.of<SessionCubit>(context).state.user;
    final archived = widget.archivedEvent;
    if (archived != null) {
      if (user != null) _cubit.start(event: archived, userId: user.id, readOnly: true);
      return;
    }
    _eventCubit = BlocProvider.of<AlbumEventCubit>(context);
    final event = widget.event ?? _eventCubit!.state.single;
    if (event != null || user == null || _eventCubit!.state.loaded) {
      if (event != null && user != null) _cubit.start(event: event, userId: user.id);
      return;
    }
    // Aberta sem o evento antes dos álbuns ativos chegarem (abertura a
    // frio): espera a escuta em vez de mostrar "nenhum álbum".
    _waitingEvent = true;
    _startWhenLoaded(user.id);
  }

  /// Aberta antes dos álbuns ativos chegarem (mostra o carregando).
  bool _waitingEvent = false;

  Future<void> _startWhenLoaded(String userId) async {
    final state = await _eventCubit!.waitLoaded();
    if (!mounted) return;
    setState(() => _waitingEvent = false);
    final event = state.single;
    if (event != null) _cubit.start(event: event, userId: userId);
  }

  @override
  void dispose() {
    // Pacote pedido e não revelado: o selo da home chama para voltar.
    _eventCubit?.refresh();
    super.dispose();
  }

  void _openPages(int index) {
    Navigator.pushNamed(context, AppRoutes.albumPagesPage, arguments: {'cubit': _cubit, 'index': index});
  }

  /// Só o admin: a abertura com um pacote simulado (5 figurinhas sorteadas
  /// do catálogo; novas = as que a conta não tem). Não grava nada.
  void _previewPack(AlbumState state) {
    if (state.stickers.isEmpty) return;
    final random = math.Random();
    final ids = [
      for (var i = 0; i < (state.event?.perPack ?? 5); i++) state.stickers[random.nextInt(state.stickers.length)].id
    ];
    showPackOpening(
      context,
      pack: AlbumPackDTO(
        id: 'preview',
        status: AlbumPackStatus.opened,
        stickers: ids,
        newOnes: ids.where((id) => !state.album.has(id)).toSet().toList(),
      ),
      stickerOf: state.sticker,
      frameOf: (sticker) => albumStyleOf(state, sticker.teamId),
      eventTitle: state.event?.title ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = BlocProvider.of<SessionCubit>(context).state.isAdmin;

    final content = BlocConsumer<AlbumCubit, AlbumState>(
      listener: (context, state) async {
        _onPointsVideo(l10n, state);
        if (state is ErrorAlbumState) {
          showSnackBar(
            context: context,
            message: state.redeemRefusal.isNotEmpty
                ? _redeemRefusalText(l10n, state.redeemRefusal)
                : state.refusal.isNotEmpty
                    ? _refusalText(l10n, state.refusal)
                    : state.errorMessage.isEmpty
                        ? l10n.albumPackFailed
                        : state.errorMessage,
            isSuccess: false,
          );
        }
        // Figurinha resgatada com os pontos: a mesma revelação, com 1 figurinha.
        if (state is StickerRedeemedAlbumState) {
          final id = state.redeem.stickerId;
          await showPackOpening(
            context,
            pack: AlbumPackDTO(id: state.redeem.id, status: AlbumPackStatus.opened, stickers: [id], newOnes: [id]),
            stickerOf: state.sticker,
            frameOf: (sticker) => albumStyleOf(state, sticker.teamId),
            eventTitle: state.event?.title ?? '',
            heading: l10n.albumRedeemHeading,
          );
        }
        if (state is PackOpenedAlbumState && context.mounted) {
          _eventCubit?.refresh();
          await showPackOpening(
            context,
            pack: state.pack,
            stickerOf: state.sticker,
            frameOf: (sticker) => albumStyleOf(state, sticker.teamId),
            eventTitle: state.event?.title ?? '',
            heading: state.arrived ? l10n.albumPackArrived : '',
          );
          // Revelado: sai dos pendentes do aparelho (e abre o próximo guardado).
          await _cubit.revealed(state.pack.id);
          _eventCubit?.refresh();
        }
      },
      builder: (context, state) {
        final referralsOn = BlocProvider.of<ReferralConfigCubit>(context).state.enabled;
        final event = state.event;
        if (event == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: AppColors.primaryDark, foregroundColor: AppColors.white),
            body: _waitingEvent
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : ArenaEmptyState(message: l10n.albumNoEvent, icon: Icons.collections_bookmark_outlined),
          );
        }
        final pages = state.pages;
        if (!state.loading && !_archive) _requestTour();
        final duplicates = [
          for (final s in state.stickers)
            if (state.album.countOf(s.id) > 1) s,
        ];

        final ranking = state.ranking;
        return Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: _tab == _CoverTab.ranking && ranking != null
              ? AlbumMyPositionBar(view: ranking, total: state.stickers.length)
              : _tab == _CoverTab.duplicates && _trade != null && event.tradeOn && !_archive
                  ? AlbumTradeBar(
                      selected: _trade!.length,
                      size: event.tradeSize,
                      opening: state.opening,
                      onCancel: () => setState(() => _trade = null),
                      onAuto: () => setState(
                          () => _trade = AlbumTrade.autoPick(state.stickers, state.album, event.tradeSize).toSet()),
                      onTrade: () => _confirmTrade(state),
                    )
                  : null,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: AppSizes.s250,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.white,
                surfaceTintColor: AppColors.transparent,
                title: Text(
                  event.title,
                  style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18),
                ),
                actions: [
                  // "Divulgar álbum" (admin): arte do evento ativo com as
                  // figurinhas já carregadas.
                  if (isAdmin && event.active && !_archive && !state.loading && state.stickers.isNotEmpty)
                    IconButton(
                      key: const ValueKey('album-promo-share'),
                      tooltip: AppLocalizations.of(context).albumPromoAction,
                      icon: const Icon(Icons.campaign_rounded),
                      onPressed: () => _openPromoArt(state, event),
                    ),
                  if (isAdmin)
                    IconButton(
                      key: const ValueKey('album-admin-settings'),
                      tooltip: AppLocalizations.of(context).albumAdminSettings,
                      icon: const Icon(Icons.settings_rounded),
                      onPressed: () => _openSettings(event),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: _Hero(state: state),
                ),
              ),
              if (state.loading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppColors.primary)))
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, 0),
                  sliver: SliverToBoxAdapter(
                    // Evento encerrado: no lugar do pacotinho, o aviso.
                    child: _archive
                        ? const _ArchivedNotice()
                        // Vídeo premiado: só para quem vê anúncios (AdsGate).
                        : AdsGate(
                            builder: (context, ads) {
                              final videosLeft = ads == null
                                  ? 0
                                  : videosLeftToday(referral: state.referral, config: ads, now: DateTime.now());
                              return PackCard(
                                key: _tourPack,
                                available: state.packReady && !state.opening,
                                opening: state.opening,
                                onOpen: _cubit.openPack,
                                extraPacks: state.extraPacks,
                                onInvite:
                                    referralsOn ? () => Navigator.pushNamed(context, AppRoutes.referralPage) : null,
                                onLongPress: isAdmin ? () => _previewPack(state) : null,
                                nextPackAt: state.nextPackAt,
                                onWatchVideo: ads != null && ads.videoPack ? _cubit.watchVideo : null,
                                videosLeft: videosLeft,
                                videoStatus: state.videoStatus,
                              );
                            },
                          ),
                  ),
                ),
                // Pontos de troca: com os pontos ligados e o álbum incompleto.
                if (!_archive &&
                    event.pointsOn &&
                    state.stickers.isNotEmpty &&
                    state.collected < state.stickers.length)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
                    sliver: SliverToBoxAdapter(
                      // Vídeo que dá pontos: só para quem vê anúncios (AdsGate).
                      child: AdsGate(
                        builder: (context, ads) {
                          final video = _pointsVideoAction(state, ads);
                          return AlbumPointsCard(
                            points: state.points!,
                            busy: state.redeemStatus.busy,
                            onChoose: () => _chooseRedeem(state, onWatchVideo: video),
                            onWatchVideo: video,
                            videosLeft: ads == null
                                ? 0
                                : pointsVideosLeftToday(referral: state.referral, config: ads, now: DateTime.now()),
                            videoStatus: state.pointsVideoStatus,
                          );
                        },
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, AppSizes.s12),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      key: _tourTabs,
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s8,
                      children: [
                        ArenaChoiceChip(
                          label: event.isChampionship ? l10n.albumTabPages : l10n.albumTabTeams,
                          icon: Icons.grid_view_rounded,
                          selected: _tab == _CoverTab.teams,
                          onTap: () => setState(() {
                            _tab = _CoverTab.teams;
                            _trade = null;
                          }),
                        ),
                        ArenaChoiceChip(
                          label: l10n.albumTabDuplicates(duplicates.length),
                          icon: Icons.copy_all_rounded,
                          selected: _tab == _CoverTab.duplicates,
                          onTap: () => setState(() => _tab = _CoverTab.duplicates),
                        ),
                        ArenaChoiceChip(
                          label: l10n.albumTabRanking,
                          icon: Icons.emoji_events_outlined,
                          selected: _tab == _CoverTab.ranking,
                          onTap: () {
                            setState(() {
                              _tab = _CoverTab.ranking;
                              _trade = null;
                            });
                            _cubit.loadRanking();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Troca de repetidas por pacotinho (com a troca ligada no evento).
                if (_tab == _CoverTab.duplicates && event.tradeOn && _trade == null && !_archive)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s12),
                    sliver: SliverToBoxAdapter(
                      // Vídeo que libera troca: só para quem vê anúncios (AdsGate).
                      child: AdsGate(
                        builder: (context, ads) {
                          final now = DateTime.now();
                          final extraTrades = state.referral.extraTrades;
                          final free = AlbumTrade.freeTradesLeft(event, state.album, now);
                          return AlbumTradeCard(
                            size: event.tradeSize,
                            distinctDuplicates: duplicates.length,
                            tradesLeft: AlbumTrade.tradesLeft(event, state.album, now, extraTrades: extraTrades),
                            unlockedByVideo: free > 0 ? 0 : extraTrades,
                            opening: state.opening,
                            onStart: () => setState(() => _trade = <String>{}),
                            onWatchVideo: ads != null && ads.videoTrade ? _cubit.watchTradeVideo : null,
                            tradeVideosLeft:
                                ads == null ? 0 : tradeVideosLeftToday(referral: state.referral, config: ads, now: now),
                            videoStatus: state.tradeVideoStatus,
                          );
                        },
                      ),
                    ),
                  ),
                if (_tab == _CoverTab.teams && pages.isEmpty)
                  SliverToBoxAdapter(child: ArenaEmptyState(message: l10n.albumEmpty, icon: Icons.style_outlined))
                else if (_tab == _CoverTab.teams)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, safeBottom(context, AppSizes.s32)),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: AppSizes.s12,
                        crossAxisSpacing: AppSizes.s12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: pages.length,
                      itemBuilder: (context, i) => TeamIndexCard(
                        key: i == 0 ? _tourFirstTeam : null,
                        page: pages[i],
                        album: state.album,
                        crestUrl: albumCrestOf(state, pages[i].teamId),
                        accent: albumAccentOf(state, pages[i].teamId),
                        onTap: () => _openPages(i),
                      ),
                    ),
                  )
                else if (_tab == _CoverTab.ranking)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s32),
                    sliver: SliverToBoxAdapter(
                      child: AlbumRankingSection(
                        view: state.ranking,
                        loading: state.rankingLoading,
                        total: state.stickers.length,
                        userId: BlocProvider.of<SessionCubit>(context).state.user?.id ?? '',
                        onRefresh: () => _cubit.loadRanking(force: true),
                        onShare: ranking == null || ranking.top.isEmpty
                            ? null
                            : () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.albumRankingArtPage,
                                  arguments: AlbumRankingArtData.of(
                                    view: ranking,
                                    total: state.stickers.length,
                                    eventTitle: event.title,
                                    userId: BlocProvider.of<SessionCubit>(context).state.user?.id ?? '',
                                  ),
                                ),
                      ),
                    ),
                  )
                else if (duplicates.isEmpty)
                  SliverToBoxAdapter(
                    child: ArenaEmptyState(message: l10n.albumNoDuplicates, icon: Icons.copy_all_outlined),
                  )
                else
                  SliverPadding(
                    padding:
                        EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s6, AppSizes.s16, safeBottom(context, AppSizes.s32)),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: AppSizes.s16,
                        crossAxisSpacing: AppSizes.s12,
                        childAspectRatio: 3 / 4,
                      ),
                      itemCount: duplicates.length,
                      itemBuilder: (context, i) {
                        final card = StickerCard(
                          sticker: duplicates[i],
                          style: albumStyleOf(state, duplicates[i].teamId),
                          count: state.album.countOf(duplicates[i].id),
                        );
                        final picked = _trade;
                        if (picked == null) return card;
                        return AlbumTradeSelectable(
                          stickerId: duplicates[i].id,
                          selected: picked.contains(duplicates[i].id),
                          onTap: () => _togglePick(duplicates[i].id, event.tradeSize),
                          child: card,
                        );
                      },
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
    // Evento encerrado: nenhum pacotinho a esperar.
    return _archive ? content : PackWaitingListener(child: content);
  }
}

/// Faixa do álbum de evento encerrado (aberto por "Minhas conquistas").
class _ArchivedNotice extends StatelessWidget {
  const _ArchivedNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('album-archived'),
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppSizes.s12)),
      child: Row(
        children: [
          const Icon(Icons.lock_clock_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s10),
          Expanded(
            child: Text(
              l10n.albumArchivedNotice,
              style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Herói da capa: fundo escuro com listras diagonais, o anel com a % e os
/// números (coladas, faltam, repetidas).
class _Hero extends StatelessWidget {
  final AlbumState state;

  const _Hero({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = state.stickers.length;
    final collected = state.collected;
    final percent = total == 0 ? 0 : (collected * 100 / total).floor();
    final rares = state.stickers.where((s) => s.rare).toList();

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primaryMedium],
            ),
          ),
        ),
        CustomPaint(painter: StripesPainter(color: AppColors.white.withValues(alpha: 0.04), diagonal: true)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s60, AppSizes.s20, AppSizes.s20),
            child: Row(
              children: [
                AlbumProgressRing(
                  value: total == 0 ? 0 : collected / total,
                  size: AppSizes.s120,
                  stroke: AppSizes.s10,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$percent%', style: AppTypography.display(color: AppColors.white)),
                      Text(
                        l10n.albumCompleted,
                        style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.s20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Stat(value: collected, label: l10n.albumStatCollected, color: AppColors.googleYellow),
                      _Stat(value: total - collected, label: l10n.albumStatMissing, color: AppColors.white),
                      _Stat(
                        value: state.album.duplicates(state.stickers),
                        label: l10n.albumStatDuplicates,
                        color: AppColors.whiteSoft,
                      ),
                      if (rares.isNotEmpty)
                        _Stat(
                          value: rares.where((s) => state.album.has(s.id)).length,
                          label: l10n.albumStatRares(rares.length),
                          color: AppColors.gold,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: AppSizes.s48,
            child: Text('$value', style: AppTypography.title(color: color).copyWith(fontSize: AppSizes.s22)),
          ),
          Text(label, style: AppTypography.subtitle(color: AppColors.whiteSoft)),
        ],
      ),
    );
  }
}

/// Abas da capa: índice dos times, repetidas e o ranking de colecionadores.
enum _CoverTab { teams, duplicates, ranking }
