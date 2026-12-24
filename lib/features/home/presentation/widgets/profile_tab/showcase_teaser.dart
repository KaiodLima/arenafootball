import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Mini prévia desenhada do perfil de atleta (capa, foto, nome, números e
/// medalhas), para mostrar o que a pessoa ganha com a vitrine.
class ShowcaseTeaser extends StatelessWidget {
  const ShowcaseTeaser({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.s16),
      child: Container(
        height: 168,
        color: AppColors.primaryDark,
        child: Stack(
          children: [
            // Capa.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 64,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.primaryStrong, AppColors.primaryMedium]),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSizes.s16),
                    child: Icon(Icons.shield_rounded, size: 56, color: AppColors.white.withValues(alpha: 0.12)),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 34,
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white,
                      border: Border.all(color: AppColors.gold, width: 3),
                    ),
                    child: const Icon(Icons.person_rounded, color: AppColors.primaryDark, size: AppSizes.s36),
                  ),
                  const SizedBox(height: AppSizes.s8),
                  const _Bar(width: 110, opacity: 0.9),
                  const SizedBox(height: AppSizes.s6),
                  const _Bar(width: 70, opacity: 0.4),
                  const SizedBox(height: AppSizes.s10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (light, dark, icon) in const [
                        (AppColors.medalGoldLight, AppColors.medalGoldDark, Icons.emoji_events_rounded),
                        (AppColors.medalSilverLight, AppColors.medalSilverDark, Icons.emoji_events_rounded),
                        (AppColors.medalBronzeLight, AppColors.medalBronzeDark, Icons.sports_soccer_rounded),
                        (AppColors.medalGoldLight, AppColors.medalGoldDark, Icons.star_rounded),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                          child: Container(
                            width: AppSizes.s28,
                            height: AppSizes.s28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [light, dark]),
                            ),
                            child: Icon(icon, color: AppColors.white, size: AppSizes.s16),
                          ),
                        ),
                    ],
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

class _Bar extends StatelessWidget {
  final double width;
  final double opacity;

  const _Bar({required this.width, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: AppSizes.s8,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(AppSizes.s4),
      ),
    );
  }
}
