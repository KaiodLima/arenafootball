import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_power_up.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';

/// Bônus do gol.
enum FreeKickBonus {
  target(150),
  corner(50),
  curve(50),
  noChance(100);

  final int points;

  const FreeKickBonus(this.points);
}

/// Resultado pontuado de uma cobrança.
class FreeKickKickResult {
  final FreeKickOutcome outcome;
  final int points;
  final List<FreeKickBonus> bonuses;

  /// Multiplicador da sequência aplicado (1, 1,5, 2...).
  final double multiplier;

  /// Bateu na trave e entrou.
  final bool woodworkGoal;

  /// Subiu de fase com este gol.
  final bool levelUp;

  /// Gol no alvo com o coração: uma vida inteira de volta.
  final bool lifeRecovered;

  /// Gol no alvo com o raio: ganhou o poder "Sem barreira".
  final bool powerEarned;

  /// Subiu para uma faixa nova: o cenário que entra (nulo = o mesmo).
  final FreeKickVenue? newVenue;

  const FreeKickKickResult({
    required this.outcome,
    this.points = 0,
    this.bonuses = const [],
    this.multiplier = 1,
    this.woodworkGoal = false,
    this.levelUp = false,
    this.lifeRecovered = false,
    this.powerEarned = false,
    this.newVenue,
  });

  bool get isGoal => outcome.isGoal;
  bool get targetHit => bonuses.contains(FreeKickBonus.target);
}

/// Carreira: pontos, vidas (em meias), sequência de gols e fase. Imutável.
class FreeKickCareer {
  final int score;

  /// Vidas em meias (6 = 3 corações).
  final int halfLives;
  final int goals;
  final int kicks;
  final int streak;
  final int bestStreak;

  /// Vida extra do vídeo assistido antes do 1º chute (um coração a mais).
  final bool bonusLife;

  /// Já usou a segunda chance (o vídeo do fim de jogo) nesta partida.
  final bool continued;

  /// O admin pulou fase ("Fase +1"): partida de teste, não grava recorde.
  final bool skipped;

  /// Gols com que a partida começa (a fase do ponto salvo): não contam como
  /// gols feitos.
  final int startGoals;

  /// Poderes "Sem barreira" guardados (0 a 2).
  final int powers;

  const FreeKickCareer({
    this.score = 0,
    this.halfLives = maxHalfLives,
    this.goals = 0,
    this.kicks = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.bonusLife = false,
    this.continued = false,
    this.skipped = false,
    this.startGoals = 0,
    this.powers = 0,
  });

  /// Partida que começa na fase [level] (ponto salvo): 0 pontos e 3 vidas.
  factory FreeKickCareer.startAt(int level) {
    final goals = (level < 1 ? 0 : level - 1) * goalsPerLevel;
    return FreeKickCareer(goals: goals, startGoals: goals);
  }

  /// Gols feitos nesta partida.
  int get scored => goals - startGoals;

  static const int maxHalfLives = 6;
  static const int goalsPerLevel = 3;
  static const int basePoints = 100;

  /// Multiplicador da sequência: +0,5 por gol seguido, até [maxStreakSteps].
  static const int maxStreakSteps = 4;
  static const double maxMultiplier = 1 + 0.5 * maxStreakSteps;

  /// Teto de vidas (em meias) desta partida: +1 coração com a vida extra.
  int get maxHalfLivesNow => maxHalfLives + (bonusLife ? 2 : 0);

  /// Pode ganhar a vida extra do vídeo: antes do 1º chute e uma vez.
  bool get canGetExtraLife => kicks == 0 && !bonusLife;

  /// Começa com um coração a mais (o vídeo assistido até o fim).
  FreeKickCareer withExtraLife() {
    if (!canGetExtraLife) return this;
    return FreeKickCareer(
      score: score,
      halfLives: halfLives + 2,
      goals: goals,
      kicks: kicks,
      streak: streak,
      bestStreak: bestStreak,
      bonusLife: true,
      continued: continued,
      skipped: skipped,
      startGoals: startGoals,
      powers: powers,
    );
  }

  /// Pode continuar com o vídeo do fim de jogo: sem vidas e uma vez só.
  bool get canContinue => over && !continued;

  /// Segunda chance: a mesma partida (pontos, gols e fase) com 3 corações e a
  /// sequência zerada. A vida extra do começo não volta.
  FreeKickCareer continueRun() {
    if (!canContinue) return this;
    return FreeKickCareer(
      score: score,
      goals: goals,
      kicks: kicks,
      bestStreak: bestStreak,
      continued: true,
      skipped: skipped,
      startGoals: startGoals,
      powers: powers,
    );
  }

  /// "Fase +1" do admin: vai para a próxima fase (a fase vem dos gols);
  /// pontos, vidas e sequência ficam.
  FreeKickCareer skipLevel() => FreeKickCareer(
        score: score,
        halfLives: halfLives,
        goals: level * goalsPerLevel,
        kicks: kicks,
        streak: streak,
        bestStreak: bestStreak,
        bonusLife: bonusLife,
        continued: continued,
        skipped: true,
        startGoals: startGoals,
        powers: powers,
      );

  /// Gasta um poder "Sem barreira".
  FreeKickCareer usePower() => powers <= 0
      ? this
      : FreeKickCareer(
          score: score,
          halfLives: halfLives,
          goals: goals,
          kicks: kicks,
          streak: streak,
          bestStreak: bestStreak,
          bonusLife: bonusLife,
          continued: continued,
          skipped: skipped,
          startGoals: startGoals,
          powers: powers - 1,
        );

  /// Fase pelos gols (sobe a cada 3).
  int get level => 1 + goals ~/ goalsPerLevel;

  bool get over => halfLives <= 0;

  /// Multiplicador do próximo gol: ×1, ×1,5, ×2... até ×3.
  double get multiplier => 1 + 0.5 * math.min(streak, maxStreakSteps);

  /// Pontua a cobrança e devolve a carreira nova com o resultado.
  (FreeKickCareer, FreeKickKickResult) apply(FreeKickOutcome outcome,
      {FreeKickGoalInfo? goal, bool strongCurve = false, bool heart = false, bool powerUp = false}) {
    if (!outcome.isGoal || goal == null) {
      final next = FreeKickCareer(
        score: score,
        halfLives: math.max(0, halfLives - 2),
        goals: goals,
        kicks: kicks + 1,
        streak: 0,
        bestStreak: bestStreak,
        bonusLife: bonusLife,
        continued: continued,
        skipped: skipped,
        startGoals: startGoals,
        powers: powers,
      );
      return (next, FreeKickKickResult(outcome: outcome));
    }
    final bonuses = [
      if (goal.target) FreeKickBonus.target,
      if (goal.corner) FreeKickBonus.corner,
      if (strongCurve) FreeKickBonus.curve,
      if (goal.noChance) FreeKickBonus.noChance,
    ];
    final raw = basePoints + bonuses.fold<int>(0, (sum, b) => sum + b.points);
    final mult = multiplier;
    final points = (raw * mult).round();
    final nextStreak = streak + 1;
    // Alvo: meia vida; com o coração dentro, uma inteira.
    final regained = goal.target ? (heart ? 2 : 1) : 0;
    final recovered = goal.target && heart && halfLives < maxHalfLivesNow;
    final earned = goal.target && powerUp && powers < FreeKickPowerUp.maxPowers;
    final next = FreeKickCareer(
      score: score + points,
      halfLives: math.min(maxHalfLivesNow, halfLives + regained),
      goals: goals + 1,
      kicks: kicks + 1,
      streak: nextStreak,
      bestStreak: math.max(bestStreak, nextStreak),
      bonusLife: bonusLife,
      continued: continued,
      skipped: skipped,
      startGoals: startGoals,
      powers: earned ? powers + 1 : powers,
    );
    return (
      next,
      FreeKickKickResult(
        outcome: outcome,
        points: points,
        bonuses: bonuses,
        multiplier: mult,
        woodworkGoal: goal.woodwork,
        levelUp: next.level > level,
        lifeRecovered: recovered,
        powerEarned: earned,
        newVenue: FreeKickVenue.forLevel(next.level) != FreeKickVenue.forLevel(level)
            ? FreeKickVenue.forLevel(next.level)
            : null,
      ),
    );
  }
}
