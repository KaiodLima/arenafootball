import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';

/// `custom_data` do vídeo que libera troca: `troca:<idEvento>` (o id puro é
/// o pacotinho, como nos apps antigos; `rewardKind` em `functions/src/ad_reward.ts`).
const String tradeRewardPrefix = 'troca:';

/// `custom_data` do vídeo que dá pontos de troca no álbum: `pontos:<idEvento>`.
const String pointsRewardPrefix = 'pontos:';

/// Vídeos premiados que a conta ainda pode assistir hoje (dia de Brasília),
/// pelo `videosDia` que as functions gravam. 0 com o vídeo desligado. O
/// servidor confere de novo; aqui só decide se o botão aparece.
int videosLeftToday({required ReferralDTO referral, required AdsConfigDTO config, required DateTime now}) {
  if (!config.enabled || !config.videoPack) return 0;
  final today = PartnerSlots.brasiliaDay(now);
  final used = referral.videoDay == today ? referral.videosOnDay : 0;
  final left = config.videosPerDay - used;
  return left > 0 ? left : 0;
}

/// Vídeos que liberam troca de repetidas que a conta ainda pode assistir hoje
/// (dia de Brasília), pelo `videosTrocaDia` das functions. 0 com o vídeo da
/// troca desligado. O servidor confere de novo.
int tradeVideosLeftToday({required ReferralDTO referral, required AdsConfigDTO config, required DateTime now}) {
  if (!config.enabled || !config.videoTrade) return 0;
  final today = PartnerSlots.brasiliaDay(now);
  final used = referral.tradeVideoDay == today ? referral.tradeVideosOnDay : 0;
  final left = config.tradeVideosPerDay - used;
  return left > 0 ? left : 0;
}

/// Vídeos de pontos de troca que a conta ainda pode assistir hoje (dia de
/// Brasília), pelo `videosPontosDia` das functions. 0 com o vídeo desligado.
/// O servidor confere de novo.
int pointsVideosLeftToday({required ReferralDTO referral, required AdsConfigDTO config, required DateTime now}) {
  if (!config.enabled || !config.videoPoints) return 0;
  final today = PartnerSlots.brasiliaDay(now);
  final used = referral.pointsVideoDay == today ? referral.pointsVideosOnDay : 0;
  final left = config.pointsVideosPerDay - used;
  return left > 0 ? left : 0;
}
