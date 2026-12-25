import 'package:flutter/foundation.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/injection_container.dart';

/// Vídeos premiados do Desafio de Falta (vida extra no começo e segunda
/// chance no fim de jogo). O prêmio é só do aparelho: a function `adReward`
/// só responde ao `custom_data` `falta:`.
class FreeKickAds {
  const FreeKickAds._();

  static const String rewardPrefix = 'falta:';

  /// Vídeo premiado (troca nos testes).
  static Future<RewardedOutcome> Function(String uid) watchVideo = (uid) => sl.isRegistered<AdsService>()
      ? sl<AdsService>().showRewarded(userId: uid, customData: '$rewardPrefix$uid')
      : Future.value(RewardedOutcome.failed);

  /// Nos testes: a conta vê anúncio com os vídeos do jogo ligados (sem os
  /// cubits, o `AdsGate` diz que não).
  @visibleForTesting
  static bool? adsOnForTest;

  /// Com a configuração do `AdsGate` (nula = sem anúncio): os vídeos do jogo
  /// aparecem com o `videoFalta` ligado.
  static bool enabled(AdsConfigDTO? config) => adsOnForTest ?? (config?.videoFreeKick ?? false);
}
