import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/home/presentation/widgets/logout_flow.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

void main() {
  late int signOuts;

  Future<void> pumpHome(WidgetTester tester) async {
    signOuts = 0;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routes: {'/login': (_) => const Scaffold(body: Text('tela de login'))},
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => runLogoutFlow(
              context,
              signOut: () async => signOuts++,
              onSignedOut: () => Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false),
            ),
            child: const Text('sair'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('sair'));
    await tester.pumpAndSettle();
  }

  testWidgets('pede confirmação; cancelar não sai da conta', (tester) async {
    await pumpHome(tester);
    expect(find.text('Sair da conta?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);
    expect(find.text('sair'), findsOneWidget);
  });

  testWidgets('confirmar: "Saindo da conta…", login e o aviso', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Sair'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saindo da conta…'), findsOneWidget);
    expect(signOuts, 1);
    await tester.pump(logoutMinProgress);
    await tester.pumpAndSettle();
    expect(find.text('Saindo da conta…'), findsNothing);
    expect(find.text('tela de login'), findsOneWidget);
    expect(find.text('Você saiu da conta'), findsOneWidget);
  });
}
