import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';

enum HighlightVideoStatus {
  idle,

  /// Carregando/mostrando o vídeo.
  loading,

  /// Assistiu: esperando o servidor mudar o prazo.
  waiting,

  /// Passou do tempo esperado; o vídeo é contado sozinho depois.
  slow,

  /// O prazo subiu (+1 dia) ou o vídeo contou para a reativação.
  granted,

  /// O vencido voltou ao carrossel.
  reactivated,

  /// Fechou o vídeo antes do fim.
  incomplete,

  /// Sem vídeo agora.
  failed,

  /// Já assistiu os vídeos de hoje: volte amanhã.
  limit;

  bool get busy => this == loading || this == waiting;
}

class HighlightVideoState extends Equatable {
  /// O destaque ao vivo (o inicial até o 1º dado).
  final HighlightDTO highlight;

  /// Vídeos do destaque já contados hoje para a conta.
  final HighlightVideoDay videoDay;
  final HighlightVideoStatus status;

  const HighlightVideoState({
    required this.highlight,
    this.videoDay = const HighlightVideoDay(),
    this.status = HighlightVideoStatus.idle,
  });

  HighlightVideoState copyWith({HighlightDTO? highlight, HighlightVideoDay? videoDay, HighlightVideoStatus? status}) =>
      HighlightVideoState(
        highlight: highlight ?? this.highlight,
        videoDay: videoDay ?? this.videoDay,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => [highlight, videoDay, status];
}

/// Vídeo premiado do destaque do parceiro ("+1 dia" no ar, reativar vencido),
/// como o `AlbumCubit.watchTradeVideo`: mostra o vídeo com o `custom_data`
/// `destaque:<id>`; o Google avisa o servidor (`adReward`), que muda o
/// `exibeAte`/`videosReativar`; a tela espera a mudança pelo stream do
/// destaque, com aviso depois de [grantTimeout].
class HighlightVideoCubit extends Cubit<HighlightVideoState> {
  final WatchHighlightUseCase _watchHighlight;
  final WatchHighlightVideoDayUseCase _watchVideoDay;

  /// SDK do AdMob (nulo = sem vídeo, ex.: testes).
  final AdsService? ads;
  final Duration grantTimeout;

  /// Relógio (teste).
  final DateTime Function() now;

  HighlightVideoCubit(
    this._watchHighlight,
    this._watchVideoDay, {
    required HighlightDTO highlight,
    this.ads,
    this.grantTimeout = const Duration(seconds: 30),
    DateTime Function()? now,
  })  : now = now ?? DateTime.now,
        super(HighlightVideoState(highlight: highlight));

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _timer;
  String _userId = '';

  /// Assinatura do prazo antes do vídeo atual: mudou = o vídeo valeu.
  String? _before;
  bool _wasExpired = false;

  static String _signatureOf(HighlightDTO h) =>
      '${h.expiresAt?.millisecondsSinceEpoch}|${h.reactivateVideos}|${h.expired}|${h.isVisible}';

  void start({required String userId}) {
    _userId = userId;
    _subscriptions
      ..add(_watchHighlight(state.highlight.id).listen((response) {
        if (isClosed || response.isLeft) return;
        final highlight = response.right;
        if (highlight == null) return;
        _onHighlight(highlight);
      }))
      ..add(_watchVideoDay(userId).listen((response) {
        if (isClosed || response.isLeft) return;
        emit(state.copyWith(videoDay: response.right));
      }));
  }

  void _onHighlight(HighlightDTO highlight) {
    final before = _before;
    final changed = before != null && _signatureOf(highlight) != before;
    if (!changed) {
      emit(state.copyWith(highlight: highlight));
      return;
    }
    _before = null;
    _timer?.cancel();
    emit(state.copyWith(highlight: highlight, status: _grantedStatus(highlight)));
  }

  HighlightVideoStatus _grantedStatus(HighlightDTO highlight) =>
      _wasExpired && highlight.isVisible && !highlight.expired
          ? HighlightVideoStatus.reactivated
          : HighlightVideoStatus.granted;

  /// Vídeos que ainda dá para assistir hoje.
  int videosLeftToday(HighlightConfigDTO config) =>
      highlightVideosLeftToday(perDay: config.videosPerDay, day: state.videoDay, now: now());

  /// Mostra o vídeo premiado (no limite do dia, só avisa).
  Future<void> watchVideo(HighlightConfigDTO config) async {
    final service = ads;
    if (service == null || _userId.isEmpty || state.status.busy) return;
    if (videosLeftToday(config) <= 0) {
      emit(state.copyWith(status: HighlightVideoStatus.limit));
      return;
    }
    final signature = _signatureOf(state.highlight);
    _wasExpired = HighlightExpiry.of(state.highlight, config, now()).isExpired;
    emit(state.copyWith(status: HighlightVideoStatus.loading));
    final outcome = await service.showRewarded(
      userId: _userId,
      customData: '$highlightRewardPrefix${state.highlight.id}',
    );
    if (isClosed) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        // O prazo pode ter mudado enquanto o vídeo rodava.
        if (_signatureOf(state.highlight) != signature) {
          emit(state.copyWith(status: _grantedStatus(state.highlight)));
          return;
        }
        _before = signature;
        emit(state.copyWith(status: HighlightVideoStatus.waiting));
        _timer?.cancel();
        _timer = Timer(grantTimeout, () {
          if (!isClosed && state.status == HighlightVideoStatus.waiting) {
            emit(state.copyWith(status: HighlightVideoStatus.slow));
          }
        });
      case RewardedOutcome.dismissed:
        emit(state.copyWith(status: HighlightVideoStatus.incomplete));
      case RewardedOutcome.failed:
        emit(state.copyWith(status: HighlightVideoStatus.failed));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    return super.close();
  }
}
