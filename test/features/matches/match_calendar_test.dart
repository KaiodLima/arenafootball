import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_calendar.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_calendar_view.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

MatchDTO _match(String id, String date, [String time = '']) =>
    MatchDTO(id: id, homeTeam: 'A', awayTeam: 'B', date: date, time: time);

void main() {
  group('MatchCalendar', () {
    final matches = [
      _match('tarde', '12/03', '16:00'),
      _match('manha', '12/03', '09:00'),
      _match('outro', '05/04'),
      _match('ruim', 'sem data'),
      _match('fev', '31/02'),
    ];

    test('agrupa por dia no ano da temporada, pelo horário, sem datas inválidas', () {
      final calendar = MatchCalendar.of(matches, year: 2025);
      expect(calendar.byDay.keys, unorderedEquals([DateTime(2025, 3, 12), DateTime(2025, 4, 5)]));
      expect(calendar.on(DateTime(2025, 3, 12)).map((m) => m.id), ['manha', 'tarde']);
      expect(calendar.on(DateTime(2025, 3, 13)), isEmpty);
    });

    test('data com ano usa o dela', () {
      expect(matchDateOf('01/02/2024', year: 2025), DateTime(2024, 2, 1));
    });

    test('ano: temporada numérica, senão o de hoje', () {
      expect(MatchCalendar.yearOf('2024', DateTime.utc(2026, 6, 1, 12)), 2024);
      expect(MatchCalendar.yearOf('', DateTime.utc(2026, 6, 1, 12)), 2026);
    });

    test('situação do dia: ao vivo > a jogar > jogados', () {
      final calendar = MatchCalendar.of(matches, year: 2025);
      final day = DateTime(2025, 3, 12);
      expect(calendar.kindOf(day, isLive: (m) => m.id == 'tarde', isUpcoming: (_) => true), CalendarDayKind.live);
      expect(calendar.kindOf(day, isLive: (_) => false, isUpcoming: (m) => m.id == 'manha'), CalendarDayKind.upcoming);
      expect(calendar.kindOf(day, isLive: (_) => false, isUpcoming: (_) => false), CalendarDayKind.finished);
      expect(calendar.kindOf(DateTime(2025, 1, 1), isLive: (_) => true, isUpcoming: (_) => true), isNull);
      // Cédula: o ao vivo, senão o próximo, senão o primeiro do dia.
      expect(calendar.featuredOn(day, isLive: (m) => m.id == 'tarde', isUpcoming: (_) => true)?.id, 'tarde');
      expect(calendar.featuredOn(day, isLive: (_) => false, isUpcoming: (m) => m.id == 'tarde')?.id, 'tarde');
      expect(calendar.featuredOn(day, isLive: (_) => false, isUpcoming: (_) => false)?.id, calendar.on(day).first.id);
      expect(calendar.featuredOn(DateTime(2025, 1, 1), isLive: (_) => true, isUpcoming: (_) => true), isNull);
    });

    test('dia inicial: hoje no ano da temporada, senão o 1º com jogo', () {
      final calendar = MatchCalendar.of(matches, year: 2025);
      expect(calendar.initialDay(year: 2025, now: DateTime.utc(2025, 8, 10, 15)), DateTime(2025, 8, 10));
      expect(calendar.initialDay(year: 2025, now: DateTime.utc(2026, 8, 10, 15)), DateTime(2025, 3, 12));
    });
  });

  testWidgets('MatchCalendarView: troca o mês e escolhe o dia', (tester) async {
    DateTime? month;
    DateTime? picked;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: MatchCalendarView(
          month: DateTime(2025, 3),
          selected: DateTime(2025, 3, 12),
          today: DateTime(2025, 3, 10),
          cellOf: (day) =>
              day.day == 12 ? const MatchCalendarCell(label: '18:00', kind: CalendarDayKind.upcoming, extra: 1) : null,
          onMonthChanged: (m) => month = m,
          onDaySelected: (d) => picked = d,
        ),
      ),
    ));
    expect(find.text('Março de 2025'), findsOneWidget);
    await tester.tap(find.byKey(const Key('match-calendar-next')));
    expect(month, DateTime(2025, 4));
    await tester.tap(find.byKey(const Key('match-calendar-prev')));
    expect(month, DateTime(2025, 2));
    await tester.tap(find.byKey(const Key('match-calendar-day-20')));
    expect(picked, DateTime(2025, 3, 20));
    expect(find.byKey(const Key('match-calendar-day-31')), findsOneWidget);
    expect(find.byKey(const Key('match-calendar-day-32')), findsNothing);
    // Dia com jogo = cédula com o confronto, o horário e o "+1"; sem jogo, só o número.
    expect(find.byKey(const Key('match-calendar-cell-12')), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
    expect(find.byKey(const Key('match-calendar-extra-12')), findsOneWidget);
    expect(find.byKey(const Key('match-calendar-cell-13')), findsNothing);
    await tester.tap(find.byKey(const Key('match-calendar-cell-12')));
    expect(picked, DateTime(2025, 3, 12));
  });
}
