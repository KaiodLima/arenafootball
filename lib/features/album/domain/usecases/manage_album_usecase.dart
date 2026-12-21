import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';
import 'package:arena_soccer/features/album/domain/repositories/album_repository_interface.dart';

/// Admin do álbum: eventos (criar, ligar/desligar, apagar) e as figurinhas
/// (com foto própria, geradas do elenco, numeradas em sequência).
class ManageAlbumUseCase {
  final IAlbumRepository _repository;
  final StorageUploadService _storage;

  ManageAlbumUseCase(this._repository, this._storage);

  Stream<Either<Failure, List<AlbumEventDTO>>> watchEvents() => _repository.watchEvents();

  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => _repository.watchStickers(eventId);

  Future<Either<Failure, String>> saveEvent(AlbumEventDTO event) => _repository.saveEvent(event);

  Future<Either<Failure, void>> setMode(String eventId, AlbumEventMode mode) =>
      _repository.setMode(eventId: eventId, mode: mode);

  Future<Either<Failure, void>> deleteEvent(String eventId) => _repository.deleteEvent(eventId);

  /// Acrescenta [added] (ex.: geradas do elenco) e renumera o álbum.
  Future<Either<Failure, void>> addStickers({
    required AlbumEventDTO event,
    required List<StickerDTO> added,
  }) async {
    if (added.isEmpty) return const Right(null);
    final saved = await _repository.saveStickers(eventId: event.id, stickers: added);
    if (saved.isLeft) return saved;
    return _renumber(event);
  }

  /// Grava a figurinha (com [image], sobe a foto nova para `album/` antes).
  Future<Either<Failure, void>> saveSticker({
    required AlbumEventDTO event,
    required StickerDTO sticker,
    File? image,
  }) async {
    var updated = sticker;
    if (image != null) {
      final upload = await _storage.uploadImage(file: image, folder: StorageFolder.album);
      if (upload.isLeft) return Left(upload.left);
      updated = updated.copyWith(imageUrl: upload.right);
    }
    final saved = await _repository.saveStickers(eventId: event.id, stickers: [updated]);
    if (saved.isLeft) return saved;
    return _renumber(event);
  }

  Future<Either<Failure, void>> deleteSticker(AlbumEventDTO event, StickerDTO sticker) async {
    final deleted = await _repository.deleteSticker(eventId: event.id, stickerId: sticker.id);
    if (deleted.isLeft) return deleted;
    return _renumber(event);
  }

  /// Várias figurinhas de uma vez: apaga em lote e renumera uma vez só.
  Future<Either<Failure, void>> deleteStickers(AlbumEventDTO event, List<StickerDTO> stickers) async {
    final ids = [
      for (final s in stickers)
        if (s.id.isNotEmpty) s.id
    ];
    if (ids.isEmpty) return const Right(null);
    final deleted = await _repository.deleteStickers(eventId: event.id, stickerIds: ids);
    if (deleted.isLeft) return deleted;
    return _renumber(event);
  }

  /// Troca só a foto das figurinhas ([photos]: id → URL).
  /// Álbum por campeonato: sobe as fotos [files] e cria uma figurinha por
  /// foto nas vagas livres da página [pageId] (o que passar das vagas fica de
  /// fora); renumera. Devolve quantas entraram.
  Future<Either<Failure, int>> addPhotos({
    required AlbumEventDTO event,
    required String pageId,
    required List<File> files,
    required String Function(int slot) defaultName,
  }) async {
    final current = await _repository.watchStickers(event.id).first;
    if (current.isLeft) return Left(current.left);
    final free = ChampionshipAlbumLayout.freeSlots(pageId, current.right, event.perPage);
    final urls = <String>[];
    for (final file in files.take(free)) {
      final upload = await _storage.uploadImage(file: file, folder: StorageFolder.album);
      if (upload.isLeft) return Left(upload.left);
      urls.add(upload.right);
    }
    final added = ChampionshipAlbumLayout.fromPhotos(
      pageId: pageId,
      imageUrls: urls,
      existing: current.right,
      perPage: event.perPage,
      defaultName: defaultName,
    );
    final saved = await addStickers(event: event, added: added);
    return saved.map((_) => added.length);
  }

  /// Álbum por campeonato: grava as páginas/vagas e renumera (a ordem das
  /// páginas muda a numeração).
  Future<Either<Failure, void>> savePages(AlbumEventDTO event) async {
    final saved = await _repository.saveEvent(event);
    if (saved.isLeft) return Left(saved.left);
    return _renumber(event);
  }

  Future<Either<Failure, void>> updateStickerPhotos(AlbumEventDTO event, Map<String, String> photos) async {
    if (photos.isEmpty) return const Right(null);
    return _repository.updateStickerPhotos(eventId: event.id, photos: photos);
  }

  /// Números em sequência, página por página (só grava o que mudou).
  Future<Either<Failure, void>> _renumber(AlbumEventDTO event) async {
    final current = await _repository.watchStickers(event.id).first;
    if (current.isLeft) return Left(current.left);
    final changed = AlbumLayout.renumber(event, current.right);
    if (changed.isEmpty) return const Right(null);
    return _repository.saveStickers(eventId: event.id, stickers: changed);
  }
}
