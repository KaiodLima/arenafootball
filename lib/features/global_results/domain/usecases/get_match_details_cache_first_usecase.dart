import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_first.dart';
import 'package:arena_soccer/core/cache/cache_ttl.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_match_details_cache_usecase.dart';

/// Detalhes de um jogo pelo fluxo [cacheFirst] (validade [CacheTtl.globalResults]).
class GetMatchDetailsCacheFirstUseCase {
  final GetMatchDetailsUseCase _getDetails;
  final GetCachedMatchDetailsUseCase _getCached;
  final SaveMatchDetailsCacheUseCase _saveCache;

  GetMatchDetailsCacheFirstUseCase(this._getDetails, this._getCached, this._saveCache);

  Stream<Either<Failure, MatchDetails>> call(String url, {bool force = false}) => cacheFirst<ScrapedMatchDetailsDTO>(
        readCache: () => _getCached(url),
        fetchRemote: () => _getDetails.scrape(url),
        saveCache: (details) => _saveCache(url, details),
        ttl: CacheTtl.globalResults,
        force: force,
        logName: 'GetMatchDetailsCacheFirstUseCase',
      ).map((response) => response.map(GetMatchDetailsUseCase.detailsOf));
}
