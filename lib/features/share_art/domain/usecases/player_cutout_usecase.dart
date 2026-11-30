import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/background_remover.dart';
import 'package:arena_soccer/core/services/cutout_cache.dart';
import 'package:arena_soccer/features/players/domain/usecases/save_player_cutout_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';

/// Recorte do atleta (foto sem fundo) para as artes:
/// 1. recorte guardado no atleta e ainda da foto atual → usa direto;
/// 2. recorte desta foto já feito no aparelho → usa o arquivo;
/// 3. senão, recorta no aparelho ([BackgroundRemover]) e guarda no aparelho.
/// Com permissão ([PlayerCutoutRequest.canSave]), o recorte do aparelho fica
/// [PlayerCutout.uploadPending] e o [upload] o grava para todos. Sem recorte
/// possível = `Left` (a arte segue com a foto normal).
class PlayerCutoutUseCase {
  final BackgroundRemover _remover;
  final CutoutCache _cache;
  final ImageBytesLoader _loader;
  final SavePlayerCutoutUseCase _save;

  PlayerCutoutUseCase(this._remover, this._cache, this._loader, this._save);

  static Failure _none(String message) => ErrorWithMessage(message, code: 'no-cutout');

  Future<Either<Failure, PlayerCutout>> call(PlayerCutoutRequest request) async {
    if (request.photoUrl.isEmpty) return Left(_none('sem foto'));
    if (request.hasValidStored) return Right(PlayerCutout(request.storedUrl));
    final path = await _cutoutOf(request.photoUrl);
    if (path == null) return Left(_none('recorte indisponível'));
    return Right(PlayerCutout(path, uploadPending: request.canSave));
  }

  /// Recorte de uma foto do aparelho (galeria; um PNG sem fundo vale como
  /// recorte): só no aparelho, nunca enviado.
  Future<Either<Failure, String>> local(String path) async {
    final cutout = await _cutoutOf(path);
    return cutout == null ? Left(_none('recorte indisponível')) : Right(cutout);
  }

  /// Envia o recorte do aparelho [path] e grava no atleta (só com permissão).
  Future<Either<Failure, String>> upload(PlayerCutoutRequest request, String path) async {
    if (!request.canSave || request.playerId.isEmpty) return Left(_none('sem permissão'));
    return _save(playerId: request.playerId, cutout: File(path), source: request.photoUrl, season: request.season);
  }

  Future<String?> _cutoutOf(String source) async {
    final cached = await _cache.pathFor(source);
    if (cached != null) return cached;
    final bytes = await _loader.load(source);
    if (bytes == null || bytes.isEmpty) return null;
    // PNG que já vem sem fundo (galeria): usa ele mesmo, sem o modelo.
    final png = await _remover.alreadyCutout(bytes) ?? await _remover.remove(bytes);
    if (png == null || png.isEmpty) return null;
    return _cache.save(source, png);
  }
}
