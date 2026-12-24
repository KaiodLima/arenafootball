import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';

/// Resultado de um jogo recente do time (do ponto de vista dele).
enum FormOutcome { win, draw, loss }

/// Um dos últimos jogos do time na liga ("Latest results" da página do jogo).
class FormResult extends Equatable {
  final FormOutcome outcome;
  final String opponent;

  /// Placar como no site, mandante primeiro ("1:0").
  final String score;

  /// O time jogou em casa.
  final bool home;

  /// Data como no site ("19 Dec"); vazia quando não veio.
  final String date;

  const FormResult({
    required this.outcome,
    required this.opponent,
    required this.score,
    required this.home,
    this.date = '',
  });

  @override
  List<Object?> get props => [outcome, opponent, score, home, date];
}

/// Números do time na temporada da liga.
class TeamStats extends Equatable {
  /// Posição na tabela (0 = desconhecida).
  final int rank;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final double pointsPerGame;

  /// Jogos em que os dois times marcaram.
  final int bothScored;

  const TeamStats({
    this.rank = 0,
    this.played = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
    this.pointsPerGame = 0,
    this.bothScored = 0,
  });

  double _rate(int value) => played == 0 ? 0 : value / played;

  /// Fração de vitórias (0 a 1).
  double get winRate => _rate(wins);

  /// Fração dos jogos com os dois marcando (0 a 1).
  double get bothScoredRate => _rate(bothScored);

  double get goalsForAvg => _rate(goalsFor);
  double get goalsAgainstAvg => _rate(goalsAgainst);

  @override
  List<Object?> get props => [rank, played, wins, draws, losses, goalsFor, goalsAgainst, pointsPerGame, bothScored];
}

/// O que a página do jogo traz: gols, forma recente e números dos dois times.
/// Cada parte pode faltar (jogo futuro, liga sem estatísticas).
class MatchDetails extends Equatable {
  final List<GoalEvent> goals;
  final List<FormResult> homeForm;
  final List<FormResult> awayForm;
  final TeamStats? homeStats;
  final TeamStats? awayStats;

  const MatchDetails({
    this.goals = const [],
    this.homeForm = const [],
    this.awayForm = const [],
    this.homeStats,
    this.awayStats,
  });

  bool get hasForm => homeForm.isNotEmpty || awayForm.isNotEmpty;
  bool get hasStats => homeStats != null && awayStats != null;

  @override
  List<Object?> get props => [goals, homeForm, awayForm, homeStats, awayStats];
}
