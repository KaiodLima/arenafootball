import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Card do evento com inscrição no feed: fundo escuro com o filete dourado,
/// o selo "INSCRIÇÕES", a faixa ("Sub 14"), o prazo, a capa, o título, as
/// vagas e o botão "Inscrever-se" / "Ver minha inscrição" / "Encerradas". O
/// toque abre a página; o ícone de compartilhar manda o link do evento.
class RegistrationFeedCard extends StatelessWidget {
  final NewsDTO news;
  final RegistrationTally tally;

  /// A inscrição da conta (nula = não se inscreveu).
  final RegistrationEntry? entry;
  final VoidCallback onTap;
  final VoidCallback? onShare;
  final Widget? trailing;

  /// Relógio (teste).
  final DateTime? now;

  const RegistrationFeedCard({
    super.key,
    required this.news,
    required this.onTap,
    this.tally = const RegistrationTally(),
    this.entry,
    this.onShare,
    this.trailing,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final event = news.registration ?? const RegistrationEvent();
    final clock = now ?? DateTime.now();
    final open = event.isOpenAt(clock);
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    final deadline = registrationDeadlineLabel(l10n, event, clock);
    final mine = entry;

    final String cta;
    final IconData ctaIcon;
    if (mine != null) {
      cta = l10n.registrationSeeMine;
      ctaIcon = registrationStatusIcon(mine.status);
    } else if (open) {
      cta = l10n.registrationSignUp;
      ctaIcon = Icons.how_to_reg_rounded;
    } else {
      cta = l10n.registrationClosedShort;
      ctaIcon = Icons.lock_rounded;
    }
    final gold = mine == null && open;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s16),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          key: ValueKey('registration-card-${news.id}'),
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: eventCardGradient,
              borderRadius: radius,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.55), width: 1.2),
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.2),
                    blurRadius: AppSizes.s12,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (news.imageUrl.isNotEmpty)
                    AspectRatio(
                      aspectRatio: 16 / 7,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(imageUrl: news.imageUrl, fit: BoxFit.cover),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [AppColors.transparent, AppColors.primaryDark],
                                stops: [0.45, 1],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s14, AppSizes.s8, 0),
                    child: Row(
                      children: [
                        const RegistrationBadge(),
                        const SizedBox(width: AppSizes.s8),
                        if (event.ageGroup.isNotEmpty) ...[
                          Flexible(
                            child: RegistrationPill(icon: Icons.groups_rounded, label: event.ageGroup),
                          ),
                          const SizedBox(width: AppSizes.s6),
                        ],
                        const Spacer(),
                        if (onShare != null)
                          IconButton(
                            key: ValueKey('registration-share-${news.id}'),
                            tooltip: l10n.registrationShare,
                            visualDensity: VisualDensity.compact,
                            onPressed: onShare,
                            icon: const Icon(Icons.share_rounded, color: AppColors.white, size: AppSizes.s20),
                          ),
                        if (trailing != null) trailing!,
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s10, AppSizes.s16, 0),
                    child: Text(
                      news.title.toUpperCase(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: eventDisplayFont,
                        fontSize: AppSizes.s24,
                        height: 1.1,
                        letterSpacing: 0.4,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  if (news.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s6, AppSizes.s16, 0),
                      child: Text(
                        news.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(color: AppColors.whiteSoft),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, 0),
                    child: Wrap(
                      spacing: AppSizes.s6,
                      runSpacing: AppSizes.s6,
                      children: [
                        if (deadline.isNotEmpty)
                          RegistrationPill(
                            icon: open ? Icons.schedule_rounded : Icons.lock_rounded,
                            label: deadline,
                            alert: !open,
                          ),
                        RegistrationPill(
                          key: ValueKey('registration-slots-${news.id}'),
                          icon: Icons.event_seat_rounded,
                          label: registrationSlotsLabel(l10n, event, tally),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s14, AppSizes.s16, AppSizes.s16),
                    child: Row(
                      children: [
                        Expanded(
                          child: mine == null
                              ? Text(
                                  event.requirements.isEmpty
                                      ? l10n.registrationNoRequirements
                                      : l10n.registrationHasRequirements,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label(color: AppColors.whiteSoft)
                                      .copyWith(fontSize: AppSizes.s12),
                                )
                              : Align(
                                  alignment: Alignment.centerLeft,
                                  child: _MineChip(status: mine.status),
                                ),
                        ),
                        const SizedBox(width: AppSizes.s10),
                        _Cta(label: cta.toUpperCase(), icon: ctaIcon, gold: gold),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Situação da inscrição da conta, clara sobre o fundo escuro.
class _MineChip extends StatelessWidget {
  final RegistrationStatus? status;

  const _MineChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: RegistrationStatusChip(status: status),
    );
  }
}

class _Cta extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool gold;

  const _Cta({required this.label, required this.icon, required this.gold});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s8),
      decoration: BoxDecoration(
        gradient: gold
            ? const LinearGradient(colors: [AppColors.medalGoldLight, AppColors.gold, AppColors.medalGoldDark])
            : null,
        color: gold ? null : AppColors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.s16, color: gold ? AppColors.black : AppColors.white),
          const SizedBox(width: AppSizes.s6),
          Text(
            label,
            style: AppTypography.label(color: gold ? AppColors.black : AppColors.white).copyWith(
              fontSize: AppSizes.s12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
