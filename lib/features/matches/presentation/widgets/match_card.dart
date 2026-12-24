import 'dart:async';

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_stream_sheet.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/matches/domain/match_start.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/card_menu_button.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';

/// Momento da partida para o centro do card: antes do jogo (horário grande e
/// o dia), em andamento (do horário até horário + duração, ou iniciada na mão
/// pelo admin), encerrada ou só jogada (sem data para saber). O status manual
/// vale mais que o horário.
class MatchCardStatus {
  final bool upcoming;
  final bool live;

  /// Passou do fim, é de dia passado ou o admin encerrou.
  final bool finished;

  /// Intervalo marcado pelo admin (conta como em andamento, relógio parado).
  final bool halfTime;

  /// Pausada pelo admin até começar ("Atrasou" → pausar): sem relógio.
  final bool waiting;

  /// Dias até a partida (0 = hoje, 1 = amanhã); só vale antes do jogo.
  final int dayOffset;

  /// Antes do jogo e sem data ("A definir": `data` vazia).
  final bool undated;

  /// Próximo instante em que o status muda sozinho (início ou fim); nulo = não muda hoje.
  final DateTime? nextChange;

  const MatchCardStatus._({
    this.upcoming = false,
    this.live = false,
    this.finished = false,
    this.halfTime = false,
    this.waiting = false,
    this.dayOffset = 0,
    this.undated = false,
    this.nextChange,
  });

  static const played = MatchCardStatus._();

  /// Antes do jogo, com a data a definir (nem hoje nem amanhã).
  static const undatedUpcoming = MatchCardStatus._(upcoming: true, undated: true, dayOffset: -1);

  /// Dias de hoje até a data "dd/MM" (ou "dd/MM/aaaa") da partida; nulo sem data.
  static int? _dayOffset(MatchDTO match, DateTime now) {
    final parts = match.date.split('/');
    final day = int.tryParse(parts.first.trim());
    final month = parts.length > 1 ? int.tryParse(parts[1].trim()) : null;
    if (day == null || month == null) return null;
    final year = parts.length > 2 ? int.tryParse(parts[2].trim()) : null;
    // "Hoje" é o dia em Brasília, qualquer que seja o fuso do aparelho.
    final local = MatchTime.today(now);
    final today = DateTime.utc(local.year, local.month, local.day);
    var date = DateTime.utc(year ?? local.year, month, day);
    // Data sem ano: janeiro visto em dezembro é do ano que vem.
    if (year == null && date.difference(today).inDays < -180) date = DateTime.utc(local.year + 1, month, day);
    return date.difference(today).inDays;
  }

  /// Hora e minuto de "HH:mm"; nulo se não der para ler.
  static (int, int)? _hourMinute(MatchDTO match) {
    final time = match.time.split(':');
    final hour = int.tryParse(time.first.trim());
    final minute = time.length > 1 ? int.tryParse(time[1].trim()) : 0;
    if (hour == null || minute == null) return null;
    return (hour, minute);
  }

  /// Instante do horário da partida (de Brasília) no dia de hoje; nulo se não der para ler.
  static DateTime? _kickoff(MatchDTO match, DateTime now) {
    final time = _hourMinute(match);
    if (time == null) return null;
    final today = MatchTime.today(now);
    return MatchTime.instant(today.year, today.month, today.day, time.$1, time.$2);
  }

  /// "15:45 – 17:15" (horário até o fim pela duração); só o horário se não der para ler.
  static String timeRange(MatchDTO match) {
    final time = match.time.trim();
    final hourMinute = _hourMinute(match);
    if (hourMinute == null) return time;
    final start = DateTime(2000, 1, 1, hourMinute.$1, hourMinute.$2);
    final end = start.add(Duration(minutes: match.durationMinutes));
    String two(int n) => n.toString().padLeft(2, '0');
    return '$time – ${two(end.hour)}:${two(end.minute)}';
  }

  static MatchCardStatus of(MatchDTO match, DateTime now) {
    final offset = _dayOffset(match, now);
    switch (match.manualStatus) {
      case MatchManualStatus.finished:
        return const MatchCardStatus._(finished: true);
      case MatchManualStatus.waiting:
        // Esquecida pausada: passado o dia, conta como encerrada.
        if (offset != null && offset < 0) return const MatchCardStatus._(finished: true);
        return MatchCardStatus._(waiting: true, dayOffset: offset ?? 0);
      case MatchManualStatus.live || MatchManualStatus.halfTime when offset == null || offset >= 0:
        // Esquecida em andamento/intervalo: encerra sozinha 30 min depois do fim esperado.
        final autoEnd = MatchClock.expectedEnd(match, now)?.add(MatchClock.autoFinishMargin);
        if (autoEnd != null && !now.isBefore(autoEnd)) return const MatchCardStatus._(finished: true);
        return MatchCardStatus._(
          live: true,
          halfTime: match.manualStatus == MatchManualStatus.halfTime,
          nextChange: autoEnd,
        );
      default:
        break;
    }
    final hasGoals = match.homeGoals > 0 || match.awayGoals > 0 || match.goals.isNotEmpty;
    if (offset == null) {
      // Data a definir: ainda vai acontecer (salvo partida antiga com placar).
      if (match.date.trim().isEmpty && !hasGoals) return undatedUpcoming;
      return played;
    }
    if (offset < 0) return const MatchCardStatus._(finished: true);
    final kickoff = offset == 0 ? _kickoff(match, now) : null;
    if (kickoff == null || now.isBefore(kickoff)) {
      return hasGoals
          ? MatchCardStatus._(nextChange: kickoff)
          : MatchCardStatus._(upcoming: true, dayOffset: offset, nextChange: kickoff);
    }
    // Início automático desligado e ninguém iniciou: AGUARDANDO até o fim do
    // dia (sem relógio); no dia seguinte, encerrada (sem resultado).
    if (MatchStart.isManualPending(match)) return const MatchCardStatus._(waiting: true);
    final end = kickoff.add(Duration(minutes: match.durationMinutes));
    if (now.isBefore(end)) return MatchCardStatus._(live: true, nextChange: end);
    return const MatchCardStatus._(finished: true);
  }
}

/// Card de uma partida, com o placar no centro: escudos grandes e nomes
/// embaixo (vencedor em negrito, perdedor esmaecido), uma faixa na cor de cada
/// time nas laterais e, antes do jogo, o horário no lugar do placar. Em cima,
/// a competição e o menu do admin (abrir/fechar votação, editar placar,
/// excluir); embaixo, o local, os gols (expandem autores e passes) e a votação.
/// A data fica no cabeçalho do dia, fora do card.
class MatchCard extends StatefulWidget {
  final MatchDTO match;

  /// Mostra a engrenagem (admin ou organizador da competição).
  final bool isAdmin;

  /// "Apagar partida" na engrenagem (só o admin).
  final bool canDelete;
  final String? homeCrest;
  final String? awayCrest;

  /// Cor principal de cada time (faixa lateral e anel do escudo); nula = verde do app.
  final Color? homeColor;
  final Color? awayColor;

  /// Partida do time do coração do usuário (borda verde + ★).
  final bool isFavorite;

  /// Diz se o time é o do coração, para a ★ ir ao lado certo.
  final bool Function(String teamName) isFavoriteTeam;
  final VoidCallback onVotingTap;
  final VoidCallback onToggleVoting;

  /// "Pausar votação"/"Retomar votação" com a votação aberta (nulo = sem o item).
  final VoidCallback? onPauseVoting;
  final VoidCallback onEditScore;

  /// "Gerenciar partida" (súmula); nulo = sem o item.
  final VoidCallback? onManage;

  /// "Atrasou" (novo horário); nulo = sem o item.
  final VoidCallback? onDelay;
  final VoidCallback onDelete;

  /// Mostra o botão de votação (falso na prévia do cadastro).
  final bool showVoting;

  /// Toque no card (abre os detalhes da partida).
  final VoidCallback? onTap;

  /// Nome da competição (lista de todas as competições); nulo = sem etiqueta.
  final String? championshipLabel;

  /// Admin: "Lançar card de gol" no menu (nulo = sem a ação).
  final VoidCallback? onGoalCard;

  /// Admin/organizador: exporta a súmula em PDF (nulo = sem o item).
  final VoidCallback? onExport;

  /// QR code da votação (aberta) ou da partida (quem gerencia a partida).
  final VoidCallback? onQrCode;

  /// Admin: iniciar, intervalo, 2º tempo ou encerrar na mão (nulo = sem as ações).
  final ValueChanged<MatchPhase>? onSetPhase;

  /// "Palpitar" antes do jogo (nulo = sem a pílula).
  final VoidCallback? onPredict;

  /// "Divulgar partida" antes do jogo: abre a arte de divulgação (nulo = sem o botão).
  final VoidCallback? onShareArt;

  /// "Editar partida" (data, horário, duração e local; nulo = sem o item).
  final VoidCallback? onEditInfo;

  /// "Acompanhar ao vivo": abre a transmissão do YouTube (nulo = sem o botão;
  /// aparece só com o link e no momento certo, `matchStreamVisible`).
  final VoidCallback? onWatchStream;

  /// Agora (só para teste).
  final DateTime? now;

  /// Card compacto em linha (lista "Todos os jogos"): status à esquerda, os
  /// dois times com o placar, os atalhos e o menu à direita.
  final bool compact;

  /// Segurar o card (entra no modo seleção da lista); nulo = sem a ação.
  final VoidCallback? onLongPress;

  /// Modo seleção da lista: sem menu nem atalhos, com a marca no canto (o
  /// toque é o [onTap] que a lista passa: marcar/desmarcar).
  final bool selecting;

  /// Marcada na seleção (borda verde e o check).
  final bool selected;

  const MatchCard({
    super.key,
    required this.match,
    required this.isAdmin,
    this.canDelete = true,
    required this.onVotingTap,
    required this.onToggleVoting,
    this.onPauseVoting,
    required this.onEditScore,
    this.onManage,
    this.onDelay,
    required this.onDelete,
    this.homeCrest,
    this.awayCrest,
    this.homeColor,
    this.awayColor,
    this.isFavorite = false,
    this.isFavoriteTeam = _none,
    this.showVoting = true,
    this.onTap,
    this.championshipLabel,
    this.onGoalCard,
    this.onExport,
    this.onQrCode,
    this.onSetPhase,
    this.onPredict,
    this.onShareArt,
    this.onEditInfo,
    this.onWatchStream,
    this.now,
    this.compact = false,
    this.onLongPress,
    this.selecting = false,
    this.selected = false,
  });

  static bool _none(String _) => false;

  @override
  State<MatchCard> createState() => _MatchCardState();
}

class _MatchCardState extends State<MatchCard> {
  /// Expandido: mostra os gols com autor e assistência.
  bool _expanded = false;

  /// Redesenha quando a partida começa ou termina pelo horário.
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _scheduleStatus();
  }

  @override
  void didUpdateWidget(covariant MatchCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.match != widget.match) _scheduleStatus();
  }

  void _scheduleStatus() {
    _statusTimer?.cancel();
    // Com o relógio fixo (teste), o status não muda.
    if (widget.now != null) return;
    final now = DateTime.now();
    final next = MatchCardStatus.of(widget.match, now).nextChange;
    if (next == null) return;
    _statusTimer = Timer(next.difference(now) + const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {});
      _scheduleStatus();
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) return _buildCompact(context);
    final l10n = AppLocalizations.of(context);
    final match = widget.match;
    final isAdmin = widget.isAdmin;
    final championshipLabel = widget.championshipLabel;
    // Sem cor = verde do app; cor clara (branco) some no card e vira cinza.
    Color accent(Color? color) => color == null
        ? AppColors.primary
        : isLightColor(color)
            ? AppColors.greyLight
            : color;
    final homeColor = accent(widget.homeColor);
    final awayColor = accent(widget.awayColor);
    final hasScorers = match.goals.any((g) => g.hasScorer);
    final now = widget.now ?? DateTime.now();
    final status = MatchCardStatus.of(match, now);
    final homeWon = !status.upcoming && match.homeGoals > match.awayGoals;
    final awayWon = !status.upcoming && match.awayGoals > match.homeGoals;
    final venue = match.venue.trim();
    final round = match.round;
    final hasTop = championshipLabel != null || isAdmin || round != null;
    final predict = status.upcoming && widget.onPredict != null && !widget.selecting;
    final shareArt = status.upcoming && widget.onShareArt != null && !widget.selecting;
    final stream = widget.onWatchStream != null && !widget.selecting && matchStreamVisible(match, status);
    final showVoting = widget.showVoting && !widget.selecting;

    Widget stripe(Color color) => Container(
          width: AppSizes.s4,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppSizes.s2)),
        );

    final content = Padding(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, hasTop ? AppSizes.s4 : AppSizes.s16, AppSizes.s16, AppSizes.s12),
      child: Column(
        children: [
          if (hasTop)
            SizedBox(
              height: AppSizes.s40,
              child: Row(
                children: [
                  if (championshipLabel != null) ...[
                    const Icon(Icons.emoji_events_outlined, size: AppSizes.s14, color: AppColors.textSecondary),
                    const SizedBox(width: AppSizes.s4),
                    Expanded(
                      child: Text(
                        championshipLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  // Fase: "GRUPO A", "SEMIFINAL", "FINAL"...
                  if (round != null) ...[
                    const SizedBox(width: AppSizes.s6),
                    MatchStageBadge(round: round),
                  ],
                  if (match.matchday != null) ...[
                    const SizedBox(width: AppSizes.s6),
                    MatchdayBadge(matchday: match.matchday!),
                  ],
                  if (match.isTest) ...[
                    const SizedBox(width: AppSizes.s6),
                    const MatchTestBadge(),
                  ],
                  // Quem gerencia: início automático desligado e ninguém iniciou ainda.
                  if (isAdmin && !status.finished && MatchStart.isManualPending(match)) ...[
                    const SizedBox(width: AppSizes.s6),
                    Tooltip(
                      message: l10n.matchManualStartBadge,
                      child: const Icon(
                        Icons.back_hand_outlined,
                        key: ValueKey('match-manual-start'),
                        size: AppSizes.s16,
                        color: AppColors.teamOrange,
                      ),
                    ),
                  ],
                  if (isAdmin && !widget.selecting) ...[
                    const SizedBox(width: AppSizes.s6),
                    CardMenuButton(actions: _menuActions(l10n, match, status, now)),
                  ],
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Team(
                  name: match.homeTeam,
                  crest: widget.homeCrest,
                  color: homeColor,
                  won: homeWon,
                  lost: awayWon,
                  isFavorite: widget.isFavoriteTeam(match.homeTeam),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.s8),
                child: _Center(match: match, status: status, now: widget.now),
              ),
              Expanded(
                child: _Team(
                  name: match.awayTeam,
                  crest: widget.awayCrest,
                  color: awayColor,
                  won: awayWon,
                  lost: homeWon,
                  isFavorite: widget.isFavoriteTeam(match.awayTeam),
                ),
              ),
            ],
          ),
          // Expandido: autores e assistências de cada lado.
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded && hasScorers
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s10),
                    child: Column(
                      children: [
                        const Divider(height: 1, color: AppColors.greyLight),
                        const SizedBox(height: AppSizes.s8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _SideGoals(goals: match.goals, side: MatchSide.home, alignEnd: true)),
                            const SizedBox(width: AppSizes.s24),
                            Expanded(child: _SideGoals(goals: match.goals, side: MatchSide.away, alignEnd: false)),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: AppSizes.s12),
          Row(
            children: [
              if (venue.isNotEmpty) ...[
                const Icon(Icons.place_outlined, size: AppSizes.s14, color: AppColors.textSecondary),
                const SizedBox(width: AppSizes.s4),
              ],
              Expanded(
                child: Text(
                  venue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              if (hasScorers) ...[
                _GoalsToggle(expanded: _expanded, onTap: () => setState(() => _expanded = !_expanded)),
                const SizedBox(width: AppSizes.s6),
              ],
              if (stream) ...[
                _StreamChip(live: status.live, onTap: widget.onWatchStream!),
                const SizedBox(width: AppSizes.s6),
              ],
              if (shareArt) ...[
                _ShareArtButton(onTap: widget.onShareArt!),
                const SizedBox(width: AppSizes.s6),
              ],
              if (predict) ...[
                _PredictChip(onTap: widget.onPredict!),
                if (showVoting && match.isVotingOpen) const SizedBox(width: AppSizes.s6),
              ],
              // Antes do jogo, com a pílula do palpite, a votação só aparece se já estiver aberta.
              if (showVoting && (!predict || match.isVotingOpen))
                _VotingChip(isOpen: match.isVotingOpen, paused: match.isVotingPaused, onTap: widget.onVotingTap),
            ],
          ),
        ],
      ),
    );

    return ArenaCard(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      margin: const EdgeInsets.only(bottom: AppSizes.s10),
      child: Container(
        foregroundDecoration: _border(),
        child: Stack(
          children: [
            content,
            Positioned(left: AppSizes.s6, top: AppSizes.s16, bottom: AppSizes.s16, child: stripe(homeColor)),
            Positioned(right: AppSizes.s6, top: AppSizes.s16, bottom: AppSizes.s16, child: stripe(awayColor)),
            if (widget.selecting)
              Positioned(right: AppSizes.s12, top: AppSizes.s10, child: _SelectionMark(widget.selected)),
          ],
        ),
      ),
    );
  }

  /// Borda verde: partida do time do coração ou marcada na seleção.
  BoxDecoration? _border() {
    if (!widget.isFavorite && !widget.selected) return null;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      border: Border.all(
        color: widget.selected ? AppColors.primaryStrong : AppColors.primary,
        width: AppSizes.s2,
      ),
    );
  }

  /// Ações do menu do admin/organizador (as mesmas nos dois layouts).
  List<CardMenuAction> _menuActions(AppLocalizations l10n, MatchDTO match, MatchCardStatus status, DateTime now) => [
        if (widget.onManage != null)
          CardMenuAction(
            icon: Icons.assignment_rounded,
            label: l10n.matchReportManage,
            onSelected: widget.onManage!,
          ),
        if (widget.onEditInfo != null)
          CardMenuAction(
            icon: Icons.edit_calendar_rounded,
            label: l10n.matchEditInfo,
            onSelected: widget.onEditInfo!,
          ),
        CardMenuAction(
          icon: match.isVotingOpen ? Icons.lock_outline_rounded : Icons.how_to_vote_outlined,
          label: match.isVotingOpen ? l10n.matchesCloseVoting : l10n.matchesOpenVoting,
          onSelected: widget.onToggleVoting,
        ),
        if (widget.onPauseVoting != null && match.isVotingOpen)
          CardMenuAction(
            icon: match.isVotingPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: match.isVotingPaused ? l10n.matchesResumeVoting : l10n.matchesPauseVoting,
            onSelected: widget.onPauseVoting!,
          ),
        CardMenuAction(
          icon: Icons.edit_outlined,
          label: l10n.matchesEditScore,
          onSelected: widget.onEditScore,
        ),
        if (widget.onDelay != null && canDelayMatch(match, status))
          CardMenuAction(
            icon: Icons.schedule_rounded,
            label: l10n.matchDelay,
            onSelected: widget.onDelay!,
          ),
        if (widget.onSetPhase != null)
          for (final action in matchPhaseActions(l10n, match, status, now))
            CardMenuAction(
              icon: action.icon,
              label: action.label,
              onSelected: () => widget.onSetPhase!(action.phase),
            ),
        if (widget.onExport != null)
          CardMenuAction(
            icon: Icons.picture_as_pdf_outlined,
            label: l10n.matchReportExport,
            onSelected: widget.onExport!,
          ),
        if (widget.onGoalCard != null)
          CardMenuAction(
            icon: Icons.sports_soccer_rounded,
            label: l10n.matchDetailsGoalCard,
            onSelected: widget.onGoalCard!,
          ),
        if (widget.onQrCode != null)
          CardMenuAction(
            icon: Icons.qr_code_2_rounded,
            label: match.isVotingOpen ? l10n.qrMatchVote : l10n.qrMatchMatch,
            onSelected: widget.onQrCode!,
          ),
        if (widget.canDelete)
          CardMenuAction(
            icon: Icons.delete_outline_rounded,
            label: l10n.matchesDeleteMatch,
            destructive: true,
            onSelected: widget.onDelete,
          ),
      ];

  /// Layout compacto (~64 px): coluna do status, as duas linhas dos times com
  /// o placar e, à direita, palpite/divulgar/votação e o menu.
  Widget _buildCompact(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = widget.match;
    final now = widget.now ?? DateTime.now();
    final status = MatchCardStatus.of(match, now);
    final started = !status.upcoming && !status.waiting;
    final homeWon = started && match.homeGoals > match.awayGoals;
    final awayWon = started && match.awayGoals > match.homeGoals;
    Color accent(Color? color) => color == null
        ? AppColors.primary
        : isLightColor(color)
            ? AppColors.greyLight
            : color;
    final selecting = widget.selecting;
    final predict = status.upcoming && widget.onPredict != null && !selecting;
    final shareArt = status.upcoming && widget.onShareArt != null && !selecting;
    final stream = widget.onWatchStream != null && !selecting && matchStreamVisible(match, status);
    final voting = widget.showVoting && match.isVotingOpen && !selecting;

    Widget action(IconData icon, String tooltip, VoidCallback onTap, {bool strong = false, Color? color, Key? key}) =>
        Tooltip(
          message: tooltip,
          child: InkResponse(
            key: key,
            onTap: onTap,
            radius: AppSizes.s20,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s6),
              child:
                  Icon(icon, size: AppSizes.s18, color: color ?? (strong ? AppColors.primary : AppColors.primaryDark)),
            ),
          ),
        );

    return ArenaCard(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      margin: const EdgeInsets.only(bottom: AppSizes.s6),
      child: Container(
        foregroundDecoration: _border(),
        padding: const EdgeInsets.fromLTRB(AppSizes.s10, AppSizes.s8, AppSizes.s4, AppSizes.s8),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s52,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactStatus(match: match, status: status, now: now),
                  if (match.round != null) ...[
                    const SizedBox(height: AppSizes.s2),
                    FittedBox(fit: BoxFit.scaleDown, child: MatchStageBadge(round: match.round!, compact: true)),
                  ],
                  if (match.matchday != null) ...[
                    const SizedBox(height: AppSizes.s2),
                    FittedBox(fit: BoxFit.scaleDown, child: MatchdayBadge(matchday: match.matchday!, compact: true)),
                  ],
                  if (match.isTest) ...[
                    const SizedBox(height: AppSizes.s2),
                    const FittedBox(fit: BoxFit.scaleDown, child: MatchTestBadge(compact: true)),
                  ],
                ],
              ),
            ),
            Container(
              width: 1,
              height: AppSizes.s36,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
              color: AppColors.greyLight,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactTeam(
                    name: match.homeTeam,
                    crest: widget.homeCrest,
                    color: accent(widget.homeColor),
                    goals: started ? match.homeGoals : null,
                    won: homeWon,
                    lost: awayWon,
                    isFavorite: widget.isFavoriteTeam(match.homeTeam),
                  ),
                  const SizedBox(height: AppSizes.s6),
                  _CompactTeam(
                    name: match.awayTeam,
                    crest: widget.awayCrest,
                    color: accent(widget.awayColor),
                    goals: started ? match.awayGoals : null,
                    won: awayWon,
                    lost: homeWon,
                    isFavorite: widget.isFavoriteTeam(match.awayTeam),
                  ),
                ],
              ),
            ),
            if (stream)
              action(
                Icons.smart_display_rounded,
                l10n.matchStreamWatch,
                widget.onWatchStream!,
                color: AppColors.danger,
                key: const ValueKey('match-stream-action'),
              ),
            if (predict) action(Icons.scoreboard_outlined, l10n.predictionAction, widget.onPredict!),
            if (shareArt) action(Icons.campaign_rounded, l10n.shareArtPreviewTitle, widget.onShareArt!),
            if (voting)
              match.isVotingPaused
                  ? action(Icons.pause_circle_outline_rounded, l10n.matchesVotingPaused, widget.onVotingTap)
                  : action(Icons.how_to_vote_rounded, l10n.matchesVoteAction, widget.onVotingTap, strong: true),
            if (selecting) ...[
              const SizedBox(width: AppSizes.s6),
              Padding(padding: const EdgeInsets.only(right: AppSizes.s6), child: _SelectionMark(widget.selected)),
            ] else if (widget.isAdmin) ...[
              const SizedBox(width: AppSizes.s6),
              CardMenuButton(actions: _menuActions(l10n, match, status, now)),
            ] else if (!predict && !shareArt && !voting && !stream)
              const SizedBox(width: AppSizes.s8),
          ],
        ),
      ),
    );
  }
}

/// Marca da seleção: check verde (marcada) ou o círculo vazio.
class _SelectionMark extends StatelessWidget {
  final bool selected;

  const _SelectionMark(this.selected);

  @override
  Widget build(BuildContext context) {
    return Icon(
      selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
      key: ValueKey(selected ? 'match-selected' : 'match-unselected'),
      size: AppSizes.s24,
      color: selected ? AppColors.primaryStrong : AppColors.textSecondary,
    );
  }
}

/// Centro do card: placar grande com "EM ANDAMENTO" durante a partida,
/// "ENCERRADA" depois do fim (ou a hora, sem data para saber) ou, antes do jogo, a hora grande com "HOJE"/"AMANHÃ"/a data.
class _Center extends StatelessWidget {
  final MatchDTO match;
  final MatchCardStatus status;

  /// Hora fixa (teste); nula = relógio de verdade.
  final DateTime? now;

  const _Center({required this.match, required this.status, this.now});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = match.time.trim();
    final beforeKickoff = status.upcoming || status.waiting;
    final big = beforeKickoff ? (time.isEmpty ? '--:--' : time) : '${match.homeGoals} × ${match.awayGoals}';
    // Atrasada ou pausada (antes do jogo): pílula âmbar e o horário antigo embaixo.
    final delayed = (status.upcoming && match.delayed) || status.waiting;
    final small = status.waiting
        ? l10n.matchCardWaiting
        : delayed
            ? l10n.matchCardDelayed
            : status.upcoming
                ? switch (status.dayOffset) {
                    _ when status.undated => l10n.matchCardUndated,
                    0 => l10n.matchCardToday,
                    1 => l10n.matchCardTomorrow,
                    _ => match.date.trim(),
                  }
                : status.finished
                    ? l10n.matchCardFinished
                    : time;
    // Antes do jogo (verde), atrasada/pausada (âmbar) e encerrada (cinza) vão numa pílula.
    final pill = beforeKickoff || status.finished;
    final pillColor = delayed
        ? AppColors.warning.withValues(alpha: 0.2)
        : status.upcoming
            ? AppColors.primarySoft
            : AppColors.greyLight;
    final pillText = delayed
        ? AppColors.teamOrange
        : status.upcoming
            ? AppColors.primaryDark
            : AppColors.textSecondary;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: AppSizes.s100),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
        child: Column(
          children: [
            Text(
              big,
              maxLines: 1,
              style: AppTypography.display(color: beforeKickoff ? AppColors.primaryDark : AppColors.textPrimary)
                  .copyWith(fontSize: AppSizes.s28, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            if (status.live) ...[
              const SizedBox(height: AppSizes.s4),
              MatchClockBadge(match: match, now: now),
            ] else if (small.isNotEmpty) ...[
              const SizedBox(height: AppSizes.s2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                decoration:
                    pill ? BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(AppSizes.s8)) : null,
                child: Text(
                  small,
                  style: AppTypography.label(color: pillText)
                      .copyWith(fontSize: AppSizes.s12, letterSpacing: pill ? 0.8 : 0),
                ),
              ),
              if (delayed && match.delayed)
                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.s2),
                  child: Text(
                    l10n.matchCardWas(match.originalTime.trim()),
                    style: AppTypography.subtitle().copyWith(
                      fontSize: AppSizes.s12,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Botão "Gols ▾/▴" do rodapé: abre/fecha os autores e passes.
class _GoalsToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _GoalsToggle({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: expanded ? l10n.matchCardHideGoals : l10n.matchCardGoals,
      child: Material(
        color: expanded ? AppColors.primarySoft : AppColors.surface,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.greyLight)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.only(left: AppSizes.s10, right: AppSizes.s4, top: AppSizes.s4, bottom: AppSizes.s4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sports_soccer_rounded, size: AppSizes.s14, color: AppColors.primaryDark),
                const SizedBox(width: AppSizes.s4),
                Text(
                  l10n.matchCardGoals,
                  style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                ),
                Icon(
                  expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: AppSizes.s18,
                  color: AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gols de um lado: autor (com "(2)" se repetiu) e as assistências embaixo.
class _SideGoals extends StatelessWidget {
  final List<MatchGoal> goals;
  final MatchSide side;
  final bool alignEnd;

  const _SideGoals({required this.goals, required this.side, required this.alignEnd});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = MatchGoal.summaryOf(goals, side);
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final textAlign = alignEnd ? TextAlign.right : TextAlign.left;
    return Column(
      crossAxisAlignment: align,
      children: [
        for (final line in summary)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s6),
            child: Column(
              crossAxisAlignment: align,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sports_soccer_rounded, size: AppSizes.s14, color: AppColors.textSecondary),
                    const SizedBox(width: AppSizes.s4),
                    Flexible(
                      child: Text(
                        line.count > 1 ? '${line.scorer} (${line.count})' : line.scorer,
                        textAlign: textAlign,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                      ),
                    ),
                  ],
                ),
                if (line.assists.isNotEmpty)
                  Text(
                    l10n.matchGoalsAssist(line.assists.join(', ')),
                    textAlign: textAlign,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Escudo grande num anel na cor do time e o nome embaixo (até 2 linhas).
class _Team extends StatelessWidget {
  final String name;
  final String? crest;
  final Color color;
  final bool won;
  final bool lost;
  final bool isFavorite;

  const _Team({
    required this.name,
    required this.crest,
    required this.color,
    required this.won,
    required this.lost,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.s4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.08),
            border: Border.all(color: color.withValues(alpha: 0.45), width: AppSizes.s2),
          ),
          child: TeamCrest(imageUrl: crest, size: AppSizes.s44),
        ),
        const SizedBox(height: AppSizes.s8),
        Text.rich(
          TextSpan(
            text: name,
            children: [
              if (isFavorite)
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: EdgeInsets.only(left: AppSizes.s2),
                    child: Icon(Icons.star_rounded, color: AppColors.gold, size: AppSizes.s14),
                  ),
                ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.label(color: lost ? AppColors.textSecondary : AppColors.textPrimary).copyWith(
            fontSize: AppSizes.s14,
            height: 1.2,
            fontWeight: won ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// "Votar no melhor" (verde, votação aberta), "Pausada" (cinza, votação
/// pausada) ou "Ver eleito" (contorno).
class _VotingChip extends StatelessWidget {
  final bool isOpen;
  final bool paused;
  final VoidCallback onTap;

  const _VotingChip({required this.isOpen, this.paused = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPaused = isOpen && paused;
    final active = isOpen && !paused;
    final foreground = active
        ? AppColors.white
        : isPaused
            ? AppColors.grey
            : AppColors.primaryDark;

    return Material(
      color: active ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: active ? AppColors.primary : AppColors.greyLight)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPaused
                    ? Icons.pause_rounded
                    : isOpen
                        ? Icons.how_to_vote_rounded
                        : Icons.workspace_premium_outlined,
                size: AppSizes.s16,
                color: foreground,
              ),
              const SizedBox(width: AppSizes.s4),
              Text(
                isPaused
                    ? l10n.matchesVotingPausedChip
                    : isOpen
                        ? l10n.matchesVoteAction
                        : l10n.matchesSeeElected,
                style: AppTypography.label(color: foreground).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pílula "Palpitar" (antes do jogo).
/// Botão redondo "Divulgar partida" (megafone), antes do jogo.
class _ShareArtButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ShareArtButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.shareArtPreviewTitle,
      child: Material(
        color: AppColors.primarySoft,
        shape: const CircleBorder(side: BorderSide(color: AppColors.primary)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.all(AppSizes.s6),
            child: Icon(Icons.campaign_rounded, size: AppSizes.s16, color: AppColors.primaryDark),
          ),
        ),
      ),
    );
  }
}

/// "Assistir" (ao vivo) ou "Transmissão" (antes do jogo): pílula vermelha
/// com o ícone do vídeo; abre a folha da transmissão.
class _StreamChip extends StatelessWidget {
  final bool live;
  final VoidCallback onTap;

  const _StreamChip({required this.live, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = live ? AppColors.white : AppColors.danger;
    return Tooltip(
      message: l10n.matchStreamWatch,
      child: Material(
        key: const ValueKey('match-stream-chip'),
        color: live ? AppColors.danger : AppColors.white,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.danger)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.smart_display_rounded, size: AppSizes.s16, color: color),
                const SizedBox(width: AppSizes.s4),
                Text(
                  live ? l10n.matchStreamLive : l10n.matchStreamUpcoming,
                  style: AppTypography.label(color: color).copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PredictChip extends StatelessWidget {
  final VoidCallback onTap;

  const _PredictChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.primarySoft,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.primary)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.scoreboard_outlined, size: AppSizes.s16, color: AppColors.primaryDark),
              const SizedBox(width: AppSizes.s4),
              Text(
                l10n.predictionAction,
                style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pílula vermelha "EM ANDAMENTO" com um ponto pulsando.
class MatchLiveBadge extends StatefulWidget {
  /// Sobre fundo escuro (cabeçalho dos detalhes): pílula branca.
  final bool onDark;

  /// Texto da pílula ("1º TEMPO · 23'"); nulo = "EM ANDAMENTO".
  final String? label;

  /// Intervalo: pílula âmbar, sem o ponto pulsando.
  final bool paused;

  const MatchLiveBadge({super.key, this.onDark = false, this.label, this.paused = false});

  @override
  State<MatchLiveBadge> createState() => _MatchLiveBadgeState();
}

class _MatchLiveBadgeState extends State<MatchLiveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = widget.paused ? AppColors.warning : AppColors.danger;
    final background = widget.onDark ? AppColors.white : accent;
    final foreground = widget.onDark ? accent : AppColors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppSizes.s10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.paused)
            Icon(Icons.pause_rounded, size: AppSizes.s12, color: foreground)
          else
            FadeTransition(
              opacity: Tween<double>(begin: 0.3, end: 1).animate(_pulse),
              child: Container(
                width: AppSizes.s6,
                height: AppSizes.s6,
                decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
              ),
            ),
          const SizedBox(width: AppSizes.s4),
          Text(
            widget.label ?? l10n.matchCardLive,
            style: AppTypography.label(color: foreground)
                .copyWith(fontSize: AppSizes.s12, letterSpacing: 0.8, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Rótulo do relógio: "1º TEMPO · 23'", "INTERVALO" ou "2º TEMPO · 67'".
String matchClockLabel(AppLocalizations l10n, MatchClock clock) {
  final minute = clock.minuteLabel;
  final phase = switch (clock.phase) {
    MatchClockPhase.firstHalf => l10n.matchClockFirstHalf,
    MatchClockPhase.halfTime => l10n.matchClockHalfTime,
    MatchClockPhase.secondHalf => l10n.matchClockSecondHalf,
  };
  return minute == null || clock.phase == MatchClockPhase.halfTime ? phase : '$phase · $minute';
}

/// Ações do admin no andamento: iniciar; no 1º tempo, intervalo; no
/// intervalo, 2º tempo; e encerrar enquanto estiver em andamento.
/// "Atrasou" no menu do admin: partida de hoje ainda no 1º tempo (ou antes).
bool canDelayMatch(MatchDTO match, MatchCardStatus status) =>
    !status.finished &&
    !status.halfTime &&
    match.halfTimeAt == null &&
    match.secondHalfAt == null &&
    (status.live || status.waiting || (status.upcoming && status.dayOffset == 0));

/// "Começou agora" na folha do atraso: em andamento só pelo horário.
bool canStartMatchNow(MatchDTO match, MatchCardStatus status) =>
    status.live && match.manualStatus == MatchManualStatus.none;

List<({IconData icon, String label, MatchPhase phase})> matchPhaseActions(
  AppLocalizations l10n,
  MatchDTO match,
  MatchCardStatus status,
  DateTime now,
) {
  if (!status.live) {
    return [(icon: Icons.play_circle_outline_rounded, label: l10n.matchStart, phase: MatchPhase.start)];
  }
  final clock = MatchClock.of(match, now);
  return [
    // "Em andamento" só pelo horário (ninguém iniciou): atrasou? Um toque
    // quando a bola rolar zera o relógio.
    if (match.manualStatus == MatchManualStatus.none)
      (icon: Icons.play_circle_outline_rounded, label: l10n.matchStartNow, phase: MatchPhase.start),
    if (status.halfTime)
      (icon: Icons.play_circle_outline_rounded, label: l10n.matchStartSecondHalf, phase: MatchPhase.secondHalf)
    else if (clock.phase == MatchClockPhase.firstHalf)
      (icon: Icons.pause_circle_outline_rounded, label: l10n.matchHalfTime, phase: MatchPhase.halfTime),
    (icon: Icons.stop_circle_outlined, label: l10n.matchFinish, phase: MatchPhase.finish),
  ];
}

/// Pílula do jogo em andamento com o relógio ("1º TEMPO · 23'"), que se
/// atualiza a cada 30 s (no intervalo fica parada). Com [now] fixo (teste),
/// não atualiza.
class MatchClockBadge extends StatefulWidget {
  final MatchDTO match;
  final bool onDark;
  final DateTime? now;

  const MatchClockBadge({super.key, required this.match, this.onDark = false, this.now});

  @override
  State<MatchClockBadge> createState() => _MatchClockBadgeState();
}

class _MatchClockBadgeState extends State<MatchClockBadge> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant MatchClockBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.match != widget.match) _schedule();
  }

  void _schedule() {
    _tick?.cancel();
    _tick = null;
    if (widget.now != null || widget.match.manualStatus == MatchManualStatus.halfTime) return;
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = MatchClock.of(widget.match, widget.now ?? DateTime.now());
    return MatchLiveBadge(
      onDark: widget.onDark,
      label: matchClockLabel(AppLocalizations.of(context), clock),
      paused: clock.phase == MatchClockPhase.halfTime,
    );
  }
}

/// Coluna do status no card compacto: horário (+ HOJE/AMANHÃ/data),
/// ATRASADA/AGUARDANDO em âmbar, AO VIVO com o minuto, ou FIM.
class _CompactStatus extends StatelessWidget {
  final MatchDTO match;
  final MatchCardStatus status;
  final DateTime now;

  const _CompactStatus({required this.match, required this.status, required this.now});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small =
        AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s10, letterSpacing: 0.4);
    if (status.live) {
      final clock = MatchClock.of(match, now);
      final minute = clock.phase == MatchClockPhase.halfTime ? l10n.matchCardHalfTimeShort : (clock.minuteLabel ?? '');
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.matchCardLiveShort, style: small.copyWith(color: AppColors.danger, fontWeight: FontWeight.w800)),
          if (minute.isNotEmpty)
            Text(minute, style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s14)),
        ],
      );
    }
    if (status.finished || (!status.upcoming && !status.waiting)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.matchCardFinishedShort, style: small),
          if (match.time.trim().isNotEmpty) Text(match.time.trim(), style: small),
        ],
      );
    }
    final delayed = (status.upcoming && match.delayed) || status.waiting;
    final time = match.time.trim();
    final sub = status.waiting
        ? l10n.matchCardWaiting
        : delayed
            ? l10n.matchCardDelayed
            : switch (status.dayOffset) {
                _ when status.undated => l10n.matchCardUndated,
                0 => l10n.matchCardToday,
                1 => l10n.matchCardTomorrow,
                _ => '',
              };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            time.isEmpty ? '--:--' : time,
            style: AppTypography.label(color: AppColors.primaryDark)
                .copyWith(fontSize: AppSizes.s16, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        if (sub.isNotEmpty)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(sub, style: small.copyWith(color: delayed ? AppColors.teamOrange : AppColors.primaryDark)),
          ),
      ],
    );
  }
}

/// Linha de um time no card compacto: faixa na cor do time, escudo, nome
/// (vencedor em negrito, perdedor esmaecido, ★ do time do coração) e o placar.
class _CompactTeam extends StatelessWidget {
  final String name;
  final String? crest;
  final Color color;
  final int? goals;
  final bool won;
  final bool lost;
  final bool isFavorite;

  const _CompactTeam({
    required this.name,
    required this.crest,
    required this.color,
    required this.goals,
    required this.won,
    required this.lost,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final ink = lost ? AppColors.textSecondary : AppColors.textPrimary;
    final weight = won ? FontWeight.w800 : FontWeight.w600;
    return Row(
      children: [
        Container(
          width: 3,
          height: AppSizes.s18,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppSizes.s2)),
        ),
        const SizedBox(width: AppSizes.s6),
        TeamCrest(imageUrl: crest, size: AppSizes.s20),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(color: ink).copyWith(fontSize: AppSizes.s14, fontWeight: weight),
          ),
        ),
        if (isFavorite)
          const Padding(
            padding: EdgeInsets.only(left: AppSizes.s2),
            child: Icon(Icons.star_rounded, color: AppColors.gold, size: AppSizes.s14),
          ),
        if (goals != null)
          SizedBox(
            width: AppSizes.s28,
            child: Text(
              '$goals',
              textAlign: TextAlign.right,
              style: AppTypography.label(color: ink).copyWith(
                fontSize: AppSizes.s16,
                fontWeight: weight,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}
