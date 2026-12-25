import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Moldura do replay: faixas de cinema, o selo "REPLAY" piscando e o
/// "Toque para pular". Não pega toques (o toque vai para a cena).
class FreeKickReplayOverlay extends StatelessWidget {
  final ValueNotifier<int> frame;
  final double Function() clock;
  final String label;
  final String skip;

  const FreeKickReplayOverlay(
      {super.key, required this.frame, required this.clock, required this.label, required this.skip});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bar = constraints.maxHeight * 0.09;
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(height: bar * t, color: AppColors.black),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(height: bar * t, color: AppColors.black),
                ),
                Positioned(
                  top: bar * t + AppSizes.s12,
                  left: AppSizes.s16,
                  child: Opacity(
                    opacity: t,
                    child: ValueListenableBuilder<int>(
                      valueListenable: frame,
                      builder: (context, _, child) {
                        final on = (clock() * 1.6).floor().isEven;
                        return Container(
                          key: const ValueKey('free-kick-replay'),
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
                          decoration: BoxDecoration(
                            color: AppColors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppSizes.s6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: AppSizes.s8,
                                height: AppSizes.s8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: on ? AppColors.danger : AppColors.danger.withValues(alpha: 0.25),
                                ),
                              ),
                              const SizedBox(width: AppSizes.s6),
                              Text(
                                label,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: AppSizes.s14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(width: AppSizes.s6),
                              const Icon(Icons.slow_motion_video_rounded, color: AppColors.white, size: AppSizes.s16),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  left: AppSizes.s16,
                  right: AppSizes.s16,
                  bottom: 0,
                  height: math.max(bar * t, AppSizes.s30),
                  child: Opacity(
                    opacity: t,
                    child: Center(
                      child: Text(
                        skip,
                        key: const ValueKey('free-kick-replay-skip'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: AppSizes.s12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
