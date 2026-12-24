import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';

/// Prefixo do `custom_data` do vídeo antes do "Abrir no YouTube": o
/// `adReward` não dá prêmio nem grava recibo para ele.
const streamRewardPrefix = 'transmissao:';

/// "Abrir no YouTube" liberado por um vídeo: uma vez por partida por dia
/// (de Brasília), guardado no aparelho.
abstract final class StreamUnlock {
  /// `<idPartida>|<dia de Brasília>`.
  static String key(String matchId, DateTime now) => '$matchId|${PartnerSlots.brasiliaDay(now)}';

  /// Dia da [key] (depois do `|`).
  static String dayOf(String key) => key.contains('|') ? key.substring(key.lastIndexOf('|') + 1) : '';

  /// Pede o vídeo: há anúncio para a conta e a partida ainda não foi liberada hoje.
  static bool needsVideo({required bool adsOn, required bool unlocked}) => adsOn && !unlocked;
}

enum StreamOpenResult { open, incomplete }

/// O que o "Abrir no YouTube" faz: sem vídeo necessário, abre; com vídeo,
/// abre só assistido até o fim ([RewardedOutcome.earned]) e também quando o
/// anúncio falha (não prende o torcedor); fechado antes do fim, não abre.
abstract final class StreamOpenFlow {
  static Future<StreamOpenResult> run({
    required bool needsVideo,
    required Future<RewardedOutcome> Function() watch,
  }) async {
    if (!needsVideo) return StreamOpenResult.open;
    final outcome = await watch();
    return outcome == RewardedOutcome.dismissed ? StreamOpenResult.incomplete : StreamOpenResult.open;
  }
}
