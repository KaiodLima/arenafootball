import 'package:flutter/material.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Faixa da troca de repetidas (aba Repetidas), no estilo do cartão do
/// pacotinho e da faixa dos pontos: anel com as repetidas diferentes até o
/// tamanho da troca, o título curto, o status em uma linha e a pílula
/// "Trocar" (ou "Vídeo" com o ⓘ, quando o vídeo libera mais uma troca).
class AlbumTradeCard extends StatelessWidget {
  /// Repetidas diferentes por pacotinho.
  final int size;

  /// Repetidas diferentes que a conta tem.
  final int distinctDuplicates;

  /// Trocas que sobram hoje (as grátis + as liberadas por vídeo).
  final int tradesLeft;

  /// Das que sobram, as liberadas por vídeo (as grátis do dia já acabaram).
  final int unlockedByVideo;
  final bool opening;
  final VoidCallback onStart;

  /// Vídeo que libera uma troca (nulo = sem vídeo: desligado ou sem anúncios).
  final VoidCallback? onWatchVideo;

  /// Vídeos de troca que sobram hoje.
  final int tradeVideosLeft;
  final VideoRewardStatus videoStatus;

  const AlbumTradeCard({
    super.key,
    required this.size,
    required this.distinctDuplicates,
    required this.tradesLeft,
    required this.opening,
    required this.onStart,
    this.unlockedByVideo = 0,
    this.onWatchVideo,
    this.tradeVideosLeft = 0,
    this.videoStatus = VideoRewardStatus.idle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enough = distinctDuplicates >= size;
    final ready = enough && tradesLeft > 0;
    // Repetidas suficientes, sem troca sobrando e com vídeo: o vídeo libera mais uma.
    final video = onWatchVideo != null && enough && tradesLeft <= 0 && tradeVideosLeft > 0;
    final status = tradesLeft <= 0
        ? (video ? l10n.albumTradeVideoShort(tradeVideosLeft) : l10n.albumTradeNoneLeft)
        : enough
            ? (unlockedByVideo > 0 ? l10n.albumTradeVideoUnlocked(unlockedByVideo) : l10n.albumTradeReadyShort(size, tradesLeft))
            : l10n.albumTradeNeedMore(distinctDuplicates, size);
    final videoMessage = onWatchVideo == null
        ? null
        : switch (videoStatus) {
            VideoRewardStatus.waiting => l10n.albumTradeVideoWaiting,
            VideoRewardStatus.slow => l10n.albumTradeVideoSlow,
            VideoRewardStatus.incomplete => l10n.albumTradeVideoIncomplete,
            VideoRewardStatus.failed => l10n.albumVideoFailed,
            _ => null,
          };
    final statusStyle = AppTypography.subtitle().copyWith(fontSize: AppSizes.s12);
    final Widget statusLine = opening
        ? Text(l10n.albumTradePreparing, maxLines: 2, overflow: TextOverflow.ellipsis, style: statusStyle)
        : videoMessage != null
            ? Text(
                videoMessage,
                key: const ValueKey('album-trade-video-status'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: statusStyle,
              )
            : Text(
                status,
                key: const ValueKey('album-trade-status'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: statusStyle,
              );

    const shape = StadiumBorder();
    const padding = EdgeInsets.symmetric(horizontal: AppSizes.s14);
    final Widget action;
    if (opening) {
      // Pacotinho pedido: o carregando no lugar da pílula (para quem fechou a espera).
      action = const SizedBox.square(
        key: ValueKey('album-trade-progress'),
        dimension: AppSizes.s20,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.gold),
      );
    } else if (video) {
      action = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSizes.s36,
            child: FilledButton(
              key: const ValueKey('album-trade-video'),
              onPressed: videoStatus.busy ? null : onWatchVideo,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.primaryDark,
                disabledBackgroundColor: AppColors.greyLight,
                disabledForegroundColor: AppColors.textSecondary,
                shape: shape,
                padding: padding,
              ),
              // Sem ícone (cabe o título); ocupado, o carregando no lugar do texto.
              child: videoStatus.busy
                  ? const SizedBox.square(
                      dimension: AppSizes.s16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textSecondary),
                    )
                  : Text(l10n.albumTradeVideoAction),
            ),
          ),
          const RewardedAdInfoButton(),
        ],
      );
    } else {
      final label = Text(l10n.albumTradeAction);
      action = SizedBox(
        height: AppSizes.s36,
        child: ready
            ? FilledButton(
                key: const ValueKey('album-trade-start'),
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.white,
                  shape: shape,
                  padding: padding,
                ),
                child: label,
              )
            : OutlinedButton(
                key: const ValueKey('album-trade-start'),
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  disabledForegroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.greyLight),
                  shape: shape,
                  padding: padding,
                ),
                child: label,
              ),
      );
    }

    return Container(
      key: const ValueKey('album-trade-card'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s10, AppSizes.s12, AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        boxShadow: [
          BoxShadow(color: AppColors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))
        ],
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: AppSizes.s40,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: size <= 0 ? 0 : (distinctDuplicates / size).clamp(0.0, 1.0),
                  strokeWidth: 3.5,
                  color: AppColors.gold,
                  backgroundColor: AppColors.greyLight,
                ),
                const Center(
                  child: Icon(Icons.swap_horiz_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.albumTradeShort,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title().copyWith(fontSize: AppSizes.s14),
                ),
                const SizedBox(height: AppSizes.s2),
                statusLine,
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s8),
          action,
        ],
      ),
    );
  }
}

/// Barra do modo de seleção da troca: "K de N", automático, cancelar e trocar.
class AlbumTradeBar extends StatelessWidget {
  final int selected;
  final int size;
  final bool opening;
  final VoidCallback onCancel;
  final VoidCallback onAuto;
  final VoidCallback onTrade;

  const AlbumTradeBar({
    super.key,
    required this.selected,
    required this.size,
    required this.opening,
    required this.onCancel,
    required this.onAuto,
    required this.onTrade,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Material(
        color: AppColors.primaryDark,
        elevation: 6,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s8, AppSizes.s8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.albumTradeSelected(selected, size),
                      key: const ValueKey('album-trade-count'),
                      style: AppTypography.label(color: AppColors.white),
                    ),
                    GestureDetector(
                      key: const ValueKey('album-trade-auto'),
                      onTap: opening ? null : onAuto,
                      child: Text(
                        l10n.albumTradeAuto,
                        style: AppTypography.label(color: AppColors.gold).copyWith(fontSize: AppSizes.s12),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey('album-trade-cancel'),
                onPressed: opening ? null : onCancel,
                style: TextButton.styleFrom(foregroundColor: AppColors.white),
                child: Text(l10n.commonCancel),
              ),
              const SizedBox(width: AppSizes.s4),
              FilledButton.icon(
                key: const ValueKey('album-trade-confirm'),
                onPressed: selected == size && !opening ? onTrade : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.primaryDark,
                ),
                icon: const Icon(Icons.swap_horiz_rounded, size: AppSizes.s18),
                label: Text(l10n.albumTradeAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figurinha da aba Repetidas no modo de seleção: toque marca/desmarca;
/// marcada = borda dourada e o selo "−1".
class AlbumTradeSelectable extends StatelessWidget {
  final String stickerId;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const AlbumTradeSelectable({
    super.key,
    required this.stickerId,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('album-trade-pick-$stickerId'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: selected ? 1 : 0.55,
            child: child,
          ),
          if (selected)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.s8),
                    border: Border.all(color: AppColors.gold, width: 3),
                  ),
                ),
              ),
            ),
          if (selected)
            Positioned(
              left: -AppSizes.s4,
              top: -AppSizes.s6,
              child: Container(
                key: ValueKey('album-trade-mark-$stickerId'),
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(AppSizes.s10),
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
                child: Text(
                  '−1',
                  style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
