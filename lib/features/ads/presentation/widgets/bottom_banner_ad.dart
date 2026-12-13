import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/ad_units.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Banner adaptativo do rodapé das telas secundárias (`bottomNavigationBar`),
/// num "dock" branco com o selo "Patrocinado" e a moldura arredondada. Sem
/// anúncio ocupa só o espaço da barra do sistema, como a tela sem barra.
class BottomBannerAd extends StatelessWidget {
  const BottomBannerAd({super.key});

  @override
  Widget build(BuildContext context) {
    return AdsGate(
      builder: (context, config) => config != null && config.banner ? const _BannerSlot() : const _NoBanner(),
    );
  }
}

class _NoBanner extends StatelessWidget {
  const _NoBanner();

  @override
  Widget build(BuildContext context) => const SafeArea(top: false, child: SizedBox.shrink());
}

class _BannerSlot extends StatefulWidget {
  const _BannerSlot();

  @override
  State<_BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<_BannerSlot> {
  static const String _logName = 'BottomBannerAd';

  // Margem lateral do dock e respiro dentro da moldura.
  static const double _sideMargin = AppSizes.s12;
  static const double _framePadding = AppSizes.s4;
  static const double _frameBorder = 1;

  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    // A largura pedida já desconta as margens: o banner cabe na moldura.
    final width = MediaQuery.sizeOf(context).width - 2 * (_sideMargin + _framePadding + _frameBorder);
    _load(width.truncate());
  }

  Future<void> _load(int width) async {
    final unitId = AdUnits.banner;
    if (unitId == null) return;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    _ad = BannerAd(
      adUnitId: unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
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
    final ad = _ad;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: !_loaded || ad == null ? const _NoBanner() : _dock(context, ad),
    );
  }

  Widget _dock(BuildContext context, BannerAd ad) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s16)),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s12, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_sideMargin, AppSizes.s8, _sideMargin, AppSizes.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).adsSponsored,
                style: AppTypography.subtitle().copyWith(
                  fontSize: AppSizes.s10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSizes.s4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(_framePadding),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.s12),
                  border: Border.all(color: AppColors.greyLight, width: _frameBorder),
                ),
                child: Center(
                  child: SizedBox(
                    width: ad.size.width.toDouble(),
                    height: ad.size.height.toDouble(),
                    child: AdWidget(ad: ad),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
