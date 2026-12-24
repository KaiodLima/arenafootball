import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';

/// Resultados pelo mundo de um dia (pela data local), já com o status
/// interpretado. A lista do
/// site só diz se o jogo já começou (com o placar) ou não (com o horário):
/// começado e dentro de [liveWindow] desde o início = ao vivo (sem o minuto,
/// que o site não manda na lista); depois disso, encerrado.
class GetGlobalResultsUseCase {
  final IGlobalResultsRepository _repository;

  GetGlobalResultsUseCase(this._repository);

  /// Até quanto depois do início um jogo com placar conta como ao vivo
  /// (90 min + intervalo + acréscimos).
  static const Duration liveWindow = Duration(minutes: 115);

  Future<Either<Failure, List<GlobalMatch>>> call(ResultsDay day) async {
    final response = await scrape(day);
    return response.map((matches) => toMatches(matches, day));
  }

  /// Partidas cruas do site (o que vai para o cache local).
  Future<Either<Failure, List<ScrapedMatchDTO>>> scrape(ResultsDay day) => _repository.getMatches(day);

  /// Só os jogos do [day] pela data local (a página do site traz os dias
  /// vizinhos); jogo sem horário fica. Público para teste ([now] = agora).
  static List<GlobalMatch> toMatches(List<ScrapedMatchDTO> scraped, ResultsDay day, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final local = clock.toLocal();
    final target = DateTime(local.year, local.month, local.day + day.offset);
    bool onDay(ScrapedMatchDTO dto) {
      final start = dto.kickoffUtc?.toLocal();
      return start == null || (start.year == target.year && start.month == target.month && start.day == target.day);
    }

    return [
      for (final dto in scraped)
        if (onDay(dto)) _fromRow(dto, clock),
    ];
  }

  /// Com placar: ao vivo dentro da janela, senão encerrado; sem placar:
  /// adiado ou agendado.
  static GlobalMatch _fromRow(ScrapedMatchDTO dto, DateTime now) {
    final hasScore = dto.homeGoals != null && dto.awayGoals != null;
    final start = dto.kickoffUtc;
    final live = hasScore && start != null && now.toUtc().isBefore(start.add(liveWindow));
    return GlobalMatch(
      league: dto.league,
      flagUrl: dto.flagUrl,
      kickoff: dto.kickoff,
      status: dto.postponed
          ? MatchStatus.postponed
          : !hasScore
              ? MatchStatus.scheduled
              : live
                  ? MatchStatus.live
                  : MatchStatus.finished,
      homeTeam: dto.homeTeam,
      awayTeam: dto.awayTeam,
      homeGoals: hasScore ? dto.homeGoals : null,
      awayGoals: hasScore ? dto.awayGoals : null,
      detailsUrl: dto.detailsUrl,
    );
  }

  /// Converte os gols do site. Quando o lado não vem informado, sai da
  /// mudança do placar parcial ("0-1" depois de "0-0" é gol do visitante).
  /// "(pen.)" no nome vira flag.
  static List<GoalEvent> goalsOf(List<ScrapedGoalDTO> scraped) {
    var home = 0;
    final goals = <GoalEvent>[];
    for (final goal in scraped) {
      final isHome = goal.isHome ?? goal.homeScore > home;
      home = goal.homeScore;
      final isPenalty = goal.isPenalty || goal.scorer.contains('(pen.)');
      goals.add(GoalEvent(
        minute: goal.minute,
        scorer: goal.scorer.replaceAll('(pen.)', '').trim(),
        isHome: isHome,
        isPenalty: isPenalty,
        isOwnGoal: goal.isOwnGoal,
      ));
    }
    return goals;
  }
}
