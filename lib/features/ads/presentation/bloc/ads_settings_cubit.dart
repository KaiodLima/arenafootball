import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/usecases/ads_config_usecases.dart';

/// Resultado da última gravação (snackbar).
enum AdsSettingsSaveResult { none, saved, failed }

class AdsSettingsState extends Equatable {
  final bool loaded;
  final AdsConfigDTO config;
  final bool saving;
  final AdsSettingsSaveResult result;
  final String? failure;

  const AdsSettingsState({
    this.loaded = false,
    this.config = const AdsConfigDTO(),
    this.saving = false,
    this.result = AdsSettingsSaveResult.none,
    this.failure,
  });

  AdsSettingsState copyWith({
    bool? loaded,
    AdsConfigDTO? config,
    bool? saving,
    AdsSettingsSaveResult? result,
    String? failure,
  }) =>
      AdsSettingsState(
        loaded: loaded ?? this.loaded,
        config: config ?? this.config,
        saving: saving ?? this.saving,
        result: result ?? AdsSettingsSaveResult.none,
        failure: failure,
      );

  @override
  List<Object?> get props => [loaded, config, saving, result, failure];
}

/// Painel do admin → "Anúncios" (`config/anuncios`): liga/desliga, intervalo
/// do feed e banner. Grava a cada mudança, como o "Início das partidas".
class AdsSettingsCubit extends Cubit<AdsSettingsState> {
  final GetAdsConfigUseCase _get;
  final SaveAdsConfigUseCase _save;

  AdsSettingsCubit(this._get, this._save) : super(const AdsSettingsState());

  Future<void> load() async {
    final response = await _get();
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(loaded: true, failure: failure.toString())),
      (config) => emit(state.copyWith(loaded: true, config: config)),
    );
  }

  Future<void> setEnabled(bool value) => _apply(state.config.copyWith(enabled: value));

  Future<void> setBanner(bool value) => _apply(state.config.copyWith(banner: value));

  Future<void> setVideoPack(bool value) => _apply(state.config.copyWith(videoPack: value));

  /// −/+ nos vídeos premiados por dia, dentro da faixa.
  Future<void> changeVideosPerDay(int delta) {
    final next =
        (state.config.videosPerDay + delta).clamp(AdsConfigDTO.minVideosPerDay, AdsConfigDTO.maxVideosPerDay).toInt();
    if (next == state.config.videosPerDay) return Future.value();
    return _apply(state.config.copyWith(videosPerDay: next));
  }

  Future<void> setVideoTrade(bool value) => _apply(state.config.copyWith(videoTrade: value));

  /// −/+ nas trocas liberadas por vídeo por dia, dentro da faixa.
  Future<void> changeTradeVideosPerDay(int delta) {
    final next = (state.config.tradeVideosPerDay + delta)
        .clamp(AdsConfigDTO.minTradeVideosPerDay, AdsConfigDTO.maxTradeVideosPerDay)
        .toInt();
    if (next == state.config.tradeVideosPerDay) return Future.value();
    return _apply(state.config.copyWith(tradeVideosPerDay: next));
  }

  /// Liga/desliga o vídeo que dá uma vida extra no Desafio de Falta.
  Future<void> setVideoFreeKick(bool value) => _apply(state.config.copyWith(videoFreeKick: value));

  /// −/+ nos vídeos que liberam um espaço de lance no Desafio de Falta (1 a 10).
  Future<void> changeFreeKickSlotVideos(int delta) {
    final next = (state.config.freeKickSlotVideos + delta)
        .clamp(AdsConfigDTO.minFreeKickSlotVideos, AdsConfigDTO.maxFreeKickSlotVideos)
        .toInt();
    if (next == state.config.freeKickSlotVideos) return Future.value();
    return _apply(state.config.copyWith(freeKickSlotVideos: next));
  }

  /// Liga/desliga o vídeo que dá pontos de troca no álbum.
  Future<void> setVideoPoints(bool value) => _apply(state.config.copyWith(videoPoints: value));

  /// −/+ nos vídeos de pontos por dia (1 a 10).
  Future<void> changePointsVideosPerDay(int delta) {
    final next = (state.config.pointsVideosPerDay + delta)
        .clamp(AdsConfigDTO.minPointsVideosPerDay, AdsConfigDTO.maxPointsVideosPerDay)
        .toInt();
    if (next == state.config.pointsVideosPerDay) return Future.value();
    return _apply(state.config.copyWith(pointsVideosPerDay: next));
  }

  /// −/+ no intervalo do feed, dentro da faixa.
  Future<void> changeFeedInterval(int delta) {
    final next =
        (state.config.feedInterval + delta).clamp(AdsConfigDTO.minFeedInterval, AdsConfigDTO.maxFeedInterval).toInt();
    if (next == state.config.feedInterval) return Future.value();
    return _apply(state.config.copyWith(feedInterval: next));
  }

  Future<void> _apply(AdsConfigDTO next) async {
    if (state.saving) return;
    final previous = state.config;
    emit(state.copyWith(config: next, saving: true));
    final response = await _save(next);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(
        config: previous,
        saving: false,
        result: AdsSettingsSaveResult.failed,
        failure: failure.toString(),
      )),
      (_) => emit(state.copyWith(saving: false, result: AdsSettingsSaveResult.saved)),
    );
  }
}
