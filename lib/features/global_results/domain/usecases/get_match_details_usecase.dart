import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_usecase.dart';

/// Detalhes de um jogo (gols, últimos resultados e números dos dois times),
/// lidos da página dele ([url] = [GlobalMatch.detailsUrl]) sob demanda.
class GetMatchDetailsUseCase {
  final IGlobalResultsRepository _repository;

  GetMatchDetailsUseCase(this._repository);

  Future<Either<Failure, MatchDetails>> call(String url) async {
    final response = await scrape(url);
    return response.map(detailsOf);
  }

  /// Detalhes crus do site (o que vai para o cache local).
  Future<Either<Failure, ScrapedMatchDetailsDTO>> scrape(String url) => _repository.getMatchDetails(url);

  static MatchDetails detailsOf(ScrapedMatchDetailsDTO scraped) => MatchDetails(
        goals: GetGlobalResultsUseCase.goalsOf(scraped.goals),
        homeForm: [for (final item in scraped.homeForm) item.toEntity()],
        awayForm: [for (final item in scraped.awayForm) item.toEntity()],
        homeStats: scraped.homeStats?.toEntity(),
        awayStats: scraped.awayStats?.toEntity(),
      );
}
