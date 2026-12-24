import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/repositories/players_repository_interface.dart';

/// Admin: remove o vínculo do atleta com uma competição que foi excluída
/// ([championshipId]); os gols e assistências dela saem do Geral.
class RemoveDeletedEnrollmentUseCase {
  final IPlayersRepository _repository;

  RemoveDeletedEnrollmentUseCase(this._repository);

  Future<Either<Failure, void>> call(PlayerDTO player, int championshipId, {String? season}) =>
      _repository.removeDeletedEnrollment(player, championshipId, season: season);
}
