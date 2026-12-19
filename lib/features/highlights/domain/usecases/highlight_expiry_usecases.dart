import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/domain/repositories/highlight_expiry_repository_interface.dart';

/// Prazo dos destaques (`config/destaques`), sempre do Firestore.
class GetHighlightConfigUseCase {
  final IHighlightExpiryRepository _repository;

  GetHighlightConfigUseCase(this._repository);

  Future<Either<Failure, HighlightConfigDTO>> call() => _repository.getConfig();
}

/// Prazo dos destaques ao vivo, para o `HighlightConfigCubit` global: ligar ou
/// desligar no painel chega na hora a todos os aparelhos.
class WatchHighlightConfigUseCase {
  final IHighlightExpiryRepository _repository;

  WatchHighlightConfigUseCase(this._repository);

  Stream<Either<Failure, HighlightConfigDTO>> call() => _repository.watchConfig();
}

/// Admin grava o prazo dos destaques.
class SaveHighlightConfigUseCase {
  final IHighlightExpiryRepository _repository;

  SaveHighlightConfigUseCase(this._repository);

  Future<Either<Failure, void>> call(HighlightConfigDTO config) => _repository.saveConfig(config);
}

/// O destaque ao vivo (o vídeo premiado muda o prazo pelo servidor).
class WatchHighlightUseCase {
  final IHighlightExpiryRepository _repository;

  WatchHighlightUseCase(this._repository);

  Stream<Either<Failure, HighlightDTO?>> call(String id) => _repository.watchHighlight(id);
}

/// Vídeos do destaque já contados hoje para a conta.
class WatchHighlightVideoDayUseCase {
  final IHighlightExpiryRepository _repository;

  WatchHighlightVideoDayUseCase(this._repository);

  Stream<Either<Failure, HighlightVideoDay>> call(String userId) => _repository.watchVideoDay(userId);
}

/// "Renovar prazo" do admin.
class RenewHighlightUseCase {
  final IHighlightExpiryRepository _repository;

  RenewHighlightUseCase(this._repository);

  Future<Either<Failure, void>> call({required String id, required DateTime until}) =>
      _repository.renewHighlight(id: id, until: until);
}
