import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_stream_sheet.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/close_voting_preview_sheet.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/set_best_player_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_report_export.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/matches/domain/match_manage_access.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_details_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_details/match_details_header.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_details/match_details_sections.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_details/match_lineup_pitch.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/edit_match_info_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_goals_sheet.dart';
import 'package:arena_soccer/features/predictions/presentation/widgets/match_prediction_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/card_menu_button.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/delay_match_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/start_match_sheet.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/features/qr_codes/presentation/page/qr_poster_page.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';

/// Detalhes da partida: cabeçalho com as cores dos dois times, escudos e
/// placar (antes do jogo, o horário), depois os gols em linha do tempo, o
/// melhor da partida e os elencos. O admin edita o placar, lança o card de
/// gol e abre/fecha a votação pelo menu ⋮.
class MatchDetailsPage extends StatefulWidget {
  final String? season;
  final String? homeCrest;
  final String? awayCrest;
  final Color? homeColor;
  final Color? awayColor;

  /// Nome da competição (ou "Amistoso"); nulo = título genérico.
  final String? championshipLabel;

  /// Link `/aovivo/…`: abre a folha do "Acompanhar ao vivo" ao entrar.
  final bool openStream;

  const MatchDetailsPage({
    super.key,
    this.season,
    this.homeCrest,
    this.awayCrest,
    this.homeColor,
    this.awayColor,
    this.championshipLabel,
    this.openStream = false,
  });

  /// Cor do fundo do cabeçalho: sem cor ou cor clara (o texto é branco) cai
  /// no verde escuro do app.
  static Color headerColor(Color? color) =>
      color == null || isLightColor(color) ? AppColors.primaryDark : Color.lerp(color, AppColors.black, 0.2)!;

  @override
  State<MatchDetailsPage> createState() => _MatchDetailsPageState();
}

class _MatchDetailsPageState extends State<MatchDetailsPage> {
  final _tourArt = GlobalKey();
  final _tourBestPlayer = GlobalKey();
  final _tourPrediction = GlobalKey();
  final _tourPitch = GlobalKey();
  bool _tourRequested = false;

  String? get season => widget.season;
  String? get homeCrest => widget.homeCrest;
  String? get awayCrest => widget.awayCrest;
  Color? get homeColor => widget.homeColor;
  Color? get awayColor => widget.awayColor;
  String? get championshipLabel => widget.championshipLabel;

  @override
  void initState() {
    super.initState();
    if (widget.openStream) {
      // O tour não disputa a tela com a folha da transmissão.
      _tourRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openStreamFromLink());
    }
  }

  /// Link `/aovivo/…`: a folha da transmissão se ela ainda vale; senão o aviso.
  void _openStreamFromLink() {
    if (!mounted) return;
    final cubit = BlocProvider.of<MatchDetailsCubit>(context);
    final match = cubit.state.match;
    if (!matchStreamVisible(match, MatchCardStatus.of(match, DateTime.now()))) {
      showSnackBar(context: context, message: AppLocalizations.of(context).matchStreamEnded, isSuccess: false);
      return;
    }
    showMatchStreamSheet(
      context,
      match: match,
      season: season,
      homeCrest: homeCrest,
      awayCrest: awayCrest,
      updates: cubit.stream.map((state) => state.match),
    );
  }

  /// Tour do detalhe da partida na 1ª visita (arte, craque, palpite e o
  /// campinho das escalações, quando confirmadas).
  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    TourService.request(
      context,
      TourIds.matchDetails,
      () => [
        TourStep(
          target: _tourArt,
          icon: Icons.auto_awesome_rounded,
          title: l10n.tourMatchArtTitle,
          body: l10n.tourMatchArtBody,
          shape: TourShape.circle,
        ),
        TourStep(
          target: _tourBestPlayer,
          icon: Icons.star_rounded,
          title: l10n.tourMatchBestPlayerTitle,
          body: l10n.tourMatchBestPlayerBody,
        ),
        TourStep(
          target: _tourPrediction,
          icon: Icons.sports_soccer_rounded,
          title: l10n.tourMatchPredictionTitle,
          body: l10n.tourMatchPredictionBody,
        ),
        TourStep(
          target: _tourPitch,
          icon: Icons.stadium_rounded,
          title: l10n.tourMatchPitchTitle,
          body: l10n.tourMatchPitchBody,
        ),
      ],
    );
  }

  void _openVoting(BuildContext context, MatchDetailsState state) {
    Navigator.pushNamed(
      context,
      state.match.isVotingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
      arguments: {'match': state.match, 'season': season},
    );
  }

  /// "Definir craque" (quem gerencia): a folha grava e devolve a partida nova.
  Future<void> _setBestPlayer(BuildContext context, MatchDTO match) async {
    final cubit = BlocProvider.of<MatchDetailsCubit>(context);
    final saved = await showSetBestPlayerSheet(context, match: match, season: season);
    if (saved != null) cubit.applyMatch(saved);
  }

  /// Pausa ou retoma a votação aberta (os votos ficam).
  Future<void> _pauseVoting(BuildContext context, MatchDTO match) async {
    final l10n = AppLocalizations.of(context);
    final paused = !match.isVotingPaused;
    final saved = await BlocProvider.of<MatchDetailsCubit>(context).setVotingPaused(paused);
    if (!saved || !context.mounted) return;
    showSnackBar(context: context, message: paused ? l10n.matchesVotingPaused : l10n.matchesVotingResumed);
  }

  /// Abrir a votação é direto; encerrar passa pela prévia do resultado.
  Future<void> _toggleVoting(BuildContext context, MatchDTO match) async {
    final cubit = BlocProvider.of<MatchDetailsCubit>(context);
    if (!match.isVotingOpen) return cubit.toggleVoting();
    await confirmCloseVoting(
      context,
      match: match,
      season: season,
      onClose: cubit.toggleVoting,
      onManual: cubit.applyMatch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = context.watch<SessionCubit>().state.isAdmin;
    final organizerIds = context.watch<OrganizerModeCubit>().state.championships.map((c) => c.championshipId).toSet();
    final cubit = BlocProvider.of<MatchDetailsCubit>(context);

    return BlocConsumer<MatchDetailsCubit, MatchDetailsState>(
      listenWhen: (a, b) => a.errorMessage != b.errorMessage && b.errorMessage != null,
      listener: (context, state) => showSnackBar(context: context, message: state.errorMessage!, isSuccess: false),
      builder: (context, state) {
        final match = state.match;
        final title = [
          championshipLabel ?? l10n.matchDetailsTitle,
          if (match.date.trim().isNotEmpty) match.date.trim(),
        ].join('  ·  ');
        final now = DateTime.now();
        final status = MatchCardStatus.of(match, now);
        final canManage = canManageMatch(match, isAdmin: isAdmin, organizerChampionshipIds: organizerIds);
        final home = MatchDetailsPage.headerColor(homeColor);
        final away = MatchDetailsPage.headerColor(awayColor);
        // Depois dos elencos: o campinho (alvo do tour) já pode estar na tela.
        if (!state.deleted && !state.squadsLoading) _requestTour();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: AppSizes.matchHeaderHeight,
                backgroundColor: home,
                foregroundColor: AppColors.white,
                title: Row(
                  children: [
                    if (championshipLabel != null) ...[
                      const Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: AppSizes.s18),
                      const SizedBox(width: AppSizes.s6),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s14),
                      ),
                    ),
                    // Fase da partida ("GRUPO A", "FINAL"...).
                    if (match.round != null) ...[
                      const SizedBox(width: AppSizes.s6),
                      MatchStageBadge(round: match.round!),
                    ],
                    if (match.matchday != null) ...[
                      const SizedBox(width: AppSizes.s6),
                      MatchdayBadge(matchday: match.matchday!),
                    ],
                    if (match.isTest) ...[
                      const SizedBox(width: AppSizes.s6),
                      const MatchTestBadge(),
                    ],
                  ],
                ),
                actions: [
                  // Arte do resultado para as redes (todos).
                  if (!state.deleted)
                    IconButton(
                      key: _tourArt,
                      tooltip: l10n.shareArtTitle,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.shareArtPage,
                        arguments: {'match': match, 'season': season},
                      ),
                    ),
                  if (canManage && !state.deleted)
                    CardMenuButton(
                      onImage: true,
                      actions: [
                        CardMenuAction(
                          icon: Icons.assignment_rounded,
                          label: l10n.matchReportManage,
                          onSelected: () => Navigator.pushNamed(
                            context,
                            AppRoutes.matchReportPage,
                            arguments: {
                              'match': match,
                              'season': season,
                              'homeCrest': homeCrest,
                              'awayCrest': awayCrest,
                              'homeColor': homeColor,
                              'awayColor': awayColor,
                            },
                          ),
                        ),
                        CardMenuAction(
                          icon: Icons.edit_calendar_rounded,
                          label: l10n.matchEditInfo,
                          onSelected: () async {
                            final info = await showEditMatchInfoSheet(
                              context,
                              match: match,
                              homeCrest: homeCrest,
                              awayCrest: awayCrest,
                            );
                            if (info == null) return;
                            final saved = await cubit.updateInfo(info);
                            if (saved && context.mounted) {
                              showSnackBar(context: context, message: l10n.matchEditInfoSaved);
                            }
                          },
                        ),
                        CardMenuAction(
                          icon: Icons.edit_outlined,
                          label: l10n.matchesEditScore,
                          onSelected: () => showMatchGoalsSheet(
                            context,
                            match: match,
                            season: season,
                            homeCrest: homeCrest,
                            awayCrest: awayCrest,
                          ),
                        ),
                        CardMenuAction(
                          icon: Icons.picture_as_pdf_outlined,
                          label: l10n.matchReportExport,
                          onSelected: () => showMatchReportExport(context, match: match, season: season),
                        ),
                        CardMenuAction(
                          icon: Icons.qr_code_2_rounded,
                          label: match.isVotingOpen ? l10n.qrMatchVote : l10n.qrMatchMatch,
                          onSelected: () => openMatchQr(
                            context,
                            match: match,
                            season: season,
                            homeCrest: homeCrest,
                            awayCrest: awayCrest,
                          ),
                        ),
                        CardMenuAction(
                          icon: Icons.sports_soccer_rounded,
                          label: l10n.matchDetailsGoalCard,
                          onSelected: () => Navigator.pushNamed(
                            context,
                            AppRoutes.goalNotificationPage,
                            arguments: {'match': match, 'season': season},
                          ),
                        ),
                        if (canDelayMatch(match, status))
                          CardMenuAction(
                            icon: Icons.schedule_rounded,
                            label: l10n.matchDelay,
                            onSelected: () => showDelayMatchSheet(
                              context,
                              match: match,
                              canStartNow: canStartMatchNow(match, status),
                              onDelay: cubit.delay,
                              onStartNow: (offset) => cubit.setPhase(MatchPhase.start, offsetMinutes: offset),
                              onPause: () => cubit.setPhase(MatchPhase.wait),
                            ),
                          ),
                        for (final action in matchPhaseActions(l10n, match, status, now))
                          CardMenuAction(
                            icon: action.icon,
                            label: action.label,
                            onSelected: () => runMatchPhase(
                              context,
                              match: match,
                              phase: action.phase,
                              apply: (phase, offset) => cubit.setPhase(phase, offsetMinutes: offset),
                            ),
                          ),
                        CardMenuAction(
                          icon: match.isVotingOpen ? Icons.lock_outline_rounded : Icons.how_to_vote_outlined,
                          label: match.isVotingOpen ? l10n.matchesCloseVoting : l10n.matchesOpenVoting,
                          onSelected: () => _toggleVoting(context, match),
                        ),
                        if (match.isVotingOpen)
                          CardMenuAction(
                            icon: match.isVotingPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                            label: match.isVotingPaused ? l10n.matchesResumeVoting : l10n.matchesPauseVoting,
                            onSelected: () => _pauseVoting(context, match),
                          ),
                        CardMenuAction(
                          icon: Icons.star_outline_rounded,
                          label: l10n.setBestPlayerAction,
                          onSelected: () => _setBestPlayer(context, match),
                        ),
                      ],
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: MatchDetailsHeader(
                    match: match,
                    homeCrest: homeCrest,
                    awayCrest: awayCrest,
                    homeColor: home,
                    awayColor: away,
                  ),
                ),
              ),
              if (state.deleted)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ArenaEmptyState(message: l10n.matchDetailsDeleted, icon: Icons.event_busy_outlined),
                )
              else
                SliverPadding(
                  padding:
                      EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s32)),
                  sliver: SliverList.list(
                    children: [
                      if (matchStreamVisible(match, status))
                        MatchStreamCard(
                          live: status.live,
                          onTap: () => showMatchStreamSheet(
                            context,
                            match: match,
                            season: season,
                            homeCrest: homeCrest,
                            awayCrest: awayCrest,
                            updates: cubit.stream.map((state) => state.match),
                          ),
                        ),
                      MatchGoalsTimeline(match: match),
                      KeyedSubtree(
                        key: _tourBestPlayer,
                        child: MatchBestPlayerCard(
                          match: match,
                          player: state.bestPlayer,
                          onTap: () => _openVoting(context, state),
                          canManage: canManage,
                          onSetBestPlayer: () => _setBestPlayer(context, match),
                        ),
                      ),
                      KeyedSubtree(
                        key: _tourPrediction,
                        child: MatchPredictionCard(
                          match: match,
                          season: season,
                          homeCrest: homeCrest,
                          awayCrest: awayCrest,
                        ),
                      ),
                      if (MatchPitch.visible(match) && !state.squadsLoading)
                        KeyedSubtree(
                          key: _tourPitch,
                          child: MatchLineupPitchCard(
                            match: match,
                            homeSquad: state.homeSquad,
                            awaySquad: state.awaySquad,
                            homeCrest: homeCrest,
                            awayCrest: awayCrest,
                            homeColor: homeColor,
                            awayColor: awayColor,
                            onPlayerTap: (spot, player) => Navigator.pushNamed(
                              context,
                              AppRoutes.playerProfilePage,
                              arguments: {
                                'playerId': spot.playerId,
                                'season': season,
                                'name': player?.name ?? spot.entry.playerName,
                                'player': player,
                              },
                            ),
                          ),
                        ),
                      MatchSquadsCard(
                        match: match,
                        selectedSide: state.selectedSide,
                        lines: state.selectedLines,
                        loading: state.squadsLoading,
                        homeCrest: homeCrest,
                        awayCrest: awayCrest,
                        onSideChanged: cubit.selectSide,
                        onPlayerTap: (player) => Navigator.pushNamed(
                          context,
                          AppRoutes.playerProfilePage,
                          arguments: {'playerId': player.id, 'season': season, 'name': player.name, 'player': player},
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
