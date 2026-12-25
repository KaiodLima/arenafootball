import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_hud.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Oferta ao entrar num cenário novo: assistir a um vídeo premiado para salvar
/// o progresso (as próximas partidas podem começar nesta fase) ou seguir sem.
/// Cobre o campo com um véu (o gesto na bola não chuta enquanto aparece).
class FreeKickCheckpointCard extends StatelessWidget {
  final FreeKickVenue venue;
  final int level;
  final bool busy;
  final VoidCallback onWatch;
  final VoidCallback onSkip;

  const FreeKickCheckpointCard({
    super.key,
    required this.venue,
    required this.level,
    required this.busy,
    required this.onWatch,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: AppColors.black.withValues(alpha: 0.45),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.s20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Container(
                key: const ValueKey('free-kick-checkpoint-card'),
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s24, AppSizes.s20, AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _FlagBadge(),
                    const SizedBox(height: AppSizes.s12),
                    _VenueChip(venue: venue, label: FreeKickResultBanner.venueLabel(l10n, venue)),
                    const SizedBox(height: AppSizes.s10),
                    Text(
                      l10n.freeKickCheckpointTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: ArtFonts.displayStyle(AppSizes.s24, AppColors.white, spacing: 0.5),
                    ),
                    const SizedBox(height: AppSizes.s6),
                    Text(
                      l10n.freeKickCheckpointBody(level),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.85),
                        fontSize: AppSizes.s14,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s20),
                    RewardedAdButtonRow(
                      iconColor: AppColors.white,
                      button: ArenaButton.primary(
                        key: const ValueKey('free-kick-checkpoint-watch'),
                        title: l10n.freeKickCheckpointWatch,
                        isLoading: busy,
                        function: busy ? null : onWatch,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s4),
                    TextButton(
                      key: const ValueKey('free-kick-checkpoint-skip'),
                      onPressed: busy ? null : onSkip,
                      child: Text(
                        l10n.freeKickCheckpointSkip,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.85),
                          fontSize: AppSizes.s14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

/// Bandeira dourada do ponto de salvamento.
class _FlagBadge extends StatelessWidget {
  const _FlagBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.s64,
      height: AppSizes.s64,
      decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
      child: const Icon(Icons.flag_rounded, color: AppColors.textPrimary, size: AppSizes.s36),
    );
  }
}

/// Ficha do cenário (ícone + nome).
class _VenueChip extends StatelessWidget {
  final FreeKickVenue venue;
  final String label;

  const _VenueChip({required this.venue, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(FreeKickResultBanner.venueIcon(venue), color: AppColors.gold, size: AppSizes.s16),
          const SizedBox(width: AppSizes.s6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.white, fontSize: AppSizes.s12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
