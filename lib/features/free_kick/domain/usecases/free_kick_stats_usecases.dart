import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';

/// Recorde do Desafio de Falta guardado no aparelho ([uid] vazio = convidado).
class GetFreeKickStatsUseCase {
  final PreferencesService preferences;

  GetFreeKickStatsUseCase(this.preferences);

  Future<FreeKickStats> call(String uid) async => FreeKickStats.fromJson(await preferences.getFreeKickStats(uid));
}

class SaveFreeKickStatsUseCase {
  final PreferencesService preferences;

  SaveFreeKickStatsUseCase(this.preferences);

  Future<void> call(String uid, FreeKickStats stats) => preferences.setFreeKickStats(uid, stats.toJson());
}
