import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/repositories/showcase_repository_interface.dart';

/// A vitrine da conta ao vivo (nula = ainda não montada).
class WatchShowcaseUseCase {
  final IShowcaseRepository _repository;

  WatchShowcaseUseCase(this._repository);

  Stream<Either<Failure, ShowcaseDTO?>> call(String userId) => _repository.watch(userId);
}

/// Salva a vitrine: envia antes a capa nova e as fotos novas da galeria
/// (`vitrines/<uid>/`, compressão do `StorageUploadService`) e grava as URLs.
class SaveShowcaseUseCase {
  final IShowcaseRepository _repository;
  final StorageUploadService _storage;

  SaveShowcaseUseCase(this._repository, this._storage);

  /// [cover]: capa nova (nula = mantém a do [showcase]). [photos]: arquivos das
  /// fotos novas, pelo id da foto na galeria (a URL vazia é preenchida aqui).
  Future<Either<Failure, ShowcaseDTO>> call(
    ShowcaseDTO showcase, {
    File? cover,
    Map<String, File> photos = const {},
  }) async {
    final folder = StorageFolder.showcase(showcase.userId);
    var coverUrl = showcase.coverUrl;
    if (cover != null) {
      final upload = await _storage.uploadImage(
        file: cover,
        folder: folder,
        fileName: 'capa_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (upload.isLeft) return Left(upload.left);
      coverUrl = upload.right;
    }
    final list = <ShowcasePhoto>[];
    for (final photo in showcase.photos) {
      final file = photos[photo.id];
      if (file == null) {
        // Foto nova sem arquivo (não deveria acontecer): fica de fora.
        if (photo.url.isNotEmpty) list.add(photo);
        continue;
      }
      final upload = await _storage.uploadImage(file: file, folder: folder, fileName: 'foto_${photo.id}');
      if (upload.isLeft) return Left(upload.left);
      list.add(photo.copyWith(url: upload.right));
    }
    final ready = showcase.copyWith(coverUrl: coverUrl, photos: list);
    final saved = await _repository.save(ready);
    return saved.isLeft ? Left(saved.left) : Right(ready);
  }
}
