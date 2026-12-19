import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/registration_usecase.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_state.dart';

/// Página do evento com inscrição: ouve o card, a inscrição da conta, os
/// vídeos contados pelo servidor e a contagem de vagas; mostra o vídeo do
/// requisito e cancela a inscrição (o admin encerra/reabre aqui também).
class RegistrationCubit extends Cubit<RegistrationState> {
  final RegistrationUseCase registrationUseCase;

  /// SDK do AdMob para o vídeo do requisito (nulo = sem vídeo, ex.: testes).
  final AdsService? ads;

  /// Quanto esperar o servidor contar o vídeo antes do aviso.
  final Duration videoGrantTimeout;

  /// Relógio (teste).
  final DateTime Function() now;

  RegistrationCubit(
    this.registrationUseCase, {
    this.ads,
    this.videoGrantTimeout = const Duration(seconds: 30),
    DateTime Function()? now,
  })  : now = now ?? DateTime.now,
        super(const RegistrationState());

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _videoTimer;

  /// Vídeos contados antes do vídeo atual: subiu = o vídeo valeu.
  int? _videosBefore;
  String _userId = '';
  String _eventId = '';

  /// [initial] (do feed) aparece na hora, antes do primeiro dado.
  void start({required String id, NewsDTO? initial, String? userId}) {
    _eventId = id;
    _userId = userId ?? '';
    if (initial != null) emit(state.copyWith(news: initial, loading: false));
    _subscriptions
      ..add(registrationUseCase.watch(id).listen((response) {
        if (isClosed) return;
        response.fold(
          (failure) =>
              emit(state.copyWith(loading: false).withNotice(RegistrationNotice.error, message: failure.toString())),
          (news) => emit(news == null
              ? state.copyWith(loading: false, notFound: true)
              : state.copyWith(news: news, loading: false)),
        );
      }))
      ..add(registrationUseCase.watchTally(id).listen((response) {
        if (isClosed) return;
        response.fold((_) {}, (tally) => emit(state.copyWith(tally: tally)));
      }));
    if (_userId.isEmpty) {
      emit(state.copyWith(entryLoaded: true));
      return;
    }
    _subscriptions
      ..add(registrationUseCase.watchMyEntry(eventId: id, userId: _userId).listen((response) {
        if (isClosed) return;
        response.fold(
          (_) => emit(state.copyWith(entryLoaded: true)),
          (entry) => emit(entry == null
              ? state.copyWith(clearEntry: true, entryLoaded: true)
              : state.copyWith(entry: entry, entryLoaded: true)),
        );
      }))
      ..add(registrationUseCase.watchVideos(eventId: id, userId: _userId).listen((response) {
        if (isClosed || response.isLeft) return;
        final videos = response.right;
        final before = _videosBefore;
        final granted = before != null && videos > before;
        if (granted) {
          _videosBefore = null;
          _videoTimer?.cancel();
        }
        emit(state.copyWith(
          videosDone: videos,
          videoStatus: granted ? RegistrationVideoStatus.granted : null,
        ));
      }));
  }

  /// O vídeo do requisito pode aparecer agora.
  bool get canWatchVideo => ads != null && _userId.isNotEmpty && !state.videoStatus.busy;

  /// Mostra o vídeo premiado. Assistido até o fim, o Google avisa o servidor
  /// (`custom_data` `inscricao:<id>`), que conta +1 vídeo; a tela espera o
  /// contador subir pelo stream.
  Future<void> watchVideo() async {
    final service = ads;
    if (service == null || _userId.isEmpty || state.videoStatus.busy) return;
    final before = state.videosDone;
    emit(state.copyWith(videoStatus: RegistrationVideoStatus.loading));
    final outcome = await service.showRewarded(userId: _userId, customData: '$registrationRewardPrefix$_eventId');
    if (isClosed) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        // O contador pode ter subido enquanto o vídeo rodava.
        if (state.videosDone > before) {
          emit(state.copyWith(videoStatus: RegistrationVideoStatus.granted));
          return;
        }
        _videosBefore = before;
        emit(state.copyWith(videoStatus: RegistrationVideoStatus.waiting));
        _videoTimer?.cancel();
        _videoTimer = Timer(videoGrantTimeout, () {
          if (!isClosed && state.videoStatus == RegistrationVideoStatus.waiting) {
            emit(state.copyWith(videoStatus: RegistrationVideoStatus.slow));
          }
        });
      case RewardedOutcome.dismissed:
        emit(state.copyWith(videoStatus: RegistrationVideoStatus.incomplete));
      case RewardedOutcome.failed:
        emit(state.copyWith(videoStatus: RegistrationVideoStatus.failed));
    }
  }

  /// Cancela a própria inscrição (antes da aprovação).
  Future<void> cancel() async {
    final entry = state.entry;
    if (entry == null || !entry.editable || state.busy) return;
    emit(state.copyWith(busy: true));
    final response = await registrationUseCase.cancel(eventId: _eventId, userId: _userId);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.withNotice(RegistrationNotice.error, message: failure.toString())),
      (_) => emit(state.copyWith(clearEntry: true).withNotice(RegistrationNotice.cancelled)),
    );
  }

  /// "Encerrar agora" / "Reabrir" (admin).
  Future<void> setClosed(bool closed) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final response = await registrationUseCase.setClosed(_eventId, closed: closed);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.withNotice(RegistrationNotice.error, message: failure.toString())),
      (_) => emit(state.withNotice(closed ? RegistrationNotice.closed : RegistrationNotice.reopened)),
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _videoTimer?.cancel();
    return super.close();
  }
}
