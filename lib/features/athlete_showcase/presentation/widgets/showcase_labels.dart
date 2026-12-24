import 'package:flutter/material.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

String footLabel(AppLocalizations l10n, DominantFoot foot) => switch (foot) {
      DominantFoot.right => l10n.showcaseFootRight,
      DominantFoot.left => l10n.showcaseFootLeft,
      DominantFoot.both => l10n.showcaseFootBoth,
    };

/// "1,78 m" (pt) / "1.78 m" (en).
String heightLabel(AppLocalizations l10n, int centimeters, {required bool portuguese}) {
  final meters = (centimeters / 100).toStringAsFixed(2);
  return l10n.showcaseHeightValue(portuguese ? meters.replaceAll('.', ',') : meters);
}

String placementLabel(AppLocalizations l10n, DeclaredPlacement placement) => switch (placement) {
      DeclaredPlacement.champion => l10n.titleChampion,
      DeclaredPlacement.runnerUp => l10n.titleRunnerUp,
      DeclaredPlacement.third => l10n.titleThird,
      DeclaredPlacement.topScorer => l10n.titleTopScorer,
      DeclaredPlacement.bestPlayer => l10n.titleBestPlayerLabel,
      DeclaredPlacement.other => l10n.titleOther,
    };

String titleKindLabel(AppLocalizations l10n, AthleteTitleKind kind) => switch (kind) {
      AthleteTitleKind.champion => l10n.titleChampion,
      AthleteTitleKind.runnerUp => l10n.titleRunnerUp,
      AthleteTitleKind.topScorer => l10n.titleTopScorer,
      AthleteTitleKind.topAssists => l10n.titleTopAssists,
      AthleteTitleKind.bestPlayer => l10n.titleBestPlayerLabel,
    };

/// Medalha da estante: ícone e as duas cores do metal (claro → escuro).
class TrophyStyle {
  final IconData icon;
  final Color light;
  final Color dark;

  const TrophyStyle(this.icon, this.light, this.dark);

  static const TrophyStyle gold =
      TrophyStyle(Icons.emoji_events_rounded, AppColors.medalGoldLight, AppColors.medalGoldDark);
  static const TrophyStyle silver =
      TrophyStyle(Icons.emoji_events_rounded, AppColors.medalSilverLight, AppColors.medalSilverDark);
  static const TrophyStyle bronze =
      TrophyStyle(Icons.emoji_events_rounded, AppColors.medalBronzeLight, AppColors.medalBronzeDark);
  static const TrophyStyle boot =
      TrophyStyle(Icons.sports_soccer_rounded, AppColors.medalGoldLight, AppColors.medalGoldDark);
  static const TrophyStyle assist = TrophyStyle(Icons.assistant_rounded, AppColors.primary, AppColors.primaryDark);
  static const TrophyStyle star = TrophyStyle(Icons.star_rounded, AppColors.medalGoldLight, AppColors.medalGoldDark);
  static const TrophyStyle other =
      TrophyStyle(Icons.workspace_premium_rounded, AppColors.primary, AppColors.primaryDark);

  static TrophyStyle ofKind(AthleteTitleKind kind) => switch (kind) {
        AthleteTitleKind.champion => gold,
        AthleteTitleKind.runnerUp => silver,
        AthleteTitleKind.topScorer => boot,
        AthleteTitleKind.topAssists => assist,
        AthleteTitleKind.bestPlayer => star,
      };

  static TrophyStyle ofPlacement(DeclaredPlacement placement) => switch (placement) {
        DeclaredPlacement.champion => gold,
        DeclaredPlacement.runnerUp => silver,
        DeclaredPlacement.third => bronze,
        DeclaredPlacement.topScorer => boot,
        DeclaredPlacement.bestPlayer => star,
        DeclaredPlacement.other => other,
      };
}
