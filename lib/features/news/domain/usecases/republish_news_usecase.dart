import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';

/// "Republicar" (admin): a notícia/publicidade volta ao topo do feed (data =
/// agora); as functions reenviam o push da notícia pelo `republicadoEm`.
class RepublishNewsUseCase {
  final INewsRepository _repository;

  RepublishNewsUseCase(this._repository);

  Future<Either<Failure, void>> call(String id) => _repository.republishNews(id);
}
