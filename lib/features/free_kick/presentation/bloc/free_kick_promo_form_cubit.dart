import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_promo.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/usecases/create_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_usecase.dart';

class FreeKickPromoFormState extends Equatable {
  final FreeKickPromoDraft draft;

  /// Card em edição (nulo = publicar um novo).
  final NewsDTO? editing;
  final bool saving;
  final bool done;

  /// Problema mostrado no campo (depois de tentar publicar).
  final FreeKickPromoError? error;

  /// Falha ao gravar.
  final String? failure;

  const FreeKickPromoFormState({
    required this.draft,
    this.editing,
    this.saving = false,
    this.done = false,
    this.error,
    this.failure,
  });

  FreeKickPromoFormState copyWith({
    FreeKickPromoDraft? draft,
    bool? saving,
    bool? done,
    FreeKickPromoError? Function()? error,
    String? Function()? failure,
  }) =>
      FreeKickPromoFormState(
        draft: draft ?? this.draft,
        editing: editing,
        saving: saving ?? this.saving,
        done: done ?? this.done,
        error: error != null ? error() : this.error,
        failure: failure != null ? failure() : this.failure,
      );

  @override
  List<Object?> get props => [draft, editing, saving, done, error, failure];
}

/// Formulário do admin que publica/edita o card do Desafio de Falta no feed.
class FreeKickPromoFormCubit extends Cubit<FreeKickPromoFormState> {
  final CreateNewsUseCase createNews;
  final UpdateNewsUseCase updateNews;

  FreeKickPromoFormCubit(this.createNews, this.updateNews, {required FreeKickPromoDraft initial, NewsDTO? editing})
      : super(FreeKickPromoFormState(
          draft: editing != null ? FreeKickPromoDraft.of(editing) : initial,
          editing: editing,
        ));

  void edit(FreeKickPromoDraft draft) {
    final error = state.error == null ? null : draft.validate();
    emit(state.copyWith(draft: draft, error: () => error, failure: () => null));
  }

  /// Publica (ou salva) na região [region] e em todas as [regionIds].
  Future<void> submit({required String region, required List<String> regionIds}) async {
    if (state.saving) return;
    final error = state.draft.validate();
    if (error != null) {
      emit(state.copyWith(error: () => error));
      return;
    }
    emit(state.copyWith(saving: true, error: () => null, failure: () => null));
    final news = state.draft.toNews(base: state.editing, region: region, regionIds: regionIds);
    final result = state.editing == null ? await createNews(news: news) : await updateNews(news: news);
    if (isClosed) return;
    if (result.isLeft) {
      emit(state.copyWith(saving: false, failure: () => result.left.toString()));
      return;
    }
    emit(state.copyWith(saving: false, done: true));
  }
}
