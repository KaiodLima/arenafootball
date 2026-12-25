import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_home_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_ranking_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_how_to_sheet.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/arena_hero_background.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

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
  final GlobalKey _tourRanking = GlobalKey();
  bool _tourRequested = false;

  String get _uid => _session?.state.user?.id ?? '';

  SessionCubit? get _session {
    try {
      return BlocProvider.of<SessionCubit>(context);
    } catch (_) {
      return null;
    }
  }

  /// Nome da região escolhida no app ('' sem o cubit, nos testes).
  String get _regionName {
    try {
      return BlocProvider.of<RegionCubit>(context).state.selectedRegion;
    } catch (_) {
      return '';
    }
  }

  String get _regionId => _regionName.isEmpty ? '' : RegionRegistry.idOf(_regionName);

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
        TourStep(
          target: _tourRanking,
          icon: Icons.leaderboard_rounded,
          title: l10n.tourFreeKickRankingTitle,
          body: l10n.tourFreeKickRankingBody,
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
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.freeKickGamePage,
      arguments: FreeKickGameArgs(
        uid: _uid,
        theme: _cubit.state.theme,
        startLevel: startLevel,
        name: _session?.state.user?.name ?? '',
        photoUrl: _session?.state.user?.photoUrl ?? '',
        regionId: _regionId,
      ),
    );
    if (!mounted) return;
    await _cubit.reloadStats(_uid);
    if (mounted && result == FreeKickGamePage.openRanking) await _openRanking();
  }

  Future<void> _openClips() async {
    await Navigator.pushNamed(context, AppRoutes.freeKickClipsPage, arguments: _uid);
    if (mounted) await _cubit.reloadStats(_uid);
  }

  Future<void> _openRanking() async {
    await Navigator.pushNamed(
      context,
      AppRoutes.freeKickRankingPage,
      arguments: FreeKickRankingArgs(uid: _uid, regionId: _regionId, regionName: _regionName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = ArenaPalette.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.freeKickTitle),
        backgroundColor: palette.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: BlocBuilder<FreeKickHomeCubit, FreeKickHomeState>(
        builder: (context, state) {
          if (!state.loading) _requestTour();
          return ListView(
            padding: EdgeInsets.only(bottom: safeBottom(context, AppSizes.s24)),
            children: [
              _Header(state: state),
              // A cena sobe sobre o fim do cabeçalho.
              Transform.translate(
                offset: const Offset(0, -_heroOverlap),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Hero(theme: state.theme),
                      const SizedBox(height: AppSizes.s16),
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
                      const SizedBox(height: AppSizes.s24),
                      Padding(
                        padding: const EdgeInsets.only(left: AppSizes.s8, bottom: AppSizes.s8),
                        child: Text(
                          l10n.freeKickMoreSection.toUpperCase(),
                          style: AppTypography.label(color: AppColors.textSecondary).copyWith(letterSpacing: 1),
                        ),
                      ),
                      ArenaCard(
                        margin: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            KeyedSubtree(
                              key: _tourRanking,
                              child: _ShortcutRow(
                                key: const ValueKey('free-kick-open-ranking'),
                                icon: Icons.emoji_events_rounded,
                                color: AppColors.medalGoldDark,
                                title: l10n.freeKickRankingOpen,
                                subtitle: l10n.freeKickRankingSubtitle,
                                onTap: _openRanking,
                              ),
                            ),
                            const Divider(height: 1, indent: AppSizes.s64),
                            _ShortcutRow(
                              key: const ValueKey('free-kick-open-clips'),
                              icon: Icons.play_circle_fill_rounded,
                              color: AppColors.teamNavy,
                              title: l10n.freeKickClipsTitle,
                              subtitle: l10n.freeKickClipsSubtitle(state.clips, state.clipCapacity),
                              onTap: _openClips,
                            ),
                            const Divider(height: 1, indent: AppSizes.s64),
                            KeyedSubtree(
                              key: _tourHow,
                              child: _ShortcutRow(
                                key: const ValueKey('free-kick-how'),
                                icon: Icons.gesture_rounded,
                                color: AppColors.primary,
                                title: l10n.freeKickHowTo,
                                subtitle: l10n.freeKickHowSubtitle,
                                onTap: () => showFreeKickHowTo(context, onPlay: _play),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Quanto a cena sobe sobre o cabeçalho.
const double _heroOverlap = AppSizes.s40;

/// Cabeçalho verde da marca (contínuo com a AppBar): selo, frase e os números
/// guardados no aparelho em pílulas.
class _Header extends StatelessWidget {
  final FreeKickHomeState state;

  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ArenaHeroBackground(
      watermarkFactor: 0.7,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          AppSizes.s4,
          AppSizes.screenPadding,
          AppSizes.s20 + _heroOverlap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.freeKickPromoBadge,
              style: AppTypography.label(color: AppColors.gold).copyWith(letterSpacing: 2),
            ),
            const SizedBox(height: AppSizes.s4),
            Text(
              l10n.freeKickSubtitle,
              style: AppTypography.body(color: AppColors.white.withValues(alpha: 0.9)).copyWith(fontSize: AppSizes.s14),
            ),
            const SizedBox(height: AppSizes.s14),
            Row(
              children: [
                _StatPill(
                  key: const ValueKey('free-kick-best'),
                  value: '${state.stats.best}',
                  label: l10n.freeKickBest,
                  highlight: true,
                ),
                const SizedBox(width: AppSizes.s8),
                _StatPill(value: '${state.stats.bestLevel}', label: l10n.freeKickBestLevel),
                const SizedBox(width: AppSizes.s8),
                _StatPill(value: '${state.stats.goals}', label: l10n.freeKickGoals),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Número em pílula do cabeçalho: dourada no destaque, translúcida nas outras.
class _StatPill extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _StatPill({super.key, required this.value, required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final ink = highlight ? AppColors.textPrimary : AppColors.white;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s8, horizontal: AppSizes.s6),
        decoration: BoxDecoration(
          color: highlight ? AppColors.gold : AppColors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSizes.s14),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: ArtFonts.displayStyle(AppSizes.s24, ink)),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: AppSizes.s12, color: ink.withValues(alpha: highlight ? 1 : 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha do cartão de atalhos: ícone colorido num círculo, título, subtítulo e seta.
class _ShortcutRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShortcutRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: AppSizes.s40,
        height: AppSizes.s40,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: AppSizes.s22),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.label(color: AppColors.textPrimary),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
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
          ],
        ),
      ),
    );
  }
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
