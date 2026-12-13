import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';

void main() {
  Future<String?> open(WidgetTester tester, {required String button}) async {
    String? result;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              var text = '9';
              final ok = await showArenaConfirm(
                context,
                title: 'Número',
                confirmLabel: 'Salvar',
                content: ArenaDialogTextField(initialText: text, onChanged: (v) => text = v, autofocus: true),
              );
              result = ok ? text : null;
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('9'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '7');
    await tester.tap(find.text(button));
    // A animação de saída, quadro a quadro: o campo segue vivo até sair.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return result;
  }

  testWidgets('salvar devolve o texto e fecha sem erro', (tester) async {
    expect(await open(tester, button: 'Salvar'), '7');
  });

  testWidgets('cancelar fecha sem erro', (tester) async {
    expect(await open(tester, button: 'Cancelar'), isNull);
  });
}
