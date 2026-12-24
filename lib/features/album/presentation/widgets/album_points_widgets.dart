import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';
import 'package:arena_soccer/features/album/domain/album_points.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/sticker_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Faixa "Pontos de troca" da capa, no estilo do cartão do pacotinho logo
/// acima: anel de progresso até o preço da comum com o saldo no meio, o
/// status em uma linha e a pílula "Trocar". Sem saldo, a pílula fica apagada
/// e o toque explica quanto falta; com o vídeo de pontos disponível
/// ([onWatchVideo] e [videosLeft] > 0), no lugar dela a pílula dourada "Vídeo".
class AlbumPointsCard extends StatelessWidget {
  final AlbumPoints points;
  final bool busy;
  final VoidCallback onChoose;

  /// Vídeo que dá pontos (nulo = sem vídeo, ex.: anúncios desligados ou admin).
  final VoidCallback? onWatchVideo;

  /// Vídeos de pontos que ainda dá para assistir hoje.
  final int videosLeft;
  final VideoRewardStatus videoStatus;

  const AlbumPointsCard({
    super.key,
    required this.points,
    required this.onChoose,
    this.busy = false,
    this.onWatchVideo,
    this.videosLeft = 0,
    this.videoStatus = VideoRewardStatus.idle,
  });

  /// O vídeo de pontos aparece (ligado, com vídeos hoje e o álbum incompleto).
  bool get canWatchVideo => onWatchVideo != null && videosLeft > 0 && points.canEarnByVideo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = points.missingForCheapest;
    final ready = missing == 0;
    final shape = const StadiumBorder();
    final padding = const EdgeInsets.symmetric(horizontal: AppSizes.s14);
    final label = Text(l10n.albumPointsTrade);
    // Sem ícone (cabe o status numa linha); ocupado, o carregando no lugar do texto.
    final child = busy
        ? const SizedBox.square(
            dimension: AppSizes.s16,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textSecondary),
          )
        : label;
    void onTap() => ready
        ? onChoose()
        : showSnackBar(context: context, message: l10n.albumPointsNotEnough(missing), isSuccess: false);
    final video = !ready && (canWatchVideo || videoStatus.busy);
    final perVideo = points.event.pointsPerVideo;
    final Widget button = video
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                key: const ValueKey('album-points-video'),
                onPressed: videoStatus.busy ? null : onWatchVideo,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.primaryDark,
                  disabledBackgroundColor: AppColors.greyLight,
                  disabledForegroundColor: AppColors.textSecondary,
                  shape: shape,
                  padding: padding,
                ),
                child: videoStatus.busy
                    ? const SizedBox.square(
                        dimension: AppSizes.s16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textSecondary),
                      )
                    : Text(l10n.albumTradeVideoAction),
              ),
              const RewardedAdInfoButton(),
            ],
          )
        : ready
        ? FilledButton(
            key: const ValueKey('album-points-choose'),
            onPressed: busy ? null : onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              shape: shape,
              padding: padding,
            ),
            child: child,
          )
        : OutlinedButton(
            key: const ValueKey('album-points-choose'),
            onPressed: busy ? null : onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: const BorderSide(color: AppColors.greyLight),
              shape: shape,
              padding: padding,
            ),
            child: child,
          );
    return Container(
      key: const ValueKey('album-points-card'),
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
                  value: points.progressToCheapest,
                  strokeWidth: 3.5,
                  color: AppColors.gold,
                  backgroundColor: AppColors.greyLight,
                ),
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.s6),
                      child: Text(
                        '${points.balance}',
                        key: const ValueKey('album-points-balance'),
                        style: AppTypography.title(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s14),
                      ),
                    ),
                  ),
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
                  l10n.albumPointsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title().copyWith(fontSize: AppSizes.s14),
                ),
                const SizedBox(height: AppSizes.s2),
                Text(
                  videoStatus.busy
                      ? l10n.albumPointsVideoWaiting
                      : video
                          ? l10n.albumPointsVideoStatus(perVideo, videosLeft)
                          : ready
                              ? l10n.albumPointsStatusReady(points.event.pointsPerPack)
                              : l10n.albumPointsStatus(missing, points.event.pointsPerPack),
                  key: const ValueKey('album-points-status'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s8),
          SizedBox(height: AppSizes.s36, child: button),
        ],
      ),
    );
  }
}

/// Folha "Escolher figurinha": as que faltam, por página, com busca; cada
/// uma com o preço (acima do saldo = apagada). Escolher pede a confirmação e
/// chama [onRedeem].
Future<void> showRedeemStickerSheet(
  BuildContext context, {
  required AlbumPoints points,
  required List<StickerDTO> stickers,
  required StickerStyle Function(StickerDTO sticker) styleOf,
  required ValueChanged<StickerDTO> onRedeem,
  VoidCallback? onWatchVideo,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s20))),
    builder: (_) => RedeemStickerSheet(
      points: points,
      stickers: stickers,
      styleOf: styleOf,
      onRedeem: onRedeem,
      onWatchVideo: onWatchVideo,
    ),
  );
}

class RedeemStickerSheet extends StatefulWidget {
  final AlbumPoints points;
  final List<StickerDTO> stickers;
  final StickerStyle Function(StickerDTO sticker) styleOf;
  final ValueChanged<StickerDTO> onRedeem;

  /// Vídeo que dá pontos (nulo = sem vídeo hoje): a linha "Assistir vídeo"
  /// no topo fecha a folha e começa o vídeo.
  final VoidCallback? onWatchVideo;

  const RedeemStickerSheet({
    super.key,
    required this.points,
    required this.stickers,
    required this.styleOf,
    required this.onRedeem,
    this.onWatchVideo,
  });

  @override
  State<RedeemStickerSheet> createState() => _RedeemStickerSheetState();
}

class _RedeemStickerSheetState extends State<RedeemStickerSheet> {
  String _query = '';
  late final List<AlbumTeamPage> _missing =
      AlbumPoints.missing(widget.points.event, widget.stickers, widget.points.album);

  Future<void> _pick(StickerDTO sticker) async {
    final l10n = AppLocalizations.of(context);
    final points = widget.points;
    final cost = points.costOf(sticker);
    if (!points.canRedeem(sticker)) {
      showSnackBar(context: context, message: l10n.albumPointsNotEnough(cost - points.balance), isSuccess: false);
      return;
    }
    final ok = await showArenaConfirm(
      context,
      title: l10n.albumRedeemConfirmTitle,
      message: l10n.albumRedeemConfirmBody(cost, sticker.number, sticker.name),
      confirmLabel: l10n.albumRedeemConfirmAction,
      icon: Icons.stars_rounded,
    );
    if (!ok || !mounted) return;
    Navigator.pop(context);
    widget.onRedeem(sticker);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = AlbumPoints.search(_missing, _query);
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.albumRedeemTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                  ),
                  const Icon(Icons.stars_rounded, color: AppColors.gold, size: AppSizes.s20),
                  const SizedBox(width: AppSizes.s4),
                  Text(
                    l10n.albumRedeemBalance(widget.points.balance),
                    style: AppTypography.label(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            if (widget.onWatchVideo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
                child: Material(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.s12),
                  child: InkWell(
                    key: const ValueKey('album-redeem-video'),
                    borderRadius: BorderRadius.circular(AppSizes.s12),
                    onTap: () {
                      Navigator.pop(context);
                      widget.onWatchVideo!();
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s4, AppSizes.s4),
                      child: Row(
                        children: [
                          const Icon(Icons.play_circle_fill_rounded, color: AppColors.medalGoldDark, size: AppSizes.s20),
                          const SizedBox(width: AppSizes.s8),
                          Expanded(
                            child: Text(
                              l10n.albumPointsVideoAction(widget.points.event.pointsPerVideo),
                              style: AppTypography.label(color: AppColors.textPrimary),
                            ),
                          ),
                          const RewardedAdInfoButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: ArenaDialogTextField(
                key: const ValueKey('album-redeem-search'),
                hintText: l10n.albumRedeemSearch,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: AppSizes.s8),
            Expanded(
              child: pages.isEmpty
                  ? ArenaEmptyState(message: l10n.albumRedeemEmpty, icon: Icons.search_off_rounded)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s24),
                      children: [
                        for (final page in pages) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: AppSizes.s12, bottom: AppSizes.s8),
                            child: Text(page.team, style: AppTypography.label(color: AppColors.textPrimary)),
                          ),
                          GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: AppSizes.s12,
                            crossAxisSpacing: AppSizes.s12,
                            childAspectRatio: 0.62,
                            children: [
                              for (final sticker in page.stickers)
                                _RedeemOption(
                                  sticker: sticker,
                                  style: widget.styleOf(sticker),
                                  cost: widget.points.costOf(sticker),
                                  affordable: widget.points.canRedeem(sticker),
                                  onTap: () => _pick(sticker),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma figurinha que falta na folha: a carta e o preço embaixo.
class _RedeemOption extends StatelessWidget {
  final StickerDTO sticker;
  final StickerStyle style;
  final int cost;
  final bool affordable;
  final VoidCallback onTap;

  const _RedeemOption({
    required this.sticker,
    required this.style,
    required this.cost,
    required this.affordable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('album-redeem-${sticker.id}'),
      onTap: onTap,
      child: Opacity(
        opacity: affordable ? 1 : 0.4,
        child: Column(
          children: [
            Expanded(child: StickerCard(sticker: sticker, style: style)),
            const SizedBox(height: AppSizes.s6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
              decoration: BoxDecoration(
                color: sticker.rare ? AppColors.gold : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(AppSizes.s12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stars_rounded, size: AppSizes.s14, color: AppColors.primaryDark),
                  const SizedBox(width: AppSizes.s2),
                  Text(
                    '$cost',
                    style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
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

/// Espera bloqueante pequena do resgate: fecha sozinha quando o servidor
/// responde; passado o tempo, avisa que está demorando e libera o "Fechar"
/// (a figurinha chega depois).
Future<void> showRedeemWaiting(BuildContext context, AlbumCubit cubit) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider<AlbumCubit>.value(value: cubit, child: const RedeemWaitingDialog()),
  );
}

class RedeemWaitingDialog extends StatefulWidget {
  const RedeemWaitingDialog({super.key});

  @override
  State<RedeemWaitingDialog> createState() => _RedeemWaitingDialogState();
}

class _RedeemWaitingDialogState extends State<RedeemWaitingDialog> {
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    if (!BlocProvider.of<AlbumCubit>(context).state.redeemStatus.busy) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
    }
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    final route = ModalRoute.of(context);
    if (route == null) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else if (route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AlbumCubit, AlbumState>(
      listenWhen: (previous, current) => !current.redeemStatus.busy,
      listener: (context, state) => _close(),
      builder: (context, state) {
        final slow = state.redeemStatus == RedeemStatus.slow;
        return PopScope(
          canPop: slow,
          child: AlertDialog(
            key: const ValueKey('album-redeem-waiting'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!slow) const CircularProgressIndicator(color: AppColors.gold),
                if (slow) const Icon(Icons.hourglass_bottom_rounded, color: AppColors.gold, size: AppSizes.s40),
                const SizedBox(height: AppSizes.s16),
                Text(
                  slow ? l10n.albumRedeemSlow : l10n.albumRedeemWaiting,
                  textAlign: TextAlign.center,
                  style: AppTypography.label(color: AppColors.textPrimary),
                ),
              ],
            ),
            actions: [
              if (slow)
                TextButton(
                  key: const ValueKey('album-redeem-waiting-close'),
                  onPressed: _close,
                  child: Text(l10n.commonClose),
                ),
            ],
          ),
        );
      },
    );
  }
}
