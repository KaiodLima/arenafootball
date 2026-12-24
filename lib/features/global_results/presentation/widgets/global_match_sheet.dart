import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_match_details_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_share.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/match_status_badge.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Detalhe de um jogo de "Resultados pelo mundo": cabeçalho com o placar, os
/// gols, o momento dos times e o comparativo na liga (da página do jogo,
/// carregada pelo [GlobalMatchDetailsCubit] da tela) e o "Compartilhar".
Future<void> showGlobalMatchSheet(BuildContext context, {required GlobalMatch match, required ResultsDay day}) {
  final cubit = BlocProvider.of<GlobalMatchDetailsCubit>(context);
  cubit.load(match);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.cardRadius))),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: SafeArea(top: false, child: GlobalMatchSheet(match: match, day: day)),
    ),
  );
}

class GlobalMatchSheet extends StatelessWidget {
  final GlobalMatch match;
  final ResultsDay day;

  const GlobalMatchSheet({super.key, required this.match, required this.day});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    final entry = match.detailsUrl.isEmpty
        ? const MatchDetailsEntry(DetailsStatus.loaded)
        : context.select<GlobalMatchDetailsCubit, MatchDetailsEntry?>((c) => c.state[match.detailsUrl]) ??
            const MatchDetailsEntry(DetailsStatus.loading);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(match: match, portuguese: portuguese),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s8),
              child: _Body(match: match, entry: entry),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, AppSizes.s16),
            child: ArenaButton.primary(
              key: const ValueKey('global-match-share'),
              title: l10n.globalResultsShare,
              function: () => shareGlobalMatch(l10n, match, day: day, portuguese: portuguese),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa verde escura: liga, status e o confronto com o placar grande.
class _Header extends StatelessWidget {
  final GlobalMatch match;
  final bool portuguese;

  const _Header({required this.match, required this.portuguese});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = switch (match.status) {
      MatchStatus.live =>
        match.minute.isNotEmpty ? "${l10n.globalResultsLive} · ${match.minute}'" : l10n.globalResultsLive,
      MatchStatus.halfTime => l10n.globalResultsHalfTime,
      MatchStatus.finished => l10n.globalResultsFinished,
      MatchStatus.postponed => l10n.globalResultsPostponed,
      MatchStatus.scheduled => match.kickoff.isEmpty ? '' : l10n.globalResultsKickoffAt(match.kickoff),
    };

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryDark, AppColors.primaryMedium],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s10, AppSizes.s16, AppSizes.s20),
        child: Column(
          children: [
            Container(
              width: AppSizes.s36,
              height: AppSizes.s4,
              decoration: BoxDecoration(color: AppColors.whiteMuted, borderRadius: BorderRadius.circular(AppSizes.s2)),
            ),
            const SizedBox(height: AppSizes.s12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LeagueFlag(url: match.flagUrl, width: AppSizes.s18),
                const SizedBox(width: AppSizes.s6),
                Flexible(
                  child: Text(
                    globalLeagueLabel(match.league, portuguese: portuguese),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.s16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _HeaderTeam(name: match.homeTeam, dimmed: match.awayWon)),
                SizedBox(
                  width: AppSizes.s110,
                  child: Column(
                    children: [
                      const SizedBox(height: AppSizes.s10),
                      Text(
                        match.hasScore ? '${match.homeGoals}  –  ${match.awayGoals}' : 'VS',
                        style: AppTypography.display(color: AppColors.white).copyWith(
                          fontSize: match.hasScore ? AppSizes.s36 : AppSizes.s28,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s8),
                      if (status.isNotEmpty)
                        _StatusChip(label: status, live: match.isLive, halfTime: match.status == MatchStatus.halfTime),
                    ],
                  ),
                ),
                Expanded(child: _HeaderTeam(name: match.awayTeam, dimmed: match.homeWon)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderTeam extends StatelessWidget {
  final String name;
  final bool dimmed;

  const _HeaderTeam({required this.name, required this.dimmed});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TeamInitialsBadge(name: name, size: AppSizes.s52),
        const SizedBox(height: AppSizes.s8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.label(color: dimmed ? AppColors.whiteSoft : AppColors.white)
              .copyWith(fontSize: AppSizes.s14, height: 1.2),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool live;
  final bool halfTime;

  const _StatusChip({required this.label, required this.live, required this.halfTime});

  @override
  Widget build(BuildContext context) {
    final color = live ? (halfTime ? AppColors.warning : AppColors.danger) : AppColors.whiteMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppSizes.s12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live && !halfTime) ...[const PulsingDot(color: AppColors.white), const SizedBox(width: AppSizes.s4)],
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10, letterSpacing: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seções do detalhe: cada uma só com dados; carregando = esqueleto; falha =
/// aviso com "Tentar de novo".
class _Body extends StatelessWidget {
  final GlobalMatch match;
  final MatchDetailsEntry entry;

  const _Body({required this.match, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (entry.status == DetailsStatus.loading) return const _Skeleton();
    if (entry.status == DetailsStatus.failed) {
      return Column(
        children: [
          const SizedBox(height: AppSizes.s12),
          const Icon(Icons.wifi_off_rounded, color: AppColors.textSecondary, size: AppSizes.s32),
          const SizedBox(height: AppSizes.s8),
          Text(l10n.globalResultsDetailsError, textAlign: TextAlign.center, style: AppTypography.subtitle()),
          const SizedBox(height: AppSizes.s12),
          ArenaButton.outlined(
            title: l10n.commonTryAgain,
            width: AppSizes.s200,
            function: () => BlocProvider.of<GlobalMatchDetailsCubit>(context).load(match),
          ),
        ],
      );
    }

    final details = entry.details;
    final goals = details.goals.isNotEmpty ? details.goals : match.goals;
    final sections = <Widget>[
      if (goals.isNotEmpty) _Section(title: l10n.globalResultsGoals, child: _GoalsTimeline(goals: goals)),
      if (details.hasForm)
        _Section(
          title: l10n.globalResultsForm,
          subtitle: l10n.globalResultsFormHint,
          child: Column(
            children: [
              _FormRow(team: match.homeTeam, form: details.homeForm),
              const SizedBox(height: AppSizes.s12),
              _FormRow(team: match.awayTeam, form: details.awayForm),
            ],
          ),
        ),
      if (details.hasStats)
        _Section(
          title: l10n.globalResultsCompare,
          child: _Compare(home: details.homeStats!, away: details.awayStats!, match: match),
        ),
    ];
    if (sections.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s20),
        child: Text(l10n.globalResultsNoDetails, textAlign: TextAlign.center, style: AppTypography.subtitle()),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections);
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _Section({required this.title, required this.child, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.s12),
      padding: const EdgeInsets.all(AppSizes.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16)),
          if (subtitle != null) ...[
            const SizedBox(height: AppSizes.s2),
            Text(subtitle!, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          ],
          const SizedBox(height: AppSizes.s12),
          child,
        ],
      ),
    );
  }
}

/// Linha do tempo: o gol do mandante à esquerda, o do visitante à direita e o
/// minuto no meio.
class _GoalsTimeline extends StatelessWidget {
  final List<GoalEvent> goals;

  const _GoalsTimeline({required this.goals});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final goal in goals)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
            child: Row(
              children: [
                Expanded(child: goal.isHome ? _scorer(l10n, goal, TextAlign.right) : const SizedBox()),
                Container(
                  width: AppSizes.s48,
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSizes.s10),
                  ),
                  child: Text(
                    goal.minute.isEmpty ? '⚽' : "${goal.minute}'",
                    textAlign: TextAlign.center,
                    style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                  ),
                ),
                Expanded(child: goal.isHome ? const SizedBox() : _scorer(l10n, goal, TextAlign.left)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _scorer(AppLocalizations l10n, GoalEvent goal, TextAlign align) {
    final note = goal.isOwnGoal
        ? l10n.globalResultsOwnGoal
        : goal.isPenalty
            ? l10n.globalResultsPenalty
            : null;
    return Text(
      note == null ? goal.scorer : '${goal.scorer} ($note)',
      textAlign: align,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body().copyWith(fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
    );
  }
}

/// Nome do time e as bolinhas V/E/D dos últimos jogos (o toque mostra o jogo).
class _FormRow extends StatelessWidget {
  final String team;
  final List<FormResult> form;

  const _FormRow({required this.team, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        TeamInitialsBadge(name: team, size: AppSizes.s28),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            team,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body().copyWith(fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: AppSizes.s8),
        Wrap(
          spacing: AppSizes.s4,
          children: [
            for (final result in form)
              Tooltip(
                triggerMode: TooltipTriggerMode.tap,
                message: l10n.globalResultsFormDetail(
                  result.score,
                  result.opponent,
                  result.home ? l10n.globalResultsFormHome : l10n.globalResultsFormAway,
                ),
                child: _FormDot(outcome: result.outcome),
              ),
          ],
        ),
      ],
    );
  }
}

class _FormDot extends StatelessWidget {
  final FormOutcome outcome;

  const _FormDot({required this.outcome});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (color, label) = switch (outcome) {
      FormOutcome.win => (AppColors.primary, l10n.globalResultsFormWin),
      FormOutcome.draw => (AppColors.grey, l10n.globalResultsFormDraw),
      FormOutcome.loss => (AppColors.danger, l10n.globalResultsFormLoss),
    };
    return Container(
      width: AppSizes.s20,
      height: AppSizes.s20,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppSizes.s6)),
      child: Text(label, style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10)),
    );
  }
}

/// Comparativo: o número de cada time nas pontas e a barra dividida no meio
/// (o melhor lado mais forte).
class _Compare extends StatelessWidget {
  final TeamStats home;
  final TeamStats away;
  final GlobalMatch match;

  const _Compare({required this.home, required this.away, required this.match});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String dec(double value) => value.toStringAsFixed(2);
    String pct(double value) => '${(value * 100).round()}%';
    return Column(
      children: [
        Row(
          children: [
            TeamInitialsBadge(name: match.homeTeam, size: AppSizes.s24),
            const Spacer(),
            TeamInitialsBadge(name: match.awayTeam, size: AppSizes.s24),
          ],
        ),
        const SizedBox(height: AppSizes.s8),
        if (home.rank > 0 && away.rank > 0)
          _CompareRow(
            label: l10n.globalResultsStatRank,
            home: '${home.rank}º',
            away: '${away.rank}º',
            // Posição: o menor número é o melhor.
            homeValue: 1 / home.rank,
            awayValue: 1 / away.rank,
          ),
        _CompareRow(
          label: l10n.globalResultsStatPpg,
          home: dec(home.pointsPerGame),
          away: dec(away.pointsPerGame),
          homeValue: home.pointsPerGame,
          awayValue: away.pointsPerGame,
        ),
        _CompareRow(
          label: l10n.globalResultsStatWins,
          home: pct(home.winRate),
          away: pct(away.winRate),
          homeValue: home.winRate,
          awayValue: away.winRate,
        ),
        _CompareRow(
          label: l10n.globalResultsStatGoalsFor,
          home: dec(home.goalsForAvg),
          away: dec(away.goalsForAvg),
          homeValue: home.goalsForAvg,
          awayValue: away.goalsForAvg,
        ),
        _CompareRow(
          label: l10n.globalResultsStatGoalsAgainst,
          home: dec(home.goalsAgainstAvg),
          away: dec(away.goalsAgainstAvg),
          // Gols sofridos: menos é melhor.
          homeValue: away.goalsAgainstAvg,
          awayValue: home.goalsAgainstAvg,
        ),
        _CompareRow(
          label: l10n.globalResultsStatBothScored,
          home: pct(home.bothScoredRate),
          away: pct(away.bothScoredRate),
          homeValue: home.bothScoredRate,
          awayValue: away.bothScoredRate,
          neutral: true,
        ),
      ],
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String label;
  final String home;
  final String away;

  /// Quanto cada lado "vale" na barra (maior = melhor).
  final double homeValue;
  final double awayValue;

  /// Sem melhor nem pior (as duas pontas na mesma cor).
  final bool neutral;

  const _CompareRow({
    required this.label,
    required this.home,
    required this.away,
    required this.homeValue,
    required this.awayValue,
    this.neutral = false,
  });

  @override
  Widget build(BuildContext context) {
    final total = homeValue + awayValue;
    final homeShare = total <= 0 ? 0.5 : (homeValue / total).clamp(0.08, 0.92);
    final homeBetter = !neutral && homeValue > awayValue;
    final awayBetter = !neutral && awayValue > homeValue;
    TextStyle style(bool better) => AppTypography.label(color: better ? AppColors.primaryDark : AppColors.textPrimary)
        .copyWith(fontSize: AppSizes.s14, fontWeight: better ? FontWeight.w800 : FontWeight.w600);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s6),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: AppSizes.s50, child: Text(home, style: style(homeBetter))),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
              SizedBox(width: AppSizes.s50, child: Text(away, textAlign: TextAlign.right, style: style(awayBetter))),
            ],
          ),
          const SizedBox(height: AppSizes.s4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.s4),
            child: SizedBox(
              height: AppSizes.s6,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: (homeShare * 1000).round(),
                    child: ColoredBox(color: homeBetter ? AppColors.primary : AppColors.blueGreyLight),
                  ),
                  const SizedBox(width: AppSizes.s2),
                  Expanded(
                    flex: ((1 - homeShare) * 1000).round(),
                    child: ColoredBox(color: awayBetter ? AppColors.primary : AppColors.blueGreyLight),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Esqueleto enquanto a página do jogo carrega.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width) => Container(
          width: width,
          height: AppSizes.s12,
          margin: const EdgeInsets.only(bottom: AppSizes.s10),
          decoration: BoxDecoration(color: AppColors.greyLight, borderRadius: BorderRadius.circular(AppSizes.s6)),
        );
    return Column(
      children: [
        for (var i = 0; i < 2; i++)
          Container(
            margin: const EdgeInsets.only(bottom: AppSizes.s12),
            padding: const EdgeInsets.all(AppSizes.s14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSizes.s16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(AppSizes.s120), bar(double.infinity), bar(AppSizes.s200), bar(double.infinity)],
            ),
          ),
        const Padding(
          padding: EdgeInsets.only(top: AppSizes.s4),
          child: SizedBox(
            width: AppSizes.s20,
            height: AppSizes.s20,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
