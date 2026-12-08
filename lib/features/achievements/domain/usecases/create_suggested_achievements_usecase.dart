import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/achievements/data/dtos/achievement_dto.dart';
import 'package:arena_soccer/features/achievements/domain/repositories/achievements_repository_interface.dart';
import 'package:arena_soccer/features/achievements/domain/suggested_achievements.dart';

/// Admin cria as conquistas sugeridas ([suggestedAchievements]) de uma vez;
/// com [only], só essas (as que faltam no catálogo).
class CreateSuggestedAchievementsUseCase {
  final IAchievementsRepository _repository;

  CreateSuggestedAchievementsUseCase(this._repository);

  Future<Either<Failure, void>> call({List<AchievementDTO>? only}) =>
      _repository.createAchievements(only ?? suggestedAchievements());
}
