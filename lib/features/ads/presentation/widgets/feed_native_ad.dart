import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/constants/ad_units.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Anúncio nativo do feed: card com o selo "Patrocinado" e o modelo médio do
/// Google nas cores do app. Carrega uma vez e fica vivo ao rolar; sem anúncio
/// (falha ou sem bloco) não ocupa espaço.
class FeedNativeAd extends StatefulWidget {
  const FeedNativeAd({super.key});

  @override
  State<FeedNativeAd> createState() => _FeedNativeAdState();
}

class _FeedNativeAdState extends State<FeedNativeAd> with AutomaticKeepAliveClientMixin {
  static const String _logName = 'FeedNativeAd';

  // Faixa de altura que o modelo médio do Google pede.
  static const double _minHeight = 320;
  static const double _maxHeight = 360;

  NativeAd? _ad;
  bool _loaded = false;

  @override
  bool get wantKeepAlive => _loaded;

  @override
  void initState() {
    super.initState();
    final unitId = AdUnits.native;
    if (unitId == null) return;
    _ad = NativeAd(
      adUnitId: unitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: AppColors.surface,
        cornerRadius: AppSizes.s12,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.white,
          backgroundColor: AppColors.primary,
          style: NativeTemplateFontStyle.bold,
          size: AppSizes.s16,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textPrimary,
          style: NativeTemplateFontStyle.bold,
          size: AppSizes.s16,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(textColor: AppColors.textSecondary, size: AppSizes.s14),
        tertiaryTextStyle: NativeTemplateTextStyle(textColor: AppColors.textSecondary, size: AppSizes.s12),
      ),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _loaded = true);
          updateKeepAlive();
        },
        onAdFailedToLoad: (ad, error) {
          AppLogger.d('sem anúncio: ${error.message}', name: _logName);
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();

    return ArenaCard(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s10, AppSizes.s12, AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(AppSizes.s8),
            ),
            child: Text(
              AppLocalizations.of(context).adsSponsored,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight, maxHeight: _maxHeight),
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}
