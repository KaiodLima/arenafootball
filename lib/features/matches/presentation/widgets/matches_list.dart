import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/close_voting_preview_sheet.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/match_art_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_report_export.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/matches/domain/match_manage_access.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_goals_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/edit_match_info_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_summary_card.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/team_filter_chips.dart';
import 'package:arena_soccer/features/predictions/presentation/widgets/prediction_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/delay_match_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/start_match_sheet.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';
import 'package:arena_soccer/features/qr_codes/presentation/page/qr_poster_page.dart';

/// Lista de partidas do [MatchesCubit] do contexto (usada pela aba de
/// tabelas, com as partidas do dia, e pela tela "todos os jogos"). Com
/// [groupByDate] ("todos os jogos"), mostra o resumo, o filtro por time e as
/// partidas agrupadas por data.
class MatchesList extends StatelessWidget {
  /// Temporada da lista: as telas de votação leem os jogadores dela.
  final String season;

  /// Conteúdo antes dos cards (ex.: atalhos e título da seção na aba de tabelas).
  final Widget? header;

  final bool groupByDate;

  /// Mensagem quando não há partidas no recorte (padrão: "Nenhuma partida cadastrada").
  final String? emptyMessage;

  /// Etiqueta da competição em cada card (nulo = sem etiqueta).
  final String? Function(MatchDTO match)? championshipLabelOf;

  /// Cards compactos em linha (lista longa, "Todos os jogos").
  final bool compact;

  /// Recorte no app sobre as partidas do cubit (ex.: o dia escolhido no
  /// calendário da aba Tabelas), mostradas pelo horário; nulo = todas.
  final bool Function(MatchDTO match)? matchFilter;

  const MatchesList({
    this.compact = false,
    super.key,
    required this.season,
    this.header,
    this.groupByDate = false,
    this.emptyMessage,
    this.championshipLabelOf,
    this.matchFilter,
  });

  void _openVoting(BuildContext context, MatchDTO match) {
    Navigator.pushNamed(
      context,
      match.isVotingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
      arguments: {'match': match, 'season': season},
    );
  }

  /// "Editar placar": os gols da partida com autor e assistência (o stream
  /// traz o placar novo).
  Future<void> _editScore(BuildContext context, MatchDTO match) async {
    final state = BlocProvider.of<MatchesCubit>(context).state;
    await showMatchGoalsSheet(
      context,
      match: match,
      season: season,
      homeCrest: state.crestOf(match.homeTeam),
      awayCrest: state.crestOf(match.awayTeam),
    );
  }

  /// "Editar partida": data, horário, duração e local.
  Future<void> _editInfo(BuildContext context, MatchDTO match) async {
    final cubit = BlocProvider.of<MatchesCubit>(context);
    final l10n = AppLocalizations.of(context);
    final info = await showEditMatchInfoSheet(
      context,
      match: match,
      homeCrest: cubit.state.crestOf(match.homeTeam),
      awayCrest: cubit.state.crestOf(match.awayTeam),
    );
    if (info == null) return;
    final saved = await cubit.updateInfo(match, info);
    if (saved && context.mounted) showSnackBar(context: context, message: l10n.matchEditInfoSaved);
  }

  Future<void> _confirmDelete(BuildContext context, MatchDTO match) async {
    final cubit = BlocProvider.of<MatchesCubit>(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.matchesDeleteConfirm,
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await cubit.delete(match);
  }

  /// Abrir a votação é direto; encerrar passa pela prévia do resultado.
  Future<void> _toggleVoting(BuildContext context, MatchDTO match) async {
    final cubit = BlocProvider.of<MatchesCubit>(context);
    if (!match.isVotingOpen) return cubit.toggleVoting(match);
    await confirmCloseVoting(context, match: match, season: season, onClose: () => cubit.toggleVoting(match));
  }

  /// Pausa ou retoma a votação aberta (os votos ficam).
  Future<void> _pauseVoting(BuildContext context, MatchDTO match) async {
    final l10n = AppLocalizations.of(context);
    final paused = !match.isVotingPaused;
    final saved = await BlocProvider.of<MatchesCubit>(context).setVotingPaused(match, paused);
    if (!saved || !context.mounted) return;
    showSnackBar(context: context, message: paused ? l10n.matchesVotingPaused : l10n.matchesVotingResumed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final isAdmin = session.isAdmin;
    // Organizador: gerencia as partidas das competições dele.
    final organizerIds = context.watch<OrganizerModeCubit>().state.championships.map((c) => c.championshipId).toSet();
    bool manages(MatchDTO match) => canManageMatch(match, isAdmin: isAdmin, organizerChampionshipIds: organizerIds);
    final user = session.user;
    // Chips de time (só o nome); a partida usa os ids quando tem.
    bool isFavoriteTeam(String team) => user?.isFavorite(name: team) ?? false;
    bool isFavoriteMatch(MatchDTO match) =>
        user != null &&
        (user.isFavorite(id: match.homeTeamId, name: match.homeTeam) ||
            user.isFavorite(id: match.awayTeamId, name: match.awayTeam));

    return BlocConsumer<MatchesCubit, MatchesState>(
      listener: (context, state) {
        // Com a lista vazia o erro já aparece na tela; aqui só o de ação.
        if (state is ErrorMatchesState && state.matches.isNotEmpty) {
          showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
        }
      },
      builder: (context, state) {
        final filter = matchFilter;
        final shown = filter == null ? state.visibleMatches : sortByKickoff(state.visibleMatches.where(filter));
        final Widget? placeholder;
        if (state is LoadingMatchesState && state.matches.isEmpty) {
          placeholder = Padding(
            padding: EdgeInsets.only(top: AppSizes.s48),
            child: Center(child: CircularProgressIndicator(color: ArenaPalette.of(context).primary)),
          );
        } else if (state is ErrorMatchesState && state.matches.isEmpty) {
          placeholder = ArenaEmptyState.error(message: l10n.matchesLoadError);
        } else if (state.matches.isEmpty) {
          placeholder = ArenaEmptyState(message: emptyMessage ?? l10n.matchesEmpty, icon: Icons.sports_soccer_outlined);
        } else if (state.visibleMatches.isEmpty) {
          placeholder = ArenaEmptyState(message: l10n.matchesEmptyForTeam, icon: Icons.filter_alt_off_outlined);
        } else if (filter != null && shown.isEmpty) {
          placeholder = ArenaEmptyState(message: emptyMessage ?? l10n.matchesEmpty, icon: Icons.event_busy_outlined);
        } else {
          placeholder = null;
        }

        Widget card(MatchDTO match) => MatchCard(
              match: match,
              compact: compact,
              championshipLabel: championshipLabelOf?.call(match),
              isAdmin: manages(match),
              canDelete: isAdmin,
              homeCrest: state.crestOf(match.homeTeam),
              awayCrest: state.crestOf(match.awayTeam),
              homeColor: colorFromHex(state.colorOf(match.homeTeam) ?? ''),
              awayColor: colorFromHex(state.colorOf(match.awayTeam) ?? ''),
              isFavorite: isFavoriteMatch(match),
              isFavoriteTeam: isFavoriteTeam,
              onVotingTap: () => _openVoting(context, match),
              onToggleVoting: () => _toggleVoting(context, match),
              onPauseVoting: () => _pauseVoting(context, match),
              onEditScore: () => _editScore(context, match),
              onManage: () => Navigator.pushNamed(
                context,
                AppRoutes.matchReportPage,
                arguments: {
                  'match': match,
                  'season': season,
                  'homeCrest': state.crestOf(match.homeTeam),
                  'awayCrest': state.crestOf(match.awayTeam),
                  'homeColor': colorFromHex(state.colorOf(match.homeTeam) ?? ''),
                  'awayColor': colorFromHex(state.colorOf(match.awayTeam) ?? ''),
                },
              ),
              onDelete: () => _confirmDelete(context, match),
              onEditInfo: manages(match) ? () => _editInfo(context, match) : null,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.matchDetailsPage,
                arguments: {
                  'match': match,
                  'season': season,
                  'homeCrest': state.crestOf(match.homeTeam),
                  'awayCrest': state.crestOf(match.awayTeam),
                  'homeColor': colorFromHex(state.colorOf(match.homeTeam) ?? ''),
                  'awayColor': colorFromHex(state.colorOf(match.awayTeam) ?? ''),
                  'championshipLabel': championshipLabelOf?.call(match),
                },
              ),
              // Admin: lança um card de gol desta partida (e atualiza o placar dela).
              // Antes do jogo: arte de divulgação; admin e atleta da partida
              // escolhem entre ela e a arte do atleta.
              onShareArt: () => openMatchArt(
                context,
                match: match,
                season: season,
                isAdmin: isAdmin,
                myPlayer: BlocProvider.of<MyPlayerCubit>(context).state.player,
              ),
              onPredict: () => showPredictionSheet(
                context,
                match: match,
                season: season,
                homeCrest: state.crestOf(match.homeTeam),
                awayCrest: state.crestOf(match.awayTeam),
              ),
              onSetPhase: manages(match)
                  ? (phase) => runMatchPhase(
                        context,
                        match: match,
                        phase: phase,
                        apply: (phase, offset) =>
                            BlocProvider.of<MatchesCubit>(context).setPhase(match, phase, offsetMinutes: offset),
                      )
                  : null,
              onDelay: manages(match)
                  ? () => showDelayMatchSheet(
                        context,
                        match: match,
                        canStartNow: canStartMatchNow(match, MatchCardStatus.of(match, DateTime.now())),
                        onDelay: (time) => BlocProvider.of<MatchesCubit>(context).delay(match, time),
                        onStartNow: (offset) => BlocProvider.of<MatchesCubit>(context)
                            .setPhase(match, MatchPhase.start, offsetMinutes: offset),
                        onPause: () => BlocProvider.of<MatchesCubit>(context).setPhase(match, MatchPhase.wait),
                      )
                  : null,
              onExport: manages(match) ? () => showMatchReportExport(context, match: match, season: season) : null,
              onQrCode: manages(match)
                  ? () => openMatchQr(
                        context,
                        match: match,
                        season: season,
                        homeCrest: state.crestOf(match.homeTeam),
                        awayCrest: state.crestOf(match.awayTeam),
                      )
                  : null,
              onGoalCard: manages(match)
                  ? () => Navigator.pushNamed(
                        context,
                        AppRoutes.goalNotificationPage,
                        arguments: {'match': match, 'season': season},
                      )
                  : null,
            );

        final teams = state.teams;
        return ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, AppSizes.s100),
          children: [
            if (header != null) header!,
            if (groupByDate && state.matches.isNotEmpty) ...[
              MatchesSummaryCard(summary: state.summary),
              const SizedBox(height: AppSizes.s14),
              TeamFilterChips(
                teams: teams,
                selected: state.teamFilter,
                favoriteTeam: teams.where(isFavoriteTeam).firstOrNull,
                crestOf: state.crestOf,
                onSelected: BlocProvider.of<MatchesCubit>(context).setTeamFilter,
              ),
              const SizedBox(height: AppSizes.s6),
            ],
            if (placeholder != null)
              placeholder
            else if (groupByDate)
              for (final day in state.days) ...[
                _DayHeader(
                  title: day.date.isEmpty ? l10n.matchesNoDate : day.date,
                  count: l10n.matchesDayCount(day.matches.length),
                ),
                for (final match in day.matches) card(match),
              ]
            else
              for (final match in shown) card(match),
          ],
        );
      },
    );
  }
}

/// "08/06  ·  2 jogos" acima das partidas do dia.
class _DayHeader extends StatelessWidget {
  final String title;
  final String count;

  const _DayHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s14, AppSizes.s4, AppSizes.s10),
      child: Row(
        children: [
          Icon(Icons.event_rounded, size: AppSizes.s18, color: ArenaPalette.of(context).primaryDark),
          const SizedBox(width: AppSizes.s8),
          Text(title, style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
          const SizedBox(width: AppSizes.s8),
          Text(count, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          const SizedBox(width: AppSizes.s12),
          const Expanded(child: Divider(height: 1, thickness: 1, color: AppColors.greyLight)),
        ],
      ),
    );
  }
}
