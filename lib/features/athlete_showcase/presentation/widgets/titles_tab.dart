import 'package:flutter/material.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_labels.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_tab.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Aba "Títulos": resumo, a estante dos automáticos e os declarados.
class TitlesTabContent extends StatelessWidget {
  final List<AthleteTitle> titles;
  final bool loaded;
  final List<DeclaredTitle> declared;

  /// Quem vê é o dono: a dica de cadastrar os de fora do app.
  final bool owner;

  /// "Compartilhar" de cada título automático (arte de comemoração); nulo =
  /// sem o botão (só o próprio atleta recebe).
  final ValueChanged<AthleteTitle>? onShareTitle;

  const TitlesTabContent({
    super.key,
    required this.titles,
    required this.loaded,
    this.declared = const [],
    this.owner = false,
    this.onShareTitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = AthleteTitles.summaryOf(titles);
    final empty = titles.isEmpty && declared.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!summary.isEmpty) ...[
          const SizedBox(height: AppSizes.s16),
          _Summary(summary: summary),
        ],
        if (!loaded && titles.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AppSizes.s32),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          )
        else if (empty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s32, AppSizes.s40, AppSizes.s32, AppSizes.s8),
            child: Column(
              children: [
                const Icon(Icons.emoji_events_outlined, size: AppSizes.s40, color: AppColors.textSecondary),
                const SizedBox(height: AppSizes.s12),
                Text(l10n.athleteTitlesEmpty, textAlign: TextAlign.center, style: AppTypography.subtitle()),
              ],
            ),
          ),
        if (titles.isNotEmpty) ...[
          const SizedBox(height: AppSizes.s8),
          _Shelf(children: [
            for (final title in titles)
              TitleTrophyCard.auto(
                title: title,
                onShare: onShareTitle == null ? null : () => onShareTitle!(title),
              )
          ]),
        ],
        if (declared.isNotEmpty) ...[
          ProfileSectionLabel(l10n.athleteTitlesDeclared),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s8),
            child:
                Text(l10n.athleteTitlesDeclaredHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          ),
          _Shelf(children: [for (final title in declared) TitleTrophyCard.declared(title: title)]),
        ],
        if (owner)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s16, AppSizes.s20, 0),
            child: Text(
              l10n.athleteTitlesOwnerHint,
              textAlign: TextAlign.center,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
            ),
          ),
      ],
    );
  }
}

/// Grade de 2 colunas com cartões de altura livre (as linhas se alinham pelo maior).
class _Shelf extends StatelessWidget {
  final List<Widget> children;

  const _Shelf({required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.s10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: AppSizes.s10),
              Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
            ],
          ),
        ),
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Column(children: rows),
    );
  }
}

class _Summary extends StatelessWidget {
  final AthleteTitleSummary summary;

  const _Summary({required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      if (summary.titles > 0) (summary.titles, l10n.titleSummaryTitles, TrophyStyle.gold),
      if (summary.runnerUps > 0) (summary.runnerUps, l10n.titleSummaryRunnerUps, TrophyStyle.silver),
      if (summary.topScorer > 0) (summary.topScorer, l10n.titleSummaryTopScorer, TrophyStyle.boot),
      if (summary.topAssists > 0) (summary.topAssists, l10n.titleSummaryAssists, TrophyStyle.assist),
      if (summary.bestPlayer > 0) (summary.bestPlayer, l10n.titleSummaryBestPlayer, TrophyStyle.star),
    ];
    return ArenaCard(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s12, horizontal: AppSizes.s8),
      child: Row(
        children: [
          for (final (count, label, style) in items)
            Expanded(
              child: Column(
                children: [
                  Icon(style.icon, color: style.dark, size: AppSizes.s22),
                  Text('$count', style: AppTypography.display().copyWith(fontSize: AppSizes.s22)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s10),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Um troféu da estante: medalha no metal do título, o nome, a competição e a
/// temporada; o declarado leva o selo "Declarado".
class TitleTrophyCard extends StatelessWidget {
  /// Título automático (comprovado pelo app).
  final AthleteTitle? title;

  /// Título declarado pelo atleta.
  final DeclaredTitle? declaredTitle;

  /// "Compartilhar" (arte de comemoração); só no automático.
  final VoidCallback? onShare;

  const TitleTrophyCard.auto({super.key, required AthleteTitle this.title, this.onShare}) : declaredTitle = null;

  const TitleTrophyCard.declared({super.key, required DeclaredTitle title})
      : declaredTitle = title,
        title = null,
        onShare = null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auto = title;
    final declared = declaredTitle;
    final TrophyStyle style;
    final String name;
    final String competition;
    final String logoUrl;
    final lines = <String>[];
    if (auto != null) {
      style = TrophyStyle.ofKind(auto.kind);
      name = titleKindLabel(l10n, auto.kind);
      competition = auto.championship;
      logoUrl = auto.logoUrl;
      if (auto.kind == AthleteTitleKind.bestPlayer) lines.add(l10n.titleBestPlayer(auto.value));
      if (auto.kind == AthleteTitleKind.topScorer) lines.add(l10n.titleGoals(auto.value));
      if (auto.kind == AthleteTitleKind.topAssists) lines.add(l10n.titleAssists(auto.value));
      lines.add([l10n.titleSeason(auto.season), if (auto.team.isNotEmpty) auto.team].join(' · '));
    } else {
      final placement = declared?.placement ?? DeclaredPlacement.other;
      style = TrophyStyle.ofPlacement(placement);
      name = placementLabel(l10n, placement);
      competition = declared?.title ?? '';
      logoUrl = '';
      final detail = [declared?.competition.trim() ?? '', if ((declared?.year ?? 0) > 0) '${declared!.year}']
          .where((s) => s.isNotEmpty)
          .join(' · ');
      if (detail.isNotEmpty) lines.add(detail);
    }

    return ArenaCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Medal(style: style),
              const SizedBox(width: AppSizes.s6),
              Expanded(
                child: Align(
                  alignment: Alignment.topRight,
                  child:
                      logoUrl.isNotEmpty ? TeamCrest(imageUrl: logoUrl, size: AppSizes.s28) : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s10),
          Text(
            name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(color: style.dark).copyWith(fontSize: AppSizes.s12, letterSpacing: 0.8),
          ),
          if (competition.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s2),
            Text(
              competition,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
            ),
          ],
          for (final line in lines)
            Text(
              line,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
            ),
          if (declared != null) ...[
            const SizedBox(height: AppSizes.s8),
            const _DeclaredBadge(),
          ],
          if (auto != null && onShare != null) ...[
            const Spacer(),
            const SizedBox(height: AppSizes.s10),
            _SharePill(
              key: ValueKey('title-share-${auto.kind.name}-${auto.championshipId}-${auto.season}'),
              style: style,
              label: l10n.titleShare,
              onTap: onShare!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Pílula "Compartilhar" no pé do cartão, na cor do metal do título.
class _SharePill extends StatelessWidget {
  final TrophyStyle style;
  final String label;
  final VoidCallback onTap;

  const _SharePill({super.key, required this.style, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: style.light.withValues(alpha: 0.22),
      shape: StadiumBorder(side: BorderSide(color: style.dark.withValues(alpha: 0.45))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.ios_share_rounded, size: AppSizes.s16, color: style.dark),
              const SizedBox(width: AppSizes.s6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: style.dark).copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  final TrophyStyle style;

  const _Medal({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.s44,
      height: AppSizes.s44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.light, style.dark],
        ),
        boxShadow: [BoxShadow(color: style.dark.withValues(alpha: 0.35), blurRadius: AppSizes.s8)],
      ),
      child: Icon(style.icon, color: AppColors.white, size: AppSizes.s24),
    );
  }
}

class _DeclaredBadge extends StatelessWidget {
  const _DeclaredBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.s12),
        border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
      ),
      child: Text(
        AppLocalizations.of(context).titleDeclared,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s10),
      ),
    );
  }
}
