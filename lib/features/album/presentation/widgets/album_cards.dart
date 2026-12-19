import 'dart:async';

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';
import 'package:arena_soccer/features/album/domain/album_pack_id.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_visuals.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Cartão do pacotinho do dia: o pacote dourado inclinado com brilho e o
/// botão; já aberto, o pacote apagado e a contagem para o próximo. Com
/// pacotinhos extras da indicação, o botão abre um deles antes das 24 h; o
/// link "Indique amigos" fica embaixo.
class PackCard extends StatefulWidget {
  final bool available;
  final bool opening;
  final VoidCallback onOpen;

  /// Pacotinhos extras guardados (indicação).
  final int extraPacks;

  /// "Ganhe pacotinhos indicando amigos" (nulo = sem o link).
  final VoidCallback? onInvite;

  /// Toque longo no cartão (a prévia da abertura, só o admin).
  final VoidCallback? onLongPress;

  /// Quando libera o próximo pacote (contagem); nulo = liberado.
  final DateTime? nextPackAt;

  /// Vídeo premiado (+1 pacotinho extra): nulo = sem o botão.
  final VoidCallback? onWatchVideo;

  /// Vídeos que ainda dá para assistir hoje.
  final int videosLeft;
  final VideoRewardStatus videoStatus;

  const PackCard({
    super.key,
    required this.available,
    required this.opening,
    required this.onOpen,
    this.onLongPress,
    this.nextPackAt,
    this.extraPacks = 0,
    this.onInvite,
    this.onWatchVideo,
    this.videosLeft = 0,
    this.videoStatus = VideoRewardStatus.idle,
  });

  @override
  State<PackCard> createState() => _PackCardState();
}

class _PackCardState extends State<PackCard> {
  Timer? _timer;
  Duration _left = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (mounted) setState(() => _left = AlbumPackId.leftUntil(widget.nextPackAt, DateTime.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = widget.available;
    // O do dia já foi, mas há extra guardado: o botão abre o extra.
    final extra = !available && widget.extraPacks > 0;
    final canOpen = available || extra;

    Widget pack = Transform.rotate(
      angle: -0.12,
      child: Container(
        width: AppSizes.s64,
        height: AppSizes.s80,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: canOpen
                ? const [AppColors.googleYellow, AppColors.teamOrange]
                : [AppColors.grey, AppColors.blueGreyLight],
          ),
          borderRadius: BorderRadius.circular(AppSizes.s10),
          border: Border.all(color: AppColors.white, width: AppSizes.s2),
          boxShadow: [
            if (canOpen) BoxShadow(color: AppColors.googleYellow.withValues(alpha: 0.6), blurRadius: 18),
          ],
        ),
        child: Center(child: Image.asset('lib/assets/images/ic_logo.png', width: AppSizes.s40)),
      ),
    );
    if (canOpen) pack = Shimmer(child: pack);

    final card = Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        boxShadow: [
          BoxShadow(color: AppColors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))
        ],
      ),
      child: Row(
        children: [
          pack,
          const SizedBox(width: AppSizes.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  available ? l10n.albumPackReady : l10n.albumPackDone,
                  style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
                ),
                const SizedBox(height: AppSizes.s4),
                Text(
                  available ? l10n.albumPackReadyHint : l10n.albumNextPackIn(_clock(_left)),
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
                if (widget.extraPacks > 0) ...[
                  const SizedBox(height: AppSizes.s4),
                  Text(
                    l10n.albumExtraPacks(widget.extraPacks),
                    style: AppTypography.label(color: AppColors.teamOrange).copyWith(fontSize: AppSizes.s12),
                  ),
                ],
                if (canOpen || widget.opening) ...[
                  const SizedBox(height: AppSizes.s10),
                  SizedBox(
                    height: AppSizes.s40,
                    child: FilledButton.icon(
                      onPressed: widget.opening ? null : widget.onOpen,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      icon: widget.opening
                          ? const SizedBox.square(
                              dimension: AppSizes.s16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                            )
                          : const Icon(Icons.card_giftcard_rounded, size: AppSizes.s18),
                      label: Text(
                        widget.opening
                            ? l10n.albumPackOpeningShort
                            : extra
                                ? l10n.albumOpenExtraPack
                                : l10n.albumOpenPack,
                      ),
                    ),
                  ),
                ],
                ..._video(l10n),
                if (widget.onInvite != null)
                  TextButton.icon(
                    onPressed: widget.onInvite,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: AppColors.primaryDark,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.group_add_outlined, size: AppSizes.s18),
                    label: Text(l10n.albumInviteForPacks, style: const TextStyle(fontSize: AppSizes.s12)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return widget.onLongPress == null ? card : GestureDetector(onLongPress: widget.onLongPress, child: card);
  }

  /// Botão "Assistir vídeo · +1 pacotinho" (com o do dia ainda travado) e o
  /// aviso do andamento do prêmio.
  List<Widget> _video(AppLocalizations l10n) {
    final status = widget.videoStatus;
    final message = switch (status) {
      VideoRewardStatus.waiting => l10n.albumVideoWaiting,
      VideoRewardStatus.slow => l10n.albumVideoSlow,
      VideoRewardStatus.granted => l10n.albumVideoGranted,
      VideoRewardStatus.incomplete => l10n.albumVideoIncomplete,
      VideoRewardStatus.failed => l10n.albumVideoFailed,
      _ => null,
    };
    final showButton = widget.onWatchVideo != null && !widget.available && !widget.opening && widget.videosLeft > 0;
    return [
      if (showButton) ...[
        const SizedBox(height: AppSizes.s8),
        RewardedAdButtonRow(
          expand: false,
          button: SizedBox(
            height: AppSizes.s40,
            child: OutlinedButton.icon(
              key: const ValueKey('album-watch-video'),
              onPressed: status.busy ? null : widget.onWatchVideo,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                side: const BorderSide(color: AppColors.primaryDark),
                shape: const StadiumBorder(),
              ),
              icon: status.busy
                  ? const SizedBox.square(
                      dimension: AppSizes.s16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryDark),
                    )
                  : const Icon(Icons.play_circle_outline_rounded, size: AppSizes.s18),
              label: Text(l10n.albumWatchVideo),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s4),
        Text(
          l10n.albumVideosLeft(widget.videosLeft),
          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
        ),
      ],
      if (message != null && widget.onWatchVideo != null) ...[
        const SizedBox(height: AppSizes.s4),
        Text(
          message,
          key: const ValueKey('album-video-status'),
          style: AppTypography.label(
            color: status == VideoRewardStatus.granted ? AppColors.primary : AppColors.textSecondary,
          ).copyWith(fontSize: AppSizes.s12),
        ),
      ],
    ];
  }
}

/// Cartão do índice: o escudo dentro do anel de progresso na cor do time, o
/// nome e "7/12"; página completa ganha o selo dourado e a borda brilhante.
class TeamIndexCard extends StatelessWidget {
  final AlbumTeamPage page;
  final UserAlbumDTO album;
  final String crestUrl;
  final Color accent;
  final VoidCallback onTap;

  const TeamIndexCard({
    super.key,
    required this.page,
    required this.album,
    required this.crestUrl,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final collected = page.collected(album);
    final total = page.stickers.length;
    final complete = page.isComplete(album);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppSizes.s8, AppSizes.s12, AppSizes.s8, AppSizes.s10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.s16),
            border: Border.all(
              color: complete ? AppColors.googleYellow : AppColors.greyLight,
              width: complete ? AppSizes.s2 : AppSizes.s1,
            ),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AlbumProgressRing(
                    value: total == 0 ? 0 : collected / total,
                    size: AppSizes.s64,
                    stroke: AppSizes.s4,
                    color: complete ? AppColors.googleYellow : accent,
                    track: AppColors.greyLight,
                    child: TeamCrest(imageUrl: crestUrl, size: AppSizes.s40),
                  ),
                  if (complete)
                    const Positioned(
                      right: -AppSizes.s4,
                      bottom: -AppSizes.s2,
                      child: CircleAvatar(
                        radius: AppSizes.s10,
                        backgroundColor: AppColors.googleYellow,
                        child: Icon(Icons.check_rounded, size: AppSizes.s14, color: AppColors.black),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSizes.s8),
              Text(
                page.team,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
              ),
              Text(
                '$collected/$total',
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
