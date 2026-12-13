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
  // Premiado (vídeo do álbum), com a verificação no servidor configurada.
  static const String _androidRewarded = 'ca-app-pub-6035772040346631/1660999084';
  static const String _iosRewarded = 'ca-app-pub-6035772040346631/1723870422';

  // IDs de teste públicos do Google.
  static const String _testAndroidNative = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testAndroidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const String _testIosNative = 'ca-app-pub-3940256099942544/3986624511';
  static const String _testIosBanner = 'ca-app-pub-3940256099942544/2435281174';
  static const String _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testIosRewarded = 'ca-app-pub-3940256099942544/1712485313';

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

  /// No debug, `--dart-define=REAL_REWARDED=true` usa o bloco premiado real
  /// (só no emulador, que o Google trata como aparelho de teste).
  static const bool _realRewardedInDebug = bool.fromEnvironment('REAL_REWARDED');

  /// Vídeo premiado do álbum (nulo = sem bloco configurado). O bloco de teste
  /// não chama a verificação no servidor: o vídeo roda, o saldo não sobe.
  static String? get rewarded {
    final real = _isIos ? _iosRewarded : _androidRewarded;
    if (kDebugMode && _realRewardedInDebug && real.isNotEmpty) return real;
    return _pick(test: _isIos ? _testIosRewarded : _testAndroidRewarded, real: real);
  }

  static String? _pick({required String test, required String real}) {
    if (kDebugMode) return test;
    return real.isEmpty ? null : real;
  }
}
