import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_author_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_state.dart';

/// Carrossel de destaques da home: os visíveis e, com um autor ([follow],
/// o parceiro logado), também os ocultos dele no fim (só ele os vê).
class HighlightsCubit extends Cubit<HighlightsState> {
  final WatchHighlightsUseCase watchHighlightsUseCase;
  final WatchAuthorHighlightsUseCase watchAuthorHighlightsUseCase;

  StreamSubscription<Either<Failure, List<HighlightDTO>>>? _visibleSubscription;
  StreamSubscription<Either<Failure, List<HighlightDTO>>>? _authorSubscription;

  String? _authorId;

  /// Última lista dos visíveis (nula até a 1ª resposta ou depois de falhar).
  List<HighlightDTO>? _visible;
  List<HighlightDTO> _authorHighlights = const [];

  HighlightsCubit(this.watchHighlightsUseCase, this.watchAuthorHighlightsUseCase)
      : super(const LoadingHighlightsState());

  /// Abre (ou reabre) as consultas. [authorId]: os ocultos desse autor
  /// entram também (sem ele, mantém o autor atual). [quiet]: "puxar para
  /// atualizar", sem passar pelo carregando.
  void watch({String? authorId, bool quiet = false}) {
    final next = authorId == null ? _authorId : (authorId.isEmpty ? null : authorId);
    final sameAuthor = next == _authorId;
    _authorId = next;
    _visibleSubscription?.cancel();
    if (!quiet) emit(LoadingHighlightsState(highlights: state.highlights));
    _visibleSubscription = watchHighlightsUseCase().listen((response) {
      response.fold(
        (failure) {
          _visible = null;
          emit(ErrorHighlightsState(errorMessage: failure.toString(), highlights: state.highlights));
        },
        (highlights) {
          _visible = highlights;
          _emitMerged();
        },
      );
    });
    // Mesmo autor (puxar para atualizar): os ocultos seguem na tela até a resposta nova.
    _watchAuthor(keepCurrent: sameAuthor);
  }

  /// Troca só o autor (entrou/saiu do modo parceiro, logout); nulo = só os
  /// visíveis.
  void follow(String? authorId) {
    final next = authorId == null || authorId.isEmpty ? null : authorId;
    if (next == _authorId) return;
    _authorId = next;
    _watchAuthor();
    _emitMerged();
  }

  void _watchAuthor({bool keepCurrent = false}) {
    _authorSubscription?.cancel();
    _authorSubscription = null;
    if (!keepCurrent) _authorHighlights = const [];
    final authorId = _authorId;
    if (authorId == null) return;
    _authorSubscription = watchAuthorHighlightsUseCase(authorId).listen((response) {
      // Falha: o carrossel segue com os visíveis (os ocultos são um extra).
      if (response.isLeft) return;
      _authorHighlights = response.right;
      _emitMerged();
    });
  }

  void _emitMerged() {
    final visible = _visible;
    if (visible == null || isClosed) return;
    emit(SuccessHighlightsState(highlights: mergeAuthorHighlights(visible, _authorHighlights)));
  }

  @override
  Future<void> close() {
    _visibleSubscription?.cancel();
    _authorSubscription?.cancel();
    return super.close();
  }
}

/// Os [visible] na ordem de sempre e, no fim, os ocultos de [author] que
/// ainda não estão na lista (sem repetir o id).
List<HighlightDTO> mergeAuthorHighlights(List<HighlightDTO> visible, List<HighlightDTO> author) {
  final ids = {for (final highlight in visible) highlight.id};
  return [
    ...visible,
    for (final highlight in author)
      if (!highlight.isVisible && !ids.contains(highlight.id)) highlight,
  ];
}
