import 'package:flutter/foundation.dart';

/// IDs dos blocos de anúncio do AdMob.
///
/// Em debug valem sempre os IDs de teste do Google. Em release, os reais
/// abaixo; vazio = sem anúncio naquele formato (nunca o de teste em produção).
/// O ID do **app** fica no `AndroidManifest.xml` e no `Info.plist`.
class AdUnits {
  AdUnits._();

  // Blocos reais (AdMob → Apps → Blocos de anúncios). Cole aqui ao criar.
  static const String _androidNative = 'ca-app-pub-6035772040346631/6148763806';
  static const String _androidBanner = 'ca-app-pub-6035772040346631/5583008789';
  static const String _iosNative = 'ca-app-pub-6035772040346631/4569310016';
  static const String _iosBanner = 'ca-app-pub-6035772040346631/5961061541';

  // IDs de teste públicos do Google.
  static const String _testAndroidNative = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testAndroidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const String _testIosNative = 'ca-app-pub-3940256099942544/3986624511';
  static const String _testIosBanner = 'ca-app-pub-3940256099942544/2435281174';

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  /// Anúncio nativo do feed (nulo = sem bloco configurado).
  static String? get native => _pick(
        test: _isIos ? _testIosNative : _testAndroidNative,
        real: _isIos ? _iosNative : _androidNative,
      );

  /// Banner do rodapé (nulo = sem bloco configurado).
  static String? get banner => _pick(
        test: _isIos ? _testIosBanner : _testAndroidBanner,
        real: _isIos ? _iosBanner : _androidBanner,
      );

  static String? _pick({required String test, required String real}) {
    if (kDebugMode) return test;
    return real.isEmpty ? null : real;
  }
}
