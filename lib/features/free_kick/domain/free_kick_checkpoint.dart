import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';

/// Ponto de salvamento do Desafio de Falta: a 1ª fase de um cenário, salva com
/// um vídeo premiado ao entrar nele; as próximas partidas podem começar dali.
class FreeKickCheckpoint {
  const FreeKickCheckpoint._();

  /// 1ª fase do cenário.
  static int levelOf(FreeKickVenue venue) => venue.index * FreeKickVenue.levelsPerVenue + 1;

  /// Oferece salvar: acabou de chegar na 1ª fase de um cenário (depois do
  /// terrão), além do ponto já salvo, fora das partidas de teste do admin.
  static bool offered({required int level, required int goals, required int saved, bool skipped = false}) =>
      level > 1 &&
      !skipped &&
      level > saved &&
      level == levelOf(FreeKickVenue.forLevel(level)) &&
      goals == (level - 1) * FreeKickCareer.goalsPerLevel;
}
