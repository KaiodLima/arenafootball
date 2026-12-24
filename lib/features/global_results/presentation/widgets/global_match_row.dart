import 'package:flutter/material.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/match_status_badge.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Linha de uma partida: status à esquerda, os dois times empilhados (com as
/// iniciais) e o placar à direita (vencedor em negrito, perdedor esmaecido).
/// O toque abre o detalhe; segurar, o menu (compartilhar, ver detalhes).
class GlobalMatchRow extends StatelessWidget {
  final GlobalMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GlobalMatchRow({super.key, required this.match, this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.s14, AppSizes.s10, AppSizes.s6, AppSizes.s10),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s72,
              child: Align(alignment: Alignment.centerLeft, child: MatchStatusBadge(match: match)),
            ),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: Column(
                children: [
                  _TeamLine(
                    name: match.homeTeam,
                    goals: match.homeGoals,
                    won: match.homeWon,
                    lost: match.awayWon,
                    live: match.isLive,
                  ),
                  const SizedBox(height: AppSizes.s6),
                  _TeamLine(
                    name: match.awayTeam,
                    goals: match.awayGoals,
                    won: match.awayWon,
                    lost: match.homeWon,
                    live: match.isLive,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: AppSizes.s24,
              child: onTap == null
                  ? null
                  : const Icon(Icons.chevron_right_rounded, size: AppSizes.s20, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamLine extends StatelessWidget {
  final String name;
  final int? goals;
  final bool won;
  final bool lost;
  final bool live;

  const _TeamLine({required this.name, required this.goals, required this.won, required this.lost, required this.live});

  @override
  Widget build(BuildContext context) {
    final color = lost ? AppColors.textSecondary : AppColors.textPrimary;
    final weight = won ? FontWeight.w800 : FontWeight.w500;

    return Row(
      children: [
        TeamInitialsBadge(name: name, size: AppSizes.s20),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(color: color).copyWith(fontSize: AppSizes.s14, fontWeight: weight),
          ),
        ),
        if (goals != null)
          Text(
            '$goals',
            style: AppTypography.title(color: live ? AppColors.danger : color).copyWith(
              fontSize: AppSizes.s16,
              fontWeight: won || live ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
