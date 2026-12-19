import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/manage_registration_usecase.dart';

/// Avisos de uma vez só (snackbar) do painel.
enum RegistrationAdminNotice { approved, rejected, movedToPending, deleted, slotsFull, closed, reopened, error }

class RegistrationAdminState extends Equatable {
  final NewsDTO? news;
  final List<RegistrationEntry> entries;
  final bool loading;
  final bool notFound;

  /// Inscrições com uma resposta a caminho (botões travados).
  final Set<String> busy;
  final RegistrationAdminNotice? notice;
  final String errorMessage;
  final int noticeSeq;

  const RegistrationAdminState({
    this.news,
    this.entries = const [],
    this.loading = true,
    this.notFound = false,
    this.busy = const {},
    this.notice,
    this.errorMessage = '',
    this.noticeSeq = 0,
  });

  RegistrationEvent get event => news?.registration ?? const RegistrationEvent();

  /// Inscrições de um status (sem status ainda = pendentes), na ordem de chegada.
  List<RegistrationEntry> of(RegistrationStatus status) =>
      entries.where((e) => (e.status ?? RegistrationStatus.pending) == status).toList();

  int countOf(RegistrationStatus status) => of(status).length;

  RegistrationAdminState copyWith({
    NewsDTO? news,
    List<RegistrationEntry>? entries,
    bool? loading,
    bool? notFound,
    Set<String>? busy,
  }) =>
      RegistrationAdminState(
        news: news ?? this.news,
        entries: entries ?? this.entries,
        loading: loading ?? this.loading,
        notFound: notFound ?? this.notFound,
        busy: busy ?? this.busy,
        errorMessage: errorMessage,
        noticeSeq: noticeSeq,
      );

  RegistrationAdminState withNotice(RegistrationAdminNotice notice, {String message = '', Set<String>? busy}) =>
      RegistrationAdminState(
        news: news,
        entries: entries,
        loading: loading,
        notFound: notFound,
        busy: busy ?? this.busy,
        notice: notice,
        errorMessage: message,
        noticeSeq: noticeSeq + 1,
      );

  @override
  List<Object?> get props => [news, entries, loading, notFound, busy, notice, errorMessage, noticeSeq];
}

/// Painel dos inscritos (admin): a lista ao vivo, aprovar (sem passar das
/// vagas), rejeitar com motivo, voltar para pendente, apagar e
/// encerrar/reabrir as inscrições.
class RegistrationAdminCubit extends Cubit<RegistrationAdminState> {
  final ManageRegistrationUseCase manageRegistrationUseCase;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  String _eventId = '';

  RegistrationAdminCubit(this.manageRegistrationUseCase) : super(const RegistrationAdminState());

  void start({required String id, NewsDTO? initial}) {
    _eventId = id;
    if (initial != null) emit(state.copyWith(news: initial));
    _subscriptions
      ..add(manageRegistrationUseCase.watch(id).listen((response) {
        if (isClosed) return;
        response.fold(
          (failure) => emit(state.withNotice(RegistrationAdminNotice.error, message: failure.toString())),
          (news) => emit(news == null ? state.copyWith(notFound: true, loading: false) : state.copyWith(news: news)),
        );
      }))
      ..add(manageRegistrationUseCase.watchEntries(id).listen((response) {
        if (isClosed) return;
        response.fold(
          (failure) => emit(
              state.copyWith(loading: false).withNotice(RegistrationAdminNotice.error, message: failure.toString())),
          (entries) => emit(state.copyWith(entries: entries, loading: false)),
        );
      }));
  }

  /// Pode aprovar sem passar das vagas.
  bool canApprove(RegistrationEntry entry) => canApproveRegistration(state.entries, state.event.slots, entry);

  Future<void> approve(RegistrationEntry entry) async {
    if (!canApprove(entry)) {
      emit(state.withNotice(RegistrationAdminNotice.slotsFull));
      return;
    }
    await _answer(entry, RegistrationStatus.approved, '', RegistrationAdminNotice.approved);
  }

  Future<void> reject(RegistrationEntry entry, String reason) =>
      _answer(entry, RegistrationStatus.rejected, reason, RegistrationAdminNotice.rejected);

  /// Volta para pendente (desfaz a resposta ou tira da espera); sem vaga, barra.
  Future<void> moveToPending(RegistrationEntry entry) async {
    final slots = state.event.slots;
    final holding = state.entries.where((e) => e.status?.holdsSlot ?? false).length;
    final holds = entry.status?.holdsSlot ?? true;
    if (slots > 0 && !holds && holding >= slots) {
      emit(state.withNotice(RegistrationAdminNotice.slotsFull));
      return;
    }
    await _answer(entry, RegistrationStatus.pending, '', RegistrationAdminNotice.movedToPending);
  }

  Future<void> _answer(
    RegistrationEntry entry,
    RegistrationStatus status,
    String reason,
    RegistrationAdminNotice done,
  ) async {
    if (state.busy.contains(entry.uid)) return;
    emit(state.copyWith(busy: {...state.busy, entry.uid}));
    final response = await manageRegistrationUseCase.setStatus(
      eventId: _eventId,
      userId: entry.uid,
      status: status,
      reason: reason,
    );
    if (isClosed) return;
    final busy = {...state.busy}..remove(entry.uid);
    response.fold(
      (failure) => emit(state.withNotice(RegistrationAdminNotice.error, message: failure.toString(), busy: busy)),
      (_) => emit(state.withNotice(done, busy: busy)),
    );
  }

  Future<void> delete(RegistrationEntry entry) async {
    if (state.busy.contains(entry.uid)) return;
    emit(state.copyWith(busy: {...state.busy, entry.uid}));
    final response = await manageRegistrationUseCase.delete(eventId: _eventId, userId: entry.uid);
    if (isClosed) return;
    final busy = {...state.busy}..remove(entry.uid);
    response.fold(
      (failure) => emit(state.withNotice(RegistrationAdminNotice.error, message: failure.toString(), busy: busy)),
      (_) => emit(state.withNotice(RegistrationAdminNotice.deleted, busy: busy)),
    );
  }

  Future<void> setClosed(bool closed) async {
    final response = await manageRegistrationUseCase.setClosed(_eventId, closed: closed);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.withNotice(RegistrationAdminNotice.error, message: failure.toString())),
      (_) => emit(state.withNotice(closed ? RegistrationAdminNotice.closed : RegistrationAdminNotice.reopened)),
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
