import 'package:flutter/material.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/results_view.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_share.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/match_status_badge.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Resumo do dia no topo escuro: jogos · ao vivo · encerrados · gols.
class DaySummaryBar extends StatelessWidget {
  final DaySummary summary;

  const DaySummaryBar({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget item(int value, String label, {bool live = false}) => Expanded(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (live && value > 0) ...[
                    const PulsingDot(color: AppColors.googleRed),
                    const SizedBox(width: AppSizes.s4),
                  ],
                  Text(
                    '$value',
                    style: AppTypography.title(color: live && value > 0 ? AppColors.googleRed : AppColors.white)
                        .copyWith(fontSize: AppSizes.s22, fontWeight: FontWeight.w900, height: 1.1),
                  ),
                ],
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        );
    Widget divider() => Container(width: AppSizes.s1, height: AppSizes.s28, color: AppColors.whiteMuted);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.s16),
      ),
      child: Row(
        children: [
          item(summary.matches, l10n.globalResultsSummaryMatches),
          divider(),
          item(summary.live, l10n.globalResultsSummaryLive, live: true),
          divider(),
          item(summary.finished, l10n.globalResultsSummaryFinished),
          divider(),
          item(summary.goals, l10n.globalResultsSummaryGoals),
        ],
      ),
    );
  }
}

/// Faixa "Em destaque": carrossel de cartões grandes (ao vivo e as
/// principais/favoritas). O toque abre o detalhe.
class FeaturedMatchesStrip extends StatelessWidget {
  final List<GlobalMatch> matches;
  final ValueChanged<GlobalMatch> onTap;

  const FeaturedMatchesStrip({super.key, required this.matches, required this.onTap});

  static const double cardWidth = 236;
  static const double height = 132;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department_rounded, color: AppColors.gold, size: AppSizes.s18),
              const SizedBox(width: AppSizes.s4),
              Text(
                l10n.globalResultsFeatured.toUpperCase(),
                style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12, letterSpacing: 1),
              ),
            ],
          ),
        ),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
            itemCount: matches.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSizes.s10),
            itemBuilder: (context, index) => _FeaturedCard(
              key: ValueKey('featured-${matches[index].homeTeam}|${matches[index].awayTeam}'),
              match: matches[index],
              onTap: () => onTap(matches[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final GlobalMatch match;
  final VoidCallback onTap;

  const _FeaturedCard({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    return SizedBox(
      width: FeaturedMatchesStrip.cardWidth,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: match.isLive ? AppColors.danger : AppColors.primary, width: AppSizes.s4),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s8, AppSizes.s12, AppSizes.s10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    LeagueFlag(url: match.flagUrl, width: AppSizes.s16),
                    const SizedBox(width: AppSizes.s6),
                    Expanded(
                      child: Text(
                        globalLeagueLabel(match.league, portuguese: portuguese),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s10),
                      ),
                    ),
                    const SizedBox(width: AppSizes.s4),
                    MatchStatusBadge(match: match),
                  ],
                ),
                const Spacer(),
                _line(match.homeTeam, match.homeGoals, won: match.homeWon, lost: match.awayWon),
                const SizedBox(height: AppSizes.s8),
                _line(match.awayTeam, match.awayGoals, won: match.awayWon, lost: match.homeWon),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String name, int? goals, {required bool won, required bool lost}) {
    final color = lost ? AppColors.textSecondary : AppColors.textPrimary;
    return Row(
      children: [
        TeamInitialsBadge(name: name, size: AppSizes.s28),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(color: color)
                .copyWith(fontSize: AppSizes.s14, fontWeight: won ? FontWeight.w800 : FontWeight.w600),
          ),
        ),
        if (goals != null)
          Text(
            '$goals',
            style: AppTypography.title(color: match.isLive ? AppColors.danger : color)
                .copyWith(fontSize: AppSizes.s22, fontWeight: FontWeight.w900, height: 1),
          ),
      ],
    );
  }
}
