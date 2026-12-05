import 'package:equatable/equatable.dart';

/// Pontos do bolão (editáveis pelo admin em `config/bolao`), da maior faixa
/// para a menor: placar exato, vencedor + saldo (ou empate com outro placar),
/// vencedor + os gols de um dos times, só o vencedor e só os gols de um time
/// (sem acertar o vencedor). Vale só a maior faixa, sem somar. Mesmas regras do
/// `predictionRules` das functions (`functions/src/predictions.ts`): inteiros de
/// 0 a 50, exato ≥ saldo ≥ vencedor + gols ≥ vencedor ≥ gols de um time;
/// inválido = padrões.
class PredictionRules extends Equatable {
  final int exact;
  final int winnerAndDiff;
  final int winnerAndGoals;
  final int winner;
  final int oneTeam;

  static const int maxValue = 50;

  const PredictionRules({
    this.exact = 10,
    this.winnerAndDiff = 7,
    this.winnerAndGoals = 5,
    this.winner = 3,
    this.oneTeam = 1,
  });

  static const defaults = PredictionRules();

  bool get isValid =>
      oneTeam >= 0 &&
      exact <= maxValue &&
      exact >= winnerAndDiff &&
      winnerAndDiff >= winnerAndGoals &&
      winnerAndGoals >= winner &&
      winner >= oneTeam;

  factory PredictionRules.fromMap(Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    int pick(String field, int fallback) {
      final value = map[field];
      return value is int && value >= 0 && value <= maxValue ? value : fallback;
    }

    final rules = PredictionRules(
      exact: pick('exato', defaults.exact),
      winnerAndDiff: pick('vencedorSaldo', defaults.winnerAndDiff),
      winnerAndGoals: pick('vencedorGols', defaults.winnerAndGoals),
      winner: pick('vencedor', defaults.winner),
      oneTeam: pick('umTime', defaults.oneTeam),
    );
    return rules.isValid ? rules : defaults;
  }

  Map<String, dynamic> toMap() => {
        'exato': exact,
        'vencedorSaldo': winnerAndDiff,
        'vencedorGols': winnerAndGoals,
        'vencedor': winner,
        'umTime': oneTeam,
      };

  PredictionRules copyWith({int? exact, int? winnerAndDiff, int? winnerAndGoals, int? winner, int? oneTeam}) =>
      PredictionRules(
        exact: (exact ?? this.exact).clamp(0, maxValue),
        winnerAndDiff: (winnerAndDiff ?? this.winnerAndDiff).clamp(0, maxValue),
        winnerAndGoals: (winnerAndGoals ?? this.winnerAndGoals).clamp(0, maxValue),
        winner: (winner ?? this.winner).clamp(0, maxValue),
        oneTeam: (oneTeam ?? this.oneTeam).clamp(0, maxValue),
      );

  /// Pontos da [tier] por estas regras.
  int pointsFor(PredictionTier tier) => switch (tier) {
        PredictionTier.exact => exact,
        PredictionTier.winnerAndDiff => winnerAndDiff,
        PredictionTier.winnerAndGoals => winnerAndGoals,
        PredictionTier.winner => winner,
        PredictionTier.oneTeam => oneTeam,
        PredictionTier.miss => 0,
      };

  @override
  List<Object?> get props => [exact, winnerAndDiff, winnerAndGoals, winner, oneTeam];
}

/// Faixa de um palpite (a maior que ele acertou).
enum PredictionTier { exact, winnerAndDiff, winnerAndGoals, winner, oneTeam, miss }

/// Faixa do palpite ([predictedHome] × [predictedAway]) contra o placar real
/// ([home] × [away]), como o `predictionPoints` das functions: o motivo dos
/// pontos vem da comparação, não do número (vale com as regras editadas).
PredictionTier predictionTier({
  required int predictedHome,
  required int predictedAway,
  required int home,
  required int away,
}) {
  if (predictedHome == home && predictedAway == away) return PredictionTier.exact;
  final predictedDiff = predictedHome - predictedAway;
  final resultDiff = home - away;
  final oneTeamGoals = predictedHome == home || predictedAway == away;
  if (predictedDiff.sign != resultDiff.sign) return oneTeamGoals ? PredictionTier.oneTeam : PredictionTier.miss;
  if (predictedDiff == resultDiff) return PredictionTier.winnerAndDiff;
  return oneTeamGoals ? PredictionTier.winnerAndGoals : PredictionTier.winner;
}
