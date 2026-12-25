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
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.freeKickClipsTitle)),
      body: BlocBuilder<FreeKickClipsCubit, FreeKickClipsState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          final book = state.book;
          return AdsGate(
            builder: (context, config) {
              final adsOn = FreeKickAds.enabled(config);
              final required = config?.freeKickSlotVideos ?? FreeKickClipBook.defaultVideosPerSlot;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.s16,
                  AppSizes.screenPadding,
                  safeBottom(context, AppSizes.s24),
                ),
                children: [
                  Text(
                    l10n.freeKickClipsCount(book.clips.length, book.capacity),
                    key: const ValueKey('free-kick-clips-count'),
                    style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
                  ),
                  const SizedBox(height: AppSizes.s4),
                  Text(l10n.freeKickClipsHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  const SizedBox(height: AppSizes.s16),
                  for (var i = 0; i < FreeKickClipBook.totalSlots; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.s10),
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
                          : i < book.capacity
                              ? const _EmptySlot()
                              : _LockedSlot(
                                  first: i == book.capacity,
                                  videos: book.videos,
                                  required: required,
                                  adsOn: adsOn,
                                  busy: state.watching,
                                  onWatch: () => _watch(required),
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

BoxDecoration get _slotDecoration => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      border: Border.all(color: AppColors.greyLight),
    );

class _FilledSlot extends StatelessWidget {
  final FreeKickClip clip;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _FilledSlot({required this.clip, required this.onOpen, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        key: ValueKey('free-kick-clip-${clip.id}'),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        onTap: onOpen,
        child: Ink(
          decoration: _slotDecoration,
          padding: const EdgeInsets.all(AppSizes.s8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.s8),
                child: SizedBox(
                  width: AppSizes.s100,
                  height: AppSizes.s72,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FreeKickClipThumb(clip: clip),
                      const Center(
                        child: Icon(Icons.play_circle_fill_rounded, color: AppColors.white, size: AppSizes.s32),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      freeKickClipCaption(l10n, clip),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title().copyWith(fontSize: AppSizes.s14),
                    ),
                    if (clip.bonuses.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.s4),
                      Text(
                        clip.bonuses.map((b) => FreeKickResultBanner.bonusLabel(l10n, b)).join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppTypography.subtitle().copyWith(fontSize: AppSizes.s12, color: AppColors.medalGoldDark),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('free-kick-clip-delete-${clip.id}'),
                tooltip: l10n.freeKickClipDelete,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textSecondary),
              ),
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
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: _slotDecoration,
      child: Row(
        children: [
          const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: AppSizes.s28),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.freeKickClipEmpty, style: AppTypography.title().copyWith(fontSize: AppSizes.s14)),
                const SizedBox(height: AppSizes.s2),
                Text(l10n.freeKickClipEmptyHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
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
    return Container(
      key: ValueKey(first ? 'free-kick-clip-locked' : 'free-kick-clip-locked-next'),
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: _slotDecoration.copyWith(color: AppColors.background),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_rounded, color: AppColors.medalGoldDark, size: AppSizes.s28),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.freeKickClipLocked, style: AppTypography.title().copyWith(fontSize: AppSizes.s14)),
                    const SizedBox(height: AppSizes.s2),
                    Text(body, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ],
                ),
              ),
            ],
          ),
          if (first && adsOn) ...[
            const SizedBox(height: AppSizes.s12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.s30),
              child: LinearProgressIndicator(
                value: required <= 0 ? 0 : videos / required,
                minHeight: AppSizes.s6,
                color: AppColors.gold,
                backgroundColor: AppColors.greyLight,
              ),
            ),
            const SizedBox(height: AppSizes.s12),
            RewardedAdButtonRow(
              button: ArenaButton.primary(
                key: const ValueKey('free-kick-clip-unlock'),
                title: l10n.freeKickClipUnlock,
                isLoading: busy,
                height: AppSizes.s44,
                function: busy ? null : onWatch,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
