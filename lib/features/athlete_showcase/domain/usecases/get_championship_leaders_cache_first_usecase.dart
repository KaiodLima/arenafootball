import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_first.dart';
import 'package:arena_soccer/core/cache/cache_ttl.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/repositories/showcase_repository_interface.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_top_players_in_championship_usecase.dart';

/// Os 3 primeiros em gols e em assistências de uma competição (títulos de
/// artilheiro/garçom da vitrine), pelo cache do aparelho (24 h: a competição
/// encerrada quase não muda). Duas leituras de até 3 docs quando vence.
class GetChampionshipLeadersCacheFirstUseCase {
  final GetTopPlayersInChampionshipUseCase _getTop;
  final IShowcaseRepository _repository;

  GetChampionshipLeadersCacheFirstUseCase(this._getTop, this._repository);

  static const int limit = 3;

  Stream<Either<Failure, ChampionshipLeaders>> call({required String? season, required int championshipId}) =>
      cacheFirst<ChampionshipLeaders>(
        readCache: () => _repository.getCachedLeaders(season: season, championshipId: championshipId),
        fetchRemote: () => _fetch(season, championshipId),
        saveCache: (leaders) => _repository.saveLeadersCache(leaders, season: season, championshipId: championshipId),
        ttl: CacheTtl.championshipLeaders,
        logName: 'GetChampionshipLeadersCacheFirstUseCase',
      );

  Future<Either<Failure, ChampionshipLeaders>> _fetch(String? season, int championshipId) async {
    Future<Either<Failure, List<LeaderEntry>>> top(String field) async {
      final response = await _getTop(championshipId: championshipId, field: field, limit: limit, season: season);
      return response.map((players) => [
            for (final p in players)
              LeaderEntry(
                playerId: p.id,
                value: field == PlayerDTO.goalsField
                    ? (p.enrollmentIn(championshipId)?.goals ?? 0)
                    : (p.enrollmentIn(championshipId)?.assists ?? 0),
              ),
          ]);
    }

    final goals = await top(PlayerDTO.goalsField);
    if (goals.isLeft) return Left(goals.left);
    final assists = await top(PlayerDTO.assistsField);
    if (assists.isLeft) return Left(assists.left);
    return Right(ChampionshipLeaders(goals: goals.right, assists: assists.right));
  }
}
