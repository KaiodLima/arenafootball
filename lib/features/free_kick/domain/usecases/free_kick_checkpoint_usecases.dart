import 'package:arena_soccer/core/services/preferences_service.dart';

/// Ponto salvo do Desafio de Falta (a fase; 0 = nenhum), no aparelho ([uid]
/// vazio = convidado).
class GetFreeKickCheckpointUseCase {
  final PreferencesService preferences;

  GetFreeKickCheckpointUseCase(this.preferences);

  Future<int> call(String uid) => preferences.getFreeKickCheckpoint(uid);
}

class SaveFreeKickCheckpointUseCase {
  final PreferencesService preferences;

  SaveFreeKickCheckpointUseCase(this.preferences);

  Future<void> call(String uid, int level) => preferences.setFreeKickCheckpoint(uid, level);
}
