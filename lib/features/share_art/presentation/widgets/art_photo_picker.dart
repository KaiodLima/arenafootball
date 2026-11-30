import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/utils/components/image_source_sheet.dart';

/// Foto do aparelho para uma arte do atleta (galeria ou câmera). Escolhe sem
/// `maxWidth`/`imageQuality`: assim o `image_picker` devolve o arquivo
/// original e um PNG continua PNG, com a transparência (um PNG sem fundo vale
/// como recorte). Foto comum grande é reduzida aqui para ~2400 px. Nulo se o
/// usuário desistir.
Future<String?> pickArtPhoto(BuildContext context) async {
  final source = await showImageSourceSheet(context);
  if (source == null || !context.mounted) return null;
  final picked = await ImagePicker().pickImage(source: source, requestFullMetadata: false);
  if (picked == null) return null;
  if (await _isPng(picked.path)) return picked.path;
  try {
    final dir = await getTemporaryDirectory();
    final target = '${dir.path}/arte_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final reduced = await FlutterImageCompress.compressAndGetFile(
      picked.path,
      target,
      minWidth: 2400,
      minHeight: 2400,
      quality: 95,
    );
    return reduced?.path ?? picked.path;
  } catch (e) {
    AppLogger.e('reduce', name: 'pickArtPhoto', error: e);
    return picked.path;
  }
}

/// Assinatura do PNG nos primeiros bytes (a extensão nem sempre vem).
Future<bool> _isPng(String path) async {
  try {
    final file = await File(path).open();
    try {
      final head = await file.read(4);
      return head.length == 4 && head[0] == 0x89 && head[1] == 0x50 && head[2] == 0x4E && head[3] == 0x47;
    } finally {
      await file.close();
    }
  } catch (_) {
    return false;
  }
}
