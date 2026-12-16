import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/domain/match_time_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/date_time_chips.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_time_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

Future<List<String>> _pump(WidgetTester tester, String selected) async {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final picked = <String>[];
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: MatchTimeChips(frequent: const ['15:00'], selected: selected, onSelected: picked.add),
      ),
    ),
  ));
  await tester.tap(find.byKey(const Key('match-time-other')));
  await tester.pumpAndSettle();
  return picked;
}

/// Gira a rodinha [key] [items] posições (positivo = para baixo na lista).
Future<void> _spin(WidgetTester tester, String key, int items) async {
  await tester.drag(find.byKey(Key(key)), Offset(0, -items * MatchTimeSheet.itemExtent));
  await tester.pumpAndSettle();
}

void main() {
  test('lê, escreve e arredonda o minuto', () {
    expect(MatchTimePicker.parse('9:05'), (9, 5));
    expect(MatchTimePicker.parse('24:00'), isNull);
    expect(MatchTimePicker.format(7, 5), '07:05');
    expect(MatchTimePicker.nearestStep(7), 5);
    expect(MatchTimePicker.nearestStep(8), 10);
    expect(MatchTimePicker.nearestStep(58), 0);
  });

  testWidgets('abre no horário do campo, gira hora e minuto e confirma; cabe na tela pequena', (tester) async {
    final picked = await _pump(tester, '16:30');
    expect(tester.takeException(), isNull);
    expect(find.text('Confirmar · 16:30'), findsOneWidget);
    await _spin(tester, 'match-time-hours', 3);
    await _spin(tester, 'match-time-minutes', 3);
    expect(find.text('Confirmar · 19:45'), findsOneWidget);
    await tester.tap(find.byKey(const Key('match-time-confirm')));
    await tester.pumpAndSettle();
    expect(picked, ['19:45']);
  });

  testWidgets('sem horário abre 16:00; o minuto gira para trás e dá a volta', (tester) async {
    await _pump(tester, '');
    expect(find.text('Confirmar · 16:00'), findsOneWidget);
    await _spin(tester, 'match-time-minutes', -1);
    expect(find.text('Confirmar · 16:55'), findsOneWidget);
  });

  testWidgets('✕ não muda', (tester) async {
    final picked = await _pump(tester, '16:00');
    await tester.tap(find.byKey(const Key('match-time-close')));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
  });
}
