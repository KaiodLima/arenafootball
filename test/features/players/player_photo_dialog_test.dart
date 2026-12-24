import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_photo_dialog.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/themes/app_theme.dart';

// Prévia em PNG fora do CI: PLAYER_PHOTO_PREVIEW=1 flutter test test/features/players/player_photo_dialog_test.dart
// → build/player_photo_previews/<caso>.png

const _player = PlayerDTO(name: 'Ronaldo Lima', team: 'Lava Jato');

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  tearDown(() => PlayerPhotoDialog.debugPick = null);

  Future<List<File?>> open(WidgetTester tester, {GlobalKey? boundary}) async {
    final results = <File?>[];
    final app = MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => results.add(await PlayerPhotoDialog.show(context, player: _player)),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(boundary == null ? app : RepaintBoundary(key: boundary, child: app));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('abre com a foto atual, Câmera e Galeria; sem Cancelar', (tester) async {
    await open(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Foto do atleta'), findsOneWidget);
    expect(find.text('Foto atual'), findsOneWidget);
    expect(find.byKey(const ValueKey('player-photo-camera')), findsOneWidget);
    expect(find.byKey(const ValueKey('player-photo-gallery')), findsOneWidget);
    expect(find.text('Tirar foto'), findsNothing);
    expect(find.text('Cancelar'), findsNothing);
  });

  testWidgets('"Salvar foto" travado até escolher; o ✕ devolve nulo', (tester) async {
    final results = await open(tester);
    await tester.tap(find.byKey(const ValueKey('player-photo-save')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('escolher na galeria mostra "Nova foto" e salvar devolve o arquivo', (tester) async {
    final file = File('test/fixtures/athlete_cutout.png');
    ImageSource? asked;
    PlayerPhotoDialog.debugPick = (source) async {
      asked = source;
      return file;
    };
    final results = await open(tester);
    await tester.tap(find.byKey(const ValueKey('player-photo-gallery')));
    await tester.pump();
    expect(asked, ImageSource.gallery);
    expect(find.text('Nova foto'), findsOneWidget);
    expect(find.text('Foto atual'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('player-photo-save')));
    await tester.pumpAndSettle();
    expect(results.single?.path, file.path);
  });

  testWidgets('320 px sem estouro', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    expect(tester.takeException(), isNull);
  });

  final skipPreview = Platform.environment['PLAYER_PHOTO_PREVIEW'] != '1';
  Future<void> preview(WidgetTester tester, String name, {double width = 400, bool picked = false}) async {
    tester.view.physicalSize = Size(width, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    if (picked) PlayerPhotoDialog.debugPick = (_) async => File('test/fixtures/athlete_cutout.png');
    final key = GlobalKey();
    await open(tester, boundary: key);
    if (picked) {
      await tester.tap(find.byKey(const ValueKey('player-photo-gallery')));
      await tester.pump();
      // Decodifica a foto do arquivo de verdade e termina a animação do anel.
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
    const dir = 'build/player_photo_previews';
    Directory(dir).createSync(recursive: true);
    final png = await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    File('$dir/$name.png').writeAsBytesSync(png!);
  }

  testWidgets('prévia: inicial', (tester) => preview(tester, 'inicial'), skip: skipPreview);
  testWidgets('prévia: nova foto', (tester) => preview(tester, 'nova_foto', picked: true), skip: skipPreview);
  testWidgets('prévia: 320', (tester) => preview(tester, '320', width: 320), skip: skipPreview);
}
