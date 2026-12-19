import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Vagas de hoje no cabeçalho verde: um medidor por permissão ligada
/// (notícias, destaques, publicidade). Cheio = dourado com "Limite de hoje".
class PartnerQuotaStrip extends StatelessWidget {
  final List<PartnerQuota> quotas;

  const PartnerQuotaStrip({super.key, required this.quotas});

  @override
  Widget build(BuildContext context) {
    // Mesma altura nos três (o cheio tem uma linha a mais).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < quotas.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSizes.s8),
            Expanded(child: _QuotaTile(quota: quotas[i])),
          ],
        ],
      ),
    );
  }
}

/// Nome da vaga (o mesmo das permissões).
String partnerQuotaLabel(AppLocalizations l10n, PartnerQuotaKind kind) => switch (kind) {
      PartnerQuotaKind.news => l10n.partnerPermNews,
      PartnerQuotaKind.highlights => l10n.partnerPermHighlights,
      PartnerQuotaKind.ads => l10n.partnerPermAds,
    };

IconData partnerQuotaIcon(PartnerQuotaKind kind) => switch (kind) {
      PartnerQuotaKind.news => Icons.article_outlined,
      PartnerQuotaKind.highlights => Icons.star_outline_rounded,
      PartnerQuotaKind.ads => Icons.campaign_outlined,
    };

class _QuotaTile extends StatelessWidget {
  final PartnerQuota quota;

  const _QuotaTile({required this.quota});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final full = quota.full && quota.known;
    final accent = full ? AppColors.gold : AppColors.primary;
    final String caption;
    String? detail;
    if (!quota.known) {
      caption = quota.daily ? l10n.partnerQuotaPerDay : l10n.partnerQuotaAtOnce;
    } else if (full) {
      caption = quota.daily ? l10n.partnerQuotaFullToday : l10n.partnerQuotaAllInUse;
      detail = switch (quota.kind) {
        PartnerQuotaKind.news => l10n.partnerQuotaNextApproval,
        PartnerQuotaKind.ads => l10n.partnerQuotaBackTomorrow,
        PartnerQuotaKind.highlights => l10n.partnerQuotaFreeOnDelete,
      };
    } else {
      caption = quota.daily ? l10n.partnerQuotaFreeToday(quota.free) : l10n.partnerQuotaFree(quota.free);
    }

    return Container(
      key: ValueKey('partner-quota-${quota.kind.name}'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s12, AppSizes.s6, AppSizes.s10),
      decoration: BoxDecoration(
        color: full ? AppColors.gold.withValues(alpha: 0.14) : AppColors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: full ? AppColors.gold.withValues(alpha: 0.6) : AppColors.whiteMuted),
      ),
      child: Column(
        children: [
          SizedBox(
            width: AppSizes.s56,
            height: AppSizes.s56,
            child: CustomPaint(
              painter: _GaugePainter(progress: quota.progress, color: accent),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
                    child: Text(
                      quota.known ? '${quota.used}/${quota.limit}' : '${quota.limit}',
                      style: AppTypography.title(color: full ? AppColors.medalGoldLight : AppColors.white)
                          .copyWith(fontSize: AppSizes.s16),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(partnerQuotaIcon(quota.kind), size: AppSizes.s14, color: AppColors.whiteSoft),
              const SizedBox(width: AppSizes.s4),
              Flexible(
                child: Text(
                  partnerQuotaLabel(l10n, quota.kind),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle(color: full ? AppColors.gold : AppColors.whiteSoft)
                .copyWith(fontSize: AppSizes.s12, height: 1.2, fontWeight: full ? FontWeight.w700 : null),
          ),
          if (detail != null)
            Text(
              detail,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s10, height: 1.2),
            ),
        ],
      ),
    );
  }
}

/// Anel do medidor: trilho apagado e o arco do uso.
class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppSizes.s6;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.whiteMuted;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.progress != progress || old.color != color;
}
