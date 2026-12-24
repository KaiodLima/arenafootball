import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/player_grid_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/report_formation.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _positions = [
  'goleiro', 'lateral', 'zagueiro', 'zagueiro', 'lateral', 'volante', 'meia', 'meia', 'atacante', 'atacante', 'atacante', //
  'atacante', 'meia', 'zagueiro', 'goleiro', '',
];

final _squad = [
  for (var i = 0; i < _positions.length; i++)
    PlayerDTO(id: 'p$i', name: 'Atleta Sobrenome $i', team: 'Leões', position: _positions[i]),
];

/// [starters] titulares, nas vagas 0.. em ordem; o 12º e o 13º reservas.
List<LineupEntry> _lineup(int starters) => [
      for (var i = 0; i < starters; i++)
        LineupEntry(playerId: 'p$i', playerName: 'Atleta Sobrenome $i', number: i + 1, slot: i),
      for (final i in [11, 12]) LineupEntry(playerId: 'p$i', playerName: 'Atleta Sobrenome $i', starter: false, number: i + 1),
    ];

Widget _app(List<LineupEntry> lineup, void Function(String?) onResult) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      theme: ThemeData(fontFamily: 'Roboto'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => onResult(await showSlotPlayerSheet(
                context,
                formation: Formation.parse('4-3-3')!,
                slot: lineup.where((e) => e.starter).length >= 11 ? 9 : 10,
                lineup: lineup,
                squad: _squad,
                color: const Color(0xFF1565C0),
              )),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );

/// Tela de celular (o padrão do teste é 800 px de largura).
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('em grade: titulares com a vaga, o ✓ na vaga atual e o elenco escolhível', (tester) async {
    _phone(tester);
    String? picked;
    await tester.pumpWidget(_app(_lineup(10), (id) => picked = id));
    await _open(tester);
    expect(find.byType(ReportPlayerTile), findsWidgets);
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('DO ELENCO'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('slot-player-p13')), 120,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const ValueKey('slot-player-p13')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('slot-player-p13')));
    await tester.pumpAndSettle();
    expect(picked, 'p13');
  });

  testWidgets('com 11 titulares, o elenco fica apagado e não responde', (tester) async {
    _phone(tester);
    String? picked = 'nada';
    await tester.pumpWidget(_app(_lineup(11), (id) => picked = id));
    await _open(tester);
    final selected = tester.widget<ReportPlayerTile>(find.byKey(const ValueKey('slot-player-p9')));
    expect(selected.selected, isTrue, reason: 'quem já está na vaga 9');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('slot-player-p13')), 120,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const ValueKey('slot-player-p13')));
    await tester.pumpAndSettle();
    expect(tester.widget<ReportPlayerTile>(find.byKey(const ValueKey('slot-player-p13'))).enabled, isFalse);
    await tester.tap(find.byKey(const ValueKey('slot-player-p13')), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('DO ELENCO'), findsOneWidget, reason: 'a folha segue aberta');
    expect(picked, 'nada');
  });

  testWidgets('cabe em 320 px', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_lineup(10), (_) {}));
    await _open(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('prévia da folha', (tester) async {
    Future<void> font(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final file = File(path);
        if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
      await loader.load();
    }

    await tester.runAsync(() async {
      await font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    Directory('build/slot_sheet_previews').createSync(recursive: true);
    tester.view.physicalSize = const Size(780, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    for (final entry in {'dez_titulares': 10, 'onze_titulares': 11}.entries) {
      final key = GlobalKey();
      await tester.pumpWidget(KeyedSubtree(
        key: UniqueKey(),
        child: RepaintBoundary(key: key, child: _app(_lineup(entry.value), (_) {})),
      ));
      await _open(tester);
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      File('build/slot_sheet_previews/${entry.key}.png').writeAsBytesSync(png!);
    }
  }, skip: Platform.environment['SLOT_SHEET_PREVIEW'] != '1');
}
