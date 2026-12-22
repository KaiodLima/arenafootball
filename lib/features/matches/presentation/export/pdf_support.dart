import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';

/// Baixa uma imagem para o PDF (escudo, logo); falha ou sem URL = nula.
Future<Uint8List?> downloadPdfImage(String url) async {
  if (!url.startsWith('http')) return null;
  try {
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 6));
    return response.statusCode == 200 ? response.bodyBytes : null;
  } catch (_) {
    return null;
  }
}

/// Roboto (com Unicode), baixada uma vez e guardada em cache pelo `printing`;
/// sem rede, nula (o PDF usa a Helvetica padrão).
Future<({pw.Font regular, pw.Font bold})?> loadPdfFonts() async {
  try {
    final regular = await PdfGoogleFonts.robotoRegular().timeout(const Duration(seconds: 8));
    final bold = await PdfGoogleFonts.robotoBold().timeout(const Duration(seconds: 8));
    return (regular: regular, bold: bold);
  } catch (e) {
    AppLogger.e('fonte do PDF indisponível (usa a padrão)', name: 'PdfSupport', error: e);
    return null;
  }
}
