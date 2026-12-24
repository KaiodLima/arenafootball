import 'package:flutter/material.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/league_group.dart';
import 'package:arena_soccer/features/global_results/domain/league_priority.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_row.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/match_status_badge.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Card de uma liga: bandeira + "País · Liga", a estrela de favorita e as
/// partidas. O toque no cabeçalho recolhe/abre; recolhida, mostra quantos
/// jogos e quantos ao vivo.
class LeagueCard extends StatelessWidget {
  final LeagueGroup group;
  final bool favorite;
  final bool collapsed;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onToggleCollapsed;
  final ValueChanged<GlobalMatch>? onMatchTap;
  final ValueChanged<GlobalMatch>? onMatchLongPress;

  /// Alvo do tour na estrela (só no 1º card).
  final GlobalKey? starKey;

  /// Alvo do tour no 1º jogo (só no 1º card).
  final GlobalKey? firstMatchKey;

  const LeagueCard({
    super.key,
    required this.group,
    this.favorite = false,
    this.collapsed = false,
    this.onToggleFavorite,
    this.onToggleCollapsed,
    this.onMatchTap,
    this.onMatchLongPress,
    this.starKey,
    this.firstMatchKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    final parts = splitLeague(group.league);
    final country = parts.country.isEmpty ? '' : countryLabel(parts.country, portuguese: portuguese);
    final live = group.matches.where((m) => m.isLive).length;

    return ArenaCard(
      margin: const EdgeInsets.only(bottom: AppSizes.s12),
      child: Column(
        children: [
          Material(
            color: favorite ? AppColors.gold.withValues(alpha: 0.12) : AppColors.background,
            child: InkWell(
              onTap: onToggleCollapsed,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s14, AppSizes.s4, AppSizes.s4, AppSizes.s4),
                child: Row(
                  children: [
                    LeagueFlag(url: group.flagUrl),
                    const SizedBox(width: AppSizes.s10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                if (country.isNotEmpty)
                                  TextSpan(
                                    text: '$country · ',
                                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                                  ),
                                TextSpan(
                                  text: parts.name,
                                  style: AppTypography.label(color: AppColors.textPrimary)
                                      .copyWith(fontSize: AppSizes.s14),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (collapsed)
                            Padding(
                              padding: const EdgeInsets.only(top: AppSizes.s2),
                              child: Row(
                                children: [
                                  Text(
                                    l10n.globalResultsMatchCount(group.matches.length),
                                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                                  ),
                                  if (live > 0) ...[
                                    const SizedBox(width: AppSizes.s8),
                                    const PulsingDot(),
                                    const SizedBox(width: AppSizes.s4),
                                    Text(
                                      l10n.globalResultsLiveCount(live),
                                      style:
                                          AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s12),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: starKey,
                      tooltip: favorite ? l10n.globalResultsUnfavorite : l10n.globalResultsFavorite,
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: favorite ? AppColors.gold : AppColors.textSecondary,
                      ),
                    ),
                    AnimatedRotation(
                      turns: collapsed ? 0 : 0.5,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: AppSizes.s8),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: collapsed
                ? const SizedBox(width: double.infinity)
                : Column(
                    children: [
                      for (var i = 0; i < group.matches.length; i++) ...[
                        if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.greyLight),
                        GlobalMatchRow(
                          key: i == 0 && firstMatchKey != null
                              ? firstMatchKey
                              : ValueKey('${group.matches[i].homeTeam}|${group.matches[i].awayTeam}'),
                          match: group.matches[i],
                          onTap: onMatchTap == null ? null : () => onMatchTap!(group.matches[i]),
                          onLongPress: onMatchLongPress == null ? null : () => onMatchLongPress!(group.matches[i]),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
