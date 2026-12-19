import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_video_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Prazo de exibição do destaque para o parceiro dono ("Meus destaques" e o
/// detalhe): no ar = "Exibindo até … · faltam N dias" + "+1 dia · assistir
/// vídeo"; vencido = o progresso dos vídeos + "Assistir vídeo". Só aparece
/// para o dono de verdade (a prévia do admin não é dona de nada) e com o
/// prazo ligado; o botão, só com os anúncios ligados.
class HighlightExpiryActions extends StatelessWidget {
  final HighlightDTO highlight;

  /// Margem em volta (só quando a faixa aparece).
  final EdgeInsetsGeometry padding;

  const HighlightExpiryActions({super.key, required this.highlight, this.padding = EdgeInsets.zero});

  /// Os anúncios estão ligados (sem o `AdsCubit` na árvore = sem vídeo).
  static bool _videosOn(BuildContext context) {
    try {
      return context.watch<AdsCubit>().state.config.enabled;
    } catch (_) {
      return false;
    }
  }

  static String? _ownerId(BuildContext context, String authorId) {
    try {
      final partner = context.watch<PartnerCubit>().state;
      return partner.owns(authorId) ? partner.partner!.userId : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = HighlightConfigCubit.of(context);
    final userId = _ownerId(context, highlight.authorId);
    if (!config.enabled || userId == null) return const SizedBox.shrink();
    final videosOn = _videosOn(context);
    return BlocProvider<HighlightVideoCubit>(
      key: ValueKey('highlight-video-${highlight.id}'),
      create: (_) => HighlightVideoCubit(sl(), sl(), highlight: highlight, ads: sl())..start(userId: userId),
      child: BlocBuilder<HighlightVideoCubit, HighlightVideoState>(
        builder: (context, state) {
          final cubit = context.read<HighlightVideoCubit>();
          final now = cubit.now();
          return HighlightExpiryPanel(
            expiry: HighlightExpiry.of(state.highlight, config, now),
            now: now,
            config: config,
            videosLeftToday: cubit.videosLeftToday(config),
            status: state.status,
            videosAvailable: videosOn,
            onWatchVideo: () => cubit.watchVideo(config),
            padding: padding,
          );
        },
      ),
    );
  }
}

/// A faixa do prazo (só a apresentação; o [HighlightExpiryActions] liga ao cubit).
class HighlightExpiryPanel extends StatelessWidget {
  final HighlightExpiry expiry;
  final DateTime now;
  final HighlightConfigDTO config;
  final int videosLeftToday;
  final HighlightVideoStatus status;

  /// Anúncios ligados: o botão do vídeo aparece.
  final bool videosAvailable;
  final VoidCallback onWatchVideo;

  /// Margem em volta (só quando a faixa aparece).
  final EdgeInsetsGeometry padding;

  const HighlightExpiryPanel({
    super.key,
    required this.expiry,
    required this.now,
    required this.config,
    required this.videosLeftToday,
    required this.status,
    required this.videosAvailable,
    required this.onWatchVideo,
    this.padding = EdgeInsets.zero,
  });

  String? _statusText(AppLocalizations l10n) => switch (status) {
        HighlightVideoStatus.waiting => l10n.highlightVideoWaiting,
        HighlightVideoStatus.slow => l10n.highlightVideoSlow,
        HighlightVideoStatus.granted => l10n.highlightVideoGranted,
        HighlightVideoStatus.reactivated => l10n.highlightVideoReactivated,
        HighlightVideoStatus.incomplete => l10n.highlightVideoIncomplete,
        HighlightVideoStatus.failed => l10n.highlightVideoFailed,
        HighlightVideoStatus.limit => l10n.highlightVideoLimit,
        _ => null,
      };

  /// O servidor ainda vai gravar o `exibeAte`: só o aviso, sem botão.
  Widget _pending(AppLocalizations l10n) => Padding(
        padding: padding,
        child: Container(
          key: const ValueKey('highlight-expiry-panel'),
          padding: const EdgeInsets.all(AppSizes.s12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          ),
          child: Row(
            children: [
              const Icon(Icons.hourglass_top_rounded, size: AppSizes.s20, color: AppColors.primaryDark),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: Text(
                  l10n.highlightExpiryPending,
                  key: const ValueKey('highlight-expiry-line'),
                  style: AppTypography.body(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (expiry.isPending) return _pending(l10n);
    if (!expiry.hasLimit) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final expired = expiry.isExpired;
    final String line;
    if (expired) {
      line = videosAvailable
          ? l10n.highlightExpiryExpired(expiry.videosNeeded, expiry.reactivateDays, expiry.videosDone)
          : l10n.highlightExpiryExpiredNoVideo;
    } else {
      final date = DateFormat('EEE, dd/MM', locale).format(expiry.until!.toLocal());
      line = l10n.highlightExpiryActive(date, expiry.daysLeft(now));
    }
    final limitReached = videosLeftToday <= 0;
    final statusText = _statusText(l10n) ?? (videosAvailable && limitReached ? l10n.highlightVideoLimit : null);

    return Padding(
      padding: padding,
      child: Container(
        key: const ValueKey('highlight-expiry-panel'),
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: expired ? AppColors.greyLight : AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  expired ? Icons.timer_off_outlined : Icons.schedule_rounded,
                  size: AppSizes.s20,
                  color: expired ? AppColors.danger : AppColors.primaryDark,
                ),
                const SizedBox(width: AppSizes.s8),
                Expanded(
                  child: Text(
                    line,
                    key: const ValueKey('highlight-expiry-line'),
                    style: AppTypography.body(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                  ),
                ),
              ],
            ),
            if (videosAvailable) ...[
              const SizedBox(height: AppSizes.s10),
              RewardedAdButtonRow(
                button: ArenaButton.outlined(
                  key: const ValueKey('highlight-expiry-video'),
                  title: expired ? l10n.highlightExpiryWatchVideo : l10n.highlightExpiryExtend(config.daysPerVideo),
                  isLoading: status.busy,
                  function: limitReached ? null : onWatchVideo,
                ),
              ),
            ],
            if (statusText != null) ...[
              const SizedBox(height: AppSizes.s6),
              Text(
                statusText,
                key: const ValueKey('highlight-expiry-status'),
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
