import 'package:flutter/material.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/app_version/domain/app_update.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Encerra em 2d 4h" ou "Inscrições encerradas"; sem prazo e aberto, vazio.
String registrationDeadlineLabel(AppLocalizations l10n, RegistrationEvent event, DateTime now) {
  if (!event.isOpenAt(now)) return l10n.registrationClosedLabel;
  final closesAt = event.closesAt;
  return closesAt == null ? '' : l10n.eventPollEndsIn(eventRemaining(closesAt, now));
}

/// "12/20 vagas", "Lista de espera" (cheio) ou, sem limite, "8 inscritos".
String registrationSlotsLabel(AppLocalizations l10n, RegistrationEvent event, RegistrationTally tally) {
  if (!event.hasSlotLimit) return l10n.registrationEntriesCount(tally.taken);
  if (tally.isFull(event.slots)) return l10n.registrationWaitingList;
  return l10n.registrationSlotsTaken(tally.taken, event.slots);
}

String registrationStatusLabel(AppLocalizations l10n, RegistrationStatus? status) => switch (status) {
      null || RegistrationStatus.pending => l10n.registrationStatusPending,
      RegistrationStatus.waiting => l10n.registrationStatusWaiting,
      RegistrationStatus.approved => l10n.registrationStatusApproved,
      RegistrationStatus.rejected => l10n.registrationStatusRejected,
    };

Color registrationStatusColor(RegistrationStatus? status) => switch (status) {
      null || RegistrationStatus.pending => AppColors.warning,
      RegistrationStatus.waiting => AppColors.textSecondary,
      RegistrationStatus.approved => AppColors.primary,
      RegistrationStatus.rejected => AppColors.danger,
    };

IconData registrationStatusIcon(RegistrationStatus? status) => switch (status) {
      null || RegistrationStatus.pending => Icons.hourglass_top_rounded,
      RegistrationStatus.waiting => Icons.format_list_numbered_rounded,
      RegistrationStatus.approved => Icons.verified_rounded,
      RegistrationStatus.rejected => Icons.block_rounded,
    };

/// Nome da posição pela chave gravada (desconhecida = a própria chave).
String registrationPositionLabel(AppLocalizations l10n, String key) {
  final position = PlayerPosition.fromKey(key);
  return position == null ? key : playerPositionLabel(l10n, position);
}

/// Texto de compartilhar o evento: título, faixa, prazo e o link (a página
/// do link abre o app ou leva às lojas), mais os links das lojas.
String registrationShareText(AppLocalizations l10n, NewsDTO news) {
  final group = news.registration?.ageGroup ?? '';
  final title = group.isEmpty ? news.title : '${news.title} · $group';
  return l10n.registrationShareText(title, newsLink(news.id), AppStores.playStore, AppStores.appStore);
}

Future<void> shareRegistration(BuildContext context, NewsDTO news) {
  final l10n = AppLocalizations.of(context);
  return ShareService.shareText(registrationShareText(l10n, news), subject: news.title);
}

/// Selo dourado "INSCRIÇÕES".
class RegistrationBadge extends StatelessWidget {
  const RegistrationBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.medalGoldLight, AppColors.gold, AppColors.medalGoldDark]),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.how_to_reg_rounded, size: AppSizes.s14, color: AppColors.black),
          const SizedBox(width: AppSizes.s4),
          Text(
            l10n.registrationTag,
            style: AppTypography.label(color: AppColors.black).copyWith(
              fontSize: AppSizes.s12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pílula clara sobre o fundo escuro (faixa "Sub 14", prazo, vagas).
class RegistrationPill extends StatelessWidget {
  final IconData icon;
  final String label;

  /// Vermelha (encerrado).
  final bool alert;

  const RegistrationPill({super.key, required this.icon, required this.label, this.alert = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: alert ? AppColors.danger.withValues(alpha: 0.85) : AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.s14, color: AppColors.white),
          const SizedBox(width: AppSizes.s4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip do status da inscrição (pendente, espera, aprovada, rejeitada).
class RegistrationStatusChip extends StatelessWidget {
  final RegistrationStatus? status;

  const RegistrationStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = registrationStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(registrationStatusIcon(status), size: AppSizes.s14, color: color),
          const SizedBox(width: AppSizes.s4),
          Text(
            registrationStatusLabel(AppLocalizations.of(context), status),
            style: AppTypography.label(color: color).copyWith(fontSize: AppSizes.s12),
          ),
        ],
      ),
    );
  }
}
