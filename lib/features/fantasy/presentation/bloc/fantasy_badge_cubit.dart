import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/domain/usecases/fantasy_config_usecases.dart';

class FantasyBadgeState extends Equatable {
  /// Fantasy ativos da temporada (todas as regiões; o selo filtra a escolhida).
  final List<FantasyConfigDTO> active;

  /// Encerrados da temporada (`isFinished`): o menu continua levando a eles.
  final List<FantasyConfigDTO> finished;

  const FantasyBadgeState({this.active = const [], this.finished = const []});

  /// Encerrados que valem para a região [region].
  List<FantasyConfigDTO> finishedForRegion(String region) => [
        for (final config in finished)
          if (config.appliesTo(region)) config,
      ];

  /// Os que valem para a região [region] (vazia = todas).
  List<FantasyConfigDTO> forRegion(String region) => [
        for (final config in active)
          if (config.appliesTo(region)) config,
      ];

  @override
  List<Object?> get props => [active, finished];
}

/// Selo do Arena Fantasy na home: escuta os Fantasy da temporada (uma
/// consulta, cache do Firestore); ativos no selo, encerrados só no menu.
class FantasyBadgeCubit extends Cubit<FantasyBadgeState> {
  final WatchSeasonFantasiesUseCase _watchSeason;

  FantasyBadgeCubit(this._watchSeason) : super(const FantasyBadgeState());

  StreamSubscription<Object?>? _subscription;
  String? _season;

  /// Liga a escuta da [season] (de novo só se a temporada mudar).
  void follow(String season) {
    if (_season == season) return;
    _season = season;
    _subscription?.cancel();
    _subscription = _watchSeason(season).listen((response) {
      if (isClosed) return;
      // Falha: some o selo (não atrapalha a home).
      final all = response.fold((_) => const <FantasyConfigDTO>[], (list) => list);
      emit(FantasyBadgeState(
        active: [
          for (final c in all)
            if (c.active) c
        ],
        finished: [
          for (final c in all)
            if (c.isFinished) c
        ],
      ));
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
