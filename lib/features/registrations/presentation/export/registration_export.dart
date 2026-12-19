import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/registration_export.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';

const _green = PdfColor.fromInt(0xFF0B6B3A);
const _grey = PdfColor.fromInt(0xFF6B7280);
const _line = PdfColor.fromInt(0xFFD1D5DB);

/// Textos da lista exportada no idioma do app.
RegistrationExportTexts registrationExportTexts(AppLocalizations l10n) => RegistrationExportTexts(
      order: l10n.registrationExportOrder,
      status: l10n.registrationExportStatus,
      name: l10n.registrationFieldName,
      birthDate: l10n.registrationFieldBirthDate,
      age: l10n.registrationExportAge,
      whatsapp: l10n.registrationFieldWhatsapp,
      guardian: l10n.registrationFieldGuardianName,
      guardianWhatsapp: l10n.registrationFieldGuardianWhatsapp,
      position: l10n.registrationFieldPosition,
      currentTeam: l10n.registrationFieldTeam,
      reason: l10n.registrationExportReason,
      photo: l10n.registrationExportPhoto,
      statusLabel: (status) => registrationStatusLabel(l10n, status),
      positionLabel: (key) => registrationPositionLabel(l10n, key),
    );

/// PDF da lista (A4 paisagem): título, resumo e a tabela de [registrationRows]
/// sem a coluna da foto. Gerado no aparelho e testável sem tela.
Future<Uint8List> buildRegistrationsPdf({
  required String title,
  required String subtitle,
  required List<List<String>> rows,
  required String generatedAt,
  pw.Font? font,
  pw.Font? fontBold,
}) async {
  final theme = font == null ? null : pw.ThemeData.withFont(base: font, bold: fontBold ?? font);
  final doc = pw.Document(title: title, author: 'Arena Football', theme: theme);
  final header = rows.isEmpty ? <String>[] : rows.first.sublist(0, rows.first.length - 1);
  final data = rows.length <= 1 ? <List<String>>[] : [for (final row in rows.skip(1)) row.sublist(0, row.length - 1)];

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.all(24),
    header: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _green)),
        pw.SizedBox(height: 2),
        pw.Text(subtitle, style: const pw.TextStyle(fontSize: 9, color: _grey)),
        pw.SizedBox(height: 8),
      ],
    ),
    footer: (context) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Arena Football · $generatedAt', style: const pw.TextStyle(fontSize: 7, color: _grey)),
        pw.Text('${context.pageNumber}/${context.pagesCount}', style: const pw.TextStyle(fontSize: 7, color: _grey)),
      ],
    ),
    build: (context) => [
      if (header.isNotEmpty)
        pw.TableHelper.fromTextArray(
          headers: header,
          data: data,
          headerStyle: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _green),
          cellStyle: const pw.TextStyle(fontSize: 7),
          cellAlignment: pw.Alignment.centerLeft,
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          oddRowDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF6F7F6)),
          border: pw.TableBorder.all(color: _line, width: 0.5),
        ),
    ],
  ));
  return doc.save();
}

Future<({pw.Font regular, pw.Font bold})?> _fonts() async {
  try {
    final regular = await PdfGoogleFonts.robotoRegular().timeout(const Duration(seconds: 8));
    final bold = await PdfGoogleFonts.robotoBold().timeout(const Duration(seconds: 8));
    return (regular: regular, bold: bold);
  } catch (e) {
    AppLogger.e('fonte do PDF indisponível (usa a padrão)', name: 'RegistrationExport', error: e);
    return null;
  }
}

/// Gera o PDF dos inscritos e abre a prévia do `printing` (imprimir/compartilhar).
Future<void> exportRegistrationsPdf(BuildContext context,
    {required NewsDTO news, required List<RegistrationEntry> entries}) async {
  final l10n = AppLocalizations.of(context);
  final event = news.registration ?? const RegistrationEvent();
  try {
    final now = DateTime.now();
    final rows = registrationRows(entries, event, registrationExportTexts(l10n), now: now);
    final fonts = await _fonts();
    final approved = entries.where((e) => e.status == RegistrationStatus.approved).length;
    final bytes = await buildRegistrationsPdf(
      title: news.title,
      subtitle: [
        if (event.ageGroup.isNotEmpty) event.ageGroup,
        l10n.registrationExportSummary(entries.length, approved),
      ].join(' · '),
      rows: rows,
      generatedAt: DateFormat('dd/MM/yyyy HH:mm').format(now),
      font: fonts?.regular,
      fontBold: fonts?.bold,
    );
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: '${registrationExportName(news.title)}.pdf');
  } catch (e) {
    AppLogger.e('exportRegistrationsPdf id=${news.id}', name: 'RegistrationExport', error: e);
    if (context.mounted) showSnackBar(context: context, message: l10n.registrationExportError, isSuccess: false);
  }
}

/// Compartilha a planilha CSV dos inscritos (abre no Excel/Planilhas).
Future<void> exportRegistrationsCsv(BuildContext context,
    {required NewsDTO news, required List<RegistrationEntry> entries}) async {
  final l10n = AppLocalizations.of(context);
  final event = news.registration ?? const RegistrationEvent();
  final csv = registrationsCsv(entries, event, registrationExportTexts(l10n), now: DateTime.now());
  await ShareService.shareFile(
    Uint8List.fromList(utf8.encode(csv)),
    mimeType: 'text/csv',
    fileName: '${registrationExportName(news.title)}.csv',
  );
}
