import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/repositories/registrations_repository_interface.dart';

/// Lado do atleta: o evento ao vivo, a inscrição da conta, os vídeos
/// contados, a contagem de vagas, enviar e cancelar (e o "Encerrar/Reabrir"
/// do admin, na mesma tela).
class RegistrationUseCase {
  final IRegistrationsRepository _repository;
  final StorageUploadService _storage;

  RegistrationUseCase(this._repository, this._storage);

  Stream<Either<Failure, NewsDTO?>> watch(String id) => _repository.watch(id);

  Stream<Either<Failure, RegistrationEntry?>> watchMyEntry({required String eventId, required String userId}) =>
      _repository.watchMyEntry(eventId: eventId, userId: userId);

  Stream<Either<Failure, int>> watchVideos({required String eventId, required String userId}) =>
      _repository.watchVideos(eventId: eventId, userId: userId);

  Stream<Either<Failure, RegistrationTally>> watchTally(String eventId) => _repository.watchTally(eventId);

  /// Envia a foto nova (pasta `inscricoes/<idEvento>`, perfil de foto 600 px,
  /// nome começando pelo uid: as regras do Storage conferem) e grava a
  /// inscrição.
  Future<Either<Failure, void>> submit({
    required String eventId,
    required String userId,
    required RegistrationEvent event,
    required RegistrationFormData data,
    required bool isNew,
  }) async {
    var imageUrl = data.imageUrl;
    final photo = data.photo;
    if (photo != null) {
      final upload = await _storage.uploadImage(
        file: photo,
        folder: '${StorageFolder.registrations}/$eventId',
        fileName: '${userId}_${DateTime.now().millisecondsSinceEpoch}',
        profile: ImageUploadProfile.photo,
      );
      if (upload.isLeft) return Left(upload.left);
      imageUrl = upload.right;
    }
    final entry = data.toEntry(uid: userId, event: event, imageUrl: imageUrl);
    return _repository.submit(eventId: eventId, entry: entry, isNew: isNew);
  }

  Future<Either<Failure, void>> cancel({required String eventId, required String userId}) =>
      _repository.delete(eventId: eventId, userId: userId);

  Future<Either<Failure, void>> setClosed(String id, {required bool closed}) =>
      _repository.setClosed(id, closed: closed);
}
