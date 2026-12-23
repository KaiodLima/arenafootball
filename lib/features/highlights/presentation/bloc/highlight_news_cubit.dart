import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_news_state.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/usecases/watch_news_by_tag_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/republish_news_usecase.dart';

class HighlightNewsCubit extends Cubit<HighlightNewsState> {
  final WatchNewsByTagUseCase watchNewsByTagUseCase;

  /// "Republicar" (admin).
  final RepublishNewsUseCase? republishNewsUseCase;
  StreamSubscription<Either<Failure, List<NewsDTO>>>? _subscription;

  HighlightNewsCubit(this.watchNewsByTagUseCase, [this.republishNewsUseCase])
      : super(const LoadingHighlightNewsState());

  /// As notícias de um destaque são as que têm o título dele como tag.
  void watch({required String highlightTitle}) {
    _subscription?.cancel();
    emit(LoadingHighlightNewsState(news: state.news));
    _subscription = watchNewsByTagUseCase(highlightTitle).listen((response) {
      response.fold(
        (failure) => emit(ErrorHighlightNewsState(errorMessage: failure.toString(), news: state.news)),
        (news) => emit(SuccessHighlightNewsState(news: news)),
      );
    });
  }

  /// Republica a notícia (volta ao topo do feed). Devolve se gravou; a
  /// falha fica no estado com a lista na tela.
  Future<bool> republish(String id) async {
    final useCase = republishNewsUseCase;
    if (useCase == null) return false;
    final response = await useCase(id);
    if (isClosed) return false;
    if (response.isLeft) {
      emit(ErrorHighlightNewsState(errorMessage: response.left.toString(), news: state.news));
      return false;
    }
    return true;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
