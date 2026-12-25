import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Oferta antes do 1º chute: assistir a um vídeo premiado para começar a
/// partida com um coração a mais, ou jogar sem. Cobre o campo com um véu (o
/// gesto na bola não chuta enquanto o cartão está na tela).
class FreeKickExtraLifeCard extends StatelessWidget {
  final FreeKickTheme theme;
  final bool busy;
  final VoidCallback onWatch;
  final VoidCallback onSkip;

  const FreeKickExtraLifeCard({
    super.key,
    required this.theme,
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
                key: const ValueKey('free-kick-extra-life'),
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s24, AppSizes.s20, AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _HeartPlusOne(),
                    const SizedBox(height: AppSizes.s12),
                    Text(
                      l10n.freeKickExtraLifeTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: ArtFonts.displayStyle(AppSizes.s24, AppColors.white, spacing: 0.5),
                    ),
                    const SizedBox(height: AppSizes.s6),
                    Text(
                      l10n.freeKickExtraLifeBody,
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
                        key: const ValueKey('free-kick-extra-life-watch'),
                        title: l10n.freeKickExtraLifeWatch,
                        isLoading: busy,
                        function: busy ? null : onWatch,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s4),
                    TextButton(
                      key: const ValueKey('free-kick-extra-life-skip'),
                      onPressed: busy ? null : onSkip,
                      child: Text(
                        l10n.freeKickExtraLifeSkip,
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

/// Coração dourado com o "+1".
class _HeartPlusOne extends StatelessWidget {
  const _HeartPlusOne();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.s64,
      height: AppSizes.s64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.favorite_rounded, color: AppColors.gold, size: AppSizes.s64),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s4),
            child: Text('+1', style: ArtFonts.displayStyle(AppSizes.s22, AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
