import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';

/// Abas do ranking do Desafio de Falta.
enum FreeKickRankingScope { week, all }

/// Semana do ranking: de segunda 0h a domingo 23h59 de Brasília (UTC-3).
abstract final class FreeKickWeek {
  static const Duration _brasilia = Duration(hours: -3);
  static const Duration length = Duration(days: 7);

  /// Início (segunda 0h de Brasília) da semana de [now], em UTC.
  static DateTime startOf(DateTime now) {
    final local = now.toUtc().add(_brasilia);
    final day = DateTime.utc(local.year, local.month, local.day);
    final monday = day.subtract(Duration(days: day.weekday - DateTime.monday));
    return monday.subtract(_brasilia);
  }

  /// Quanto falta para a semana de [now] zerar.
  static Duration leftOf(DateTime now) => startOf(now).add(length).difference(now.toUtc());
}

/// Teto de pontos por gol: todos os bônus no multiplicador máximo. As regras
/// do Firestore recusam pontuação acima de gols × isso.
abstract final class FreeKickRankingLimits {
  static int get maxPointsPerGoal {
    final bonuses = FreeKickBonus.values.fold<int>(0, (sum, b) => sum + b.points);
    return ((FreeKickCareer.basePoints + bonuses) * FreeKickCareer.maxMultiplier).round();
  }

  static const int maxGoals = 500;
  static const int maxLevel = 99;
  static const int nameMaxLength = 40;
}

/// Linha do ranking (de uma aba).
class FreeKickRankingEntry extends Equatable {
  final String uid;
  final String name;
  final String photoUrl;
  final String regionId;
  final int points;
  final int level;

  /// Quando chegou nessa pontuação (desempate: quem chegou antes).
  final DateTime? at;

  const FreeKickRankingEntry({
    required this.uid,
    required this.name,
    this.photoUrl = '',
    this.regionId = '',
    required this.points,
    this.level = 1,
    this.at,
  });

  /// Maior pontuação primeiro; empate, quem chegou antes; depois o nome.
  static int compare(FreeKickRankingEntry a, FreeKickRankingEntry b) {
    final byPoints = b.points.compareTo(a.points);
    if (byPoints != 0) return byPoints;
    final aAt = a.at?.millisecondsSinceEpoch ?? 0;
    final bAt = b.at?.millisecondsSinceEpoch ?? 0;
    if (aAt != bAt) return aAt.compareTo(bAt);
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  @override
  List<Object?> get props => [uid, name, photoUrl, regionId, points, level, at];
}

/// Posição de cada linha (já ordenada): mesma pontuação = mesma posição.
List<int> freeKickRankingPositions(List<FreeKickRankingEntry> sorted) {
  final positions = <int>[];
  for (var i = 0; i < sorted.length; i++) {
    positions.add(i > 0 && sorted[i].points == sorted[i - 1].points ? positions[i - 1] : i + 1);
  }
  return positions;
}

/// O que a conta tem gravado no ranking (nulo = ainda não entrou).
class FreeKickRankingRecord extends Equatable {
  final int best;
  final int bestGoals;
  final int bestLevel;
  final DateTime? bestAt;
  final DateTime? weekStart;
  final int weekBest;
  final int weekGoals;
  final int weekLevel;
  final DateTime? weekBestAt;

  const FreeKickRankingRecord({
    this.best = 0,
    this.bestGoals = 0,
    this.bestLevel = 1,
    this.bestAt,
    this.weekStart,
    this.weekBest = 0,
    this.weekGoals = 0,
    this.weekLevel = 1,
    this.weekBestAt,
  });

  /// Pontos da semana de [now] (outra semana = 0).
  int weekPointsAt(DateTime now) =>
      weekStart != null && weekStart!.isAtSameMomentAs(FreeKickWeek.startOf(now)) ? weekBest : 0;

  @override
  List<Object?> get props =>
      [best, bestGoals, bestLevel, bestAt, weekStart, weekBest, weekGoals, weekLevel, weekBestAt];
}

/// Uma partida terminada, para o ranking.
class FreeKickRun {
  final int score;

  /// Gols feitos nesta partida (sem os da fase inicial do ponto salvo).
  final int goals;
  final int level;

  const FreeKickRun({required this.score, required this.goals, required this.level});

  /// Dentro do teto das regras (pontos ≤ gols × máximo por gol).
  bool get plausible =>
      score > 0 &&
      goals > 0 &&
      goals <= FreeKickRankingLimits.maxGoals &&
      score <= goals * FreeKickRankingLimits.maxPointsPerGoal;
}

/// O registro novo depois da partida, ou nulo se ela não melhora nada.
abstract final class FreeKickRankingUpdate {
  static FreeKickRankingRecord? of(FreeKickRankingRecord? previous, FreeKickRun run, DateTime now) {
    if (!run.plausible) return null;
    final prev = previous ?? const FreeKickRankingRecord();
    final week = FreeKickWeek.startOf(now);
    final level = run.level.clamp(1, FreeKickRankingLimits.maxLevel);
    final sameWeek = prev.weekStart != null && prev.weekStart!.isAtSameMomentAs(week);
    final betterAll = run.score > prev.best;
    final betterWeek = !sameWeek || run.score > prev.weekBest;
    if (!betterAll && !betterWeek) return null;
    return FreeKickRankingRecord(
      best: betterAll ? run.score : prev.best,
      bestGoals: betterAll ? run.goals : prev.bestGoals,
      bestLevel: betterAll ? level : prev.bestLevel,
      bestAt: betterAll ? now : prev.bestAt,
      weekStart: week,
      weekBest: betterWeek ? run.score : prev.weekBest,
      weekGoals: betterWeek ? run.goals : prev.weekGoals,
      weekLevel: betterWeek ? level : prev.weekLevel,
      weekBestAt: betterWeek ? now : prev.weekBestAt,
    );
  }
}

/// Uma aba do ranking carregada: o top e a linha/posição da conta.
class FreeKickRankingBoard extends Equatable {
  final List<FreeKickRankingEntry> top;
  final FreeKickRankingEntry? mine;
  final int? myPosition;

  const FreeKickRankingBoard({this.top = const [], this.mine, this.myPosition});

  static const empty = FreeKickRankingBoard();

  /// Quem a conta persegue (logo acima dela) e quantos pontos faltam.
  (FreeKickRankingEntry, int)? chased(String uid) {
    final me = mine;
    if (me == null) return null;
    final sorted = [...top]..sort(FreeKickRankingEntry.compare);
    FreeKickRankingEntry? above;
    for (final e in sorted) {
      if (e.uid == uid) break;
      if (e.points > me.points) above = e;
    }
    if (above == null) return null;
    return (above, above.points - me.points + 1);
  }

  @override
  List<Object?> get props => [top, mine, myPosition];
}
