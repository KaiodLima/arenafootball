import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_clips_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_clip_widgets.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/arena_hero_background.dart';
import 'package:arena_soccer/utils/components/dashed_border.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';

/// "Meus lances" do Desafio de Falta: os 5 espaços (3 grátis + 2 liberados
/// por vídeo), cheio = miniatura do gol que abre o replay.
class FreeKickClipsPage extends StatefulWidget {
  const FreeKickClipsPage({super.key});

  @override
  State<FreeKickClipsPage> createState() => _FreeKickClipsPageState();
}

class _FreeKickClipsPageState extends State<FreeKickClipsPage> {
  late final FreeKickClipsCubit _cubit = context.read<FreeKickClipsCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  Future<void> _delete(FreeKickClip clip) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showArenaConfirm(
      context,
      title: l10n.freeKickClipDeleteTitle,
      message: l10n.freeKickClipDeleteBody(freeKickClipCaption(l10n, clip)),
      confirmLabel: l10n.freeKickClipDelete,
      cancelLabel: l10n.commonCancel,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (ok) await _cubit.delete(clip.id);
  }

  Future<void> _watch(int required) async {
    final l10n = AppLocalizations.of(context);
    final result = await _cubit.watchVideo(required);
    if (!mounted) return;
    switch (result) {
      case FreeKickSlotVideo.unlocked:
        HapticFeedback.mediumImpact();
        showSnackBar(context: context, message: l10n.freeKickClipSlotUnlocked);
      case FreeKickSlotVideo.progress:
        showSnackBar(context: context, message: l10n.freeKickClipVideoProgress(_cubit.state.book.videos, required));
      case FreeKickSlotVideo.dismissed:
        showSnackBar(context: context, message: l10n.freeKickClipVideoDismissed, isSuccess: false);
      case FreeKickSlotVideo.failed:
        showSnackBar(context: context, message: l10n.freeKickExtraLifeUnavailable, isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = ArenaPalette.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.freeKickClipsTitle),
        backgroundColor: palette.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: BlocBuilder<FreeKickClipsCubit, FreeKickClipsState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          final book = state.book;
          return AdsGate(
            builder: (context, config) {
              final adsOn = FreeKickAds.enabled(config);
              final required = config?.freeKickSlotVideos ?? FreeKickClipBook.defaultVideosPerSlot;
              final locked = FreeKickClipBook.totalSlots - book.capacity;
              return ListView(
                padding: EdgeInsets.only(bottom: safeBottom(context, AppSizes.s24)),
                children: [
                  _Header(used: book.clips.length, capacity: book.capacity),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.s20,
                      AppSizes.screenPadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionLabel(l10n.freeKickClipsSaved),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth < 300 ? 1 : 2;
                            final width = (constraints.maxWidth - AppSizes.s12 * (columns - 1)) / columns;
                            return Wrap(
                              spacing: AppSizes.s12,
                              runSpacing: AppSizes.s12,
                              children: [
                                for (var i = 0; i < book.capacity; i++)
                                  SizedBox(
                                    width: width,
                                    child: i < book.clips.length
                                        ? _FilledSlot(
                                            clip: book.clips[i],
                                            onOpen: () => Navigator.pushNamed(
                                              context,
                                              AppRoutes.freeKickClipPlayerPage,
                                              arguments: book.clips[i],
                                            ),
                                            onDelete: () => _delete(book.clips[i]),
                                          )
                                        : const _EmptySlot(),
                                  ),
                              ],
                            );
                          },
                        ),
                        if (locked > 0) ...[
                          const SizedBox(height: AppSizes.s24),
                          _SectionLabel(l10n.freeKickClipsExtras),
                          ArenaCard(
                            margin: EdgeInsets.zero,
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (var i = 0; i < locked; i++) ...[
                                  if (i > 0) const Divider(height: 1, indent: AppSizes.s64),
                                  _LockedSlot(
                                    first: i == 0,
                                    videos: book.videos,
                                    required: required,
                                    adsOn: adsOn,
                                    busy: state.watching,
                                    onWatch: () => _watch(required),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Cabeçalho verde: anel dourado dos espaços usados e a dica.
class _Header extends StatelessWidget {
  final int used;
  final int capacity;

  const _Header({required this.used, required this.capacity});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ArenaHeroBackground(
      watermarkFactor: 0.7,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.screenPadding, AppSizes.s8, AppSizes.screenPadding, AppSizes.s20),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s64,
              height: AppSizes.s64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: capacity <= 0 ? 0 : used / capacity,
                    strokeWidth: AppSizes.s6,
                    color: AppColors.gold,
                    backgroundColor: AppColors.white.withValues(alpha: 0.18),
                  ),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.s10),
                        child: Text('$used/$capacity', style: ArtFonts.displayStyle(AppSizes.s20, AppColors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.freeKickClipsCount(used, capacity),
                    key: const ValueKey('free-kick-clips-count'),
                    style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s16),
                  ),
                  const SizedBox(height: AppSizes.s4),
                  Text(
                    l10n.freeKickClipsHint,
                    style: TextStyle(fontSize: AppSizes.s12, color: AppColors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSizes.s8, bottom: AppSizes.s8),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(letterSpacing: 1),
      ),
    );
  }
}

/// Círculo escuro translúcido sobre a miniatura.
class _DarkDot extends StatelessWidget {
  final double size;
  final Widget child;

  const _DarkDot({required this.size, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
      child: Center(child: child),
    );
  }
}

class _FilledSlot extends StatelessWidget {
  final FreeKickClip clip;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _FilledSlot({required this.clip, required this.onOpen, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = clip.savedAt;
    final date = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      elevation: 0,
      shadowColor: AppColors.shadow,
      child: InkWell(
        key: ValueKey('free-kick-clip-${clip.id}'),
        borderRadius: radius,
        onTap: onOpen,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
            color: AppColors.surface,
          ),
          padding: const EdgeInsets.all(AppSizes.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.s12),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FreeKickClipThumb(clip: clip),
                      const Center(
                        child: _DarkDot(
                          size: AppSizes.s44,
                          child: Icon(Icons.play_arrow_rounded, color: AppColors.white, size: AppSizes.s28),
                        ),
                      ),
                      Positioned(
                        left: AppSizes.s6,
                        top: AppSizes.s6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                          decoration: BoxDecoration(
                            color: AppColors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppSizes.s20),
                          ),
                          child: Text(
                            l10n.freeKickClipLevelPill(clip.level),
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: AppSizes.s10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: AppSizes.s2,
                        top: AppSizes.s2,
                        child: IconButton(
                          key: ValueKey('free-kick-clip-delete-${clip.id}'),
                          tooltip: l10n.freeKickClipDelete,
                          visualDensity: VisualDensity.compact,
                          onPressed: onDelete,
                          icon: const _DarkDot(
                            size: AppSizes.s28,
                            child: Icon(Icons.delete_outline_rounded, color: AppColors.white, size: AppSizes.s16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.freeKickRankingPoints(clip.points),
                          style: ArtFonts.displayStyle(AppSizes.s20, AppColors.textPrimary),
                        ),
                      ),
                    ),
                    Text(date, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ],
                ),
              ),
              if (clip.bonuses.isNotEmpty) ...[
                const SizedBox(height: AppSizes.s6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                  child: Wrap(
                    spacing: AppSizes.s4,
                    runSpacing: AppSizes.s4,
                    children: [
                      for (final b in clip.bonuses)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(AppSizes.s20),
                          ),
                          child: Text(
                            FreeKickResultBanner.bonusLabel(l10n, b),
                            style: const TextStyle(
                              color: AppColors.medalGoldDark,
                              fontWeight: FontWeight.w700,
                              fontSize: AppSizes.s10,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.s4),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('free-kick-clip-empty'),
      padding: const EdgeInsets.all(AppSizes.s8),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppSizes.s12),
          ),
          child: CustomPaint(
            painter: const DashedBorderPainter(color: AppColors.primary, radius: AppSizes.s12),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, color: AppColors.primaryStrong, size: AppSizes.s28),
                    const SizedBox(height: AppSizes.s4),
                    Text(
                      l10n.freeKickClipEmpty,
                      style: AppTypography.label(color: AppColors.primaryStrong).copyWith(fontSize: AppSizes.s12),
                    ),
                    Text(
                      l10n.freeKickClipEmptyHint,
                      textAlign: TextAlign.center,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LockedSlot extends StatelessWidget {
  /// O primeiro trancado (o único com o vídeo).
  final bool first;
  final int videos;
  final int required;
  final bool adsOn;
  final bool busy;
  final VoidCallback onWatch;

  const _LockedSlot({
    required this.first,
    required this.videos,
    required this.required,
    required this.adsOn,
    required this.busy,
    required this.onWatch,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = !first
        ? l10n.freeKickClipLockedNext
        : adsOn
            ? l10n.freeKickClipLockedVideos(required, videos)
            : l10n.freeKickClipLockedNoAds;
    final progress = first && adsOn && required > 0 ? (videos / required).clamp(0.0, 1.0) : 0.0;
    return Opacity(
      opacity: first ? 1 : 0.55,
      child: Padding(
        key: ValueKey(first ? 'free-kick-clip-locked' : 'free-kick-clip-locked-next'),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s12),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s40,
              height: AppSizes.s40,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: AppSizes.s4,
                    color: AppColors.gold,
                    backgroundColor: AppColors.gold.withValues(alpha: 0.18),
                  ),
                  const Center(child: Icon(Icons.lock_rounded, color: AppColors.medalGoldDark, size: AppSizes.s18)),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.freeKickClipLocked, style: AppTypography.label(color: AppColors.textPrimary)),
                  const SizedBox(height: AppSizes.s2),
                  Text(body, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ),
            ),
            if (first && adsOn) ...[
              const SizedBox(width: AppSizes.s8),
              Material(
                color: AppColors.gold,
                shape: const StadiumBorder(),
                child: InkWell(
                  key: const ValueKey('free-kick-clip-unlock'),
                  customBorder: const StadiumBorder(),
                  onTap: busy ? null : onWatch,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s8),
                    child: busy
                        ? const SizedBox(
                            width: AppSizes.s16,
                            height: AppSizes.s16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.play_circle_fill_rounded,
                                  color: AppColors.textPrimary, size: AppSizes.s16),
                              const SizedBox(width: AppSizes.s4),
                              Text(
                                l10n.freeKickClipVideoPill,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: AppSizes.s12,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const RewardedAdInfoButton(),
            ],
          ],
        ),
      ),
    );
  }
}
