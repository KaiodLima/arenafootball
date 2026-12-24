import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';

abstract class IGlobalResultsRepository {
  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day);

  /// Página do jogo: gols, forma e números dos times.
  Future<Either<Failure, ScrapedMatchDetailsDTO>> getMatchDetails(String url);

  /// Cache local das partidas do [day] (do dia de hoje no aparelho). Nunca
  /// falha: sem cache = `Right(null)`.
  Future<Either<Failure, CachedValue<List<ScrapedMatchDTO>>?>> getCachedMatches(ResultsDay day);

  Future<Either<Failure, void>> saveMatchesCache(ResultsDay day, List<ScrapedMatchDTO> matches);

  /// Cache local dos detalhes de um jogo (pela [url] da página dele).
  Future<Either<Failure, CachedValue<ScrapedMatchDetailsDTO>?>> getCachedMatchDetails(String url);

  Future<Either<Failure, void>> saveMatchDetailsCache(String url, ScrapedMatchDetailsDTO details);

  /// Apaga o cache dos resultados e dos jogos.
  Future<void> deleteGlobalResultsCache();
}
