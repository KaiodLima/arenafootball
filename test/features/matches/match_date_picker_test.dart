import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/date_time_chips.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// 16/12/2026, meio-dia em Brasília (quarta-feira).
final _now = DateTime.utc(2026, 12, 16, 15);

Future<List<DateTime?>> _pump(
  WidgetTester tester,
  String selected, {
  bool allowUndefined = true,
  Map<DateTime, MatchDayMark> marks = const {},
  Size size = const Size(360, 640),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final picked = <DateTime?>[];
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: MatchDateField(
          selected: selected,
          now: _now,
          allowUndefined: allowUndefined,
          marks: marks,
          onSelected: picked.add,
        ),
      ),
    ),
  ));
  return picked;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('match-date-field')));
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('match-date-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  group('MatchDatePicker', () {
    test('grade do mês começa no domingo', () {
      final dec = MatchDatePicker.monthGrid(2026, 12);
      // 1/12/2026 é terça: dois vazios antes.
      expect(dec.first.take(3), [null, null, DateTime(2026, 12, 1)]);
      expect(dec.every((w) => w.length == 7), isTrue);
      final feb = MatchDatePicker.monthGrid(2027, 2).expand((w) => w).whereType<DateTime>();
      expect(feb.length, 28);
    });

    test('atalhos sem repetir', () {
      // Quarta: hoje, amanhã, sáb, dom, próximo sáb.
      expect(MatchDatePicker.shortcuts(DateTime(2026, 12, 16)).map((d) => d.day), [16, 17, 19, 20, 26]);
      // Sábado: hoje já é o sábado.
      expect(MatchDatePicker.shortcuts(DateTime(2026, 12, 19)).map((d) => d.day), [19, 20, 26]);
      // Domingo: o sábado é o que vem.
      expect(MatchDatePicker.shortcuts(DateTime(2026, 12, 20)).map((d) => d.day), [20, 21, 26, 2]);
    });

    test('dias de diferença e o ano mais perto', () {
      final today = DateTime(2026, 12, 16);
      expect(MatchDatePicker.offsetOf(DateTime(2027, 1, 5), today), 20);
      expect(MatchDatePicker.offsetOf(DateTime(2026, 12, 14), today), -2);
      expect(MatchDatePicker.dayOf('05/01', today), DateTime(2027, 1, 5));
    });

    test('marcas: jogos do dia e choque pelo id ou pelo nome', () {
      final marks = MatchDatePicker.marks(
        const [
          MatchDTO(homeTeam: 'Volta', awayTeam: 'Riacho', homeTeamId: 'v', date: '19/12'),
          MatchDTO(homeTeam: 'Açaí', awayTeam: 'Mulekada', date: '19/12'),
          MatchDTO(homeTeam: 'Lava Jato', awayTeam: 'Açaí', date: '20/12'),
          MatchDTO(homeTeam: 'X', awayTeam: 'Y', date: ''),
        ],
        today: DateTime(2026, 12, 16),
        home: (id: 'v', name: 'Volta FC'),
        away: (id: '', name: 'lava jato'),
      );
      expect(marks[DateTime(2026, 12, 19)], const MatchDayMark(games: 2, clash: true));
      expect(marks[DateTime(2026, 12, 20)], const MatchDayMark(games: 1, clash: true));
      expect(marks.length, 2);
    });
  });

  testWidgets('campo: data por extenso e quanto falta', (tester) async {
    await _pump(tester, '19/12');
    expect(find.text('Sábado, 19 de dezembro'), findsOneWidget);
    expect(find.text('Em 3 dias'), findsOneWidget);
  });

  testWidgets('campo vazio: "Data a definir"', (tester) async {
    await _pump(tester, '');
    expect(find.text('Data a definir'), findsOneWidget);
    expect(find.byKey(const Key('match-date-relative')), findsNothing);
  });

  testWidgets('folha: atalho "Amanhã" + Confirmar devolve o dia; cabe na tela pequena', (tester) async {
    final picked = await _pump(tester, '19/12');
    await _open(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Dezembro de 2026'), findsOneWidget);
    await tester.tap(find.byKey(const Key('match-date-shortcut-17-12')));
    await tester.pump();
    expect(find.text('Confirmar · qui, 17/12'), findsOneWidget);
    await _confirm(tester);
    expect(picked, [DateTime(2026, 12, 17)]);
  });

  testWidgets('folha: mês seguinte e escolhe 05/01 do ano novo', (tester) async {
    final picked = await _pump(tester, '19/12');
    await _open(tester);
    await tester.tap(find.byKey(const Key('match-date-next')));
    await tester.pumpAndSettle();
    expect(find.text('Janeiro de 2027'), findsOneWidget);
    expect(find.byKey(const Key('match-date-today')), findsOneWidget);
    await tester.tap(find.byKey(const Key('match-date-day-2027-1-5')));
    await tester.pump();
    await _confirm(tester);
    expect(picked, [DateTime(2027, 1, 5)]);
  });

  testWidgets('folha: "A definir" + Confirmar devolve nulo; ✕ não muda', (tester) async {
    final picked = await _pump(tester, '19/12');
    await _open(tester);
    await tester.tap(find.byKey(const Key('match-date-close')));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);

    await _open(tester);
    await tester.tap(find.byKey(const Key('match-date-undefined')));
    await tester.pump();
    expect(find.text('Confirmar · A definir'), findsOneWidget);
    await _confirm(tester);
    expect(picked, [null]);
  });

  testWidgets('sem allowUndefined, a folha não oferece "A definir"', (tester) async {
    await _pump(tester, '19/12', allowUndefined: false);
    await _open(tester);
    expect(find.byKey(const Key('match-date-undefined')), findsNothing);
  });

  testWidgets('folha: bolinha vermelha onde um dos times já joga e a legenda', (tester) async {
    await _pump(tester, '19/12', marks: {
      DateTime(2026, 12, 19): const MatchDayMark(games: 2, clash: true),
      DateTime(2026, 12, 22): const MatchDayMark(games: 1),
    });
    await _open(tester);
    expect(find.byKey(const Key('match-date-clash-2026-12-19')), findsOneWidget);
    expect(find.byKey(const Key('match-date-busy-2026-12-22')), findsOneWidget);
    expect(find.text('Um dos times já joga'), findsOneWidget);
    expect(find.text('Jogos marcados'), findsOneWidget);
  });
}
