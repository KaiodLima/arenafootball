import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';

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
}
