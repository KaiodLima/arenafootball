import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/utils/constants/ad_units.dart';

/// Como terminou o vídeo premiado.
enum RewardedOutcome {
  /// Assistiu até o fim: o Google avisa o servidor, que dá o prêmio.
  earned,

  /// Fechou antes do fim.
  dismissed,

  /// Sem vídeo (sem bloco, sem anúncio no momento ou erro).
  failed,
}

/// Único ponto que fala com o SDK do AdMob: consentimento (UMP) e
/// inicialização. Roda uma vez; falha = sem anúncio, nunca erro na tela.
class AdsService {
  static const String _logName = 'AdsService';

  Future<bool>? _starting;

  /// Só Android e iOS têm o SDK.
  bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Pede o consentimento (só mostra o formulário quando a lei exige, ex.:
  /// Europa; no iOS, o aviso de rastreamento configurado no AdMob) e
  /// inicializa o SDK. `true` = pode pedir anúncios.
  Future<bool> start() => _starting ??= _start();

  Future<bool> _start() async {
    if (!supported) return false;
    try {
      await _updateConsent();
      if (!await ConsentInformation.instance.canRequestAds()) {
        AppLogger.d('sem consentimento para anúncios', name: _logName);
        return false;
      }
      await MobileAds.instance.initialize();
      return true;
    } catch (e) {
      AppLogger.e('start', name: _logName, error: e);
      return false;
    }
  }

  Future<void> _updateConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) AppLogger.d('formulário de consentimento: ${error.message}', name: _logName);
        });
        if (!done.isCompleted) done.complete();
      },
      (error) {
        // Sem a resposta do UMP vale o consentimento guardado de antes.
        AppLogger.d('consentimento: ${error.message}', name: _logName);
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  /// O UMP pede o item "Privacidade dos anúncios" nas Configurações.
  Future<bool> privacyOptionsRequired() async {
    if (!supported) return false;
    try {
      final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (e) {
      AppLogger.e('privacyOptionsRequired', name: _logName, error: e);
      return false;
    }
  }

  /// Reabre o formulário de privacidade dos anúncios (o usuário revê a escolha).
  Future<void> showPrivacyOptions() async {
    if (!supported) return;
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) AppLogger.d('opções de privacidade: ${error.message}', name: _logName);
      });
    } catch (e) {
      AppLogger.e('showPrivacyOptions', name: _logName, error: e);
    }
  }

  /// Carrega e mostra um vídeo premiado. [userId] e [customData] vão para a
  /// verificação no servidor (SSV), que confere a assinatura e dá o prêmio.
  Future<RewardedOutcome> showRewarded({required String userId, String customData = ''}) async {
    final unitId = AdUnits.rewarded;
    if (!supported || unitId == null || !await start()) return RewardedOutcome.failed;
    final RewardedAd ad;
    try {
      ad = await _loadRewarded(unitId);
    } catch (e) {
      AppLogger.d('vídeo premiado indisponível: $e', name: _logName);
      return RewardedOutcome.failed;
    }
    final done = Completer<RewardedOutcome>();
    var earned = false;
    try {
      await ad.setServerSideOptions(ServerSideVerificationOptions(userId: userId, customData: customData));
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          if (!done.isCompleted) done.complete(earned ? RewardedOutcome.earned : RewardedOutcome.dismissed);
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          AppLogger.d('vídeo premiado não abriu: ${error.message}', name: _logName);
          ad.dispose();
          if (!done.isCompleted) done.complete(RewardedOutcome.failed);
        },
      );
      await ad.show(onUserEarnedReward: (_, __) => earned = true);
    } catch (e) {
      AppLogger.e('showRewarded', name: _logName, error: e);
      ad.dispose();
      if (!done.isCompleted) done.complete(RewardedOutcome.failed);
    }
    return done.future;
  }

  Future<RewardedAd> _loadRewarded(String unitId) {
    final loaded = Completer<RewardedAd>();
    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: loaded.complete,
        onAdFailedToLoad: (error) => loaded.completeError(error.message),
      ),
    );
    return loaded.future;
  }
}
