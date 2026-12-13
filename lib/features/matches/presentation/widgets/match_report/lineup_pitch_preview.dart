import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/lineup_pitch_preview.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_details/match_lineup_pitch.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/report_formation.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/pitch_painter.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Prévia do campo ao tocar num titular na aba Escalação da súmula: o meio
/// campo com os titulares do time, o tocado em destaque. Tocar noutra ficha
/// troca o destaque. Só visualização.
Future<void> showLineupPitchPreview(
  BuildContext context, {
  required String playerId,
  required String teamName,
  required String? crest,
  required Color color,
  required List<LineupEntry> lineup,
  required String? formationCode,
  required List<PlayerDTO> squad,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: LineupPitchPreviewSheet(
          playerId: playerId,
          teamName: teamName,
          crest: crest,
          color: color,
          lineup: lineup,
          formationCode: formationCode,
          squad: squad,
        ),
      ),
    );

class LineupPitchPreviewSheet extends StatefulWidget {
  final String playerId;
  final String teamName;
  final String? crest;
  final Color color;
  final List<LineupEntry> lineup;
  final String? formationCode;
  final List<PlayerDTO> squad;

  const LineupPitchPreviewSheet({
    super.key,
    required this.playerId,
    required this.teamName,
    required this.crest,
    required this.color,
    required this.lineup,
    required this.formationCode,
    required this.squad,
  });

  @override
  State<LineupPitchPreviewSheet> createState() => _LineupPitchPreviewSheetState();
}

class _LineupPitchPreviewSheetState extends State<LineupPitchPreviewSheet> {
  late String _selected = widget.playerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final players = {for (final p in widget.squad) p.id: p};
    final positions = {
      for (final p in widget.squad)
        if (p.position.isNotEmpty) p.id: p.position,
    };
    final spots = LineupPitchPreview.spots(widget.lineup, widget.formationCode, positions);
    final formation = LineupPitchPreview.formationOf(spots, widget.formationCode);
    final selected = spots.where((s) => s.entry.playerId == _selected).firstOrNull;
    final entry = selected?.entry;
    final player = players[_selected] ?? PlayerDTO(id: _selected, name: entry?.playerName ?? '', team: widget.teamName);
    final position = PlayerPosition.fromKey(player.position);
    final slot = selected?.slot;
    final details = [
      if (position != null) playerPositionLabel(l10n, position),
      if (formation != null && slot != null) l10n.reportPitchPreviewSlot(slotRoleLabel(l10n, formation.roleOf(slot))),
    ].join(' · ');
    final strip = MatchLineupPitchCard.stripColor(widget.color);

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PlayerAvatar(player: player, size: AppSizes.s48),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [if (entry?.number != null) '${entry!.number}', player.name].join(' · '),
                      key: const ValueKey('pitch-preview-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                    if (details.isNotEmpty)
                      Text(details, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              Container(
                padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s4, AppSizes.s10, AppSizes.s4),
                decoration: BoxDecoration(
                  color: strip.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.s20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TeamCrest(imageUrl: widget.crest, size: AppSizes.s24),
                    const SizedBox(width: AppSizes.s6),
                    Text(
                      formation?.code ?? l10n.reportPitchPreviewFree,
                      style: AppTypography.label(color: strip).copyWith(fontSize: AppSizes.s12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          _HalfPitch(
            spots: spots,
            selected: _selected,
            players: players,
            color: strip,
            onTap: (id) => setState(() => _selected = id),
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
  final ValueChanged<String> onTap;

  const _HalfPitch({
    required this.spots,
    required this.selected,
    required this.players,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.s14),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final height = width * 1.05;
          // Margem para as fichas das pontas não cortarem.
          const pad = _Token.height / 2 + AppSizes.s4;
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
                for (final spot in spots)
                  Positioned(
                    left: spot.x * width - _Token.width / 2,
                    top: pad + spot.y * (height - pad * 2) - _Token.height / 2,
                    width: _Token.width,
                    child: _Token(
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
  final VoidCallback onTap;

  const _Token({
    super.key,
    required this.entry,
    required this.player,
    required this.color,
    required this.highlighted,
    required this.onTap,
  });

  static const double width = AppSizes.s72;
  static const double _circle = AppSizes.s32;
  static const double _big = AppSizes.s44;
  static const double height = _big + AppSizes.s2 + AppSizes.s16;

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
    final size = highlighted ? _Token._big : _Token._circle;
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
        style: AppTypography.label(color: AppColors.white)
            .copyWith(fontSize: highlighted ? AppSizes.s16 : AppSizes.s12, fontWeight: FontWeight.w900),
      ),
    );
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: highlighted ? 1 : 0.7,
        child: SizedBox(
          height: _Token.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (highlighted)
                AnimatedBuilder(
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
              else
                circle,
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
