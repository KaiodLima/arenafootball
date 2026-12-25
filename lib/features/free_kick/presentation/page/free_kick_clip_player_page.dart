import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_replay_runner.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_clip_widgets.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_replay_overlay.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Player de um lance salvo: a cobrança refeita em câmera lenta com zoom
/// (o mesmo replay do jogo), no cenário da fase e nas cores do time.
class FreeKickClipPlayerPage extends StatefulWidget {
  final FreeKickClip clip;

  const FreeKickClipPlayerPage({super.key, required this.clip});

  @override
  State<FreeKickClipPlayerPage> createState() => _FreeKickClipPlayerPageState();
}

class _FreeKickClipPlayerPageState extends State<FreeKickClipPlayerPage> with SingleTickerProviderStateMixin {
  late final FreeKickScene _scene = FreeKickScene(
    setup: widget.clip.setup,
    theme: FreeKickTheme.fromValues(widget.clip.colors, teamName: widget.clip.teamName),
  );
  final FreeKickReplayRunner _runner = FreeKickReplayRunner();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _play();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  /// Bola parada na marca antes do chute (maior que a do jogo: a tela acabou
  /// de abrir).
  static const double leadIn = 0.8;

  void _play() {
    _scene
      ..reset(widget.clip.setup)
      ..showTarget = widget.clip.target;
    _runner.startShot(widget.clip.setup, widget.clip.shot, _scene, leadIn: leadIn);
    _finished = false;
  }

  void _onTick(Duration elapsed) {
    final dt = math.min(1 / 20, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    _scene.clock += dt;
    // Enquanto a tela abre, fica no 1º quadro (a bola parada na marca): a
    // saída da bola não toca escondida pela animação da rota.
    final opening = !(ModalRoute.of(context)?.animation?.isCompleted ?? true);
    if (!_finished && _size != Size.zero && _runner.step(opening ? 0 : dt, _scene, _size)) {
      // Fica parado no último quadro, com o zoom (a rede ainda balança).
      _finished = true;
      if (mounted) setState(() {});
    }
    _frame.value++;
  }

  void _again() => setState(_play);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = constraints.biggest;
          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: CustomPaint(painter: FreeKickPainter(_scene, repaint: _frame))),
              if (!_finished)
                FreeKickReplayOverlay(
                  frame: _frame,
                  clock: () => _scene.clock,
                  label: l10n.freeKickReplay,
                  skip: freeKickClipCaption(l10n, widget.clip),
                ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.s8),
                    child: IconButton.filled(
                      key: const ValueKey('free-kick-clip-close'),
                      style: IconButton.styleFrom(backgroundColor: AppColors.black.withValues(alpha: 0.55)),
                      tooltip: l10n.freeKickClipClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.white),
                    ),
                  ),
                ),
              ),
              if (_finished)
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.s20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            freeKickClipCaption(l10n, widget.clip),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: AppSizes.s16,
                              fontWeight: FontWeight.w700,
                              shadows: [Shadow(color: AppColors.black, blurRadius: 6)],
                            ),
                          ),
                          const SizedBox(height: AppSizes.s12),
                          FilledButton.icon(
                            key: const ValueKey('free-kick-clip-again'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.textPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20, vertical: AppSizes.s12),
                            ),
                            onPressed: _again,
                            icon: const Icon(Icons.replay_rounded),
                            label: Text(l10n.freeKickClipAgain,
                                style: const TextStyle(fontSize: AppSizes.s16, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
