import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/lineup_board.dart';
import 'package:arena_soccer/features/matches/domain/lineup_carry.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/lineup_pitch_preview.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/lineup_section_label.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/report_formation.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_report_cubit.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_card.dart';
import 'package:arena_soccer/utils/components/arena_text_field.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Aba Escalação da súmula: o time escolhido nas abas com escudo e cor, o
/// placar de vagas (titulares x/11, reservas) e os atletas em três grupos
/// (Titulares, Reservas, Não relacionados) com a camisa, a foto e a pílula
/// Titular | Reserva; no fim, o espaço tracejado "+ Adicionar atleta".
/// No alto, o "Confirmar escalações" (o campinho do detalhe da partida);
/// depois dos titulares, a formação e o editor de vagas.
class ReportLineup extends StatefulWidget {
  final MatchReportState state;
  final String? homeCrest;
  final String? awayCrest;
  final Color homeColor;
  final Color awayColor;
  final void Function(MatchSide side, PlayerDTO player, LineupRole role) onRole;
  final void Function(MatchSide side, LineupEntry entry) onNumber;
  final ValueChanged<MatchSide> onAddPlayer;

  /// "Confirmar escalações" e o "Desfazer" da faixa de confirmadas.
  final VoidCallback onConfirmLineups;
  final VoidCallback onUndoConfirmation;

  /// Formação do time (nula = Livre), vaga de um titular e "Sugerir pela posição".
  final void Function(MatchSide side, Formation? formation) onFormation;
  final void Function(MatchSide side, int slot, String playerId) onSlot;

  /// Vaga vazia preenchida com um reserva/não relacionado (vira titular nela).
  final void Function(MatchSide side, int slot, PlayerDTO player) onFillSlot;
  final ValueChanged<MatchSide> onSuggestSlots;

  /// "Limpar" da faixa da escalação copiada do jogo anterior.
  final ValueChanged<MatchSide>? onClearCarried;

  const ReportLineup({
    super.key,
    required this.state,
    required this.homeCrest,
    required this.awayCrest,
    required this.homeColor,
    required this.awayColor,
    required this.onRole,
    required this.onNumber,
    required this.onAddPlayer,
    required this.onConfirmLineups,
    required this.onUndoConfirmation,
    required this.onFormation,
    required this.onSlot,
    required this.onFillSlot,
    required this.onSuggestSlots,
    this.onClearCarried,
  });

  @override
  State<ReportLineup> createState() => _ReportLineupState();
}

class _ReportLineupState extends State<ReportLineup> {
  MatchSide _side = MatchSide.home;

  /// Busca no elenco, por time.
  final Map<MatchSide, TextEditingController> _search = {
    for (final side in MatchSide.values) side: TextEditingController(),
  };

  /// Campinho flutuante: o titular em destaque (lado + atleta), se está à
  /// vista e onde o usuário largou o cartão (nulo = canto de baixo à direita).
  MatchSide? _focusSide;
  String? _focusId;
  bool _pitchVisible = false;
  Offset? _pitchOffset;

  @override
  void didUpdateWidget(covariant ReportLineup oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Confirmou as escalações: o campinho some.
    final was = oldWidget.state.match?.lineupConfirmed ?? false;
    if (!was && (widget.state.match?.lineupConfirmed ?? false)) _pitchVisible = false;
  }

  void _focus(MatchSide side, String playerId) => setState(() {
        _focusSide = side;
        _focusId = playerId;
        _pitchVisible = true;
      });

  @override
  void dispose() {
    for (final controller in _search.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final match = state.match!;
    final color = _side == MatchSide.home ? widget.homeColor : widget.awayColor;
    final squad = state.squadOf(_side);
    final entries = {for (final e in match.lineup.of(_side)) e.playerId: e};
    final count = MatchReport.lineupCount(match.lineup.of(_side));
    final startersFull = count.starters >= MatchReport.maxStarters;
    final lineup = match.lineup.of(_side);
    final starters = squad.where((p) => state.roleOf(_side, p.id) == LineupRole.starter).toList();
    final search = _search[_side]!;

    Widget card(PlayerDTO player, LineupRole role) => _PlayerCard(
          key: ValueKey('report-card-${player.id}'),
          player: player,
          entry: entries[player.id],
          role: role,
          color: color,
          starterLocked: startersFull && role != LineupRole.starter,
          onRole: (next) {
            widget.onRole(_side, player, next);
            // Escalou um titular (sem a trava dos 11): o campinho com ele em destaque.
            if (next == LineupRole.starter && !(startersFull && role != LineupRole.starter)) {
              _focus(_side, player.id);
            }
          },
          onNumber: () {
            final entry = entries[player.id];
            if (entry != null) widget.onNumber(_side, entry);
          },
          // Titular: o campinho flutuante com ele no lugar dele.
          onTap: role == LineupRole.starter ? () => _focus(_side, player.id) : null,
        );

    // O elenco em blocos por posição, na ordem do campo ("Goleiros · 2"…,
    // sem posição no fim): cada bloco numa grade, 3 por linha no celular (o
    // cartão não passa de 130 px). Wrap com a largura calculada: sem um
    // Scrollable a mais dentro da lista.
    List<Widget> grid(List<PlayerDTO> players) => [
          for (final section in LineupBoard.sections(players, lineup)) ...[
            LineupSectionLabel(position: section.position, count: section.players.length),
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.s2, bottom: AppSizes.s10),
              child: LayoutBuilder(
                builder: (context, box) {
                  const spacing = AppSizes.s8;
                  final columns = math.max(1, ((box.maxWidth + spacing) / (130 + spacing)).ceil());
                  final width = (box.maxWidth - spacing * (columns - 1)) / columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final player in section.players)
                        SizedBox(
                          width: width,
                          height: _PlayerCard.height,
                          child: card(player, state.roleOf(_side, player.id)),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ];

    // Destaque do campinho: o escolhido, ou outro titular se ele saiu dos titulares.
    final starterIds = [
      for (final e in lineup)
        if (e.starter) e.playerId
    ];
    final focusId = !_pitchVisible || _focusSide != _side || starterIds.isEmpty
        ? null
        : (starterIds.contains(_focusId) ? _focusId : starterIds.first);

    final list = ListView(
      key: const ValueKey('report-lineup-list'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, AppSizes.s120),
      children: [
        Row(
          children: [
            for (final side in MatchSide.values) ...[
              if (side == MatchSide.away) const SizedBox(width: AppSizes.s8),
              Expanded(
                child: _SideTab(
                  name: side == MatchSide.home ? match.homeTeam : match.awayTeam,
                  crest: side == MatchSide.home ? widget.homeCrest : widget.awayCrest,
                  color: side == MatchSide.home ? widget.homeColor : widget.awayColor,
                  selected: _side == side,
                  onTap: () => setState(() => _side = side),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSizes.s12),
        _Counter(starters: count.starters, subs: count.subs, color: color, starterPlayers: starters),
        const SizedBox(height: AppSizes.s8),
        if (state.carriedFrom[_side] case final carried?) ...[
          CarriedLineupBanner(
            key: ValueKey('report-carried-${_side.key}'),
            carried: carried,
            onClear: () => widget.onClearCarried?.call(_side),
          ),
          const SizedBox(height: AppSizes.s8),
        ],
        ConfirmLineupsPanel(
          confirmed: match.lineupConfirmed,
          canConfirm: MatchReport.canConfirmLineup(match.lineup),
          onConfirm: widget.onConfirmLineups,
          onUndo: widget.onUndoConfirmation,
        ),
        const SizedBox(height: AppSizes.s8),
        if (state.loadingSquads)
          const Padding(padding: EdgeInsets.all(AppSizes.s24), child: Center(child: CircularProgressIndicator()))
        else ...[
          // O elenco inteiro num bloco só, na ordem do campo: o cartão não sai
          // do lugar ao trocar TIT/RES (o titular fica em verde claro).
          _GroupLabel('${l10n.reportSquadTitle} (${squad.length})'),
          if (squad.length >= LineupBoard.searchFrom)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.s8),
              child: ArenaTextField(
                key: ValueKey('report-lineup-search-${_side.key}'),
                controller: search,
                hintText: l10n.reportSearchPlayer,
                icon: const Icon(Icons.search_rounded),
                onChaged: (_) => setState(() {}),
              ),
            ),
          ...grid(LineupBoard.search(squad, search.text)),
          // Depois da grade: a formação e o editor de vagas (com titulares).
          if (starters.isNotEmpty)
            ReportFormationSection(
              key: ValueKey('report-formation-${_side.key}'),
              side: _side,
              teamName: _side == MatchSide.home ? match.homeTeam : match.awayTeam,
              lineup: lineup,
              formationCode: match.formations[_side],
              squad: squad,
              color: color,
              onFormation: (formation) => widget.onFormation(_side, formation),
              onSlot: (slot, playerId) => widget.onSlot(_side, slot, playerId),
              onFillSlot: (slot, player) => widget.onFillSlot(_side, slot, player),
              onSuggest: () => widget.onSuggestSlots(_side),
            ),
          const SizedBox(height: AppSizes.s8),
          _AddTile(onTap: state.busy ? null : () => widget.onAddPlayer(_side)),
        ],
      ],
    );
    if (focusId == null) return list;

    return LayoutBuilder(
      builder: (context, box) {
        const cardWidth = FloatingLineupPitch.width;
        const cardHeight = FloatingLineupPitch.height;
        Offset clamp(Offset o) => Offset(
              o.dx.clamp(0, (box.maxWidth - cardWidth).clamp(0, double.infinity)).toDouble(),
              o.dy.clamp(0, (box.maxHeight - cardHeight).clamp(0, double.infinity)).toDouble(),
            );
        // Padrão: embaixo à direita (a barra "Salvar súmula" fica fora da aba).
        final offset = clamp(
          _pitchOffset ?? Offset(box.maxWidth - cardWidth - AppSizes.s12, box.maxHeight - cardHeight - AppSizes.s16),
        );
        return Stack(
          children: [
            Positioned.fill(child: list),
            Positioned(
              left: offset.dx,
              top: offset.dy,
              child: FloatingLineupPitch(
                selected: focusId,
                teamName: _side == MatchSide.home ? match.homeTeam : match.awayTeam,
                crest: _side == MatchSide.home ? widget.homeCrest : widget.awayCrest,
                color: color,
                lineup: lineup,
                formationCode: match.formations[_side],
                squad: squad,
                onSelect: (id) => _focus(_side, id),
                onHide: () => setState(() => _pitchVisible = false),
                onDrag: (delta) => setState(() => _pitchOffset = clamp(offset + delta)),
                onFormation: (formation) => widget.onFormation(_side, formation),
                onSlot: (slot, playerId) => widget.onSlot(_side, slot, playerId),
                onFillSlot: (slot, player) => widget.onFillSlot(_side, slot, player),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Faixa da escalação copiada: "Escalação copiada do jogo contra X (dd/mm)"
/// com o "Limpar" (volta à escalação vazia).
class CarriedLineupBanner extends StatelessWidget {
  final CarriedLineup carried;
  final VoidCallback onClear;

  const CarriedLineupBanner({super.key, required this.carried, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s4, AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s14),
        border: Border.all(color: AppColors.warning),
      ),
      child: Row(
        children: [
          const Icon(Icons.content_copy_rounded, color: AppColors.warning, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(
              l10n.reportLineupCarried(carried.opponent, carried.date),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
            ),
          ),
          TextButton(
            key: const ValueKey('report-carried-clear'),
            onPressed: onClear,
            child: Text(l10n.reportLineupCarriedClear, style: AppTypography.label(color: AppColors.primaryDark)),
          ),
        ],
      ),
    );
  }
}

/// "Confirmar escalações" (com pelo menos um titular em cada time) ou, já
/// confirmadas, a faixa "Escalações confirmadas · Desfazer".
class ConfirmLineupsPanel extends StatelessWidget {
  final bool confirmed;
  final bool canConfirm;
  final VoidCallback onConfirm;
  final VoidCallback onUndo;

  const ConfirmLineupsPanel({
    super.key,
    required this.confirmed,
    required this.canConfirm,
    required this.onConfirm,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (confirmed) {
      return Container(
        key: const ValueKey('report-lineups-confirmed'),
        padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s4, AppSizes.s4),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppSizes.s14),
          border: Border.all(color: AppColors.primary),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: Text(
                l10n.reportLineupsConfirmed,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s14),
              ),
            ),
            TextButton(
              key: const ValueKey('report-lineups-undo'),
              onPressed: onUndo,
              child: Text(l10n.reportUndo, style: AppTypography.label(color: AppColors.primaryDark)),
            ),
          ],
        ),
      );
    }
    // Botão compacto (a lista de atletas logo abaixo); sem titular num dos
    // times, travado com o aviso.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('report-lineups-confirm'),
          onPressed: canConfirm ? onConfirm : null,
          icon: const Icon(Icons.how_to_reg_rounded, size: AppSizes.s20),
          label: Text(l10n.reportConfirmLineups),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            backgroundColor: AppColors.surface,
            minimumSize: const Size.fromHeight(AppSizes.s44),
            side: BorderSide(color: canConfirm ? AppColors.primary : AppColors.greyLight),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s14)),
            textStyle: AppTypography.label().copyWith(fontSize: AppSizes.s14),
          ),
        ),
        if (!canConfirm)
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.s4, left: AppSizes.s4),
            child: Text(
              l10n.reportConfirmLineupsNeedStarters,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
            ),
          ),
      ],
    );
  }
}

class _SideTab extends StatelessWidget {
  final String name;
  final String? crest;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _SideTab(
      {required this.name, required this.crest, required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.12) : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s14),
        border: Border.all(color: selected ? color : AppColors.greyLight, width: selected ? AppSizes.s2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s8),
          child: Row(
            children: [
              TeamCrest(imageUrl: crest, size: AppSizes.s28),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Titulares 9/11 · Reservas 4" com a barrinha das vagas de titular.
class _Counter extends StatelessWidget {
  final int starters;
  final int subs;
  final Color color;

  /// Titulares do elenco (o resumo por linha e o aviso sem goleiro).
  final List<PlayerDTO> starterPlayers;

  const _Counter({required this.starters, required this.subs, required this.color, required this.starterPlayers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.s14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reportStarters(starters),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              Flexible(
                child: Text(
                  l10n.reportSubs(subs),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.s4),
            child: LinearProgressIndicator(
              value: (starters / 11).clamp(0.0, 1.0),
              minHeight: AppSizes.s6,
              backgroundColor: color.withValues(alpha: 0.15),
              color: color,
            ),
          ),
          if (starterPlayers.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s8),
            _LineSummary(players: starterPlayers, color: color),
          ],
        ],
      ),
    );
  }
}

/// Titulares por linha ("1 GOL · 4 DEF · 4 MEI · 2 ATA") e o aviso sem goleiro.
class _LineSummary extends StatelessWidget {
  final List<PlayerDTO> players;
  final Color color;

  const _LineSummary({required this.players, required this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = LineupBoard.lineCounts(players);
    Widget chip(int value, String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
          decoration: BoxDecoration(
            color: value > 0 ? color.withValues(alpha: 0.12) : AppColors.background,
            borderRadius: BorderRadius.circular(AppSizes.s10),
          ),
          child: Text(
            '$value $label',
            style: AppTypography.label(color: value > 0 ? AppColors.textPrimary : AppColors.textSecondary)
                .copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w700),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          key: const ValueKey('report-line-summary'),
          spacing: AppSizes.s6,
          runSpacing: AppSizes.s4,
          children: [
            chip(counts.goalkeepers, l10n.reportLineGoalkeeper),
            chip(counts.defenders, l10n.reportLineDefense),
            chip(counts.midfielders, l10n.reportLineMidfield),
            chip(counts.forwards, l10n.reportLineAttack),
          ],
        ),
        if (LineupBoard.missingGoalkeeper(players)) ...[
          const SizedBox(height: AppSizes.s6),
          Row(
            key: const ValueKey('report-no-goalkeeper'),
            children: [
              const Icon(Icons.warning_amber_rounded, size: AppSizes.s16, color: AppColors.warning),
              const SizedBox(width: AppSizes.s4),
              Expanded(
                child: Text(
                  l10n.reportNoGoalkeeper,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Título do bloco (Titulares, Reservas, Não relacionados). Com [onTap], o
/// bloco recolhe e abre ([expanded] gira a seta).
class _GroupLabel extends StatelessWidget {
  final String text;

  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s12, AppSizes.s4, AppSizes.s6),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s12, letterSpacing: 0.6),
      ),
    );
  }
}

/// Cartão do atleta na grade da aba Escalação: foto (toque no titular abre
/// o campinho), selo da camisa no canto (toque edita o número), o nome
/// e a pílula curta TIT | RES (a posição fica no rótulo do bloco).
class _PlayerCard extends StatelessWidget {
  static const double height = 136;

  final PlayerDTO player;
  final LineupEntry? entry;
  final LineupRole role;
  final Color color;

  /// Já há 11 titulares: o "TIT" deste atleta fica apagado.
  final bool starterLocked;
  final ValueChanged<LineupRole> onRole;
  final VoidCallback onNumber;

  /// Toque na foto/nome (só titulares: a prévia do campo).
  final VoidCallback? onTap;

  const _PlayerCard({
    super.key,
    required this.player,
    required this.entry,
    required this.role,
    required this.color,
    this.starterLocked = false,
    required this.onRole,
    required this.onNumber,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final related = role != LineupRole.none;
    final number = entry?.number;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s8, AppSizes.s6, AppSizes.s6),
      decoration: BoxDecoration(
        // Titular em verde claro; reserva e não relacionado em branco.
        color: role == LineupRole.starter ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s14),
        // Borda em todos (transparente fora do titular): o conteúdo não desalinha.
        border: Border.all(
          color: role == LineupRole.starter ? AppColors.primary.withValues(alpha: 0.4) : AppColors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: InkWell(
              key: onTap == null ? null : ValueKey('report-starter-${player.id}'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSizes.s10),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PlayerAvatar(player: player, size: AppSizes.s48),
                      // Camisa com o número (toque para trocar; alvo maior que o selo).
                      Positioned(
                        right: -AppSizes.s12,
                        bottom: -AppSizes.s8,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: related ? onNumber : null,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.s4),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: AppSizes.s24),
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4, vertical: AppSizes.s1),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: related ? color : AppColors.background,
                                borderRadius: BorderRadius.circular(AppSizes.s8),
                                border: Border.all(color: AppColors.white, width: AppSizes.s2),
                              ),
                              child: related && number == null
                                  ? const Icon(Icons.edit_rounded, size: AppSizes.s12, color: AppColors.white)
                                  : Text(
                                      number?.toString() ?? '–',
                                      style: AppTypography.label(
                                              color: related ? AppColors.white : AppColors.textSecondary)
                                          .copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w900),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s6),
                  // Flexível: com fonte grande, o nome encolhe em vez de estourar.
                  Flexible(
                    child: Text(
                      player.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _RolePill(role: role, color: color, starterLocked: starterLocked, onChanged: onRole, compact: true),
        ],
      ),
    );
  }
}

/// Pílula segmentada Titular | Reserva; tocar na escolhida tira o atleta.
class _RolePill extends StatelessWidget {
  final LineupRole role;
  final Color color;

  /// "Titular" apagado (11 titulares); o toque ainda chega ao cubit, que avisa.
  final bool starterLocked;
  final ValueChanged<LineupRole> onChanged;

  /// Rótulos curtos (TIT | RES), ocupando a largura do cartão.
  final bool compact;

  const _RolePill({
    required this.role,
    required this.color,
    this.starterLocked = false,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget segment(LineupRole value, String label) {
      final selected = role == value;
      final locked = value == LineupRole.starter && starterLocked;
      return GestureDetector(
        key: ValueKey('report-role-${value.name}'),
        onTap: () => onChanged(selected ? LineupRole.none : value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: compact ? Alignment.center : null,
          padding: EdgeInsets.symmetric(horizontal: compact ? AppSizes.s4 : AppSizes.s10, vertical: AppSizes.s6),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.s20),
          ),
          child: Text(
            label,
            style: AppTypography.label(
              color: selected
                  ? AppColors.white
                  : locked
                      ? AppColors.textSecondary.withValues(alpha: 0.35)
                      : AppColors.textSecondary,
            ).copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.s2),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(AppSizes.s20)),
      child: compact
          ? Row(
              children: [
                Expanded(child: segment(LineupRole.starter, l10n.reportStarterShort)),
                Expanded(child: segment(LineupRole.sub, l10n.reportSubShort)),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                segment(LineupRole.starter, l10n.reportStarter),
                segment(LineupRole.sub, l10n.reportSub),
              ],
            ),
    );
  }
}

/// Espaço tracejado "+ Adicionar atleta".
class _AddTile extends StatelessWidget {
  final VoidCallback? onTap;

  const _AddTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.s14),
      child: CustomPaint(
        painter: _DashedRect(color: AppColors.primary.withValues(alpha: 0.6)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primary),
              const SizedBox(width: AppSizes.s8),
              Text(l10n.matchReportAddPlayer, style: AppTypography.label(color: AppColors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRect extends CustomPainter {
  final Color color;

  const _DashedRect({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppSizes.s14)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRect old) => old.color != color;
}
