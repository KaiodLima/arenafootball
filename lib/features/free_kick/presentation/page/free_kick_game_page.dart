import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_checkpoint.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_replay.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_replay_runner.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_checkpoint_card.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_clip_widgets.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_extra_life_card.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_game_over_sheet.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_replay_overlay.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Argumentos da rota do jogo: a conta (recorde) e as cores do time.
class FreeKickGameArgs {
  final String uid;
  final FreeKickTheme theme;

  /// Fase em que a partida começa (1 ou a do ponto salvo).
  final int startLevel;

  /// Linha da conta no ranking: nome, foto e o id da região escolhida.
  final String name;
  final String photoUrl;
  final String regionId;

  const FreeKickGameArgs({
    required this.uid,
    this.theme = FreeKickTheme.brand,
    this.startLevel = 1,
    this.name = '',
    this.photoUrl = '',
    this.regionId = '',
  });
}

/// Partida do Desafio de Falta em tela cheia: a cena desenhada, o gesto de
/// estilingue na bola, o placar e o resultado de cada cobrança.
class FreeKickGamePage extends StatefulWidget {
  /// Resultado da rota quando o jogador pede o ranking no fim de jogo.
  static const String openRanking = 'ranking';

  final FreeKickTheme theme;

  /// Liga o modo imersivo e trava em retrato (desligado nos testes).
  final bool immersive;

  const FreeKickGamePage({super.key, this.theme = FreeKickTheme.brand, this.immersive = true});

  @override
  State<FreeKickGamePage> createState() => _FreeKickGamePageState();
}

class _FreeKickGamePageState extends State<FreeKickGamePage> with SingleTickerProviderStateMixin {
  late final FreeKickGameCubit _cubit = context.read<FreeKickGameCubit>();
  late final FreeKickScene _scene = FreeKickScene(setup: _cubit.state.setup, theme: widget.theme);
  final ValueNotifier<int> _frame = ValueNotifier(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  final List<DragPoint> _drag = [];
  Size _size = Size.zero;
  bool _paused = false;

  /// Vida extra: o cartão foi dispensado nesta partida / vídeo abrindo.
  bool _extraLifeDismissed = false;
  bool _watching = false;

  /// O vídeo da segunda chance falhou nesta partida (a folha volta sem ele).
  bool _continueFailed = false;

  /// Ponto de salvamento: a fase em que o cartão foi dispensado / vídeo abrindo.
  int? _checkpointDismissed;
  bool _savingCheckpoint = false;

  /// Vida de volta: o coração voa do alvo até as vidas do placar.
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _livesKey = GlobalKey();
  (Offset, Offset, int)? _heartFlight;

  /// Cobrança que a cena está mostrando (o poder não refaz a cena).
  int? _sceneKick;
  bool _leaving = false;
  double? _nextAt;

  /// Replay em câmera lenta: a mesma cobrança simulada de novo (física de
  /// passo fixo = o mesmo voo), com a câmera que segue a bola.
  bool _replayDone = false;
  final FreeKickReplayRunner _runner = FreeKickReplayRunner();
  final ValueNotifier<bool> _replaying = ValueNotifier(false);

  /// Mirando uma falta rasteira: a pílula "RASTEIRA" sobre a bola.
  final ValueNotifier<bool> _lowAim = ValueNotifier(false);

  /// "Salvar lance" do replay do gol: salvando agora / já salvo nesta cobrança.
  bool _savingClip = false;
  bool _clipSaved = false;

  @override
  void initState() {
    super.initState();
    if (widget.immersive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    }
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _replaying.dispose();
    _lowAim.dispose();
    if (widget.immersive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations(const []);
    }
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = math.min(1 / 20, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    if (_paused) return;
    _scene.clock += dt;
    if (_runner.running) {
      _stepReplay(dt);
    } else {
      _stepFlight(dt);
    }
    final next = _nextAt;
    if (next != null && _scene.clock >= next) {
      _nextAt = null;
      _cubit.next();
    }
    _frame.value++;
  }

  void _stepFlight(double dt) {
    final sim = _cubit.sim;
    if (sim == null) return;
    final events = _cubit.tick(dt);
    for (final event in events) {
      _onEvent(event, sim);
    }
    _scene
      ..ball = sim.position
      ..rotation = sim.rotation
      ..trail = List.of(sim.trail)
      ..keeper = sim.keeperPose
      ..flightTime = sim.time;
    if (sim.outcome != null && !(sim.outcome!.isGoal && sim.goal!.target)) _scene.showTarget = false;
    if (sim.finished && _nextAt == null && _cubit.state.phase == FreeKickPhase.result) {
      if (!_replayDone && FreeKickReplay.shouldPlay(sim)) {
        _startReplay(sim);
      } else {
        _nextAt = _scene.clock + 0.5;
      }
    }
  }

  void _startReplay(FreeKickSim sim) {
    _replayDone = true;
    _runner.start(sim, _scene);
    _replaying.value = true;
  }

  /// Câmera lenta com zoom seguindo a bola.
  void _stepReplay(double dt) {
    if (_runner.step(dt, _scene, _size)) {
      _endReplay();
      _nextAt = _scene.clock + 0.4;
    }
  }

  void _endReplay() {
    _runner.stop(_scene);
    _replaying.value = false;
  }

  /// Toque durante o replay: pula para a próxima cobrança.
  void _skipReplay() {
    if (!_runner.running || _paused) return;
    _endReplay();
    _nextAt = _scene.clock;
  }

  void _onEvent(FreeKickEvent event, FreeKickSim sim) {
    switch (event) {
      case FreeKickEvent.goal:
        final goal = sim.goal!;
        _scene
          ..goalAt = _scene.clock
          ..goalX = goal.x
          ..goalY = goal.y
          ..targetGoal = goal.target;
        HapticFeedback.heavyImpact();
      case FreeKickEvent.woodwork:
        HapticFeedback.heavyImpact();
      case FreeKickEvent.save:
        HapticFeedback.mediumImpact();
      case FreeKickEvent.wall:
        HapticFeedback.lightImpact();
      case FreeKickEvent.net:
        _scene.goalAt ??= _scene.clock;
    }
  }

  double get _maxDrag => math.min(_size.width * 0.55, _size.height * 0.3);

  bool _nearBall(Offset p) {
    final ball = FreeKickPainter.ballOnScreen(_scene, _size);
    if (ball == null) return false;
    final (center, radius) = ball;
    return (p - center).distance <= math.max(AppSizes.s56, radius * 3);
  }

  void _onPanStart(DragStartDetails details) {
    if (_paused || _cubit.state.phase != FreeKickPhase.aiming) return;
    if (!_nearBall(details.localPosition)) return;
    final ball = FreeKickPainter.ballOnScreen(_scene, _size)!.$1;
    _drag
      ..clear()
      ..add(DragPoint(ball.dx, ball.dy))
      ..add(DragPoint(details.localPosition.dx, details.localPosition.dy));
    _updateAim(details.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_drag.isEmpty) return;
    _drag.add(DragPoint(details.localPosition.dx, details.localPosition.dy));
    _updateAim(details.localPosition);
  }

  void _updateAim(Offset finger) {
    final shot = FreeKickShot.fromDrag(_drag, _maxDrag);
    _scene
      ..dragTo = finger
      ..power = shot?.power ?? 0
      ..preview = shot == null ? const [] : FreeKickSim.previewPath(_scene.setup, shot)
      ..low = shot?.low ?? false;
    _lowAim.value = _scene.low;
    _frame.value++;
  }

  void _onPanEnd([DragEndDetails? _]) {
    if (_drag.isEmpty) return;
    final shot = FreeKickShot.fromDrag(_drag, _maxDrag);
    _drag.clear();
    _scene
      ..dragTo = null
      ..preview = const []
      ..power = 0
      ..low = false;
    _lowAim.value = false;
    if (shot == null) return;
    HapticFeedback.mediumImpact();
    _replayDone = false;
    _cubit.shoot(shot);
  }

  /// Admin de verdade (fora dos modos jogador/torcedor/parceiro); sem a
  /// sessão na árvore (testes), não.
  bool get _isAdmin {
    try {
      return BlocProvider.of<SessionCubit>(context).state.isAdmin;
    } catch (_) {
      return false;
    }
  }

  /// "Fase +1" do admin: limpa a mira e pula para a próxima fase.
  void _skipLevel() {
    _drag.clear();
    _scene
      ..dragTo = null
      ..preview = const []
      ..power = 0
      ..low = false;
    _lowAim.value = false;
    HapticFeedback.selectionClick();
    _cubit.skipLevel();
  }

  /// Oferece salvar o progresso: chegou agora na 1ª fase de um cenário novo,
  /// além do ponto salvo, e o cartão não foi dispensado nesta fase.
  bool _offerCheckpoint(FreeKickGameState state) =>
      _cubit.saveCheckpoints != null &&
      _cubit.uid.isNotEmpty &&
      _checkpointDismissed != state.setup.level &&
      FreeKickCheckpoint.offered(
        level: state.setup.level,
        goals: state.career.goals,
        saved: state.checkpoint,
        skipped: state.career.skipped,
      );

  /// Vídeo do ponto de salvamento (o jogo fica parado enquanto isso).
  Future<void> _watchCheckpoint() async {
    if (_savingCheckpoint) return;
    final l10n = AppLocalizations.of(context);
    final level = _cubit.state.setup.level;
    setState(() => _savingCheckpoint = true);
    _ticker.muted = true;
    final outcome = await FreeKickAds.watchVideo(_cubit.uid);
    if (!mounted) return;
    var saved = false;
    if (outcome == RewardedOutcome.earned) saved = await _cubit.saveCheckpoint();
    if (!mounted) return;
    setState(() => _savingCheckpoint = false);
    _ticker.muted = false;
    switch (outcome) {
      case RewardedOutcome.earned:
        HapticFeedback.mediumImpact();
        if (saved) showSnackBar(context: context, message: l10n.freeKickCheckpointSaved(level));
      case RewardedOutcome.dismissed:
        showSnackBar(context: context, message: l10n.freeKickCheckpointDismissed, isSuccess: false);
      case RewardedOutcome.failed:
        setState(() => _checkpointDismissed = level);
        showSnackBar(context: context, message: l10n.freeKickCheckpointUnavailable, isSuccess: false);
    }
  }

  /// Assiste ao vídeo da vida extra (o jogo fica parado enquanto isso).
  Future<void> _watchExtraLife() async {
    if (_watching) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _watching = true);
    _ticker.muted = true;
    final outcome = await FreeKickAds.watchVideo(_cubit.uid);
    if (!mounted) return;
    _ticker.muted = false;
    setState(() => _watching = false);
    switch (outcome) {
      case RewardedOutcome.earned:
        _cubit.grantExtraLife();
        HapticFeedback.mediumImpact();
        showSnackBar(context: context, message: l10n.freeKickExtraLifeEarned);
      case RewardedOutcome.dismissed:
        showSnackBar(context: context, message: l10n.freeKickExtraLifeDismissed, isSuccess: false);
      case RewardedOutcome.failed:
        setState(() => _extraLifeDismissed = true);
        showSnackBar(context: context, message: l10n.freeKickExtraLifeUnavailable, isSuccess: false);
    }
  }

  /// O replay deste gol pode ser salvo em "Meus lances".
  bool _canSaveClip(FreeKickGameState state) =>
      _cubit.saveClips != null && state.phase == FreeKickPhase.result && (state.result?.isGoal ?? false);

  /// "Salvar lance": grava o gol; cheio = pausa e abre a folha (substituir ou
  /// liberar espaço).
  Future<void> _saveClip() async {
    if (_savingClip || _clipSaved) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _savingClip = true);
    var outcome = await _cubit.saveClip(widget.theme);
    if (!mounted) return;
    if (outcome == FreeKickClipSave.full) {
      _ticker.muted = true;
      setState(() => _paused = true);
      final book = await _cubit.getClips!(_cubit.uid);
      if (!mounted) return;
      final replacing = await showFreeKickClipsFullSheet(context, book: book);
      if (!mounted) return;
      if (replacing != null) outcome = await _cubit.saveClip(widget.theme, replacing: replacing);
      if (!mounted) return;
      setState(() => _paused = false);
      _ticker.muted = false;
      if (replacing == null) {
        setState(() => _savingClip = false);
        return;
      }
    }
    setState(() {
      _savingClip = false;
      _clipSaved = outcome == FreeKickClipSave.saved;
    });
    if (outcome == FreeKickClipSave.saved) {
      HapticFeedback.mediumImpact();
      showSnackBar(context: context, message: l10n.freeKickClipSaved);
    } else if (outcome == FreeKickClipSave.failed) {
      showSnackBar(context: context, message: l10n.freeKickClipSaveFailed, isSuccess: false);
    }
  }

  Future<void> _pause() async {
    if (_paused || _cubit.state.phase == FreeKickPhase.over) return;
    setState(() => _paused = true);
    _ticker.muted = true;
    final l10n = AppLocalizations.of(context);
    final leave = await showArenaConfirm(
      context,
      title: l10n.freeKickPausedTitle,
      message: l10n.freeKickPausedBody,
      confirmLabel: l10n.freeKickExit,
      cancelLabel: l10n.freeKickContinue,
      icon: Icons.pause_circle_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (!mounted) return;
    if (!leave) {
      setState(() => _paused = false);
      _ticker.muted = false;
      return;
    }
    _leaving = true;
    await _cubit.finish();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _showGameOver(FreeKickGameState state) async {
    final l10n = AppLocalizations.of(context);
    final action = await showFreeKickGameOver(
      context,
      state: state,
      theme: widget.theme,
      canContinue: state.career.canContinue && !_continueFailed,
    );
    if (!mounted) return;
    switch (action) {
      case FreeKickOverAction.continueRun:
        await _watchContinue(state);
      case FreeKickOverAction.again:
        _cubit.restart();
      case FreeKickOverAction.share:
        await ShareService.shareText(
          l10n.freeKickShareText(state.career.score, state.career.level, state.career.scored, appLink),
        );
        if (mounted) await _showGameOver(state);
      case FreeKickOverAction.ranking:
        // Quem abriu o jogo (a tela inicial) abre o ranking.
        Navigator.of(context).pop(FreeKickGamePage.openRanking);
      case FreeKickOverAction.exit:
      case null:
        Navigator.of(context).pop();
    }
  }

  /// Segunda chance: vídeo assistido até o fim = a mesma partida segue na
  /// fase onde parou; senão, a folha do fim de jogo volta.
  Future<void> _watchContinue(FreeKickGameState state) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await FreeKickAds.watchVideo(_cubit.uid);
    if (!mounted) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        _cubit.continueRun();
        HapticFeedback.mediumImpact();
        showSnackBar(context: context, message: l10n.freeKickContinueStarted(state.career.level));
      case RewardedOutcome.dismissed:
        showSnackBar(context: context, message: l10n.freeKickContinueDismissed, isSuccess: false);
        await _showGameOver(state);
      case RewardedOutcome.failed:
        _continueFailed = true;
        showSnackBar(context: context, message: l10n.freeKickExtraLifeUnavailable, isSuccess: false);
        await _showGameOver(state);
    }
  }

  void _onState(BuildContext context, FreeKickGameState state) {
    switch (state.phase) {
      case FreeKickPhase.aiming:
        _ticker.muted = false;
        // Partida nova: a oferta da vida extra (e a do ponto salvo) volta.
        if (state.kick == 0) {
          _extraLifeDismissed = false;
          _continueFailed = false;
          _checkpointDismissed = null;
        }
        // Poder usado na mesma cobrança: só some a barreira (mira e alvo ficam).
        if (state.noWall && _sceneKick == state.kick && _scene.setup.hasWall) {
          _removeWall(state);
          return;
        }
        _sceneKick = state.kick;
        _scene
          ..reset(state.setup)
          ..heart = state.heart
          ..powerUp = state.powerUp;
        _clipSaved = false;
        _endReplay();
        _nextAt = null;
        _heartFlight = null;
      case FreeKickPhase.over:
        // Parado no fim de jogo (sem quadros à toa).
        _ticker.muted = true;
        if (!_leaving) _showGameOver(state);
      case FreeKickPhase.result:
        if (state.result?.lifeRecovered ?? false) _flyHeart(state);
        if (state.result?.powerEarned ?? false) {
          _scene.powerUpTaken = true;
          HapticFeedback.heavyImpact();
        }
      case FreeKickPhase.flying:
        break;
    }
  }

  /// A barreira afunda e some (desenho pelo `wallFade`) e a cena segue com o
  /// setup sem ela.
  void _removeWall(FreeKickGameState state) {
    final old = _scene.setup;
    _scene
      ..wallFade = [for (final o in old.wallOffsets) old.wallCenter + old.wallAcross * o]
      ..wallFadeAt = _scene.clock
      ..setup = state.setup;
    HapticFeedback.mediumImpact();
  }

  void _usePower() {
    _drag.clear();
    _scene
      ..dragTo = null
      ..preview = const []
      ..power = 0
      ..low = false;
    _lowAim.value = false;
    _cubit.usePower();
  }

  /// Coração do alvo (posição na tela pela câmera da cena) até as vidas.
  void _flyHeart(FreeKickGameState state) {
    HapticFeedback.heavyImpact();
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final lives = _livesKey.currentContext?.findRenderObject() as RenderBox?;
    final target = state.setup.target;
    final from = FreeKickPainter.cameraFor(_scene, _size).project(Vec3(target.x, target.y, 0));
    if (stack == null || lives == null || from == null) return;
    final to = stack.globalToLocal(lives.localToGlobal(lives.size.center(Offset.zero)));
    _scene.heartTaken = true;
    setState(() => _heartFlight = (Offset(from.x, from.y), to, state.kick));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: BlocConsumer<FreeKickGameCubit, FreeKickGameState>(
          listenWhen: (a, b) => a.phase != b.phase || a.kick != b.kick || a.noWall != b.noWall,
          listener: _onState,
          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                _size = constraints.biggest;
                return Stack(
                  key: _stackKey,
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      key: const ValueKey('free-kick-field'),
                      behavior: HitTestBehavior.opaque,
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      onPanCancel: _onPanEnd,
                      onTap: _skipReplay,
                      child: RepaintBoundary(
                        child: CustomPaint(painter: FreeKickPainter(_scene, repaint: _frame)),
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: _lowAim,
                      builder: (context, low, _) {
                        final ball = low ? FreeKickPainter.ballOnScreen(_scene, _size) : null;
                        if (ball == null) return const SizedBox.shrink();
                        return Positioned(
                          left: ball.$1.dx - AppSizes.s64 * 1.5,
                          width: AppSizes.s64 * 3,
                          top: ball.$1.dy - ball.$2 - AppSizes.s36,
                          child: IgnorePointer(
                            child: Center(
                              child: FittedBox(fit: BoxFit.scaleDown, child: _LowShotLabel(text: l10n.freeKickLowShot)),
                            ),
                          ),
                        );
                      },
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: _replaying,
                      builder: (context, replaying, _) {
                        if (replaying) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              FreeKickReplayOverlay(
                                frame: _frame,
                                clock: () => _scene.clock,
                                label: l10n.freeKickReplay,
                                skip: l10n.freeKickReplaySkip,
                              ),
                              if (_canSaveClip(state))
                                Positioned(
                                  right: AppSizes.s16,
                                  bottom: _size.height * 0.09 + AppSizes.s12,
                                  child: FreeKickSaveClipButton(
                                    saving: _savingClip,
                                    saved: _clipSaved,
                                    onTap: _saveClip,
                                  ),
                                ),
                            ],
                          );
                        }
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            SafeArea(
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: FreeKickHud(
                                  career: state.career,
                                  setup: state.setup,
                                  theme: widget.theme,
                                  onPause: _pause,
                                  livesKey: _livesKey,
                                  onSkipLevel: _isAdmin && state.phase == FreeKickPhase.aiming ? _skipLevel : null,
                                  powers: state.career.powers,
                                  noWall: state.noWall && state.phase != FreeKickPhase.result,
                                  onUsePower:
                                      state.phase == FreeKickPhase.aiming && state.setup.hasWall ? _usePower : null,
                                ),
                              ),
                            ),
                            if (state.phase == FreeKickPhase.result && state.result != null)
                              IgnorePointer(
                                child: Align(
                                  alignment: const Alignment(0, 0.15),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                                    child: FreeKickResultBanner(key: ValueKey(state.kick), result: state.result!),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    if (state.phase == FreeKickPhase.aiming)
                      AdsGate(
                        builder: (context, config) {
                          final adsOn = FreeKickAds.enabled(config);
                          if (state.kick == 0 && adsOn && state.career.canGetExtraLife && !_extraLifeDismissed) {
                            // Cobre o campo: o gesto na bola não chuta.
                            return FreeKickExtraLifeCard(
                              theme: widget.theme,
                              busy: _watching,
                              onWatch: _watchExtraLife,
                              onSkip: () => setState(() => _extraLifeDismissed = true),
                            );
                          }
                          if (adsOn && _offerCheckpoint(state)) {
                            return FreeKickCheckpointCard(
                              venue: FreeKickVenue.forLevel(state.setup.level),
                              level: state.setup.level,
                              busy: _savingCheckpoint,
                              onWatch: _watchCheckpoint,
                              onSkip: () => setState(() => _checkpointDismissed = state.setup.level),
                            );
                          }
                          if (state.kick != 0) return const SizedBox.shrink();
                          return IgnorePointer(
                            child: SafeArea(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: _Hint(text: l10n.freeKickHint),
                              ),
                            ),
                          );
                        },
                      ),
                    if (_heartFlight != null)
                      _HeartFlight(
                        key: ValueKey('free-kick-heart-flight-${_heartFlight!.$3}'),
                        from: _heartFlight!.$1,
                        to: _heartFlight!.$2,
                        onDone: () {
                          if (mounted) setState(() => _heartFlight = null);
                        },
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Dica da 1ª cobrança, com a mão puxando.
class _Hint extends StatelessWidget {
  final String text;

  const _Hint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s24),
      child: Container(
        key: const ValueKey('free-kick-hint'),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s10),
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(AppSizes.s30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              builder: (context, t, child) => Transform.translate(offset: Offset(0, AppSizes.s8 * t), child: child),
              child: const Icon(Icons.touch_app_rounded, color: AppColors.white, size: AppSizes.s22),
            ),
            const SizedBox(width: AppSizes.s8),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(color: AppColors.white, fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Coração que voa do alvo até as vidas (arco para cima, encolhendo).
class _HeartFlight extends StatelessWidget {
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  const _HeartFlight({super.key, required this.from, required this.to, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 750),
        curve: Curves.easeInOutCubic,
        onEnd: onDone,
        builder: (context, t, _) {
          // Bézier quadrática com o controle acima do meio do caminho.
          final control = Offset((from.dx + to.dx) / 2, math.min(from.dy, to.dy) - AppSizes.s80);
          final u = 1 - t;
          final p = from * (u * u) + control * (2 * u * t) + to * (t * t);
          final scale = 1.8 - 0.9 * t + 0.4 * math.sin(t * math.pi);
          const size = AppSizes.s24;
          return Stack(
            children: [
              Positioned(
                left: p.dx - size * scale / 2,
                top: p.dy - size * scale / 2,
                child: Icon(
                  Icons.favorite_rounded,
                  key: const ValueKey('free-kick-heart-flight'),
                  color: AppColors.danger,
                  size: size * scale,
                  shadows: const [Shadow(color: AppColors.black, blurRadius: 8)],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Pílula "RASTEIRA" sobre a bola enquanto se mira uma falta rasteira.
class _LowShotLabel extends StatelessWidget {
  final String text;

  const _LowShotLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('free-kick-low-label'),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSizes.s20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.85)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.trending_flat_rounded, color: AppColors.white, size: AppSizes.s16),
          const SizedBox(width: AppSizes.s4),
          Text(text, style: ArtFonts.displayStyle(AppSizes.s14, AppColors.white, spacing: 1)),
        ],
      ),
    );
  }
}
