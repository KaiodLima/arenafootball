import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(body: Center(child: child)),
      );

  testWidgets('o ⓘ abre "Por que vídeos?" e o "Entendi" fecha', (tester) async {
    await tester.pumpWidget(app(const RewardedAdInfoButton()));
    expect(find.byTooltip('Por que vídeos?'), findsOneWidget);
    expect(find.byKey(const ValueKey('rewarded-ad-info-sheet')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rewarded-ad-info')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rewarded-ad-info-sheet')), findsOneWidget);
    expect(find.text('Por que vídeos?'), findsOneWidget);
    expect(find.textContaining('continua gratuito'), findsOneWidget);
    expect(find.textContaining('nenhum vídeo abre sozinho'), findsOneWidget);
    expect(find.textContaining('Assista até o fim'), findsOneWidget);
    expect(find.textContaining('limite de vídeos por dia'), findsOneWidget);

    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rewarded-ad-info-sheet')), findsNothing);
  });

  testWidgets('a linha mantém o botão e põe o ⓘ no fim', (tester) async {
    var taps = 0;
    await tester.pumpWidget(app(RewardedAdButtonRow(
      button: ElevatedButton(onPressed: () => taps++, child: const Text('Assistir vídeo')),
    )));
    await tester.tap(find.text('Assistir vídeo'));
    expect(taps, 1);
    final button = tester.getRect(find.text('Assistir vídeo'));
    final info = tester.getRect(find.byKey(const ValueKey('rewarded-ad-info')));
    expect(info.left, greaterThan(button.right));
    expect(find.byKey(const ValueKey('rewarded-ad-info-sheet')), findsNothing);
  });

  testWidgets('sem expandir: a linha não estica o botão', (tester) async {
    await tester.pumpWidget(app(RewardedAdButtonRow(
      expand: false,
      button: OutlinedButton(onPressed: () {}, child: const Text('Vídeo')),
    )));
    final row = tester.getSize(find.byType(RewardedAdButtonRow));
    expect(row.width, lessThan(400));
  });
}
