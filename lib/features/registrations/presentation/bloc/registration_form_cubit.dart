import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/registration_usecase.dart';

class RegistrationFormState extends Equatable {
  final NewsDTO? news;

  /// Inscrição em edição; nula = nova.
  final RegistrationEntry? editing;
  final RegistrationFormData data;
  final bool saving;

  /// Tentou enviar: os erros aparecem.
  final bool submitted;

  /// Enviada (a tela fecha).
  final bool saved;
  final String errorMessage;
  final int errorSeq;

  const RegistrationFormState({
    this.news,
    this.editing,
    this.data = const RegistrationFormData(),
    this.saving = false,
    this.submitted = false,
    this.saved = false,
    this.errorMessage = '',
    this.errorSeq = 0,
  });

  RegistrationEvent get event => news?.registration ?? const RegistrationEvent();

  RegistrationFormState copyWith({
    RegistrationFormData? data,
    bool? saving,
    bool? submitted,
    bool? saved,
  }) =>
      RegistrationFormState(
        news: news,
        editing: editing,
        data: data ?? this.data,
        saving: saving ?? this.saving,
        submitted: submitted ?? this.submitted,
        saved: saved ?? this.saved,
        errorMessage: errorMessage,
        errorSeq: errorSeq,
      );

  RegistrationFormState withError(String message) => RegistrationFormState(
        news: news,
        editing: editing,
        data: data,
        submitted: submitted,
        errorMessage: message,
        errorSeq: errorSeq + 1,
      );

  @override
  List<Object?> get props => [news, editing, data, saving, submitted, saved, errorMessage, errorSeq];
}

/// Formulário de inscrição preenchido pelo próprio atleta: valida, envia a
/// foto e grava (nova ou correção enquanto não aprovada).
class RegistrationFormCubit extends Cubit<RegistrationFormState> {
  final RegistrationUseCase registrationUseCase;
  final DateTime Function() now;

  RegistrationFormCubit(this.registrationUseCase, {DateTime Function()? now})
      : now = now ?? DateTime.now,
        super(const RegistrationFormState());

  void start({required NewsDTO news, RegistrationEntry? editing, String defaultName = ''}) {
    emit(RegistrationFormState(
      news: news,
      editing: editing,
      data: editing == null ? RegistrationFormData.blank(name: defaultName) : RegistrationFormData.of(editing),
    ));
  }

  void update(RegistrationFormData data) => emit(state.copyWith(data: data));

  void setPhoto(File file) => update(state.data.copyWith(photo: file));

  void setAnswer(String questionId, String value) =>
      update(state.data.copyWith(answers: {...state.data.answers, questionId: value}));

  Future<void> submit({required String userId}) async {
    final news = state.news;
    if (news == null || state.saving || userId.isEmpty) return;
    emit(state.copyWith(submitted: true));
    if (state.data.validate(state.event, now()) != null) return;
    emit(state.copyWith(saving: true));
    final response = await registrationUseCase.submit(
      eventId: news.id,
      userId: userId,
      event: state.event,
      data: state.data,
      isNew: state.editing == null,
    );
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(saving: false).withError(failure.toString())),
      (_) => emit(state.copyWith(saving: false, saved: true)),
    );
  }
}
