import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_schedule_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Textos do documento (no idioma do app), separados do `BuildContext` para
/// o PDF ser gerado e testado sem tela.
class MatchSchedulePdfTexts {
  final String title;
  final String undated;
  final String number;
  final String time;
  final String home;
  final String score;
  final String away;
  final String phase;
  final String venue;
  final String status;
  final String Function(ScheduleStatus status) statusLabel;
  final String Function(DateTime day) dayLabel;
  final String Function(MatchRound round) roundLabel;
  final String Function(int matchday) matchdayLabel;
  final String Function(String team) teamFilter;
  final String Function(String date) generatedAt;
  final String Function(int page, int total) page;
  final String Function(MatchScheduleSheet sheet) summary;

  const MatchSchedulePdfTexts({
    required this.title,
    required this.undated,
    required this.number,
    required this.time,
    required this.home,
    required this.score,
    required this.away,
    required this.phase,
    required this.venue,
    required this.status,
    required this.statusLabel,
    required this.dayLabel,
    required this.roundLabel,
    required this.matchdayLabel,
    required this.teamFilter,
    required this.generatedAt,
    required this.page,
    required this.summary,
  });

  factory MatchSchedulePdfTexts.of(AppLocalizations l10n) {
    final locale = l10n.localeName;
    String capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
    return MatchSchedulePdfTexts(
      title: l10n.matchSchedulePdfTitle,
      undated: l10n.matchScheduleUndated,
      number: l10n.matchScheduleColNumber,
      time: l10n.matchScheduleColTime,
      home: l10n.matchScheduleColHome,
      score: l10n.matchScheduleColScore,
      away: l10n.matchScheduleColAway,
      phase: l10n.matchScheduleColPhase,
      venue: l10n.matchScheduleColVenue,
      status: l10n.matchScheduleColStatus,
      statusLabel: (status) => switch (status) {
        ScheduleStatus.finished => l10n.reportFinished,
        ScheduleStatus.halfTime => l10n.reportHalfTime,
        ScheduleStatus.live => l10n.reportLive,
        ScheduleStatus.waiting => l10n.matchScheduleWaiting,
        ScheduleStatus.upcoming => l10n.reportNotStarted,
      },
      dayLabel: (day) => capitalized(DateFormat("EEEE, dd/MM/yyyy", locale).format(day)),
      roundLabel: (round) => matchRoundLabel(l10n, round),
      matchdayLabel: l10n.matchScheduleMatchday,
      teamFilter: l10n.matchScheduleTeamFilter,
      generatedAt: l10n.pdfGeneratedAt,
      page: l10n.pdfPage,
      summary: (sheet) => l10n.matchScheduleSummary(sheet.total, sheet.played, sheet.upcoming, sheet.undated),
    );
  }
}

const _green = PdfColor.fromInt(0xFF1B431C);
const _greenSoft = PdfColor.fromInt(0xFFE8F1E8);
const _grey = PdfColor.fromInt(0xFF6B7280);
const _line = PdfColor.fromInt(0xFFD1D5DB);
const _zebra = PdfColor.fromInt(0xFFF6F7F6);
const _red = PdfColor.fromInt(0xFFD32F2F);

/// Gera o PDF (A4 paisagem) da tabela de jogos: cabeçalho com a competição,
/// o resumo e, por dia, a tabela Nº · Hora · Mandante · Placar · Visitante ·
/// Fase/Rodada · Local · Situação. [crests]: escudo por nome do time.
Future<Uint8List> buildMatchSchedulePdf({
  required MatchScheduleSheet sheet,
  required MatchSchedulePdfTexts texts,
  required String championship,
  required String subtitle,
  required String generatedAt,
  String? teamFilter,
  Map<String, Uint8List> crests = const {},
  Uint8List? logo,
  Uint8List? championshipLogo,
  pw.Font? font,
  pw.Font? fontBold,
}) async {
  // Com a fonte (Roboto, com Unicode), acentos saem certos; sem ela, a
  // Helvetica padrão (só Latin-1).
  final theme = font == null ? null : pw.ThemeData.withFont(base: font, bold: fontBold ?? font);
  final doc = pw.Document(title: '${texts.title} · $championship', author: 'Arena Football', theme: theme);
  final small = pw.TextStyle(fontSize: 8, color: _grey);
  const body = pw.TextStyle(fontSize: 8.5);
  final bold = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold);
  final images = {for (final e in crests.entries) e.key: pw.MemoryImage(e.value)};

  pw.Widget image(Uint8List? bytes, double size) => bytes == null
      ? pw.SizedBox(width: size, height: size)
      : pw.SizedBox(width: size, height: size, child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain));

  pw.Widget cell(pw.Widget child, {pw.Alignment alignment = pw.Alignment.centerLeft}) => pw.Container(
        alignment: alignment,
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: child,
      );

  pw.Widget team(String name, {required bool home}) {
    final crest = images[name];
    final text = pw.Flexible(
      child: pw.Text(
        name.trim().isEmpty ? '-' : name,
        style: bold,
        maxLines: 2,
        textAlign: home ? pw.TextAlign.right : pw.TextAlign.left,
      ),
    );
    final badge = crest == null
        ? pw.SizedBox(width: 12)
        : pw.SizedBox(width: 12, height: 12, child: pw.Image(crest, fit: pw.BoxFit.contain));
    return cell(
      pw.Row(
        mainAxisAlignment: home ? pw.MainAxisAlignment.end : pw.MainAxisAlignment.start,
        children: home ? [text, pw.SizedBox(width: 4), badge] : [badge, pw.SizedBox(width: 4), text],
      ),
      alignment: home ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
    );
  }

  String phase(ScheduleRow row) => [
        if (row.round != null) texts.roundLabel(row.round!),
        if (row.matchday != null) texts.matchdayLabel(row.matchday!),
      ].join(' · ');

  pw.Widget status(ScheduleRow row) {
    final live = row.status == ScheduleStatus.live || row.status == ScheduleStatus.halfTime;
    final color = switch (row.status) {
      ScheduleStatus.finished => _grey,
      ScheduleStatus.live || ScheduleStatus.halfTime => _red,
      _ => _green,
    };
    return cell(pw.Text(texts.statusLabel(row.status),
        style: pw.TextStyle(fontSize: 8, color: color, fontWeight: live ? pw.FontWeight.bold : null)));
  }

  pw.TableRow header() => pw.TableRow(
        decoration: const pw.BoxDecoration(color: _green),
        children: [
          for (final (text, align) in [
            (texts.number, pw.Alignment.center),
            (texts.time, pw.Alignment.center),
            (texts.home, pw.Alignment.centerRight),
            (texts.score, pw.Alignment.center),
            (texts.away, pw.Alignment.centerLeft),
            (texts.phase, pw.Alignment.centerLeft),
            (texts.venue, pw.Alignment.centerLeft),
            (texts.status, pw.Alignment.centerLeft),
          ])
            cell(
              pw.Text(text.toUpperCase(),
                  style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              alignment: align,
            ),
        ],
      );

  pw.Widget dayTable(ScheduleDay day) => pw.Table(
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: _line, width: 0.5),
          bottom: pw.BorderSide(color: _line, width: 0.5),
        ),
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: pw.FixedColumnWidth(26),
          1: pw.FixedColumnWidth(40),
          2: pw.FlexColumnWidth(3),
          3: pw.FixedColumnWidth(46),
          4: pw.FlexColumnWidth(3),
          5: pw.FlexColumnWidth(2.2),
          6: pw.FlexColumnWidth(2.2),
          7: pw.FixedColumnWidth(70),
        },
        children: [
          header(),
          for (var i = 0; i < day.rows.length; i++)
            pw.TableRow(
              decoration: i.isOdd ? const pw.BoxDecoration(color: _zebra) : null,
              children: [
                cell(pw.Text('${day.rows[i].number}', style: small), alignment: pw.Alignment.center),
                cell(pw.Text(day.rows[i].time, style: bold), alignment: pw.Alignment.center),
                team(day.rows[i].match.homeTeam, home: true),
                cell(
                  pw.Text(
                    day.rows[i].score ?? 'x',
                    style: day.rows[i].score == null
                        ? small
                        : pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _green),
                  ),
                  alignment: pw.Alignment.center,
                ),
                team(day.rows[i].match.awayTeam, home: false),
                cell(pw.Text(phase(day.rows[i]).isEmpty ? '-' : phase(day.rows[i]), style: body)),
                cell(pw.Text(day.rows[i].match.venue.trim().isEmpty ? '-' : day.rows[i].match.venue.trim(),
                    style: body)),
                status(day.rows[i]),
              ],
            ),
        ],
      );

  pw.Widget dayBar(ScheduleDay day) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10, bottom: 3),
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration:
            const pw.BoxDecoration(color: _greenSoft, border: pw.Border(left: pw.BorderSide(color: _green, width: 3))),
        child: pw.Row(
          children: [
            pw.Text(
              (day.date == null ? texts.undated : texts.dayLabel(day.date!)).toUpperCase(),
              style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _green),
            ),
            pw.Spacer(),
            pw.Text('${day.rows.length}', style: pw.TextStyle(fontSize: 8, color: _green)),
          ],
        ),
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
    footer: (context) => pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Row(
        children: [
          pw.Text(texts.generatedAt(generatedAt), style: small),
          pw.Spacer(),
          pw.Text(texts.page(context.pageNumber, context.pagesCount), style: small),
        ],
      ),
    ),
    build: (context) => [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          image(championshipLogo ?? logo, 44),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(texts.title.toUpperCase(),
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _grey)),
                pw.Text(championship, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _green)),
                if (subtitle.isNotEmpty) pw.Text(subtitle, style: const pw.TextStyle(fontSize: 9)),
                if (teamFilter != null && teamFilter.isNotEmpty)
                  pw.Text(texts.teamFilter(teamFilter), style: pw.TextStyle(fontSize: 9, color: _grey)),
              ],
            ),
          ),
          if (championshipLogo != null && logo != null) image(logo, 34),
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: pw.BoxDecoration(
          color: _greenSoft,
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Text(texts.summary(sheet), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
      ),
      for (final day in sheet.days) ...[dayBar(day), dayTable(day)],
    ],
  ));
  return doc.save();
}
