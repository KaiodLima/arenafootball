import 'package:equatable/equatable.dart';

/// Gol extraído da cronologia da página da partida.
class ScrapedGoalDTO extends Equatable {
  final int homeScore;
  final int awayScore;
  final String scorer;
  final String minute;

  /// Lado do gol (nulo = sai da mudança do placar).
  final bool? isHome;
  final bool isOwnGoal;
  final bool isPenalty;

  const ScrapedGoalDTO({
    required this.homeScore,
    required this.awayScore,
    required this.scorer,
    required this.minute,
    this.isHome,
    this.isOwnGoal = false,
    this.isPenalty = false,
  });

  /// Cache local (ver `CacheStore`).
  factory ScrapedGoalDTO.fromCache(Map<String, dynamic> json) => ScrapedGoalDTO(
        homeScore: (json['homeScore'] as num?)?.toInt() ?? 0,
        awayScore: (json['awayScore'] as num?)?.toInt() ?? 0,
        scorer: json['scorer']?.toString() ?? '',
        minute: json['minute']?.toString() ?? '',
        isHome: json['isHome'] as bool?,
        isOwnGoal: json['isOwnGoal'] == true,
        isPenalty: json['isPenalty'] == true,
      );

  Map<String, dynamic> toCache() => {
        'homeScore': homeScore,
        'awayScore': awayScore,
        'scorer': scorer,
        'minute': minute,
        'isHome': isHome,
        'isOwnGoal': isOwnGoal,
        'isPenalty': isPenalty,
      };

  @override
  List<Object?> get props => [homeScore, awayScore, scorer, minute, isHome, isOwnGoal, isPenalty];
}

/// Partida extraída do HTML do soccerstats.com (o UseCase interpreta o
/// status). Campos vazios/nulos = o site não informou.
class ScrapedMatchDTO extends Equatable {
  /// "Albania - Abissnet Superiore" (país - liga).
  final String league;

  /// Bandeira do país da liga (URL do flagcdn); vazia quando o site não trouxe.
  final String flagUrl;

  /// Horário de início "HH:mm" no fuso do aparelho.
  final String kickoff;

  /// Início em UTC (`data-utc` do site): diz se o jogo de hoje ainda está em andamento.
  final DateTime? kickoffUtc;
  final String homeTeam;
  final String awayTeam;
  final int? homeGoals;
  final int? awayGoals;
  final bool postponed;

  /// Página da partida (tem a cronologia dos gols).
  final String detailsUrl;

  const ScrapedMatchDTO({
    required this.homeTeam,
    required this.awayTeam,
    this.league = '',
    this.flagUrl = '',
    this.kickoff = '',
    this.kickoffUtc,
    this.homeGoals,
    this.awayGoals,
    this.postponed = false,
    this.detailsUrl = '',
  });

  /// Cache local (ver `CacheStore`).
  factory ScrapedMatchDTO.fromCache(Map<String, dynamic> json) => ScrapedMatchDTO(
        league: json['league']?.toString() ?? '',
        flagUrl: json['flagUrl']?.toString() ?? '',
        kickoff: json['kickoff']?.toString() ?? '',
        kickoffUtc: DateTime.tryParse(json['kickoffUtc']?.toString() ?? ''),
        homeTeam: json['homeTeam']?.toString() ?? '',
        awayTeam: json['awayTeam']?.toString() ?? '',
        homeGoals: (json['homeGoals'] as num?)?.toInt(),
        awayGoals: (json['awayGoals'] as num?)?.toInt(),
        postponed: json['postponed'] == true,
        detailsUrl: json['detailsUrl']?.toString() ?? '',
      );

  Map<String, dynamic> toCache() => {
        'league': league,
        'flagUrl': flagUrl,
        'kickoff': kickoff,
        'kickoffUtc': kickoffUtc?.toIso8601String(),
        'homeTeam': homeTeam,
        'awayTeam': awayTeam,
        'homeGoals': homeGoals,
        'awayGoals': awayGoals,
        'postponed': postponed,
        'detailsUrl': detailsUrl,
      };

  @override
  List<Object?> get props => [
        league,
        flagUrl,
        kickoff,
        kickoffUtc,
        homeTeam,
        awayTeam,
        homeGoals,
        awayGoals,
        postponed,
        detailsUrl,
      ];
}
