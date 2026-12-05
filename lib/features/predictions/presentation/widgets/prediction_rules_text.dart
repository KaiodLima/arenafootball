import 'package:arena_soccer/features/predictions/domain/prediction_rules.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// "Placar exato: 10 pts · vencedor e saldo: 7 · vencedor e gols de um time: 5
/// · vencedor: 3 · gols de um time: 1" pelas [rules].
String predictionRulesText(AppLocalizations l10n, PredictionRules rules) =>
    l10n.predictionRules(rules.exact, rules.winnerAndDiff, rules.winnerAndGoals, rules.winner, rules.oneTeam);

/// Rótulo curto da faixa ("Exato", "Saldo"...) para o "+N" do palpite; nulo
/// quando não pontuou.
String? predictionTierChip(AppLocalizations l10n, PredictionTier tier) => switch (tier) {
      PredictionTier.exact => l10n.predictionHubExactChip,
      PredictionTier.winnerAndDiff => l10n.predictionHubWinnerDiffChip,
      PredictionTier.winnerAndGoals => l10n.predictionHubWinnerGoalsChip,
      PredictionTier.winner => l10n.predictionHubWinnerChip,
      PredictionTier.oneTeam => l10n.predictionHubOneTeamChip,
      PredictionTier.miss => null,
    };

/// Frase do motivo dos pontos ("Acertou o vencedor!") na seção "Palpite".
String predictionTierMessage(AppLocalizations l10n, PredictionTier tier) => switch (tier) {
      PredictionTier.exact => l10n.predictionExact,
      PredictionTier.winnerAndDiff => l10n.predictionTierWinnerDiff,
      PredictionTier.winnerAndGoals => l10n.predictionTierWinnerGoals,
      PredictionTier.winner => l10n.predictionTierWinner,
      PredictionTier.oneTeam => l10n.predictionTierOneTeam,
      PredictionTier.miss => l10n.predictionMiss,
    };
