import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';

/// Pausa ou retoma a votação do craque (quem gerencia a partida): a votação
/// segue aberta, só deixa de receber votos enquanto pausada.
class SetVotingPausedUseCase {
  final IMatchesRepository _repository;

  SetVotingPausedUseCase(this._repository);

  Future<Either<Failure, MatchDTO>> call({required MatchDTO match, required bool paused, String? season}) async {
    final response = await _repository.setVotingPaused(matchId: match.id, paused: paused, season: season);
    return response.map((_) => match.copyWith(isVotingPaused: paused));
  }
}
