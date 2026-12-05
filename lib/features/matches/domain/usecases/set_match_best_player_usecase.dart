import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_craque.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';

/// Atleta escolhido como craque, com os votos reais dele e o total de votos
/// válidos da partida no momento da escolha (0 sem votos).
typedef BestPlayerPick = ({String playerId, String playerName, String teamId, int votes, int totalVotes});

/// "Definir craque" (admin e organizador da competição, `canManageMatch`): grava
/// o `craque` com `manual: true` numa gravação só; com a votação aberta, fecha
/// junto (`votacao: "false"`). Para o público, aparece igual ao eleito pelos
/// votos. [clear] = "Voltar para a votação": apaga o `craque` (com a votação
/// fechada, as functions apuram de novo pelos votos).
class SetMatchBestPlayerUseCase {
  final IMatchesRepository _repository;

  SetMatchBestPlayerUseCase(this._repository);

  /// Porcentagem (0–100) de [votes] em [total].
  static int percentOf(int votes, int total) => total <= 0 ? 0 : ((votes * 100) / total).round().clamp(0, 100);

  Future<Either<Failure, MatchDTO>> call({
    required MatchDTO match,
    required BestPlayerPick pick,
    required String setBy,
    String? season,
  }) async {
    if (setBy.isEmpty || pick.playerName.trim().isEmpty) {
      return Left(ErrorWithMessage('Escolha um atleta para ser o craque.'));
    }
    final votes = pick.votes < 0 ? 0 : pick.votes;
    final craque = MatchCraque(
      playerId: pick.playerId,
      playerName: pick.playerName.trim(),
      teamId: pick.teamId,
      votes: votes,
      percent: percentOf(votes, pick.totalVotes),
      manual: true,
      setBy: setBy,
    );
    final response = await _repository.setBestPlayer(
      matchId: match.id,
      craque: craque,
      closeVoting: match.isVotingOpen,
      season: season,
    );
    return response.map((_) => match.copyWith(craque: () => craque, isVotingOpen: false, isVotingPaused: false));
  }

  Future<Either<Failure, MatchDTO>> clear({required MatchDTO match, String? season}) async {
    final response = await _repository.setBestPlayer(matchId: match.id, season: season);
    return response.map((_) => match.copyWith(craque: () => null));
  }
}
