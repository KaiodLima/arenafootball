import 'dart:async';

import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/player_cutout_usecase.dart';

/// Recorte do atleta (foto sem fundo) nas telas de arte do atleta: começa
/// quando a foto é conhecida, mostra "Recortando…" enquanto processa e troca
/// a foto pelo recorte quando termina. Foto da galeria: o recorte dela (ou o
/// próprio PNG sem fundo), só no aparelho. Sem o caso de uso (testes), nada.
mixin ArtCutoutLogic {
  PlayerCutoutUseCase? get cutouts;
  bool get isClosed;

  /// Grava no estado: [busy], quando [cutout] vem, o recorte (nulo = sem), e
  /// [unavailable] = não há recorte neste aparelho (chave desabilitada).
  void emitCutout({required bool busy, String? Function()? cutout, bool? unavailable});

  int _cutoutRun = 0;
  PlayerCutoutRequest? _athleteRequest;
  String? _athleteCutout;

  /// Recorte da foto do atleta ([request]); com permissão, envia para todos
  /// em segundo plano (sem segurar a arte).
  Future<void> startCutout(PlayerCutoutRequest request) async {
    _athleteRequest = request;
    final useCase = cutouts;
    if (useCase == null || request.photoUrl.isEmpty) return;
    final run = ++_cutoutRun;
    emitCutout(busy: true);
    final result = await useCase(request);
    if (isClosed || run != _cutoutRun) return;
    _athleteCutout = result.isRight ? result.right.source : null;
    emitCutout(
      busy: false,
      cutout: () => _athleteCutout,
      unavailable: result.isLeft && PlayerCutoutUseCase.isUnavailable(result.left),
    );
    if (result.isRight && result.right.uploadPending) unawaited(useCase.upload(request, result.right.source));
  }

  /// Foto do aparelho [path]: recorta no aparelho (um PNG que já vem sem
  /// fundo vale como recorte); nunca é enviada.
  Future<void> cutoutLocalPhoto(String path) async {
    final run = ++_cutoutRun;
    final useCase = cutouts;
    if (useCase == null) {
      emitCutout(busy: false, cutout: () => null);
      return;
    }
    emitCutout(busy: true, cutout: () => null);
    final result = await useCase.local(path);
    if (isClosed || run != _cutoutRun) return;
    emitCutout(
      busy: false,
      cutout: () => result.isRight ? result.right : null,
      unavailable: result.isLeft && PlayerCutoutUseCase.isUnavailable(result.left),
    );
  }

  /// Volta à foto do atleta: o recorte dela (ou recorta de novo, se não deu).
  void restoreAthleteCutout() {
    final request = _athleteRequest;
    if (_athleteCutout == null && request != null && request.photoUrl.isNotEmpty) {
      unawaited(startCutout(request));
      return;
    }
    ++_cutoutRun;
    emitCutout(busy: false, cutout: () => _athleteCutout);
  }
}
