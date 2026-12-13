import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/refresh_waiter.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/watch_teams_usecase.dart';
import 'package:arena_soccer/features/teams/presentation/bloc/teams_state.dart';

/// Times da região/temporada em tempo real (aba "Times" da home).
class TeamsCubit extends Cubit<TeamsState> with RefreshWaiter {
  final WatchTeamsUseCase watchTeamsUseCase;
  StreamSubscription<Either<Failure, List<TeamDTO>>>? _subscription;
  String? _region;
  String? _season;

  TeamsCubit(this.watchTeamsUseCase) : super(const LoadingTeamsState());

  void watch({required String region, required String season}) {
    _region = region;
    _season = season;
    emit(LoadingTeamsState(teams: state.teams));
    _subscribe();
  }

  /// "Puxar para atualizar": reabre a escuta (a lista fica na tela).
  Future<void> refresh() async {
    if (_region == null || _season == null) return;
    final done = startRefreshWait();
    _subscribe();
    await done;
  }

  void _subscribe() {
    _subscription?.cancel();
    _subscription = watchTeamsUseCase(region: _region!, season: _season!).listen((response) {
      markResponded();
      response.fold(
        (failure) => emit(ErrorTeamsState(errorMessage: failure.toString(), teams: state.teams)),
        (teams) => emit(SuccessTeamsState(teams: teams)),
      );
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
