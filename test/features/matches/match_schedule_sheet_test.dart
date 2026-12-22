import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_schedule_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_schedule_pdf.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;

// Prévia fora do CI: SCHEDULE_PDF_PREVIEW=1 flutter test test/features/matches/match_schedule_sheet_test.dart
// → build/schedule_pdf/tabela.pdf

// 20/12/2026 às 15h de Brasília (18h UTC).
final _now = DateTime.utc(2026, 12, 20, 18);

MatchDTO _m(
  String id,
  String date,
  String time, {
  String home = 'Tigres',
  String away = 'Leões',
  int homeGoals = 0,
  int awayGoals = 0,
  MatchManualStatus status = MatchManualStatus.none,
  MatchRound? round,
  int? matchday,
  String venue = '',
}) =>
    MatchDTO(
      id: id,
      homeTeam: home,
      awayTeam: away,
      date: date,
      time: time,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
      manualStatus: status,
      round: round,
      matchday: matchday,
      venue: venue,
    );

final _matches = [
  _m('a', '', '', home: 'Unidos', away: 'Estrela'),
  _m('b', '27/12', '16:00', round: const MatchRound.knockout(MatchStage.finalMatch)),
  _m('c', '13/12', '18:00', homeGoals: 2, awayGoals: 1, round: const MatchRound.group(groupId: 'g', groupName: 'A')),
  _m('d', '20/12', '14:30', homeGoals: 1, awayGoals: 1, status: MatchManualStatus.live, matchday: 3),
  _m('e', '13/12', '09:00', homeGoals: 0, awayGoals: 3, venue: 'Campo do Vale'),
  _m('f', '20/12', '19:00'),
];

Future<AppLocalizations> _l10n(WidgetTester tester) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    }),
  ));
  return l10n;
}

void main() {
  test('ordem cronológica, horário no dia, sem data no fim e numeração', () {
    final sheet = MatchScheduleSheet.of(_matches, year: 2026, now: _now);
    expect(
        sheet.days.map((d) => d.date), [DateTime(2026, 12, 13), DateTime(2026, 12, 20), DateTime(2026, 12, 27), null]);
    expect(sheet.days.first.rows.map((r) => r.match.id), ['e', 'c']);
    expect(sheet.days.expand((d) => d.rows).map((r) => r.number), [1, 2, 3, 4, 5, 6]);
    expect(sheet.days.last.rows.single.time, '--:--');
  });

  test('situação, placar só de quem começou e o resumo', () {
    final sheet = MatchScheduleSheet.of(_matches, year: 2026, now: _now);
    final rows = {for (final r in sheet.days.expand((d) => d.rows)) r.match.id: r};
    expect(rows['c']!.status, ScheduleStatus.finished);
    expect(rows['c']!.score, '2 x 1');
    expect(rows['d']!.status, ScheduleStatus.live);
    expect(rows['d']!.score, '1 x 1');
    expect(rows['f']!.status, ScheduleStatus.upcoming);
    expect(rows['f']!.score, isNull);
    expect(rows['a']!.score, isNull);
    expect(sheet.total, 6);
    expect(sheet.played, 2);
    expect(sheet.live, 1);
    expect(sheet.upcoming, 2);
    expect(sheet.undated, 1);
  });

  test('nome do arquivo', () {
    expect(MatchScheduleSheet.fileName('Copa Açaí de Futsal Sub-14'), 'tabela_de_jogos_copa_acai_de_futsal_sub_14.pdf');
    expect(MatchScheduleSheet.fileName('  '), 'tabela_de_jogos.pdf');
  });

  testWidgets('PDF com 60 jogos em várias páginas, sem fonte nem escudo', (tester) async {
    final l10n = await _l10n(tester);
    final texts = MatchSchedulePdfTexts.of(l10n);
    expect(texts.dayLabel(DateTime(2026, 12, 19)), 'Sábado, 19/12/2026');
    expect(texts.roundLabel(const MatchRound.knockout(MatchStage.semiFinal)), isNotEmpty);
    expect(texts.summary(MatchScheduleSheet.of(_matches, year: 2026, now: _now)),
        '6 jogos  ·  2 jogados  ·  2 a jogar  ·  1 a definir');
    final many = [
      for (var i = 0; i < 60; i++)
        _m('m$i', '${(i % 28) + 1}/11', '${8 + i % 12}:00',
            home: 'Associação Atlética Floresta do Vale $i',
            away: 'Leões $i',
            homeGoals: i % 4,
            awayGoals: i % 3,
            matchday: i ~/ 6 + 1,
            venue: 'Estádio Municipal $i'),
    ];
    final bytes = await tester.runAsync(() => buildMatchSchedulePdf(
          sheet: MatchScheduleSheet.of(many, year: 2026, now: _now),
          texts: texts,
          championship: 'Copa Verde',
          subtitle: 'Floresta  ·  2026',
          generatedAt: '20/12/2026 15:00',
          teamFilter: 'Leões 1',
        ));
    expect(bytes, isNotNull);
    expect(String.fromCharCodes(bytes!.take(5)), '%PDF-');
    // Várias páginas.
    expect(RegExp(r'/Type\s*/Page[^s]').allMatches(String.fromCharCodes(bytes)).length, greaterThan(1));
    if (Platform.environment['SCHEDULE_PDF_PREVIEW'] == '1') {
      Directory('build/schedule_pdf').createSync(recursive: true);
      final font = File('lib/assets/fonts/roboto/Roboto-Regular.ttf');
      final withFont = font.existsSync()
          ? await tester.runAsync(() => buildMatchSchedulePdf(
                sheet: MatchScheduleSheet.of([..._matches, ...many], year: 2026, now: _now),
                texts: texts,
                championship: 'Copa Verde de Futebol Amador',
                subtitle: 'Floresta  ·  2026',
                generatedAt: '20/12/2026 15:00',
                font: pw.Font.ttf(font.readAsBytesSync().buffer.asByteData()),
              ))
          : bytes;
      File('build/schedule_pdf/tabela.pdf').writeAsBytesSync(withFont!);
    }
  });
}
