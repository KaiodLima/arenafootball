import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';

// Recorte do atleta (foto sem fundo) feito no próprio aparelho, de graça:
// - Android: ML Kit Subject Segmentation (modelo do Google Play), com o
//   Selfie Segmentation de reserva;
// - iPhone com iOS 17+: Vision (`VNGenerateForegroundInstanceMaskRequest`),
//   pelo canal `arena/background_remover` do `AppDelegate.swift`;
// - iOS 15–16: ML Kit Selfie Segmentation.
// O resultado é sempre um PNG com transparência, cortado na caixa da pessoa
// (com uma pequena margem) e com até [cutoutMaxSide] px no lado maior.

/// Lado maior do recorte final (px).
const int cutoutMaxSide = 800;

/// Lado maior da foto entregue ao modelo (memória e tempo sob controle).
const int segmentationMaxSide = 1280;

/// Remove o fundo da foto: devolve o PNG do recorte ou nulo se não conseguir
/// (aí a arte usa a foto normal). Nunca lança.
abstract class BackgroundRemover {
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

  /// Opacidade pela confiança da máscara (0 a 1): abaixo de 0,3 some, acima
  /// de 0,7 é cheio, no meio a borda suave.
  static int alphaOf(double confidence) {
    final t = ((confidence - 0.3) / 0.4).clamp(0.0, 1.0);
    return (t * t * (3 - 2 * t) * 255).round();
  }

  /// Recorte pela máscara de confiança ([mask] linha a linha, com
  /// [maskWidth]×[maskHeight]; outro tamanho que a foto = amostra pela
  /// proporção). Nulo se a máscara não achou ninguém (ou pegou tudo).
  static Uint8List? fromMask(img.Image image, List<double> mask, int maskWidth, int maskHeight) {
    if (maskWidth <= 0 || maskHeight <= 0 || mask.length < maskWidth * maskHeight) return null;
    final out = img.Image(width: image.width, height: image.height, numChannels: 4);
    final sx = maskWidth / image.width;
    final sy = maskHeight / image.height;
    for (var y = 0; y < image.height; y++) {
      final my = math.min(maskHeight - 1, (y * sy).floor());
      for (var x = 0; x < image.width; x++) {
        final mx = math.min(maskWidth - 1, (x * sx).floor());
        final a = alphaOf(mask[my * maskWidth + mx]);
        if (a == 0) continue;
        final p = image.getPixel(x, y);
        out.setPixelRgba(x, y, p.r, p.g, p.b, a);
      }
    }
    return trim(out);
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

/// Foto preparada para o modelo: RGBA cru + o JPEG sem EXIF (já na orientação certa).
typedef _Prepared = ({Uint8List rgba, int width, int height, Uint8List jpeg});

_Prepared? _prepare(Uint8List bytes) {
  final image = CutoutComposer.prepare(bytes);
  if (image == null) return null;
  return (
    rgba: image.getBytes(order: img.ChannelOrder.rgba),
    width: image.width,
    height: image.height,
    jpeg: img.encodeJpg(image, quality: 92),
  );
}

Uint8List? _compose(({_Prepared image, Float32List mask, int maskWidth, int maskHeight}) args) {
  final rgba = args.image.rgba;
  final whole = rgba.offsetInBytes == 0 && rgba.lengthInBytes == rgba.buffer.lengthInBytes;
  final source = img.Image.fromBytes(
    width: args.image.width,
    height: args.image.height,
    bytes: whole ? rgba.buffer : Uint8List.fromList(rgba).buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return CutoutComposer.fromMask(source, args.mask, args.maskWidth, args.maskHeight);
}

/// Recorte de verdade, no aparelho (ver o topo do arquivo).
class DeviceBackgroundRemover implements BackgroundRemover {
  static const MethodChannel _vision = MethodChannel('arena/background_remover');

  const DeviceBackgroundRemover();

  @override
  Future<Uint8List?> alreadyCutout(Uint8List bytes) async {
    try {
      return await compute(_readyCutout, bytes);
    } catch (e) {
      AppLogger.e('alreadyCutout', name: 'BackgroundRemover', error: e);
      return null;
    }
  }

  @override
  Future<Uint8List?> remove(Uint8List bytes) async {
    try {
      final prepared = await compute(_prepare, bytes);
      if (prepared == null) return null;
      if (Platform.isIOS) {
        final png = await _visionCutout(prepared.jpeg);
        if (png != null) return await compute(CutoutComposer.trimPng, png);
      }
      final mask = await _mlkitMask(prepared);
      if (mask == null) return null;
      return await compute(
        _compose,
        (image: prepared, mask: mask.values, maskWidth: mask.width, maskHeight: mask.height),
      );
    } catch (e) {
      AppLogger.e('remove', name: 'BackgroundRemover', error: e);
      return null;
    }
  }

  /// Vision (iOS 17+): o PNG já recortado; nulo no iOS antigo ou se falhar.
  Future<Uint8List?> _visionCutout(Uint8List jpeg) async {
    try {
      return await _vision.invokeMethod<Uint8List>('removeBackground', {'bytes': jpeg});
    } on PlatformException catch (e) {
      // `unsupported` = iOS 15–16: segue no ML Kit.
      if (e.code != 'unsupported') AppLogger.e('vision', name: 'BackgroundRemover', error: e);
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Máscara de confiança pelo ML Kit: Subject (Android) e, sem ela, Selfie.
  Future<({Float32List values, int width, int height})?> _mlkitMask(_Prepared prepared) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/recorte_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await file.writeAsBytes(prepared.jpeg, flush: true);
    try {
      final input = InputImage.fromFilePath(file.path);
      if (Platform.isAndroid) {
        final subject = await _subjectMask(input);
        if (subject != null && subject.length >= prepared.width * prepared.height) {
          return (values: Float32List.fromList(subject), width: prepared.width, height: prepared.height);
        }
      }
      final segmenter = SelfieSegmenter(mode: SegmenterMode.single);
      try {
        final mask = await segmenter.processImage(input);
        if (mask == null) return null;
        return (values: Float32List.fromList(mask.confidences), width: mask.width, height: mask.height);
      } finally {
        await segmenter.close();
      }
    } catch (e) {
      AppLogger.e('mlkit', name: 'BackgroundRemover', error: e);
      return null;
    } finally {
      try {
        await file.delete();
      } catch (_) {}
    }
  }

  Future<List<double>?> _subjectMask(InputImage input) async {
    final segmenter = SubjectSegmenter(
      options: SubjectSegmenterOptions(
        enableForegroundBitmap: false,
        enableForegroundConfidenceMask: true,
        enableMultipleSubjects: SubjectResultOptions(enableConfidenceMask: false, enableSubjectBitmap: false),
      ),
    );
    try {
      return (await segmenter.processImage(input)).foregroundConfidenceMask;
    } catch (e) {
      // Modelo ainda baixando (Google Play) ou aparelho sem suporte: Selfie.
      AppLogger.e('subject', name: 'BackgroundRemover', error: e);
      return null;
    } finally {
      await segmenter.close();
    }
  }
}
