import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';

/// Prazo de exibição dos destaques dos parceiros.
abstract class IHighlightExpiryRepository {
  Future<Either<Failure, HighlightConfigDTO>> getConfig();

  /// Ao vivo (o `HighlightConfigCubit` global escuta).
  Stream<Either<Failure, HighlightConfigDTO>> watchConfig();

  Future<Either<Failure, void>> saveConfig(HighlightConfigDTO config);

  Stream<Either<Failure, HighlightDTO?>> watchHighlight(String id);

  Stream<Either<Failure, HighlightVideoDay>> watchVideoDay(String userId);

  Future<Either<Failure, void>> renewHighlight({required String id, required DateTime until});
}
