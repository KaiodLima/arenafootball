import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_keys.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/players/data/datasources/players_datasource.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/repositories/players_repository_interface.dart';
import 'package:arena_soccer/features/players/domain/player_link.dart';
import 'package:arena_soccer/features/players/domain/player_season_summary.dart';

class PlayersRepositoryImpl implements IPlayersRepository {
  final PlayersDataSource _dataSource;
  final CacheStore _cache;

  PlayersRepositoryImpl(this._dataSource, this._cache);

  @override
  Stream<Either<Failure, List<PlayerDTO>>> watchTeamPlayers(
          {String teamId = '', required String teamName, String? season}) =>
      _dataSource.watchTeamPlayers(teamId: teamId, teamName: teamName, season: season);

  @override
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayersInChampionship({
    required int championshipId,
    required String field,
    int limit = 50,
    String? season,
  }) =>
      _dataSource.getTopPlayersInChampionship(
          championshipId: championshipId, field: field, limit: limit, season: season);

  @override
  Stream<Either<Failure, PlayerDTO?>> watchPlayer({required String id, String? season}) =>
      _dataSource.watchPlayer(id: id, season: season);

  @override
  Stream<Either<Failure, PlayerDTO?>> watchPlayerOfUser({required String userId, String? season}) =>
      _dataSource.watchPlayerOfUser(userId: userId, season: season);

  @override
  Future<Either<Failure, List<PlayerDTO>>> getPlayers({String? season}) => _dataSource.getPlayers(season: season);

  @override
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayers({
    required List<String> teamIds,
    required String field,
    int limit = 50,
    String? season,
  }) =>
      _dataSource.getTopPlayers(teamIds: teamIds, field: field, limit: limit, season: season);

  @override
  Future<Either<Failure, void>> createPlayer(PlayerDTO player, {String? season}) async =>
      _invalidate(await _dataSource.createPlayer(player, season: season));

  @override
  Future<Either<Failure, void>> updatePlayer(PlayerDTO player, {String? season}) async =>
      _invalidate(await _dataSource.updatePlayer(player, season: season));

  @override
  Future<Either<Failure, void>> updatePlayerPhoto({required String id, required String url, String? season}) async =>
      _invalidate(await _dataSource.updatePlayerPhoto(id: id, url: url, season: season));

  @override
  Future<Either<Failure, void>> savePlayerCutout({
    required String id,
    required String url,
    required String source,
    String? season,
  }) async =>
      _invalidate(await _dataSource.savePlayerCutout(id: id, url: url, source: source, season: season));

  @override
  Future<Either<Failure, void>> deletePlayer(PlayerDTO player, {String? season}) async =>
      _invalidate(await _dataSource.deletePlayer(player, season: season));

  @override
  Future<Either<Failure, void>> removeFromSquad(PlayerDTO player, {int? championshipId, String? season}) async =>
      _invalidate(await _dataSource.removeFromSquad(player, championshipId: championshipId, season: season));

  @override
  Future<Either<Failure, void>> removeDeletedEnrollment(PlayerDTO player, int championshipId, {String? season}) async =>
      _invalidate(await _dataSource.removeDeletedEnrollment(player, championshipId, season: season));

  @override
  Future<Either<Failure, void>> setChampionships(
    PlayerDTO player, {
    required String teamId,
    required String team,
    required Set<int> selected,
    required List<int> teamChampionships,
    String? season,
  }) async =>
      _invalidate(await _dataSource.setChampionships(
        player,
        teamId: teamId,
        team: team,
        selected: selected,
        teamChampionships: teamChampionships,
        season: season,
      ));

  @override
  Future<Either<Failure, void>> enroll(PlayerDTO player, PlayerEnrollment enrollment, {String? season}) async =>
      _invalidate(await _dataSource.enroll(player, enrollment, season: season));

  @override
  Future<Either<Failure, void>> incrementStats({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    bool friendly = false,
    String? season,
  }) async =>
      _invalidate(await _dataSource.incrementStats(
        playerId: playerId,
        goals: goals,
        assists: assists,
        enrollment: enrollment,
        friendly: friendly,
        season: season,
      ));

  @override
  Future<Either<Failure, int>> repairTotals(
    Map<String, ({int goals, int assists})> friendlyCounts, {
    String? season,
    Map<String, Map<int, ChampionshipStatCount>> championshipCounts = const {},
  }) async {
    final response =
        await _dataSource.repairTotals(friendlyCounts, season: season, championshipCounts: championshipCounts);
    await _invalidate(response.map((_) {}));
    return response;
  }

  @override
  Future<Either<Failure, void>> assignUnassigned({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    String? season,
  }) async =>
      _invalidate(await _dataSource.assignUnassigned(
        playerId: playerId,
        goals: goals,
        assists: assists,
        enrollment: enrollment,
        season: season,
      ));

  /// Depois de mexer num jogador (números, time, elenco): os rankings e o
  /// histórico por temporada do cache local ficam velhos.
  Future<Either<Failure, void>> _invalidate(Either<Failure, void> response) async {
    if (response.isRight) {
      await _cache.deleteWhere((key) => CacheKeys.isRankingKey(key) || CacheKeys.isPlayerSeasonKey(key));
    }
    return response;
  }

  @override
  Future<Either<Failure, PlayerDTO?>> getPlayerByUser({required String userId, String? season}) =>
      _dataSource.getPlayerByUser(userId: userId, season: season);

  @override
  Future<Either<Failure, List<PlayerDTO>>> getLinkCandidates({required List<String> teamIds, String? season}) =>
      _dataSource.getLinkCandidates(teamIds: teamIds, season: season);

  @override
  Future<Either<Failure, void>> linkToTeam(
    PlayerDTO player,
    PlayerLinkPlan plan, {
    required String teamId,
    required String team,
    String? season,
  }) async =>
      _invalidate(await _dataSource.linkToTeam(player, plan, teamId: teamId, team: team, season: season));

  @override
  Future<Either<Failure, CachedValue<PlayerSeasonSummary?>?>> getCachedSeasonSummary(
          {required String userId, required String season}) =>
      _cache.read<PlayerSeasonSummary?>(
        CacheKeys.playerSeason(userId: userId, season: season),
        (json) => json == null ? null : PlayerSeasonSummary.fromCache(Map<String, dynamic>.from(json as Map)),
      );

  @override
  Future<Either<Failure, void>> saveSeasonSummaryCache(PlayerSeasonSummary? summary,
          {required String userId, required String season}) =>
      _cache.save(CacheKeys.playerSeason(userId: userId, season: season), summary?.toCache());
}
