import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';

/// Lances salvos do Desafio de Falta, no aparelho ([uid] vazio = convidado).
class GetFreeKickClipsUseCase {
  final PreferencesService preferences;

  GetFreeKickClipsUseCase(this.preferences);

  Future<FreeKickClipBook> call(String uid) async => FreeKickClipBook.fromJson(await preferences.getFreeKickClips(uid));
}

class SaveFreeKickClipsUseCase {
  final PreferencesService preferences;

  SaveFreeKickClipsUseCase(this.preferences);

  Future<void> call(String uid, FreeKickClipBook book) => preferences.setFreeKickClips(uid, book.toJson());
}
