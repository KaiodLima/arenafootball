import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/utils/refresh_waiter.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_ranking_usecases.dart';

class FreeKickRankingState extends Equatable {
  final FreeKickRankingScope scope;

  /// Só a região escolhida no app (falso = o app inteiro).
  final bool onlyRegion;
  final String uid;
  final String regionId;
  final String regionName;
  final FreeKickRankingBoard board;
  final bool loading;
  final bool failed;

  const FreeKickRankingState({
    this.scope = FreeKickRankingScope.week,
    this.onlyRegion = false,
    this.uid = '',
    this.regionId = '',
    this.regionName = '',
    this.board = FreeKickRankingBoard.empty,
    this.loading = true,
    this.failed = false,
  });

  bool get guest => uid.isEmpty;

  /// Dá para filtrar pela região (há uma escolhida com id).
  bool get canFilterRegion => regionId.isNotEmpty;

  FreeKickRankingState copyWith({
    FreeKickRankingScope? scope,
    bool? onlyRegion,
    String? uid,
    String? regionId,
    String? regionName,
    FreeKickRankingBoard? board,
    bool? loading,
    bool? failed,
  }) =>
      FreeKickRankingState(
        scope: scope ?? this.scope,
        onlyRegion: onlyRegion ?? this.onlyRegion,
        uid: uid ?? this.uid,
        regionId: regionId ?? this.regionId,
        regionName: regionName ?? this.regionName,
        board: board ?? this.board,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
      );

  @override
  List<Object?> get props => [scope, onlyRegion, uid, regionId, regionName, board, loading, failed];
}

/// Ranking do Desafio de Falta: aba Semana/Geral e o filtro da região.
class FreeKickRankingCubit extends Cubit<FreeKickRankingState> with RefreshWaiter {
  final GetFreeKickRankingCacheFirstUseCase _getRanking;
  final DateTime Function() _now;

  StreamSubscription? _sub;

  FreeKickRankingCubit(this._getRanking, {DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(const FreeKickRankingState());

  DateTime get now => _now();

  void load({required String uid, String regionId = '', String regionName = ''}) {
    emit(state.copyWith(uid: uid, regionId: regionId, regionName: regionName));
    _listen();
  }

  void selectScope(FreeKickRankingScope scope) {
    if (scope == state.scope) return;
    emit(state.copyWith(scope: scope, board: FreeKickRankingBoard.empty));
    _listen();
  }

  void toggleRegion() {
    if (!state.canFilterRegion) return;
    emit(state.copyWith(onlyRegion: !state.onlyRegion, board: FreeKickRankingBoard.empty));
    _listen();
  }

  /// Puxar para atualizar: lê de novo ignorando a validade do cache.
  Future<void> refresh() async {
    final done = startRefreshWait();
    _listen(force: true);
    await done;
  }

  void _listen({bool force = false}) {
    _sub?.cancel();
    if (!force) emit(state.copyWith(loading: true, failed: false));
    _sub = _getRanking(
      scope: state.scope,
      uid: state.uid,
      regionId: state.onlyRegion ? state.regionId : '',
      now: _now(),
      force: force,
    ).listen((result) {
      markResponded();
      if (result.isLeft) {
        emit(state.copyWith(loading: false, failed: state.board.top.isEmpty));
      } else {
        emit(state.copyWith(loading: false, failed: false, board: result.right));
      }
    }, onDone: () {
      markResponded();
      if (state.loading) emit(state.copyWith(loading: false));
    });
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
