import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/players/domain/repositories/players_repository_interface.dart';

/// Guarda o recorte da foto do atleta para todos: envia o PNG para
/// `jogadores/` (perfil [ImageUploadProfile.cutout], nunca JPEG) e grava
/// `urlImagemRecorte` + `recorteDe` ([source] = a foto de onde saiu).
/// Devolve a URL do recorte.
class SavePlayerCutoutUseCase {
  final IPlayersRepository _repository;
  final StorageUploadService _storage;

  SavePlayerCutoutUseCase(this._repository, this._storage);

  Future<Either<Failure, String>> call({
    required String playerId,
    required File cutout,
    required String source,
    String? season,
  }) async {
    final upload = await _storage.uploadImage(
      file: cutout,
      folder: StorageFolder.players,
      fileName: 'recorte_${DateTime.now().millisecondsSinceEpoch}',
      profile: ImageUploadProfile.cutout,
    );
    if (upload.isLeft) return Left(upload.left);
    final saved = await _repository.savePlayerCutout(id: playerId, url: upload.right, source: source, season: season);
    return saved.map((_) => upload.right);
  }
}
