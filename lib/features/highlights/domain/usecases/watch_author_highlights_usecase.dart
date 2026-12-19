import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/repositories/highlights_repository_interface.dart';

/// Destaques de um autor (o parceiro), visíveis ou não: o carrossel mostra
/// ao dono os ocultos dele.
class WatchAuthorHighlightsUseCase {
  final IHighlightsRepository _repository;

  WatchAuthorHighlightsUseCase(this._repository);

  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) => _repository.watchAuthorHighlights(authorId);
}
