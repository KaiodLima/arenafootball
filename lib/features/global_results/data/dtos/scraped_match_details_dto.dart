import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';

/// Um dos últimos jogos do time ("Latest results" da página do jogo).
class ScrapedFormDTO extends Equatable {
  /// "w", "d" ou "l" (classe `win-row`/`draw-row`/`loss-row`).
  final String outcome;
  final String opponent;
  final String score;
  final bool home;
  final String date;

  const ScrapedFormDTO({
    required this.outcome,
    required this.opponent,
    required this.score,
    required this.home,
    this.date = '',
  });

  factory ScrapedFormDTO.fromCache(Map<String, dynamic> json) => ScrapedFormDTO(
        outcome: json['outcome']?.toString() ?? '',
        opponent: json['opponent']?.toString() ?? '',
        score: json['score']?.toString() ?? '',
        home: json['home'] == true,
        date: json['date']?.toString() ?? '',
      );

  Map<String, dynamic> toCache() => {
        'outcome': outcome,
        'opponent': opponent,
        'score': score,
        'home': home,
        'date': date,
      };

  FormResult toEntity() => FormResult(
        outcome: switch (outcome) {
          'w' => FormOutcome.win,
          'l' => FormOutcome.loss,
          _ => FormOutcome.draw,
        },
        opponent: opponent,
        score: score,
        home: home,
        date: date,
      );

  @override
  List<Object?> get props => [outcome, opponent, score, home, date];
}

/// Números do time na liga (`window.__matchTeamStatsHome/Away` da página).
class ScrapedTeamStatsDTO extends Equatable {
  final int rank;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final double pointsPerGame;
  final int bothScored;

  const ScrapedTeamStatsDTO({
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

  static int _int(Object? value) => value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;
  static double _double(Object? value) => value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  /// Do JSON do site (`gp`, `w`, `d`, `l`, `gf`, `ga`, `ppg` em texto, `bts`,
  /// `rank`) ou do cache (mesmas chaves). Sem jogos = nulo.
  static ScrapedTeamStatsDTO? fromJson(Map<String, dynamic> json) {
    final stats = ScrapedTeamStatsDTO(
      rank: _int(json['rank']),
      played: _int(json['gp']),
      wins: _int(json['w']),
      draws: _int(json['d']),
      losses: _int(json['l']),
      goalsFor: _int(json['gf']),
      goalsAgainst: _int(json['ga']),
      pointsPerGame: _double(json['ppg']),
      bothScored: _int(json['bts']),
    );
    return stats.played > 0 ? stats : null;
  }

  Map<String, dynamic> toCache() => {
        'rank': rank,
        'gp': played,
        'w': wins,
        'd': draws,
        'l': losses,
        'gf': goalsFor,
        'ga': goalsAgainst,
        'ppg': pointsPerGame,
        'bts': bothScored,
      };

  TeamStats toEntity() => TeamStats(
        rank: rank,
        played: played,
        wins: wins,
        draws: draws,
        losses: losses,
        goalsFor: goalsFor,
        goalsAgainst: goalsAgainst,
        pointsPerGame: pointsPerGame,
        bothScored: bothScored,
      );

  @override
  List<Object?> get props => [rank, played, wins, draws, losses, goalsFor, goalsAgainst, pointsPerGame, bothScored];
}

/// O que a página do jogo traz, cru (o que vai para o cache local).
class ScrapedMatchDetailsDTO extends Equatable {
  final List<ScrapedGoalDTO> goals;
  final List<ScrapedFormDTO> homeForm;
  final List<ScrapedFormDTO> awayForm;
  final ScrapedTeamStatsDTO? homeStats;
  final ScrapedTeamStatsDTO? awayStats;

  const ScrapedMatchDetailsDTO({
    this.goals = const [],
    this.homeForm = const [],
    this.awayForm = const [],
    this.homeStats,
    this.awayStats,
  });

  static List<Map<String, dynamic>> _maps(Object? value) =>
      [for (final item in value is List ? value : const []) Map<String, dynamic>.from(item as Map)];

  factory ScrapedMatchDetailsDTO.fromCache(Map<String, dynamic> json) => ScrapedMatchDetailsDTO(
        goals: [for (final item in _maps(json['goals'])) ScrapedGoalDTO.fromCache(item)],
        homeForm: [for (final item in _maps(json['homeForm'])) ScrapedFormDTO.fromCache(item)],
        awayForm: [for (final item in _maps(json['awayForm'])) ScrapedFormDTO.fromCache(item)],
        homeStats: json['homeStats'] is Map
            ? ScrapedTeamStatsDTO.fromJson(Map<String, dynamic>.from(json['homeStats'] as Map))
            : null,
        awayStats: json['awayStats'] is Map
            ? ScrapedTeamStatsDTO.fromJson(Map<String, dynamic>.from(json['awayStats'] as Map))
            : null,
      );

  Map<String, dynamic> toCache() => {
        'goals': [for (final goal in goals) goal.toCache()],
        'homeForm': [for (final item in homeForm) item.toCache()],
        'awayForm': [for (final item in awayForm) item.toCache()],
        'homeStats': homeStats?.toCache(),
        'awayStats': awayStats?.toCache(),
      };

  @override
  List<Object?> get props => [goals, homeForm, awayForm, homeStats, awayStats];
}
