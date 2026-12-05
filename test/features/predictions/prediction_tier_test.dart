import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/predictions/data/dtos/prediction_dto.dart';
import 'package:arena_soccer/features/predictions/domain/prediction_hub.dart';
import 'package:arena_soccer/features/predictions/domain/prediction_rules.dart';
import 'package:arena_soccer/features/predictions/presentation/widgets/hub_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

PredictionTier _tier(int predictedHome, int predictedAway, {int home = 2, int away = 1}) =>
    predictionTier(predictedHome: predictedHome, predictedAway: predictedAway, home: home, away: away);

const _match = MatchDTO(id: 'm1', homeTeam: 'Casa', awayTeam: 'Fora', homeGoals: 2, awayGoals: 1);

void main() {
  test('faixas contra 2×1 (só a maior, como as functions)', () {
    expect(_tier(2, 1), PredictionTier.exact);
    expect(_tier(3, 2), PredictionTier.winnerAndDiff);
    expect(_tier(2, 0), PredictionTier.winnerAndGoals);
    expect(_tier(3, 1), PredictionTier.winnerAndGoals);
    expect(_tier(4, 2), PredictionTier.winner);
    expect(_tier(1, 1), PredictionTier.oneTeam);
    expect(_tier(0, 1), PredictionTier.oneTeam);
    expect(_tier(0, 2), PredictionTier.miss);
    // Empate com outro empate = saldo; empate contra 1×2 acerta só um time.
    expect(_tier(1, 1, home: 2, away: 2), PredictionTier.winnerAndDiff);
    expect(_tier(1, 1, home: 1, away: 2), PredictionTier.oneTeam);
  });

  test('pontos da faixa pelas regras (padrão e editadas)', () {
    const rules = PredictionRules.defaults;
    expect(PredictionTier.values.map(rules.pointsFor), [10, 7, 5, 3, 1, 0]);
    const custom = PredictionRules(exact: 15, winnerAndDiff: 8, winnerAndGoals: 6, winner: 4, oneTeam: 2);
    expect(custom.pointsFor(PredictionTier.winnerAndGoals), 6);
  });

  test('tierOf: sem apuração nulo, fora do prazo/sem pontos = errou, senão pela comparação', () {
    expect(PredictionHub.tierOf(const PredictionDTO(uid: 'u', home: 2, away: 0), _match), isNull);
    expect(
        PredictionHub.tierOf(
            const PredictionDTO(uid: 'u', home: 2, away: 1, points: 10, exact: true, valid: true), _match),
        PredictionTier.exact);
    expect(PredictionHub.tierOf(const PredictionDTO(uid: 'u', home: 2, away: 0, points: 5, valid: true), _match),
        PredictionTier.winnerAndGoals);
    expect(PredictionHub.tierOf(const PredictionDTO(uid: 'u', home: 2, away: 0, points: 0, valid: false), _match),
        PredictionTier.miss);
    // Regra antiga congelada: "gols de um time" valeu 0.
    expect(PredictionHub.tierOf(const PredictionDTO(uid: 'u', home: 1, away: 1, points: 0, valid: true), _match),
        PredictionTier.miss);
  });

  testWidgets('último palpite: "+N" com o motivo da faixa', (tester) async {
    Future<void> pump(PredictionDTO prediction) => tester.pumpWidget(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(
            body: HubRecentPick(match: _match, teams: TeamDirectory(const []), prediction: prediction, onTap: () {}),
          ),
        ));
    await pump(const PredictionDTO(uid: 'u', home: 2, away: 0, points: 5, valid: true));
    expect(find.text('+5 Vencedor + gols'), findsOneWidget);
    await pump(const PredictionDTO(uid: 'u', home: 4, away: 2, points: 3, valid: true));
    expect(find.text('+3 Vencedor'), findsOneWidget);
    await pump(const PredictionDTO(uid: 'u', home: 1, away: 1, points: 1, valid: true));
    expect(find.text('+1 Gols de um time'), findsOneWidget);
    await pump(const PredictionDTO(uid: 'u', home: 3, away: 2, points: 7, valid: true));
    expect(find.text('+7 Saldo'), findsOneWidget);
  });
}
