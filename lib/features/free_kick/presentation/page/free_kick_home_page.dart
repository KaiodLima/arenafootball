import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_home_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Entrada do Desafio de Falta (menu lateral): a cena de chamada, o recorde
/// guardado no aparelho, "Jogar" e "Como jogar".
class FreeKickHomePage extends StatefulWidget {
  const FreeKickHomePage({super.key});

  @override
  State<FreeKickHomePage> createState() => _FreeKickHomePageState();
}

class _FreeKickHomePageState extends State<FreeKickHomePage> {
  late final FreeKickHomeCubit _cubit = context.read<FreeKickHomeCubit>();
  final GlobalKey _tourPlay = GlobalKey();
  final GlobalKey _tourHow = GlobalKey();
  bool _tourRequested = false;

  String get _uid => _session?.state.user?.id ?? '';

  SessionCubit? get _session {
    try {
      return BlocProvider.of<SessionCubit>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    final user = _session?.state.user;
    _cubit.load(uid: _uid, favoriteTeam: user?.favoriteTeam ?? '', favoriteTeamId: user?.favoriteTeamId ?? '');
  }

  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    TourService.request(
      context,
      TourIds.freeKick,
      () => [
        TourStep(
          target: _tourPlay,
          icon: Icons.sports_soccer_rounded,
          title: l10n.tourFreeKickPlayTitle,
          body: l10n.tourFreeKickPlayBody,
        ),
        TourStep(
          target: _tourHow,
          icon: Icons.gesture_rounded,
          title: l10n.tourFreeKickHowTitle,
          body: l10n.tourFreeKickHowBody,
        ),
      ],
    );
  }

  Future<void> _play() async {
    var startLevel = 1;
    final checkpoint = _cubit.state.checkpoint;
    if (checkpoint > 1) {
      final chosen = await showFreeKickStartSheet(context, checkpoint: checkpoint);
      if (chosen == null || !mounted) return;
      startLevel = chosen;
    }
    await Navigator.pushNamed(
      context,
      AppRoutes.freeKickGamePage,
      arguments: FreeKickGameArgs(uid: _uid, theme: _cubit.state.theme, startLevel: startLevel),
    );
    if (mounted) await _cubit.reloadStats(_uid);
  }

  Future<void> _openClips() async {
    await Navigator.pushNamed(context, AppRoutes.freeKickClipsPage, arguments: _uid);
    if (mounted) await _cubit.reloadStats(_uid);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.freeKickTitle)),
      body: BlocBuilder<FreeKickHomeCubit, FreeKickHomeState>(
        builder: (context, state) {
          if (!state.loading) _requestTour();
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSizes.screenPadding,
              AppSizes.s16,
              AppSizes.screenPadding,
              safeBottom(context, AppSizes.s24),
            ),
            children: [
              _Hero(theme: state.theme),
              const SizedBox(height: AppSizes.s16),
              Text(l10n.freeKickTitle, style: AppTypography.title()),
              const SizedBox(height: AppSizes.s6),
              Text(l10n.freeKickSubtitle, style: AppTypography.subtitle()),
              const SizedBox(height: AppSizes.s16),
              Row(
                children: [
                  _StatTile(
                    key: const ValueKey('free-kick-best'),
                    icon: Icons.emoji_events_rounded,
                    color: AppColors.medalGoldDark,
                    label: l10n.freeKickBest,
                    value: '${state.stats.best}',
                  ),
                  const SizedBox(width: AppSizes.s8),
                  _StatTile(
                    icon: Icons.trending_up_rounded,
                    color: AppColors.primary,
                    label: l10n.freeKickBestLevel,
                    value: '${state.stats.bestLevel}',
                  ),
                  const SizedBox(width: AppSizes.s8),
                  _StatTile(
                    icon: Icons.sports_soccer_rounded,
                    color: AppColors.teamNavy,
                    label: l10n.freeKickGoals,
                    value: '${state.stats.goals}',
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s20),
              KeyedSubtree(
                key: _tourPlay,
                child: ArenaButton.primary(
                  key: const ValueKey('free-kick-play'),
                  title: l10n.freeKickPlay,
                  function: _play,
                ),
              ),
              if (state.checkpoint > 1) ...[
                const SizedBox(height: AppSizes.s8),
                _CheckpointLine(level: state.checkpoint),
              ],
              const SizedBox(height: AppSizes.s10),
              KeyedSubtree(
                key: _tourHow,
                child: ArenaButton.outlined(
                  key: const ValueKey('free-kick-how'),
                  title: l10n.freeKickHowTo,
                  function: () => showFreeKickHowTo(context, onPlay: _play),
                ),
              ),
              const SizedBox(height: AppSizes.s10),
              ArenaButton.outlined(
                key: const ValueKey('free-kick-open-clips'),
                title: l10n.freeKickClipsOpen(state.clips, state.clipCapacity),
                function: _openClips,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Cena de chamada: a mesma do jogo, parada, com a prévia de uma curva.
class _Hero extends StatelessWidget {
  final FreeKickTheme theme;

  const _Hero({required this.theme});

  @override
  Widget build(BuildContext context) {
    final setup = FreeKickSetup.forLevel(1, 3);
    const shot = FreeKickShot(power: 0.55, yaw: 0.12, curve: -0.8);
    final scene = FreeKickScene(setup: setup, theme: theme, venue: FreeKickVenue.finale)
      ..preview = FreeKickSim.previewPath(setup, shot, fraction: 0.6)
      ..clock = 0.4;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: FreeKickPainter(scene))),
            Positioned(
              left: AppSizes.s12,
              bottom: AppSizes.s12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
                decoration: BoxDecoration(
                  color: theme.primary,
                  borderRadius: BorderRadius.circular(AppSizes.s20),
                ),
                child: Text(
                  'FREE KICK',
                  style: ArtFonts.displayStyle(AppSizes.s16, theme.onPrimary, spacing: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatTile({super.key, required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s12, horizontal: AppSizes.s8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppSizes.s22),
            const SizedBox(height: AppSizes.s4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: ArtFonts.displayStyle(AppSizes.s24, AppColors.textPrimary)),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppSizes.s12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Como jogar": os três passos do chute e as dicas de pontuação.
Future<void> showFreeKickHowTo(BuildContext context, {VoidCallback? onPlay}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
    ),
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final steps = [
        (Icons.touch_app_rounded, l10n.freeKickHowStep1Title, l10n.freeKickHowStep1Body),
        (Icons.compare_arrows_rounded, l10n.freeKickHowStep2Title, l10n.freeKickHowStep2Body),
        (Icons.gesture_rounded, l10n.freeKickHowStep3Title, l10n.freeKickHowStep3Body),
        (Icons.trending_flat_rounded, l10n.freeKickHowStep4Title, l10n.freeKickHowStep4Body),
      ];
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s20, AppSizes.s20, AppSizes.s16),
          child: Column(
            key: const ValueKey('free-kick-how-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.freeKickHowTo, style: AppTypography.title()),
              const SizedBox(height: AppSizes.s16),
              for (var i = 0; i < steps.length; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + 150 * i),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(offset: Offset(0, AppSizes.s16 * (1 - t)), child: child),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.s14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: AppSizes.s44,
                          height: AppSizes.s44,
                          decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                          child: Icon(steps[i].$1, color: AppColors.primary),
                        ),
                        const SizedBox(width: AppSizes.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i + 1}. ${steps[i].$2}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppSizes.s16),
                              ),
                              const SizedBox(height: AppSizes.s2),
                              Text(steps[i].$3, style: AppTypography.subtitle()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.medalGoldLight.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.medalGoldDark),
                    const SizedBox(width: AppSizes.s8),
                    Expanded(
                        child: Text(l10n.freeKickHowTips, style: AppTypography.subtitle(color: AppColors.textPrimary))),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s8),
              Container(
                key: const ValueKey('free-kick-how-power'),
                padding: const EdgeInsets.all(AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.freeKickPower.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.teamBlue),
                    const SizedBox(width: AppSizes.s8),
                    Expanded(
                        child:
                            Text(l10n.freeKickHowPower, style: AppTypography.subtitle(color: AppColors.textPrimary))),
                  ],
                ),
              ),
              if (onPlay != null) ...[
                const SizedBox(height: AppSizes.s16),
                ArenaButton.primary(
                  title: l10n.freeKickPlay,
                  function: () {
                    Navigator.pop(sheetContext);
                    onPlay();
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Linha do ponto salvo debaixo do "Jogar".
class _CheckpointLine extends StatelessWidget {
  final int level;

  const _CheckpointLine({required this.level});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final venue = FreeKickVenue.forLevel(level);
    return Row(
      key: const ValueKey('free-kick-checkpoint-line'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.flag_rounded, color: AppColors.medalGoldDark, size: AppSizes.s16),
        const SizedBox(width: AppSizes.s6),
        Flexible(
          child: Text(
            l10n.freeKickCheckpointLine(FreeKickResultBanner.venueLabel(l10n, venue), level),
            overflow: TextOverflow.ellipsis,
            style: AppTypography.subtitle(),
          ),
        ),
      ],
    );
  }
}

/// Onde começar a partida, com um ponto salvo: dele ([checkpoint]) ou da fase
/// 1. Devolve a fase escolhida (nula = fechou).
Future<int?> showFreeKickStartSheet(BuildContext context, {required int checkpoint}) {
  final l10n = AppLocalizations.of(context);
  final venue = FreeKickVenue.forLevel(checkpoint);
  return showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
    ),
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        key: const ValueKey('free-kick-start-sheet'),
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s24, AppSizes.s20, AppSizes.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: AppSizes.s56,
                height: AppSizes.s56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                child: Icon(FreeKickResultBanner.venueIcon(venue), color: AppColors.textPrimary, size: AppSizes.s28),
              ),
            ),
            const SizedBox(height: AppSizes.s12),
            Text(l10n.freeKickStartTitle, textAlign: TextAlign.center, style: AppTypography.title()),
            const SizedBox(height: AppSizes.s6),
            Text(l10n.freeKickStartBody, textAlign: TextAlign.center, style: AppTypography.subtitle()),
            const SizedBox(height: AppSizes.s20),
            ArenaButton.primary(
              key: const ValueKey('free-kick-start-checkpoint'),
              title: l10n.freeKickStartCheckpoint(FreeKickResultBanner.venueLabel(l10n, venue), checkpoint),
              function: () => Navigator.of(context).pop(checkpoint),
            ),
            const SizedBox(height: AppSizes.s10),
            ArenaButton.outlined(
              key: const ValueKey('free-kick-start-fresh'),
              title: l10n.freeKickStartFresh,
              function: () => Navigator.of(context).pop(1),
            ),
          ],
        ),
      ),
    ),
  );
}
