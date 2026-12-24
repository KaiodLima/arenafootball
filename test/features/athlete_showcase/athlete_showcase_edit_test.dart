import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/showcase_edit_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/page/athlete_showcase_edit_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/themes/app_theme.dart';

import 'showcase_fakes.dart';

// Prévia em PNG fora do CI: SHOWCASE_EDIT_PREVIEW=1 flutter test test/features/athlete_showcase/athlete_showcase_edit_test.dart
// → build/showcase_edit_previews/<caso>.png

class _NoStorage implements StorageUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

const _filled = ShowcaseDTO(
  userId: 'u1',
  bio: 'Atacante rápido, gosto de jogar pelos lados e finalizar de primeira.',
  foot: DominantFoot.left,
  height: 178,
  city: 'Floresta',
  links: {ShowcaseNetwork.instagram: 'https://instagram.com/dudu'},
  coverUrl: 'https://img/capa.jpg',
  photos: [
    ShowcasePhoto(id: 'f1', url: 'https://img/f1.jpg', caption: 'Final da Copa'),
    ShowcasePhoto(id: 'f2', url: 'https://img/f2.jpg'),
    ShowcasePhoto(id: 'f3', url: 'https://img/f3.jpg'),
    ShowcasePhoto(id: 'f4', url: 'https://img/f4.jpg'),
  ],
  videos: [
    ShowcaseVideo(id: 'v1', url: 'https://www.instagram.com/reel/abc', title: 'Golaço de bicicleta'),
    ShowcaseVideo(id: 'v2', url: 'https://youtu.be/xyz'),
  ],
  titles: [
    DeclaredTitle(id: 't1', title: 'Copa Verão', competition: 'Liga de Floresta', year: 2022),
    DeclaredTitle(id: 't2', title: 'Torneio da Praia', year: 2021, placement: DeclaredPlacement.topScorer),
  ],
);

void main() {
  late ShowcaseEditCubit cubit;

  Future<void> pump(
    WidgetTester tester, {
    ShowcaseDTO initial = const ShowcaseDTO(userId: 'u1'),
    bool asAdmin = false,
    double width = 400,
    double height = 2600,
    GlobalKey? boundary,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit = ShowcaseEditCubit(SaveShowcaseUseCase(FakeShowcaseRepository(), _NoStorage()), initial: initial);
    addTearDown(cubit.close);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: RepaintBoundary(
        key: boundary,
        child: BlocProvider<ShowcaseEditCubit>.value(value: cubit, child: AthleteShowcaseEditPage(asAdmin: asAdmin)),
      ),
    ));
    await tester.pump();
  }

  testWidgets('campos no padrão: bio com contador e altura em cm', (tester) async {
    await pump(tester, initial: _filled);
    expect(find.text('${_filled.bio.length}/300'), findsOneWidget);
    expect(find.text('cm'), findsOneWidget);
    expect(find.byKey(const ValueKey('showcase-add-photos')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin: sem enviar fotos nem trocar a capa, só remover', (tester) async {
    await pump(tester, initial: _filled, asAdmin: true);
    expect(find.byKey(const ValueKey('showcase-add-photos')), findsNothing);
    expect(find.byKey(const ValueKey('showcase-cover-pick')), findsNothing);
    expect(find.byKey(const ValueKey('showcase-cover-remove')), findsOneWidget);
  });

  testWidgets('vídeo com link inválido avisa e não entra', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('showcase-add-video')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('showcase-video-url')), 'meu video');
    await tester.tap(find.text('Adicionar vídeo').last);
    await tester.pumpAndSettle();
    expect(cubit.state.draft.videos, isEmpty);
    expect(find.text('Cole um link válido (https://…).'), findsOneWidget);
  });

  testWidgets('remover vídeo e título', (tester) async {
    await pump(tester, initial: _filled);
    await tester.tap(find.byKey(const ValueKey('showcase-remove-v1')));
    await tester.tap(find.byKey(const ValueKey('showcase-remove-t1')));
    await tester.pump();
    expect(cubit.state.draft.videos.map((v) => v.id), ['v2']);
    expect(cubit.state.draft.titles.map((t) => t.id), ['t2']);
  });

  testWidgets('320 px sem estouro', (tester) async {
    await pump(tester, initial: _filled, width: 320, asAdmin: true);
    expect(tester.takeException(), isNull);
  });

  final skipPreview = Platform.environment['SHOWCASE_EDIT_PREVIEW'] != '1';
  Future<void> preview(WidgetTester tester, String name,
      {ShowcaseDTO initial = const ShowcaseDTO(userId: 'u1'), bool asAdmin = false, double width = 400}) async {
    final tmp = Directory.systemTemp.createTempSync('showcase_edit_preview');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => tmp.path,
    );
    await tester.runAsync(() async {
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    final key = GlobalKey();
    await pump(tester, initial: initial, asAdmin: asAdmin, width: width, boundary: key);
    const dir = 'build/showcase_edit_previews';
    Directory(dir).createSync(recursive: true);
    final png = await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    File('$dir/$name.png').writeAsBytesSync(png!);
    // Imagens de rede falham no teste: só importa o layout.
    tester.takeException();
  }

  testWidgets('prévia: vazia', (tester) => preview(tester, 'vazia'), skip: skipPreview);
  testWidgets('prévia: preenchida', (tester) => preview(tester, 'preenchida', initial: _filled), skip: skipPreview);
  testWidgets(
      'prévia: admin 320', (tester) => preview(tester, 'admin_320', initial: _filled, asAdmin: true, width: 320),
      skip: skipPreview);
}
