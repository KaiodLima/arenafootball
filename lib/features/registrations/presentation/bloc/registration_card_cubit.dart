import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/registration_usecase.dart';

class RegistrationCardState extends Equatable {
  final RegistrationTally tally;

  /// A inscrição da conta (nula = não se inscreveu ou convidado).
  final RegistrationEntry? entry;

  const RegistrationCardState({this.tally = const RegistrationTally(), this.entry});

  @override
  List<Object?> get props => [tally, entry];
}

/// Card do feed: a contagem de vagas (pública) e a inscrição da conta, para
/// o "12/20 vagas" e o "Ver minha inscrição".
class RegistrationCardCubit extends Cubit<RegistrationCardState> {
  final RegistrationUseCase registrationUseCase;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  RegistrationCardCubit(this.registrationUseCase) : super(const RegistrationCardState());

  void start({required String eventId, String? userId}) {
    _subscriptions.add(registrationUseCase.watchTally(eventId).listen((response) {
      if (isClosed || response.isLeft) return;
      emit(RegistrationCardState(tally: response.right, entry: state.entry));
    }));
    if (userId == null || userId.isEmpty) return;
    _subscriptions.add(registrationUseCase.watchMyEntry(eventId: eventId, userId: userId).listen((response) {
      if (isClosed || response.isLeft) return;
      emit(RegistrationCardState(tally: state.tally, entry: response.right));
    }));
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
