import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';

/// Quem vê anúncio: com os anúncios ligados pelo admin e o SDK pronto (com
/// consentimento), toda conta que não é admin (nem nos modos torcedor/jogador)
/// nem parceira. Convidado também vê.
bool adsVisible({
  required AdsConfigDTO config,
  required bool ready,
  required bool isAccountAdmin,
  required bool isPartner,
}) =>
    config.enabled && ready && !isAccountAdmin && !isPartner;
