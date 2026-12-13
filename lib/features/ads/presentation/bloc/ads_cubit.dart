import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/usecases/ads_config_usecases.dart';

class AdsState extends Equatable {
  final AdsConfigDTO config;

  /// SDK inicializado e com consentimento para pedir anúncios.
  final bool ready;

  const AdsState({this.config = const AdsConfigDTO(), this.ready = false});

  AdsState copyWith({AdsConfigDTO? config, bool? ready}) =>
      AdsState(config: config ?? this.config, ready: ready ?? this.ready);

  @override
  List<Object?> get props => [config, ready];
}

/// Global: a configuração dos anúncios (`config/anuncios`, cache de 1 h) e
/// se o SDK está pronto. Quem vê anúncio sai do `adsVisible`, com a sessão e
/// a parceria (`watchAdsVisible`).
class AdsCubit extends Cubit<AdsState> {
  final AdsConfigCacheFirstUseCase _config;
  final AdsService _service;
  bool _started = false;

  AdsCubit(this._config, this._service) : super(const AdsState());

  /// Lê a configuração e, só com os anúncios ligados, pede o consentimento e
  /// inicializa o SDK (desligado = nem formulário nem SDK).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await for (final response in _config()) {
      if (isClosed) return;
      if (response.isRight) emit(state.copyWith(config: response.right));
    }
    if (!state.config.enabled || state.ready) return;
    final ready = await _service.start();
    if (isClosed || !ready) return;
    emit(state.copyWith(ready: true));
  }
}
