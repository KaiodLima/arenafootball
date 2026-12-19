import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';

/// Notícias e publicidades de um autor (`idAutor`), ao vivo: "Minhas
/// publicações" da área do parceiro (as ocultas também).
class WatchAuthorNewsUseCase {
  final INewsRepository _repository;

  WatchAuthorNewsUseCase(this._repository);

  Stream<Either<Failure, List<NewsDTO>>> call(String authorId, {int limit = 30}) =>
      _repository.watchAuthorNews(authorId, limit: limit);
}
