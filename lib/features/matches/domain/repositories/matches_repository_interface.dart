import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_craque.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';

abstract class IMatchesRepository {
  /// Com [region], só as partidas daquela região (filtradas no servidor).
  Stream<Either<Failure, List<MatchDTO>>> watchMatches({String? season, String? region, int? championshipId});

  /// Uma partida ao vivo; null se foi apagada.
  Stream<Either<Failure, MatchDTO?>> watchMatch({required String matchId, String? season});

  Future<Either<Failure, void>> createMatch(MatchDTO match, {String? season});

  Future<Either<Failure, void>> updateScore({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? season,
  });

  /// Grava a lista de gols e o placar contado dela.
  Future<Either<Failure, void>> updateGoals({required String matchId, required List<MatchGoal> goals, String? season});

  /// Súmula: cartões, escalação, árbitro, observações e dados do jogo de [match].
  Future<Either<Failure, void>> updateReport(MatchDTO match, {String? season});

  /// Acrescenta um gol (card de gol) com o placar dado.
  Future<Either<Failure, void>> appendGoal({
    required String matchId,
    required MatchGoal goal,
    required int homeGoals,
    required int awayGoals,
    String? season,
  });

  Future<Either<Failure, void>> setVotingOpen({required String matchId, required bool isOpen, String? season});

  /// Pausa ([paused] true) ou retoma a votação aberta (`votacaoPausada`).
  Future<Either<Failure, void>> setVotingPaused({required String matchId, required bool paused, String? season});

  /// Craque definido manualmente ([craque] com `manual`), numa gravação só e,
  /// com [closeVoting], fechando a votação junto; [craque] nulo apaga o
  /// `craque` ("Voltar para a votação").
  Future<Either<Failure, void>> setBestPlayer({
    required String matchId,
    MatchCraque? craque,
    bool closeVoting = false,
    String? season,
  });

  Future<Either<Failure, void>> setManualStatus({
    required String matchId,
    required MatchManualStatus status,
    String? stampField,
    List<String> clearFields = const [],
    Map<String, Object> fields = const {},
    String? season,
  });

  /// "Atrasou": novo horário, guardando o original.
  /// "Editar partida": data, horário, duração e local. [manualStart] nulo =
  /// não mexe no início automático (`inicioManual`). [streamUrl]: link da
  /// transmissão (`transmissao`); nulo = não mexe, vazio = apaga.
  Future<Either<Failure, void>> updateMatchInfo({
    required String matchId,
    required String date,
    required String time,
    required int durationMinutes,
    required String venue,
    MatchRound? round,
    bool writeRound = false,
    int? matchday,
    bool writeMatchday = false,
    bool? manualStart,
    String? streamUrl,
    String? region,
    List<String>? regionIds,
    String? season,
  });

  /// "Editar várias partidas": [changes] por id, em lotes; o cache das
  /// partidas por região é apagado uma vez no fim.
  Future<Either<Failure, void>> bulkUpdateMatchInfo(Map<String, BulkMatchChange> changes, {String? season});

  Future<Either<Failure, void>> delayMatch({
    required String matchId,
    required String newTime,
    required String originalTime,
    required bool resetClock,
    String? season,
  });

  Future<Either<Failure, void>> deleteMatch({required String matchId, String? season});

  Future<Either<Failure, List<MatchDTO>>> getElectedMatches({required String playerId, String? season});

  Future<Either<Failure, int>> countElectedMatches({required String playerId, String? season});

  /// Partidas da região salvas no cache local (nunca falha: sem cache = `Right(null)`).
  Future<Either<Failure, CachedValue<List<MatchDTO>>?>> getCachedRegionMatches(
      {required String region, String? season});

  Future<Either<Failure, void>> saveRegionMatchesCache(List<MatchDTO> matches,
      {required String region, String? season});

  /// Apaga o cache das partidas por região (as gravações já fazem isso).
  Future<void> deleteRegionMatchesCache();

  /// Troféus de craque do atleta na temporada, do cache local.
  Future<Either<Failure, CachedValue<List<MatchDTO>>?>> getCachedElectedMatches(
      {required String playerId, String? season});

  Future<Either<Failure, void>> saveElectedMatchesCache(List<MatchDTO> matches,
      {required String playerId, String? season});
}
