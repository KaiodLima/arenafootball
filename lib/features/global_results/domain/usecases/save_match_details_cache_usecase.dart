import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';

class SaveMatchDetailsCacheUseCase {
  final IGlobalResultsRepository _repository;

  SaveMatchDetailsCacheUseCase(this._repository);

  Future<Either<Failure, void>> call(String url, ScrapedMatchDetailsDTO details) =>
      _repository.saveMatchDetailsCache(url, details);
}
