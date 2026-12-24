import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_stream_sheet.dart';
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
import 'package:arena_soccer/features/matches/presentation/widgets/match_selection_bar.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/bulk_edit_matches_sheet.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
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
class MatchesList extends StatefulWidget {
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
    this.selection,
  });

  /// Modo seleção ("Editar várias"); nulo = a lista cria o dela (só pelo
  /// segurar). A tela passa o seu para o ícone "Selecionar" da barra.
  final MatchSelectionController? selection;

  @override
  State<MatchesList> createState() => _MatchesListState();
}

class _MatchesListState extends State<MatchesList> {
  MatchSelectionController? _own;

  MatchSelectionController get _selection => widget.selection ?? (_own ??= MatchSelectionController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _openVoting(BuildContext context, MatchDTO match) {
    Navigator.pushNamed(
      context,
      match.isVotingOpen ? AppRoutes.voteBestPlayerPage : AppRoutes.electedPlayerPage,
      arguments: {'match': match, 'season': widget.season},
    );
  }

  /// "Editar placar": os gols da partida com autor e assistência (o stream
  /// traz o placar novo).
  Future<void> _editScore(BuildContext context, MatchDTO match) async {
    final state = BlocProvider.of<MatchesCubit>(context).state;
    await showMatchGoalsSheet(
      context,
      match: match,
      season: widget.season,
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

  /// "Acompanhar ao vivo": a transmissão do YouTube com o placar que a
  /// lista já ouve.
  Future<void> _watchStream(BuildContext context, MatchDTO match) {
    final cubit = BlocProvider.of<MatchesCubit>(context);
    return showMatchStreamSheet(
      context,
      match: match,
      season: widget.season,
      homeCrest: cubit.state.crestOf(match.homeTeam),
      awayCrest: cubit.state.crestOf(match.awayTeam),
      updates: cubit.stream.expand((state) => state.matches.where((m) => m.id == match.id)),
    );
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
    await confirmCloseVoting(context, match: match, season: widget.season, onClose: () => cubit.toggleVoting(match));
  }

  /// Pausa ou retoma a votação aberta (os votos ficam).
  Future<void> _pauseVoting(BuildContext context, MatchDTO match) async {
    final l10n = AppLocalizations.of(context);
    final paused = !match.isVotingPaused;
    final saved = await BlocProvider.of<MatchesCubit>(context).setVotingPaused(match, paused);
    if (!saved || !context.mounted) return;
    showSnackBar(context: context, message: paused ? l10n.matchesVotingPaused : l10n.matchesVotingResumed);
  }

  /// "Editar várias": folha dos campos, confirmação com o resumo e a gravação
  /// em lote. Salvo (ou nada mudou), sai da seleção; falha mantém.
  Future<void> _bulkEdit(BuildContext context, List<MatchDTO> matches) async {
    if (matches.isEmpty) return;
    final cubit = BlocProvider.of<MatchesCubit>(context);
    final l10n = AppLocalizations.of(context);
    final edit = await showBulkEditMatchesSheet(context, matches: matches);
    if (edit == null || !context.mounted) return;
    final changed = edit.applicable(matches).length;
    if (changed == 0) {
      showSnackBar(context: context, message: l10n.bulkEditNothingChanged);
      _selection.exit();
      return;
    }
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.bulkEditConfirmTitle,
      message: bulkEditSummaryText(l10n, edit, changed),
      confirmLabel: l10n.playersPhotoSave,
      icon: Icons.edit_calendar_rounded,
    );
    if (!confirmed || !context.mounted) return;
    final saved = await cubit.bulkUpdateInfo(matches, edit);
    if (saved == null || !context.mounted) return;
    showSnackBar(context: context, message: saved == 0 ? l10n.bulkEditNothingChanged : l10n.bulkEditSaved(saved));
    _selection.exit();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _selection, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final l10n = AppLocalizations.of(context);
    final selection = _selection;
    final selecting = selection.active;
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
        final filter = widget.matchFilter;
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
          placeholder =
              ArenaEmptyState(message: widget.emptyMessage ?? l10n.matchesEmpty, icon: Icons.sports_soccer_outlined);
        } else if (state.visibleMatches.isEmpty) {
          placeholder = ArenaEmptyState(message: l10n.matchesEmptyForTeam, icon: Icons.filter_alt_off_outlined);
        } else if (filter != null && shown.isEmpty) {
          placeholder =
              ArenaEmptyState(message: widget.emptyMessage ?? l10n.matchesEmpty, icon: Icons.event_busy_outlined);
        } else {
          placeholder = null;
        }

        Widget matchCard(MatchDTO match) => MatchCard(
              match: match,
              selecting: selecting && manages(match),
              selected: selecting && selection.contains(match.id),
              onLongPress:
                  manages(match) ? () => selecting ? selection.toggle(match.id) : selection.start(match.id) : null,
              compact: widget.compact,
              championshipLabel: widget.championshipLabelOf?.call(match),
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
                  'season': widget.season,
                  'homeCrest': state.crestOf(match.homeTeam),
                  'awayCrest': state.crestOf(match.awayTeam),
                  'homeColor': colorFromHex(state.colorOf(match.homeTeam) ?? ''),
                  'awayColor': colorFromHex(state.colorOf(match.awayTeam) ?? ''),
                },
              ),
              onDelete: () => _confirmDelete(context, match),
              onEditInfo: manages(match) ? () => _editInfo(context, match) : null,
              onWatchStream: () => _watchStream(context, match),
              onTap: selecting
                  ? () => selection.toggle(match.id)
                  : () => Navigator.pushNamed(
                        context,
                        AppRoutes.matchDetailsPage,
                        arguments: {
                          'match': match,
                          'season': widget.season,
                          'homeCrest': state.crestOf(match.homeTeam),
                          'awayCrest': state.crestOf(match.awayTeam),
                          'homeColor': colorFromHex(state.colorOf(match.homeTeam) ?? ''),
                          'awayColor': colorFromHex(state.colorOf(match.awayTeam) ?? ''),
                          'championshipLabel': widget.championshipLabelOf?.call(match),
                        },
                      ),
              // Admin: lança um card de gol desta partida (e atualiza o placar dela).
              // Antes do jogo: arte de divulgação; admin e atleta da partida
              // escolhem entre ela e a arte do atleta.
              onShareArt: () => openMatchArt(
                context,
                match: match,
                season: widget.season,
                isAdmin: isAdmin,
                myPlayer: BlocProvider.of<MyPlayerCubit>(context).state.player,
              ),
              onPredict: () => showPredictionSheet(
                context,
                match: match,
                season: widget.season,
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
              onExport:
                  manages(match) ? () => showMatchReportExport(context, match: match, season: widget.season) : null,
              onQrCode: manages(match)
                  ? () => openMatchQr(
                        context,
                        match: match,
                        season: widget.season,
                        homeCrest: state.crestOf(match.homeTeam),
                        awayCrest: state.crestOf(match.awayTeam),
                      )
                  : null,
              onGoalCard: manages(match)
                  ? () => Navigator.pushNamed(
                        context,
                        AppRoutes.goalNotificationPage,
                        arguments: {'match': match, 'season': widget.season},
                      )
                  : null,
            );

        // Na seleção, quem não gerencia a partida fica apagado e sem toque.
        Widget card(MatchDTO match) {
          final built = matchCard(match);
          if (!selecting || manages(match)) return built;
          return IgnorePointer(child: Opacity(opacity: 0.4, child: built));
        }

        // "Selecionar o dia"/"Desmarcar": só as partidas que a conta gerencia.
        Widget? dayAction(List<MatchDTO> matches) {
          if (!selecting) return null;
          final ids = [
            for (final m in matches)
              if (manages(m)) m.id
          ];
          if (ids.isEmpty) return null;
          final all = ids.every(selection.contains);
          return TextButton(
            key: ValueKey('match-select-day-${matches.first.date}'),
            onPressed: () => selection.setAll(ids, !all),
            style: TextButton.styleFrom(
              foregroundColor: ArenaPalette.of(context).primaryDark,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
            ),
            child: Text(all ? l10n.matchesUnselectDay : l10n.matchesSelectDay),
          );
        }

        final selectedMatches = [
          for (final m in state.matches)
            if (selection.contains(m.id) && manages(m)) m
        ];

        final teams = state.teams;
        final list = ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.fromLTRB(
            AppSizes.s16,
            AppSizes.s20,
            AppSizes.s16,
            selecting ? safeBottom(context, AppSizes.s100) : AppSizes.s100,
          ),
          children: [
            if (widget.header != null) widget.header!,
            if (widget.groupByDate && state.matches.isNotEmpty) ...[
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
            else if (widget.groupByDate)
              for (final day in state.days) ...[
                _DayHeader(
                  title: day.date.isEmpty ? l10n.matchesNoDate : day.date,
                  count: l10n.matchesDayCount(day.matches.length),
                  action: dayAction(day.matches),
                ),
                for (final match in day.matches) card(match),
              ]
            else
              for (final match in shown) card(match),
          ],
        );
        return PopScope(
          // Voltar sai da seleção antes de sair da tela.
          canPop: !selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) selection.exit();
          },
          child: Stack(
            children: [
              list,
              if (selecting)
                Positioned(
                  left: AppSizes.s12,
                  right: AppSizes.s12,
                  bottom: AppSizes.s12,
                  child: MatchSelectionBar(
                    count: selectedMatches.length,
                    onCancel: selection.exit,
                    onEdit: selectedMatches.isEmpty ? null : () => _bulkEdit(context, selectedMatches),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "08/06  ·  2 jogos" acima das partidas do dia.
class _DayHeader extends StatelessWidget {
  final String title;
  final String count;

  /// "Selecionar o dia"/"Desmarcar" no modo seleção; nulo = sem o botão.
  final Widget? action;

  const _DayHeader({required this.title, required this.count, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s14, AppSizes.s4, AppSizes.s10),
      child: Row(
        children: [
          Icon(Icons.event_rounded, size: AppSizes.s18, color: ArenaPalette.of(context).primaryDark),
          const SizedBox(width: AppSizes.s8),
          Flexible(
            flex: 2,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
            ),
          ),
          const SizedBox(width: AppSizes.s8),
          // Na seleção, o botão do dia toma o lugar do traço.
          if (action == null) ...[
            Text(count, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            const SizedBox(width: AppSizes.s12),
            const Expanded(child: Divider(height: 1, thickness: 1, color: AppColors.greyLight)),
          ] else ...[
            Expanded(
              child: Text(
                count,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ),
            action!,
          ],
        ],
      ),
    );
  }
}
