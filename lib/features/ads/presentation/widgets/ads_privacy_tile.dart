import 'package:flutter/material.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Configurações → "Privacidade dos anúncios": reabre o formulário de
/// consentimento do Google. Só aparece quando o UMP pede (ex.: Europa).
class AdsPrivacyTile extends StatefulWidget {
  const AdsPrivacyTile({super.key});

  @override
  State<AdsPrivacyTile> createState() => _AdsPrivacyTileState();
}

class _AdsPrivacyTileState extends State<AdsPrivacyTile> {
  late final Future<bool> _required = sl<AdsService>().privacyOptionsRequired();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<bool>(
      future: _required,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSizes.s10),
          child: ArenaCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s14),
            onTap: sl<AdsService>().showPrivacyOptions,
            child: Row(
              children: [
                Container(
                  width: AppSizes.s36,
                  height: AppSizes.s36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppSizes.s10),
                  ),
                  child: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary, size: AppSizes.s20),
                ),
                const SizedBox(width: AppSizes.s14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsAdsPrivacy,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                      ),
                      Text(l10n.settingsAdsPrivacyHint,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
              ],
            ),
          ),
        );
      },
    );
  }
}
