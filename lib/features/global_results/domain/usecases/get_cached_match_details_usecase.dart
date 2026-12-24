import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';

/// Detalhes de um jogo no cache local, ainda crus (nunca falha: sem cache = `Right(null)`).
class GetCachedMatchDetailsUseCase {
  final IGlobalResultsRepository _repository;

  GetCachedMatchDetailsUseCase(this._repository);

  Future<Either<Failure, CachedValue<ScrapedMatchDetailsDTO>?>> call(String url) =>
      _repository.getCachedMatchDetails(url);
}
