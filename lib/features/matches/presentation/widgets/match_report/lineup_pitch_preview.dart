import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/lineup_pitch_preview.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_details/match_lineup_pitch.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/report_formation.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/pitch_painter.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Campinho flutuante da aba Escalação da súmula: aparece ao escalar um
/// titular, com os titulares do time no meio campo e o [selected] em
/// destaque. Arrasta pela barra de cima ([onDrag]), o "x" oculta ([onHide])
/// e tocar numa ficha troca o destaque ([onSelect]). A pílula da formação
/// abre a folha de formações ([onFormation]) e a vaga vazia, a folha "Quem
/// joga nesta vaga?" ([onSlot] troca um titular, [onFillSlot] escala do elenco).
class FloatingLineupPitch extends StatelessWidget {
  final String selected;
  final String teamName;
  final String? crest;
  final Color color;
  final List<LineupEntry> lineup;
  final String? formationCode;
  final List<PlayerDTO> squad;
  final ValueChanged<String> onSelect;
  final VoidCallback onHide;
  final ValueChanged<Offset> onDrag;
  final ValueChanged<Formation?> onFormation;
  final void Function(int slot, String playerId) onSlot;
  final void Function(int slot, PlayerDTO player) onFillSlot;

  const FloatingLineupPitch({
    super.key,
    required this.selected,
    required this.teamName,
    required this.crest,
    required this.color,
    required this.lineup,
    required this.formationCode,
    required this.squad,
    required this.onSelect,
    required this.onHide,
    required this.onDrag,
    required this.onFormation,
    required this.onSlot,
    required this.onFillSlot,
  });

  Future<void> _pickFormation(BuildContext context) async {
    final starters = lineup.where((e) => e.starter).length;
    final picked = await showFormationSheet(
      context,
      teamName: teamName,
      options: Formation.fitting(starters),
      current: formationCode,
    );
    if (picked != null) onFormation(Formation.parse(picked));
  }

  Future<void> _fillSlot(BuildContext context, Formation formation, int slot) async {
    final id = await pickSlotPlayer(
      context,
      formation: formation,
      slot: slot,
      lineup: lineup,
      squad: squad,
      color: color,
      onSlot: onSlot,
      onFillSlot: onFillSlot,
    );
    if (id != null) onSelect(id);
  }

  /// Largura do cartão; a altura sai do campo ([pitchAspect]) + barra + rodapé.
  static const double width = 232;
  static const double _bar = AppSizes.s36;
  static const double _footer = AppSizes.s40;
  static const double pitchAspect = 1.05;
  static const double height = _bar + width * pitchAspect + _footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final players = {for (final p in squad) p.id: p};
    final positions = {
      for (final p in squad)
        if (p.position.isNotEmpty) p.id: p.position,
    };
    final spots = LineupPitchPreview.spots(lineup, formationCode, positions);
    final formation = LineupPitchPreview.formationOf(spots, formationCode);
    final empty = formation == null
        ? const <({int slot, double x, double y})>[]
        : LineupPitchPreview.emptySpots(lineup, formationCode);
    final spot = spots.where((s) => s.entry.playerId == selected).firstOrNull;
    final entry = spot?.entry;
    final player = players[selected];
    final name = player?.name.isNotEmpty == true ? player!.name : (entry?.playerName ?? '');
    final position = PlayerPosition.fromKey(player?.position);
    final details = [
      if (formation != null && spot?.slot != null)
        l10n.reportPitchPreviewSlot(slotRoleLabel(l10n, formation.roleOf(spot!.slot!)))
      else if (position != null)
        playerPositionLabel(l10n, position),
    ].join();
    final strip = MatchLineupPitchCard.stripColor(color);

    return Material(
      key: const ValueKey('floating-pitch'),
      color: AppColors.surface,
      elevation: AppSizes.s8,
      shadowColor: AppColors.black.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(AppSizes.s16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          children: [
            // Barra de cima: o arrastar (escudo e formação) e o "x".
            Container(
              height: _bar,
              color: strip,
              child: Row(
                children: [
                  Expanded(
                    // Ganha o gesto no toque: senão o arrastar de lado troca a aba da súmula.
                    child: RawGestureDetector(
                      key: const ValueKey('floating-pitch-handle'),
                      behavior: HitTestBehavior.opaque,
                      gestures: {
                        _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
                          _EagerPan.new,
                          (recognizer) => recognizer.onUpdate = (details) => onDrag(details.delta),
                        ),
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSizes.s6),
                        child: Row(
                          children: [
                            TeamCrest(imageUrl: crest, size: AppSizes.s24),
                            const SizedBox(width: AppSizes.s6),
                            const Icon(Icons.drag_indicator_rounded, size: AppSizes.s16, color: AppColors.whiteSoft),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Formação: abre a folha das formações.
                  Flexible(
                    flex: 0,
                    child: InkWell(
                      key: const ValueKey('floating-pitch-formation'),
                      onTap: () => _pickFormation(context),
                      borderRadius: BorderRadius.circular(AppSizes.s12),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(AppSizes.s8, AppSizes.s2, AppSizes.s4, AppSizes.s2),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(AppSizes.s12),
                          border: Border.all(color: AppColors.white.withValues(alpha: 0.6)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                formation?.code ?? l10n.reportFormationFree,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down_rounded, size: AppSizes.s18, color: AppColors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('floating-pitch-hide'),
                    tooltip: l10n.reportPitchPreviewHide,
                    onPressed: onHide,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, size: AppSizes.s18, color: AppColors.white),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: width,
              height: width * pitchAspect,
              child: _HalfPitch(
                spots: spots,
                selected: selected,
                players: players,
                color: strip,
                compact: true,
                onTap: onSelect,
                empty: [
                  if (formation != null)
                    for (final e in empty)
                      (
                        slot: e.slot,
                        x: e.x,
                        y: e.y,
                        label: slotRoleLabel(l10n, formation.roleOf(e.slot)),
                        onTap: () => _fillSlot(context, formation, e.slot),
                      ),
                ],
              ),
            ),
            SizedBox(
              height: _footer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot == null
                          ? l10n.reportPitchTapSlot
                          : [if (entry?.number != null) '${entry!.number}', name].join(' · '),
                      key: const ValueKey('pitch-preview-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s10, height: 1.2),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Arrastar que vence a disputa já no toque (a aba e a lista ao redor também
/// querem o gesto).
class _EagerPan extends PanGestureRecognizer {
  _EagerPan() : super();

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Vaga vazia no meio campo: lugar, sigla e o toque.
typedef PitchEmptySlot = ({int slot, double x, double y, String label, VoidCallback onTap});

/// Ficha da vaga vazia: círculo translúcido com "+" e a sigla da vaga.
class _EmptySlot extends StatelessWidget {
  final String label;
  final double size;

  /// Altura da área do círculo (a mesma das fichas ocupadas).
  final double boxHeight;
  final VoidCallback onTap;

  const _EmptySlot({
    super.key,
    required this.label,
    required this.size,
    required this.boxHeight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          SizedBox(
            height: boxHeight,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.75), width: AppSizes.s2),
                ),
                child: const Icon(Icons.add_rounded, color: AppColors.white, size: AppSizes.s16),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.s2),
          Text(
            label,
            style: AppTypography.label(color: AppColors.white)
                .copyWith(fontSize: AppSizes.s10, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Meio campo (o ataque no alto) com uma ficha por titular.
class _HalfPitch extends StatelessWidget {
  final List<LineupPreviewSpot> spots;
  final String selected;
  final Map<String, PlayerDTO> players;
  final Color color;

  /// Fichas menores (cartão flutuante): só o destacado com o nome.
  final bool compact;
  final ValueChanged<String> onTap;

  /// Vagas vazias da formação (ficha com "+" e a sigla).
  final List<PitchEmptySlot> empty;

  const _HalfPitch({
    required this.spots,
    required this.selected,
    required this.players,
    required this.color,
    this.compact = false,
    required this.onTap,
    this.empty = const [],
  });

  @override
  Widget build(BuildContext context) {
    final tokenWidth = _Token.widthOf(compact);
    final tokenHeight = _Token.heightOf(compact);
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 0 : AppSizes.s14),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final height = box.hasBoundedHeight ? box.maxHeight : width * FloatingLineupPitch.pitchAspect;
          // Margem para as fichas das pontas não cortarem.
          final pad = tokenHeight / 2 + AppSizes.s4;
          return SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.primaryDark, AppColors.primaryMedium],
                      ),
                    ),
                  ),
                ),
                // O campo inteiro com o dobro da altura: aparece só a metade de baixo.
                Positioned(
                  left: 0,
                  right: 0,
                  top: -height,
                  height: height * 2,
                  child: const CustomPaint(painter: PitchPainter()),
                ),
                for (final slot in empty)
                  Positioned(
                    left: slot.x * width - tokenWidth / 2,
                    top: pad + slot.y * (height - pad * 2) - tokenHeight / 2,
                    width: tokenWidth,
                    height: tokenHeight,
                    child: _EmptySlot(
                      key: ValueKey('pitch-empty-${slot.slot}'),
                      label: slot.label,
                      size: _Token.circleOf(compact) + AppSizes.s4,
                      boxHeight: _Token.bigOf(compact),
                      onTap: slot.onTap,
                    ),
                  ),
                for (final spot in spots)
                  Positioned(
                    left: spot.x * width - tokenWidth / 2,
                    top: pad + spot.y * (height - pad * 2) - tokenHeight / 2,
                    width: tokenWidth,
                    child: _Token(
                      compact: compact,
                      key: ValueKey('pitch-preview-${spot.entry.playerId}'),
                      entry: spot.entry,
                      player: players[spot.entry.playerId],
                      color: color,
                      highlighted: spot.entry.playerId == selected,
                      onTap: () => onTap(spot.entry.playerId),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Token extends StatefulWidget {
  final LineupEntry entry;
  final PlayerDTO? player;
  final Color color;
  final bool highlighted;
  final bool compact;
  final VoidCallback onTap;

  const _Token({
    super.key,
    this.compact = false,
    required this.entry,
    required this.player,
    required this.color,
    required this.highlighted,
    required this.onTap,
  });

  static double widthOf(bool compact) => compact ? AppSizes.s56 : AppSizes.s72;
  static double circleOf(bool compact) => compact ? AppSizes.s22 : AppSizes.s32;
  static double bigOf(bool compact) => compact ? AppSizes.s32 : AppSizes.s44;
  static double heightOf(bool compact) => bigOf(compact) + AppSizes.s2 + AppSizes.s16;

  @override
  State<_Token> createState() => _TokenState();
}

class _TokenState extends State<_Token> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Token oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.highlighted && !MediaQuery.of(context).disableAnimations) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.highlighted;
    final name = widget.player?.name.isNotEmpty == true ? widget.player!.name : widget.entry.playerName;
    final compact = widget.compact;
    final size = highlighted ? _Token.bigOf(compact) : _Token.circleOf(compact);
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: AppSizes.s2),
      ),
      child: Text(
        widget.entry.number?.toString() ?? _initials(name),
        style: AppTypography.label(color: AppColors.white).copyWith(
          fontSize: compact ? (highlighted ? AppSizes.s12 : AppSizes.s10) : (highlighted ? AppSizes.s16 : AppSizes.s12),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: highlighted ? 1 : 0.7,
        child: SizedBox(
          height: _Token.heightOf(compact),
          child: Column(
            children: [
              // O círculo centrado na mesma altura em todas as fichas (e nas vagas vazias).
              SizedBox(
                height: _Token.bigOf(compact),
                child: Center(
                  child: highlighted
                      ? AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) => DecoratedBox(
                            key: const ValueKey('pitch-preview-highlight'),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withValues(alpha: 0.35 + 0.45 * _pulse.value),
                                  blurRadius: AppSizes.s8 + AppSizes.s8 * _pulse.value,
                                  spreadRadius: AppSizes.s2 + AppSizes.s2 * _pulse.value,
                                ),
                              ],
                            ),
                            child: child,
                          ),
                          child: circle,
                        )
                      : circle,
                ),
              ),
              if (!compact || highlighted) ...[
                const SizedBox(height: AppSizes.s2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                  decoration: BoxDecoration(
                    color: highlighted ? AppColors.gold : AppColors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppSizes.s4),
                  ),
                  child: Text(
                    MatchPitch.shortName(name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: highlighted ? AppColors.textPrimary : AppColors.white).copyWith(
                      fontSize: AppSizes.s10,
                      fontWeight: highlighted ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }
}
