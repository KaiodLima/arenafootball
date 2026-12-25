import 'dart:convert';
import 'dart:math' as math;

/// Recorde e números do Desafio de Falta, guardados no aparelho (por conta).
class FreeKickStats {
  final int best;
  final int bestLevel;
  final int goals;
  final int games;
  final int bestStreak;

  const FreeKickStats({this.best = 0, this.bestLevel = 0, this.goals = 0, this.games = 0, this.bestStreak = 0});

  static const empty = FreeKickStats();

  bool get played => games > 0;

  /// Soma uma partida; o segundo valor diz se bateu o recorde.
  (FreeKickStats, bool) withRun({required int score, required int level, required int goals, required int streak}) {
    final record = score > best;
    return (
      FreeKickStats(
        best: math.max(best, score),
        bestLevel: math.max(bestLevel, level),
        goals: this.goals + goals,
        games: games + 1,
        bestStreak: math.max(bestStreak, streak),
      ),
      record && score > 0,
    );
  }

  String toJson() =>
      jsonEncode({'best': best, 'bestLevel': bestLevel, 'goals': goals, 'games': games, 'bestStreak': bestStreak});

  static FreeKickStats fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return empty;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      int read(String key) => (map[key] as num?)?.toInt() ?? 0;
      return FreeKickStats(
        best: read('best'),
        bestLevel: read('bestLevel'),
        goals: read('goals'),
        games: read('games'),
        bestStreak: read('bestStreak'),
      );
    } catch (_) {
      return empty;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FreeKickStats &&
      other.best == best &&
      other.bestLevel == bestLevel &&
      other.goals == goals &&
      other.games == games &&
      other.bestStreak == bestStreak;

  @override
  int get hashCode => Object.hash(best, bestLevel, goals, games, bestStreak);
}
