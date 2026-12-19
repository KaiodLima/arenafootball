import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/repositories/registrations_repository_interface.dart';

/// Lado do admin: cria/edita o evento (com a capa em `noticias/`), acompanha
/// os inscritos, responde (aprovar/rejeitar/voltar para pendente), apaga e
/// encerra/reabre as inscrições.
class ManageRegistrationUseCase {
  final IRegistrationsRepository _repository;
  final StorageUploadService _storage;

  ManageRegistrationUseCase(this._repository, this._storage);

  Future<Either<Failure, NewsDTO>> _withCover(NewsDTO card, File? cover) async {
    if (cover == null) return Right(card);
    final upload = await _storage.uploadImage(file: cover, folder: StorageFolder.news);
    if (upload.isLeft) return Left(upload.left);
    return Right(card.copyWith(imageUrl: upload.right));
  }

  Future<Either<Failure, String>> create(NewsDTO card, {File? cover}) async {
    final ready = await _withCover(card, cover);
    if (ready.isLeft) return Left(ready.left);
    return _repository.create(ready.right);
  }

  Future<Either<Failure, void>> update(NewsDTO card, {File? cover}) async {
    final ready = await _withCover(card, cover);
    if (ready.isLeft) return Left(ready.left);
    return _repository.update(ready.right);
  }

  Stream<Either<Failure, NewsDTO?>> watch(String id) => _repository.watch(id);

  Stream<Either<Failure, List<RegistrationEntry>>> watchEntries(String eventId) => _repository.watchEntries(eventId);

  Future<Either<Failure, void>> setStatus({
    required String eventId,
    required String userId,
    required RegistrationStatus status,
    String reason = '',
  }) =>
      _repository.setStatus(eventId: eventId, userId: userId, status: status, reason: reason);

  Future<Either<Failure, void>> delete({required String eventId, required String userId}) =>
      _repository.delete(eventId: eventId, userId: userId);

  Future<Either<Failure, void>> setClosed(String id, {required bool closed}) =>
      _repository.setClosed(id, closed: closed);
}
