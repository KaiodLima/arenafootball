import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';

/// "Editar várias partidas": aplica [BulkMatchEdit] às [matches] e grava só
/// as que mudam (em lotes, no repositório). Devolve quantas mudaram (0 = nada
/// a gravar, sem ir ao servidor).
class BulkUpdateMatchInfoUseCase {
  final IMatchesRepository _repository;

  BulkUpdateMatchInfoUseCase(this._repository);

  Future<Either<Failure, int>> call({
    required List<MatchDTO> matches,
    required BulkMatchEdit edit,
    String? season,
  }) async {
    final changes = edit.applicable(matches);
    if (changes.isEmpty) return const Right(0);
    final response = await _repository.bulkUpdateMatchInfo(changes, season: season);
    return response.map((_) => changes.length);
  }
}
