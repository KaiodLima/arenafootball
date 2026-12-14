import 'package:flutter/material.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/squad_player_row.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Cabeçalho de um bloco por posição ("Goleiros · 2"): aba Escalação e a
/// folha "Quem joga nesta vaga?".
class LineupSectionLabel extends StatelessWidget {
  final PlayerPosition? position;
  final int count;

  const LineupSectionLabel({super.key, required this.position, required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s8, AppSizes.s4, AppSizes.s4, AppSizes.s4),
      child: Row(
        children: [
          Container(
            width: AppSizes.s4,
            height: AppSizes.s12,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppSizes.s2)),
          ),
          const SizedBox(width: AppSizes.s6),
          Text(
            '${squadSectionTitle(l10n, position)} · $count',
            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
