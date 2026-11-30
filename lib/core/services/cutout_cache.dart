import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';

/// Recortes do atleta guardados no aparelho (pasta `recortes` nos arquivos do
/// app): a chave é a URL (ou o caminho) da foto de origem, então abrir a arte
/// de novo não reprocessa e foto nova gera outro recorte.
class CutoutCache {
  final Future<Directory> Function() _directory;

  CutoutCache([Future<Directory> Function()? directory]) : _directory = directory ?? _documents;

  static Future<Directory> _documents() async =>
      Directory('${(await getApplicationDocumentsDirectory()).path}/recortes');

  /// Nome do arquivo pela origem (FNV-1a de 64 bits, estável entre execuções).
  static String keyOf(String source) {
    var hash = 0xcbf29ce484222325;
    for (final unit in source.codeUnits) {
      hash ^= unit;
      hash *= 0x100000001b3; // estoura em 64 bits de propósito
    }
    String half(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return half(hash >> 32) + half(hash);
  }

  Future<File> _file(String source) async => File('${(await _directory()).path}/${keyOf(source)}.png');

  /// Caminho do recorte já feito para [source]; nulo se não há.
  Future<String?> pathFor(String source) async {
    try {
      final file = await _file(source);
      return await file.exists() && await file.length() > 0 ? file.path : null;
    } catch (e) {
      AppLogger.e('pathFor', name: 'CutoutCache', error: e);
      return null;
    }
  }

  /// Guarda o PNG do recorte de [source]; devolve o caminho (nulo se falhar).
  Future<String?> save(String source, Uint8List png) async {
    try {
      final file = await _file(source);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(png, flush: true);
      return file.path;
    } catch (e) {
      AppLogger.e('save', name: 'CutoutCache', error: e);
      return null;
    }
  }
}

/// Bytes da foto a recortar: URL pelo cache de imagens do app (a arte já
/// baixou a foto) ou arquivo do aparelho. Nulo se falhar.
class ImageBytesLoader {
  const ImageBytesLoader();

  Future<Uint8List?> load(String source) async {
    try {
      if (source.startsWith('http://') || source.startsWith('https://')) {
        final file = await DefaultCacheManager().getSingleFile(source);
        return await file.readAsBytes();
      }
      return await File(source).readAsBytes();
    } catch (e) {
      AppLogger.e('load', name: 'ImageBytesLoader', error: e);
      return null;
    }
  }
}
