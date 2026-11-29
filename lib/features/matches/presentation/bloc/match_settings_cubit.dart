import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/match_settings_usecases.dart';

/// Resultado da última gravação (snackbar).
enum MatchSettingsSaveResult { none, saved, failed }

class MatchSettingsState extends Equatable {
  final bool loaded;
  final MatchSettingsDTO settings;
  final bool saving;
  final MatchSettingsSaveResult result;
  final String? failure;

  const MatchSettingsState({
    this.loaded = false,
    this.settings = const MatchSettingsDTO(),
    this.saving = false,
    this.result = MatchSettingsSaveResult.none,
    this.failure,
  });

  MatchSettingsState copyWith({
    bool? loaded,
    MatchSettingsDTO? settings,
    bool? saving,
    MatchSettingsSaveResult? result,
    String? failure,
  }) =>
      MatchSettingsState(
        loaded: loaded ?? this.loaded,
        settings: settings ?? this.settings,
        saving: saving ?? this.saving,
        result: result ?? MatchSettingsSaveResult.none,
        failure: failure,
      );

  @override
  List<Object?> get props => [loaded, settings, saving, result, failure];
}

/// Painel do admin → "Partidas": início automático das partidas novas
/// (`config/partidas.inicioAutomatico`). Grava ao tocar na chave.
class MatchSettingsCubit extends Cubit<MatchSettingsState> {
  final GetMatchSettingsUseCase _get;
  final SaveMatchSettingsUseCase _save;

  MatchSettingsCubit(this._get, this._save) : super(const MatchSettingsState());

  Future<void> load() async {
    final response = await _get();
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(loaded: true, failure: failure.toString())),
      (settings) => emit(state.copyWith(loaded: true, settings: settings)),
    );
  }

  Future<void> setAutoStart(bool value) async {
    if (state.saving) return;
    final previous = state.settings;
    final next = MatchSettingsDTO(autoStart: value);
    emit(state.copyWith(settings: next, saving: true));
    final response = await _save(next);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(
        settings: previous,
        saving: false,
        result: MatchSettingsSaveResult.failed,
        failure: failure.toString(),
      )),
      (_) => emit(state.copyWith(saving: false, result: MatchSettingsSaveResult.saved)),
    );
  }
}
