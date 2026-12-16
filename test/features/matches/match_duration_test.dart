import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/domain/match_duration.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_duration_picker.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

void main() {
  test('passo de 5 com limites e múltiplo vizinho', () {
    expect(MatchDuration.step(90, 1), 95);
    expect(MatchDuration.step(90, -1), 85);
    expect(MatchDuration.step(180, 1), 180);
    expect(MatchDuration.step(10, -1), 10);
    expect(MatchDuration.step(93, 1), 95);
    expect(MatchDuration.step(93, -1), 90);
    expect(MatchDuration.clamp(300), 180);
    expect(MatchDuration.clamp(0), 10);
  });

  Future<List<int>> pump(WidgetTester tester, int value) async {
    final changes = <int>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => MatchDurationPicker(
            value: value,
            onChanged: (v) => setState(() {
              value = v;
              changes.add(v);
            }),
          ),
        ),
      ),
    ));
    return changes;
  }

  testWidgets('+ três vezes a partir de 90 chega a 105; pílula 60 preenche', (tester) async {
    final changes = await pump(tester, 90);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('match-duration-plus')));
      await tester.pump();
    }
    expect(find.text('105 min'), findsOneWidget);
    await tester.tap(find.byKey(const Key('match-duration-60')));
    await tester.pump();
    expect(changes, [95, 100, 105, 60]);
  });

  testWidgets('segurar o + repete', (tester) async {
    final changes = await pump(tester, 90);
    final gesture = await tester.startGesture(tester.getCenter(find.byKey(const Key('match-duration-plus'))));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await tester.pump();
    expect(changes.length, greaterThan(1));
    expect(changes.last, greaterThan(95));
  });

  testWidgets('no limite o botão desativa', (tester) async {
    await pump(tester, 180);
    final plus = tester.widget<IconButton>(find.byKey(const Key('match-duration-plus')));
    expect(plus.onPressed, isNull);
  });
}
