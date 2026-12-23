import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_news_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_news_state.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/republish_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/watch_news_by_tag_usecase.dart';

class _FakeRepository implements INewsRepository {
  final republished = <String>[];
  Failure? failure;

  @override
  Future<Either<Failure, void>> republishNews(String id) async {
    republished.add(id);
    return failure != null ? Left(failure!) : const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('republicar pela página do destaque grava e devolve se deu certo', () async {
    final repo = _FakeRepository();
    final cubit = HighlightNewsCubit(WatchNewsByTagUseCase(repo), RepublishNewsUseCase(repo));
    expect(await cubit.republish('n1'), isTrue);
    expect(repo.republished, ['n1']);

    repo.failure = ErrorWithMessage('falhou');
    expect(await cubit.republish('n2'), isFalse);
    expect(cubit.state, isA<ErrorHighlightNewsState>());
    await cubit.close();
  });

  test('sem o use case não faz nada', () async {
    final cubit = HighlightNewsCubit(WatchNewsByTagUseCase(_FakeRepository()));
    expect(await cubit.republish('n1'), isFalse);
    await cubit.close();
  });
}
