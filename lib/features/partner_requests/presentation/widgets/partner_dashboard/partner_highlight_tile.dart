import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Altura do cartão na grade da aba Destaques.
const double partnerHighlightTileHeight = AppSizes.s200 + AppSizes.s12;

enum _HighlightAction { edit, delete }

/// Cartão do destaque na grade: o anel grande, o título e o selo da situação
/// (No ar até · Vence em · Vencido · Oculto · Definindo prazo); menu ⋮ com
/// Editar/Excluir; o toque abre o detalhe.
class PartnerHighlightTile extends StatelessWidget {
  final HighlightDTO highlight;
  final PartnerHighlightStatus status;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PartnerHighlightTile({
    super.key,
    required this.highlight,
    required this.status,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expiring = status.phase == PartnerHighlightPhase.expiring;
    final expired = status.phase == PartnerHighlightPhase.expired;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.s16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.s16),
            border: Border.all(
              color: expired
                  ? AppColors.danger.withValues(alpha: 0.45)
                  : expiring
                      ? AppColors.gold.withValues(alpha: 0.8)
                      : AppColors.greyLight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: AppSizes.s120,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: status.dimmed
                                ? [AppColors.greyLight, AppColors.surface]
                                : [AppColors.primarySoft, AppColors.surface],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Opacity(
                        opacity: status.dimmed ? 0.45 : 1,
                        child: HighlightRing(imageUrl: highlight.imageUrl, size: AppSizes.s100 - AppSizes.s8),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: PopupMenuButton<_HighlightAction>(
                        key: ValueKey('partner-highlight-menu-${highlight.id}'),
                        tooltip: l10n.partnerHighlightOptions,
                        icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
                        onSelected: (action) => action == _HighlightAction.edit ? onEdit() : onDelete(),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: _HighlightAction.edit,
                            child: _MenuRow(icon: Icons.edit_outlined, label: l10n.commonEdit),
                          ),
                          PopupMenuItem(
                            value: _HighlightAction.delete,
                            child: _MenuRow(
                              icon: Icons.delete_outline_rounded,
                              label: l10n.commonDelete,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s10, AppSizes.s4, AppSizes.s10, AppSizes.s10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          highlight.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: AppColors.textPrimary).copyWith(height: 1.25),
                        ),
                      ),
                      PartnerHighlightBadge(status: status),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MenuRow({required this.icon, required this.label, this.color = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: AppSizes.s20, color: color),
        const SizedBox(width: AppSizes.s12),
        Text(label, style: AppTypography.body(color: color).copyWith(fontSize: AppSizes.s14)),
      ],
    );
  }
}

/// Selo da situação do destaque.
class PartnerHighlightBadge extends StatelessWidget {
  final PartnerHighlightStatus status;

  const PartnerHighlightBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String date() => status.until == null ? '' : DateFormat('dd/MM').format(status.until!.toLocal());
    final (IconData icon, String label, Color fg, Color bg) = switch (status.phase) {
      PartnerHighlightPhase.expired => (
          Icons.timer_off_outlined,
          l10n.highlightExpiredBadge,
          AppColors.danger,
          AppColors.danger.withValues(alpha: 0.1),
        ),
      PartnerHighlightPhase.expiring => (
          Icons.schedule_rounded,
          l10n.partnerHighlightExpiring(status.daysLeft),
          AppColors.medalGoldDark,
          AppColors.gold.withValues(alpha: 0.2),
        ),
      PartnerHighlightPhase.onAir => (
          Icons.circle,
          l10n.partnerHighlightOnAirUntil(date()),
          AppColors.primaryStrong,
          AppColors.primarySoft,
        ),
      PartnerHighlightPhase.live => (
          Icons.circle,
          l10n.partnerHighlightOnAir,
          AppColors.primaryStrong,
          AppColors.primarySoft,
        ),
      PartnerHighlightPhase.scheduling => (
          Icons.hourglass_top_rounded,
          l10n.partnerHighlightScheduling,
          AppColors.textSecondary,
          AppColors.greyLight,
        ),
      PartnerHighlightPhase.hidden => (
          Icons.visibility_off_outlined,
          l10n.partnerHighlightHidden,
          AppColors.textSecondary,
          AppColors.greyLight,
        ),
    };
    final dot = icon == Icons.circle;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppSizes.s20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: dot ? AppSizes.s8 : AppSizes.s12, color: fg),
          const SizedBox(width: AppSizes.s4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: fg).copyWith(fontSize: AppSizes.s12),
            ),
          ),
        ],
      ),
    );
  }
}
