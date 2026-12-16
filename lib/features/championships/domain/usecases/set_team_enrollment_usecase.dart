import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/repositories/championships_repository_interface.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';

/// Inscreve ([enrolled]) ou tira o [team] de uma competição e devolve a
/// competição como ficou (detalhe da competição). Só o time entra: os atletas
/// são inscritos um a um.
class SetTeamEnrollmentUseCase {
  final IChampionshipsRepository _repository;

  SetTeamEnrollmentUseCase(this._repository);

  Future<Either<Failure, ChampionshipDTO>> call({
    required ChampionshipDTO championship,
    required TeamDTO team,
    required bool enrolled,
  }) =>
      _repository.setTeamEnrollment(championshipDocId: championship.id, team: team, enrolled: enrolled);
}
