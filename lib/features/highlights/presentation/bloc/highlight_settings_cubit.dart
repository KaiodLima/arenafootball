import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';

/// Resultado da última gravação (snackbar).
enum HighlightSettingsSaveResult { none, saved, failed }

/// Os cinco números do prazo, com as faixas do [HighlightConfigDTO].
enum HighlightSettingsField {
  initialDays(HighlightConfigDTO.minInitialDays, HighlightConfigDTO.maxInitialDays),
  reactivateVideos(HighlightConfigDTO.minReactivateVideos, HighlightConfigDTO.maxReactivateVideos),
  reactivateDays(HighlightConfigDTO.minReactivateDays, HighlightConfigDTO.maxReactivateDays),
  daysPerVideo(HighlightConfigDTO.minDaysPerVideo, HighlightConfigDTO.maxDaysPerVideo),
  videosPerDay(HighlightConfigDTO.minVideosPerDay, HighlightConfigDTO.maxVideosPerDay);

  final int min;
  final int max;

  const HighlightSettingsField(this.min, this.max);

  int valueOf(HighlightConfigDTO config) => switch (this) {
        initialDays => config.initialDays,
        reactivateVideos => config.reactivateVideos,
        reactivateDays => config.reactivateDays,
        daysPerVideo => config.daysPerVideo,
        videosPerDay => config.videosPerDay,
      };

  HighlightConfigDTO apply(HighlightConfigDTO config, int value) => switch (this) {
        initialDays => config.copyWith(initialDays: value),
        reactivateVideos => config.copyWith(reactivateVideos: value),
        reactivateDays => config.copyWith(reactivateDays: value),
        daysPerVideo => config.copyWith(daysPerVideo: value),
        videosPerDay => config.copyWith(videosPerDay: value),
      };
}

class HighlightSettingsState extends Equatable {
  final bool loaded;
  final HighlightConfigDTO config;
  final bool saving;
  final HighlightSettingsSaveResult result;
  final String? failure;

  const HighlightSettingsState({
    this.loaded = false,
    this.config = const HighlightConfigDTO(),
    this.saving = false,
    this.result = HighlightSettingsSaveResult.none,
    this.failure,
  });

  HighlightSettingsState copyWith({
    bool? loaded,
    HighlightConfigDTO? config,
    bool? saving,
    HighlightSettingsSaveResult? result,
    String? failure,
  }) =>
      HighlightSettingsState(
        loaded: loaded ?? this.loaded,
        config: config ?? this.config,
        saving: saving ?? this.saving,
        result: result ?? HighlightSettingsSaveResult.none,
        failure: failure,
      );

  @override
  List<Object?> get props => [loaded, config, saving, result, failure];
}

/// Painel do admin → "Destaques dos parceiros" (`config/destaques`): liga o
/// prazo e os −/+ dos cinco números. Grava a cada mudança, como "Anúncios".
class HighlightSettingsCubit extends Cubit<HighlightSettingsState> {
  final GetHighlightConfigUseCase _get;
  final SaveHighlightConfigUseCase _save;

  HighlightSettingsCubit(this._get, this._save) : super(const HighlightSettingsState());

  Future<void> load() async {
    final response = await _get();
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(loaded: true, failure: failure.toString())),
      (config) => emit(state.copyWith(loaded: true, config: config)),
    );
  }

  Future<void> setEnabled(bool value) => _apply(state.config.copyWith(enabled: value));

  /// −/+ num dos números, dentro da faixa.
  Future<void> change(HighlightSettingsField field, int delta) {
    final current = field.valueOf(state.config);
    final next = (current + delta).clamp(field.min, field.max).toInt();
    if (next == current) return Future.value();
    return _apply(field.apply(state.config, next));
  }

  Future<void> _apply(HighlightConfigDTO next) async {
    if (state.saving) return;
    final previous = state.config;
    emit(state.copyWith(config: next, saving: true));
    final response = await _save(next);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(
        config: previous,
        saving: false,
        result: HighlightSettingsSaveResult.failed,
        failure: failure.toString(),
      )),
      (_) => emit(state.copyWith(saving: false, result: HighlightSettingsSaveResult.saved)),
    );
  }
}
