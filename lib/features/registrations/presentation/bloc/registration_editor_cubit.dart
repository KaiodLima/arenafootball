import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_draft.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/manage_registration_usecase.dart';

class RegistrationEditorState extends Equatable {
  /// Card em edição; nulo = evento novo.
  final NewsDTO? editing;
  final RegistrationDraft draft;

  /// Capa nova escolhida no aparelho; [coverUrl] = a salva (vazio = sem capa).
  final File? cover;
  final String coverUrl;
  final bool saving;

  /// Tentou salvar: os erros aparecem.
  final bool submitted;

  /// Salvo (a tela fecha).
  final bool saved;
  final String errorMessage;
  final int errorSeq;

  const RegistrationEditorState({
    this.editing,
    this.draft = const RegistrationDraft(),
    this.cover,
    this.coverUrl = '',
    this.saving = false,
    this.submitted = false,
    this.saved = false,
    this.errorMessage = '',
    this.errorSeq = 0,
  });

  RegistrationEditorState copyWith({
    RegistrationDraft? draft,
    File? cover,
    bool clearCover = false,
    bool? saving,
    bool? submitted,
    bool? saved,
  }) =>
      RegistrationEditorState(
        editing: editing,
        draft: draft ?? this.draft,
        cover: clearCover ? null : cover ?? this.cover,
        coverUrl: clearCover ? '' : coverUrl,
        saving: saving ?? this.saving,
        submitted: submitted ?? this.submitted,
        saved: saved ?? this.saved,
        errorMessage: errorMessage,
        errorSeq: errorSeq,
      );

  RegistrationEditorState withError(String message) => RegistrationEditorState(
        editing: editing,
        draft: draft,
        cover: cover,
        coverUrl: coverUrl,
        submitted: submitted,
        errorMessage: message,
        errorSeq: errorSeq + 1,
      );

  @override
  List<Object?> get props => [editing, draft, cover?.path, coverUrl, saving, submitted, saved, errorMessage, errorSeq];
}

/// Formulário do evento com inscrição (admin): cria ou edita.
class RegistrationEditorCubit extends Cubit<RegistrationEditorState> {
  final ManageRegistrationUseCase manageRegistrationUseCase;
  final DateTime Function() now;

  RegistrationEditorCubit(this.manageRegistrationUseCase, {DateTime Function()? now})
      : now = now ?? DateTime.now,
        super(const RegistrationEditorState());

  void start({NewsDTO? editing, required String region}) {
    emit(editing == null
        ? RegistrationEditorState(draft: RegistrationDraft.blank(region: region, now: now()))
        : RegistrationEditorState(
            editing: editing, draft: RegistrationDraft.of(editing), coverUrl: editing.imageUrl));
  }

  void update(RegistrationDraft draft) => emit(state.copyWith(draft: draft));

  void setCover(File? file) => emit(file == null ? state.copyWith(clearCover: true) : state.copyWith(cover: file));

  void addQuestion() {
    if (state.draft.questions.length >= RegistrationEvent.maxQuestions) return;
    update(state.draft.copyWith(
      questions: [...state.draft.questions, RegistrationQuestion(id: RegistrationQuestion.newId())],
    ));
  }

  void removeQuestion(String id) =>
      update(state.draft.copyWith(questions: state.draft.questions.where((q) => q.id != id).toList()));

  void updateQuestion(RegistrationQuestion question) => update(state.draft.copyWith(questions: [
        for (final current in state.draft.questions) current.id == question.id ? question : current,
      ]));

  /// Vagas: −/+ de 1 (0 = sem limite).
  void stepSlots(int delta) =>
      update(state.draft.copyWith(slots: (state.draft.slots + delta).clamp(0, RegistrationEvent.maxSlots)));

  /// Vídeos pedidos: −/+ de 1 (0 a 10).
  void stepVideos(int delta) => update(
      state.draft.copyWith(videos: (state.draft.videos + delta).clamp(0, RegistrationRequirements.maxVideos)));

  Future<void> save({required String authorId}) async {
    if (state.saving) return;
    emit(state.copyWith(submitted: true));
    if (state.draft.validate(now(), editing: state.editing != null) != null) return;
    emit(state.copyWith(saving: true));
    final card = state.draft.toNews(base: state.editing, authorId: authorId, imageUrl: state.coverUrl);
    final response = state.editing == null
        ? (await manageRegistrationUseCase.create(card, cover: state.cover)).map((_) {})
        : await manageRegistrationUseCase.update(card, cover: state.cover);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(saving: false).withError(failure.toString())),
      (_) => emit(state.copyWith(saving: false, saved: true)),
    );
  }
}
