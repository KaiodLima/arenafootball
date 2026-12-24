import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/player_link.dart';
import 'package:arena_soccer/features/players/domain/player_season_summary.dart';

abstract class IPlayersRepository {
  Stream<Either<Failure, List<PlayerDTO>>> watchTeamPlayers(
      {String teamId = '', required String teamName, String? season});

  Future<Either<Failure, List<PlayerDTO>>> getPlayers({String? season});

  /// Os [limit] jogadores com mais [field] (`PlayerDTO.goalsField` ou
  /// `assistsField`) entre os times [teamIds], em ordem decrescente.
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayers({
    required List<String> teamIds,
    required String field,
    int limit = 50,
    String? season,
  });

  /// Os [limit] jogadores com mais [field] na competição [championshipId].
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayersInChampionship({
    required int championshipId,
    required String field,
    int limit = 50,
    String? season,
  });

  Stream<Either<Failure, PlayerDTO?>> watchPlayer({required String id, String? season});

  /// Atleta vinculado à conta (nulo se não tem).
  Stream<Either<Failure, PlayerDTO?>> watchPlayerOfUser({required String userId, String? season});

  Future<Either<Failure, void>> createPlayer(PlayerDTO player, {String? season});

  Future<Either<Failure, void>> updatePlayer(PlayerDTO player, {String? season});

  /// Só a foto do jogador (o próprio atleta troca a dele).
  Future<Either<Failure, void>> updatePlayerPhoto({required String id, required String url, String? season});

  /// Grava só o recorte da foto (`urlImagemRecorte`/`recorteDe`).
  Future<Either<Failure, void>> savePlayerCutout({
    required String id,
    required String url,
    required String source,
    String? season,
  });

  Future<Either<Failure, void>> deletePlayer(PlayerDTO player, {String? season});

  /// Tira do elenco: com [championshipId], só da competição.
  Future<Either<Failure, void>> removeFromSquad(PlayerDTO player, {int? championshipId, String? season});

  /// Admin: remove a inscrição de competição excluída (números saem do Geral).
  Future<Either<Failure, void>> removeDeletedEnrollment(PlayerDTO player, int championshipId, {String? season});

  /// Inscrições do atleta pelo time nas competições [selected].
  Future<Either<Failure, void>> setChampionships(
    PlayerDTO player, {
    required String teamId,
    required String team,
    required Set<int> selected,
    required List<int> teamChampionships,
    String? season,
  });

  /// Inscreve o atleta numa competição (time da [enrollment]).
  Future<Either<Failure, void>> enroll(PlayerDTO player, PlayerEnrollment enrollment, {String? season});

  /// Soma gols/assistências ao jogador (atômico); com [enrollment], também na
  /// competição dela; [friendly] soma só na contagem de amistosos.
  Future<Either<Failure, void>> incrementStats({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    bool friendly = false,
    String? season,
  });

  /// Manutenção: acerta o Geral e grava os amistosos contados nas partidas;
  /// devolve quantos atletas mudaram.
  Future<Either<Failure, int>> repairTotals(
    Map<String, ({int goals, int assists})> friendlyCounts, {
    String? season,
    Map<String, Map<int, ChampionshipStatCount>> championshipCounts = const {},
  });

  Future<Either<Failure, void>> assignUnassigned({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    String? season,
  });

  Future<Either<Failure, PlayerDTO?>> getPlayerByUser({required String userId, String? season});

  Future<Either<Failure, List<PlayerDTO>>> getLinkCandidates({required List<String> teamIds, String? season});

  Future<Either<Failure, void>> linkToTeam(
    PlayerDTO player,
    PlayerLinkPlan plan, {
    required String teamId,
    required String team,
    String? season,
  });

  /// Histórico da conta [userId] na [season], do cache local (`data` nulo =
  /// sem cadastro naquela temporada).
  Future<Either<Failure, CachedValue<PlayerSeasonSummary?>?>> getCachedSeasonSummary(
      {required String userId, required String season});

  Future<Either<Failure, void>> saveSeasonSummaryCache(PlayerSeasonSummary? summary,
      {required String userId, required String season});
}
