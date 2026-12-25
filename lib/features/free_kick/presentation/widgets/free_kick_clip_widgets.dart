import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Salvar lance" sobre o replay do gol (dourado; salvo = verde com ✓).
class FreeKickSaveClipButton extends StatelessWidget {
  final bool saving;
  final bool saved;
  final VoidCallback onTap;

  const FreeKickSaveClipButton({super.key, required this.saving, required this.saved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = saved ? AppColors.primary : AppColors.gold;
    final onColor = saved ? AppColors.white : AppColors.textPrimary;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppSizes.s30),
      elevation: 4,
      child: InkWell(
        key: const ValueKey('free-kick-save-clip'),
        borderRadius: BorderRadius.circular(AppSizes.s30),
        onTap: saving || saved ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s14, vertical: AppSizes.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (saving)
                SizedBox(
                  width: AppSizes.s16,
                  height: AppSizes.s16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: onColor),
                )
              else
                Icon(saved ? Icons.check_rounded : Icons.bookmark_add_rounded, color: onColor, size: AppSizes.s18),
              const SizedBox(width: AppSizes.s6),
              Text(
                saved ? l10n.freeKickClipSavedShort : l10n.freeKickClipSave,
                style: TextStyle(color: onColor, fontSize: AppSizes.s14, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Miniatura do lance: a cena no instante do gol, pela câmera do replay.
class FreeKickClipThumb extends StatefulWidget {
  final FreeKickClip clip;

  const FreeKickClipThumb({super.key, required this.clip});

  @override
  State<FreeKickClipThumb> createState() => _FreeKickClipThumbState();
}

class _FreeKickClipThumbState extends State<FreeKickClipThumb> {
  late final FreeKickSim _sim = _decided(widget.clip);

  /// A cobrança refeita até pouco antes do momento decisivo (a bola chegando).
  static FreeKickSim _decided(FreeKickClip clip) {
    final full = FreeKickSim(clip.setup, clip.shot)..run();
    final sim = FreeKickSim(clip.setup, clip.shot);
    final at = (full.decidedAt ?? full.time) - 0.2;
    if (at > 0) sim.advance(at);
    sim.drainEvents();
    return sim;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final setup = _sim.setup;
        final start = setup.ball.z;
        final scene = FreeKickScene(setup: setup, theme: FreeKickTheme.fromValues(widget.clip.colors))
          ..ball = _sim.position
          ..rotation = _sim.rotation
          ..trail = List.of(_sim.trail)
          ..keeper = _sim.keeperPose
          ..flightTime = _sim.time
          ..clock = 1.0
          ..showTarget = widget.clip.target
          ..cameraOverride = FreeKickCamera.replay(
            setup.ball,
            focus: _sim.position,
            progress: start <= 0 ? 1 : ((start - _sim.position.z) / start).clamp(0.0, 1.0),
            width: size.width,
            height: size.height,
            wall: setup.hasWall ? setup.wallCenter : null,
            wallTop: setup.wallHeight + setup.wallJump,
          );
        return RepaintBoundary(child: CustomPaint(size: size, painter: FreeKickPainter(scene)));
      },
    );
  }
}

/// "Fase 7 · 450 pts · 12/03".
String freeKickClipCaption(AppLocalizations l10n, FreeKickClip clip) {
  final d = clip.savedAt;
  final date = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  return l10n.freeKickClipCaption(clip.level, clip.points, date);
}

/// Espaços cheios: escolhe o lance que dá lugar ao novo (nulo = não salvar).
Future<int?> showFreeKickClipsFullSheet(BuildContext context, {required FreeKickClipBook book}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
    ),
    builder: (_) => _ClipsFullSheet(book: book),
  );
}

class _ClipsFullSheet extends StatelessWidget {
  final FreeKickClipBook book;

  const _ClipsFullSheet({required this.book});

  Future<void> _replace(BuildContext context, FreeKickClip clip) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showArenaConfirm(
      context,
      title: l10n.freeKickClipReplaceTitle,
      message: l10n.freeKickClipReplaceBody(freeKickClipCaption(l10n, clip)),
      confirmLabel: l10n.freeKickClipReplace,
      cancelLabel: l10n.commonCancel,
      icon: Icons.swap_horiz_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (ok && context.mounted) Navigator.pop(context, clip.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('free-kick-clips-full'),
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s20, AppSizes.s20, AppSizes.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.freeKickClipsFullTitle, textAlign: TextAlign.center, style: AppTypography.title()),
            const SizedBox(height: AppSizes.s6),
            Text(
              book.canUnlock ? l10n.freeKickClipsFullBodyUnlock : l10n.freeKickClipsFullBody,
              textAlign: TextAlign.center,
              style: AppTypography.subtitle(),
            ),
            const SizedBox(height: AppSizes.s16),
            for (final clip in book.clips)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.s8),
                      child: SizedBox(width: AppSizes.s80, height: AppSizes.s56, child: FreeKickClipThumb(clip: clip)),
                    ),
                    const SizedBox(width: AppSizes.s12),
                    Expanded(
                      child: Text(
                        freeKickClipCaption(l10n, clip),
                        maxLines: 2,
                        style: AppTypography.subtitle().copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    TextButton(
                      key: ValueKey('free-kick-clip-replace-${clip.id}'),
                      onPressed: () => _replace(context, clip),
                      child: Text(l10n.freeKickClipReplace),
                    ),
                  ],
                ),
              ),
            TextButton(
              key: const ValueKey('free-kick-clips-full-cancel'),
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.freeKickClipKeep),
            ),
          ],
        ),
      ),
    );
  }
}
