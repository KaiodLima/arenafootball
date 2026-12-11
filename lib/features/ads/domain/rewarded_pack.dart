import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';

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
