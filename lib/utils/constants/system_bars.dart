import 'package:flutter/services.dart';

/// Estilos das barras do sistema **sem cor**: só o brilho dos ícones.
///
/// O app é de ponta a ponta e a transparência das barras vem do tema do
/// Android (`styles.xml`). Passar cor aqui faz o Flutter chamar
/// `setStatusBarColor`/`setNavigationBarColor`, descontinuadas no Android 15,
/// e os `SystemUiOverlayStyle.light/.dark` prontos pintam a barra de
/// navegação de preto no Android 14 ou anterior.
class SystemBars {
  SystemBars._();

  /// Ícones claros (fundo escuro).
  static const SystemUiOverlayStyle light = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  );

  /// Ícones escuros (fundo claro).
  static const SystemUiOverlayStyle dark = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );
}
