import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:arena_soccer/core/utils/app_logger.dart';

// Recorte do atleta (foto sem fundo) feito no próprio aparelho, de graça,
// pelo canal nativo `arena/background_remover` (método `removeBackground`:
// JPEG → PNG com transparência):
// - iPhone com iOS 17+: Vision (`VNGenerateForegroundInstanceMaskRequest`),
//   no `AppDelegate.swift`;
// - Android: ML Kit Subject Segmentation do Google Play Services, no
//   `BackgroundRemoverPlugin.kt` (sem plugin Flutter: nenhum pod do ML Kit
//   entra no iOS, e o simulador do iPhone continua compilando).
// iOS 15–16, simulador e Android sem o modelo respondem `unsupported`: a arte
// usa a foto normal. O PNG que volta é cortado na caixa da pessoa (com uma
// pequena margem) e fica com até [cutoutMaxSide] px no lado maior.

/// Lado maior do recorte final (px).
const int cutoutMaxSide = 800;

/// Lado maior da foto entregue ao modelo (memória e tempo sob controle).
const int segmentationMaxSide = 1280;

/// Remove o fundo da foto: devolve o PNG do recorte ou nulo se não conseguir
/// (aí a arte usa a foto normal). Nunca lança.
abstract class BackgroundRemover {
  /// O recorte não existe neste aparelho/build (simulador do iPhone, plugin
  /// nativo ausente depois de um hot restart): nem adianta tentar.
  bool get unavailable;

  Future<Uint8List?> remove(Uint8List bytes);

  /// A foto já vem sem fundo (PNG com transparência, ex.: escolhido na
  /// galeria)? Devolve o recorte pronto (cortado na pessoa) ou nulo.
  Future<Uint8List?> alreadyCutout(Uint8List bytes);
}

/// Contas do recorte em Dart puro (pacote `image`), fora da thread da tela.
abstract final class CutoutComposer {
  /// Fração mínima da foto que precisa ser "pessoa" (menos = falhou).
  static const double minCoverage = 0.02;

  /// Fração máxima (mais = a máscara pegou a foto inteira, falhou).
  static const double maxCoverage = 0.97;

  /// Margem em volta da pessoa, pela maior medida da caixa.
  static const double margin = 0.04;

  /// Decodifica, aplica a orientação da câmera (EXIF) e reduz o lado maior a
  /// [maxSide]; sempre RGBA. Nulo se não decodificar.
  static img.Image? prepare(Uint8List bytes, {int maxSide = segmentationMaxSide}) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    var image = img.bakeOrientation(decoded);
    final longest = math.max(image.width, image.height);
    if (longest > maxSide) {
      final ratio = maxSide / longest;
      image = img.copyResize(
        image,
        width: math.max(1, (image.width * ratio).round()),
        height: math.max(1, (image.height * ratio).round()),
        interpolation: img.Interpolation.average,
      );
    }
    return image.numChannels == 4 && image.format == img.Format.uint8
        ? image
        : image.convert(format: img.Format.uint8, numChannels: 4);
  }

  /// Corta na caixa do que não é transparente (mais a [margin]; no pé, sem
  /// margem quando a pessoa já encosta na borda) e reduz a [cutoutMaxSide].
  /// Nulo se quase nada (ou quase tudo) é opaco.
  static Uint8List? trim(img.Image rgba) {
    final image = rgba.numChannels == 4 ? rgba : rgba.convert(numChannels: 4);
    var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
    var opaque = 0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (image.getPixel(x, y).a < 128) continue;
        opaque++;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
    final total = image.width * image.height;
    if (maxX < 0 || opaque < total * minCoverage || opaque > total * maxCoverage) return null;
    final pad = (math.max(maxX - minX, maxY - minY) * margin).round();
    final left = math.max(0, minX - pad);
    final top = math.max(0, minY - pad);
    final right = math.min(image.width - 1, maxX + pad);
    final bottom = maxY >= image.height - 2 ? image.height - 1 : math.min(image.height - 1, maxY + pad);
    var cropped = img.copyCrop(image, x: left, y: top, width: right - left + 1, height: bottom - top + 1);
    final longest = math.max(cropped.width, cropped.height);
    if (longest > cutoutMaxSide) {
      final ratio = cutoutMaxSide / longest;
      cropped = img.copyResize(
        cropped,
        width: math.max(1, (cropped.width * ratio).round()),
        height: math.max(1, (cropped.height * ratio).round()),
        interpolation: img.Interpolation.average,
      );
    }
    return img.encodePng(cropped, level: 6);
  }

  /// O arquivo é um PNG que já vem sem fundo (pedaço razoável transparente)?
  static bool isTransparentPng(Uint8List bytes) {
    const magic = [0x89, 0x50, 0x4E, 0x47];
    if (bytes.length < 8) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return false;
    }
    final image = img.decodePng(bytes);
    if (image == null || !image.hasAlpha) return false;
    // Amostra em grade (rápido mesmo em foto grande).
    final step = math.max(1, (math.max(image.width, image.height) / 200).floor());
    var clear = 0, seen = 0;
    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        seen++;
        if (image.getPixel(x, y).a < 16) clear++;
      }
    }
    return seen > 0 && clear / seen >= 0.08;
  }

  /// PNG sem fundo já pronto (galeria): corta na pessoa e reduz. Nulo se não der.
  static Uint8List? trimPng(Uint8List bytes) {
    final image = prepare(bytes, maxSide: 2 * cutoutMaxSide);
    return image == null ? null : trim(image);
  }
}

Uint8List? _readyCutout(Uint8List bytes) =>
    CutoutComposer.isTransparentPng(bytes) ? CutoutComposer.trimPng(bytes) : null;

/// Foto para o canal: orientação aplicada, até [segmentationMaxSide], JPEG sem EXIF.
Uint8List? _prepareJpeg(Uint8List bytes) {
  final image = CutoutComposer.prepare(bytes);
  return image == null ? null : img.encodeJpg(image, quality: 92);
}

/// Recorte de verdade, no aparelho, pelo canal nativo (ver o topo do
/// arquivo). Sem recorte possível neste aparelho/build — `unsupported`
/// (simulador, iOS < 17, Android sem o modelo) ou o canal ausente
/// (`MissingPluginException`, app de um build antigo depois de hot restart)
/// — fica [unavailable] na sessão, com um aviso de info só, nunca erro.
class DeviceBackgroundRemover implements BackgroundRemover {
  static const MethodChannel defaultChannel = MethodChannel('arena/background_remover');

  final MethodChannel _channel;
  bool _unavailable = false;
  bool _warned = false;

  DeviceBackgroundRemover({MethodChannel channel = defaultChannel}) : _channel = channel;

  @override
  bool get unavailable => _unavailable;

  /// Um aviso de info por sessão (as falhas do recorte nunca são erro).
  void _info(String message) {
    if (_warned) return;
    _warned = true;
    AppLogger.d(message, name: 'BackgroundRemover');
  }

  void _markUnavailable(String reason) {
    _unavailable = true;
    _info('recorte indisponível neste aparelho: $reason');
  }

  @override
  Future<Uint8List?> alreadyCutout(Uint8List bytes) async {
    try {
      return await compute(_readyCutout, bytes);
    } catch (e) {
      _info('recorte: PNG da galeria ilegível ($e)');
      return null;
    }
  }

  @override
  Future<Uint8List?> remove(Uint8List bytes) async {
    if (_unavailable) return null;
    try {
      final jpeg = await compute(_prepareJpeg, bytes);
      if (jpeg == null) return null;
      final png = await _channel.invokeMethod<Uint8List>('removeBackground', {'bytes': jpeg});
      if (png == null || png.isEmpty) return null;
      return await compute(CutoutComposer.trimPng, png);
    } on MissingPluginException {
      _markUnavailable('canal nativo ausente (rode o app de novo do zero)');
      return null;
    } on PlatformException catch (e) {
      if (e.code == 'unsupported') {
        _markUnavailable(e.message ?? 'sem suporte');
      } else {
        _info('recorte não saiu: ${e.code} ${e.message ?? ''}');
      }
      return null;
    } catch (e) {
      _info('recorte não saiu: $e');
      return null;
    }
  }
}
