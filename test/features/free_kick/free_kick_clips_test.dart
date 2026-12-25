import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_clips_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_clip_player_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_clips_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_clip_widgets.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

Widget _app(Widget child, {Map<String, WidgetBuilder> routes = const {}}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routes: routes,
      home: child,
    );

/// Um chute que entra na cobrança [setup].
FreeKickShot _goalShot(FreeKickSetup setup) {
  for (var p = 0.4; p <= 0.8; p += 0.02) {
    for (var yaw = -0.36; yaw <= 0.36; yaw += 0.01) {
      for (final c in [-1.0, -0.5, 0.0, 0.5, 1.0]) {
        final shot = FreeKickShot(power: p, yaw: yaw, curve: c);
        final sim = FreeKickSim(setup, shot)..run();
        if (sim.outcome == FreeKickOutcome.goal) return shot;
      }
    }
  }
  throw StateError('sem gol');
}

FreeKickClip _clip(int id, {int level = 1, int seed = 3}) {
  final setup = FreeKickSetup.forLevel(level, seed);
  final shot = _goalShot(setup);
  return FreeKickClip(
    id: id,
    level: level,
    seed: seed,
    power: shot.power,
    yaw: shot.yaw,
    curve: shot.curve,
    points: 250 + id,
    bonuses: const [FreeKickBonus.target, FreeKickBonus.curve],
    colors: FreeKickTheme.brand.colorValues,
    savedAt: DateTime(2026, 12, 20 + id % 5),
  );
}

FreeKickGameCubit _gameCubit(PreferencesService prefs, {int seed = 5}) => FreeKickGameCubit(
      GetFreeKickStatsUseCase(prefs),
      SaveFreeKickStatsUseCase(prefs),
      uid: 'u',
      seed: seed,
      getClips: GetFreeKickClipsUseCase(prefs),
      saveClips: SaveFreeKickClipsUseCase(prefs),
    );

/// Chuta o gol e avança até o resultado.
void _scoreGoal(FreeKickGameCubit cubit) {
  cubit.shoot(_goalShot(cubit.state.setup));
  while (cubit.state.phase == FreeKickPhase.flying) {
    cubit.tick(1 / 30);
  }
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _fonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
  await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
  await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
  await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FreeKickAds.adsOnForTest = null;
  });
  tearDown(() {
    FreeKickAds.adsOnForTest = null;
    FreeKickAds.watchVideo = (_) async => RewardedOutcome.failed;
  });

  group('domínio', () {
    test('o lance refaz o mesmo gol e passa pelo JSON', () {
      final clip = _clip(1, level: 7, seed: 11);
      final sim = FreeKickSim(clip.setup, clip.shot)..run();
      expect(sim.outcome, FreeKickOutcome.goal);
      final book = FreeKickClipBook.fromJson(FreeKickClipBook.empty.add(clip)!.toJson());
      final back = book.clips.single;
      expect(back.level, 7);
      expect(back.seed, 11);
      expect(back.shot.power, clip.power);
      expect(back.bonuses, clip.bonuses);
      expect(back.target, isTrue);
      expect(back.savedAt, clip.savedAt);
      expect((FreeKickSim(back.setup, back.shot)..run()).outcome, FreeKickOutcome.goal);
      expect(FreeKickTheme.fromValues(back.colors).primary, FreeKickTheme.brand.primary);
    });

    test('3 espaços grátis, cheio recusa; os vídeos liberam até mais 2', () {
      var book = FreeKickClipBook.empty;
      for (var i = 0; i < 3; i++) {
        book = book.add(_clip(i))!;
      }
      expect(book.capacity, 3);
      expect(book.isFull, isTrue);
      expect(book.add(_clip(9)), isNull);
      expect(book.clips.first.id, 2);

      book = book.watchedVideo(3).watchedVideo(3);
      expect(book.videos, 2);
      expect(book.unlocked, 0);
      book = book.watchedVideo(3);
      expect(book.unlocked, 1);
      expect(book.videos, 0);
      expect(book.capacity, 4);
      expect(book.add(_clip(9)), isNotNull);

      book = book.watchedVideo(1);
      expect(book.unlocked, 2);
      expect(book.canUnlock, isFalse);
      expect(book.watchedVideo(1).unlocked, 2);
      expect(book.capacity, FreeKickClipBook.totalSlots);
    });

    test('excluir, substituir e JSON inválido', () {
      var book = FreeKickClipBook.empty.add(_clip(1))!.add(_clip(2))!;
      book = book.remove(1);
      expect(book.clips.map((c) => c.id), [2]);
      book = book.replace(2, _clip(3));
      expect(book.clips.map((c) => c.id), [3]);
      expect(FreeKickClipBook.fromJson('lixo').clips, isEmpty);
      expect(FreeKickClipBook.fromJson('{"clips":[{"id":"x"}],"unlocked":9}').unlocked, 2);
      expect(FreeKickClipBook.fromJson('{"clips":[{"id":"x"}]}').clips, isEmpty);
    });
  });

  group('salvar no jogo', () {
    test('salva o gol atual; cheio devolve full; substituir troca', () async {
      final prefs = PreferencesService();
      final cubit = _gameCubit(prefs);
      addTearDown(cubit.close);
      expect(await cubit.saveClip(FreeKickTheme.brand), FreeKickClipSave.failed);
      _scoreGoal(cubit);
      expect(cubit.state.result!.isGoal, isTrue);
      expect(await cubit.saveClip(FreeKickTheme.brand), FreeKickClipSave.saved);
      var book = await GetFreeKickClipsUseCase(prefs)('u');
      expect(book.clips.single.level, cubit.state.setup.level);
      expect(book.clips.single.seed, cubit.state.setup.seed);
      expect(book.clips.single.points, cubit.state.result!.points);

      await SaveFreeKickClipsUseCase(prefs)('u', book.add(_clip(1))!.add(_clip(2))!);
      expect(await cubit.saveClip(FreeKickTheme.brand), FreeKickClipSave.full);
      expect(await cubit.saveClip(FreeKickTheme.brand, replacing: 1), FreeKickClipSave.saved);
      book = await GetFreeKickClipsUseCase(prefs)('u');
      expect(book.clips.length, 3);
      expect(book.clips.any((c) => c.id == 1), isFalse);
    });

    testWidgets('"Salvar lance" só no replay do gol; o toque grava', (tester) async {
      final prefs = PreferencesService();
      final cubit = _gameCubit(prefs);
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const FreeKickGamePage(immersive: false))));
      await tester.pump();
      expect(find.byKey(const ValueKey('free-kick-save-clip')), findsNothing);
      cubit.shoot(_goalShot(cubit.state.setup));
      for (var i = 0; i < 200 && find.byKey(const ValueKey('free-kick-replay')).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      expect(find.byKey(const ValueKey('free-kick-save-clip')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-save-clip')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Salvo'), findsOneWidget);
      final book = await tester.runAsync(() => GetFreeKickClipsUseCase(prefs)('u'));
      expect(book!.clips, hasLength(1));
      // Termina o replay sem erro.
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('Meus lances', () {
    Future<FreeKickClipsCubit> pumpPage(WidgetTester tester, FreeKickClipBook book, {double width = 390}) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      await tester.runAsync(() => SaveFreeKickClipsUseCase(prefs)('u', book));
      final cubit = FreeKickClipsCubit(GetFreeKickClipsUseCase(prefs), SaveFreeKickClipsUseCase(prefs), uid: 'u');
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(
        BlocProvider.value(value: cubit, child: const FreeKickClipsPage()),
        routes: {AppRoutes.freeKickClipPlayerPage: (_) => const Scaffold(body: Text('player'))},
      ));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      return cubit;
    }

    testWidgets('cheios, livre e trancados; o vídeo até o fim libera o espaço', (tester) async {
      FreeKickAds.adsOnForTest = true;
      var calls = 0;
      FreeKickAds.watchVideo = (_) async {
        calls++;
        return RewardedOutcome.earned;
      };
      final book = FreeKickClipBook.empty.add(_clip(1))!.add(_clip(2))!;
      final cubit = await pumpPage(tester, book);
      expect(find.byKey(const ValueKey('free-kick-clip-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-clip-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-clip-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-clip-locked')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-clip-locked-next')), findsOneWidget);
      expect(find.text('2 de 3 espaços usados'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const ValueKey('free-kick-clip-unlock')));
        await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(calls, 3);
      expect(cubit.state.book.unlocked, 1);
      expect(find.text('2 de 4 espaços usados'), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-clip-empty')), findsNWidgets(2));
    });

    testWidgets('sem anúncio, o trancado não tem botão; excluir com confirmação', (tester) async {
      final book = FreeKickClipBook.empty.add(_clip(1))!;
      final cubit = await pumpPage(tester, book);
      expect(find.byKey(const ValueKey('free-kick-clip-unlock')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('free-kick-clip-delete-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir lance').last);
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      expect(cubit.state.book.clips, isEmpty);
    });

    testWidgets('320 px sem estouro e o toque abre o player', (tester) async {
      FreeKickAds.adsOnForTest = true;
      final book = FreeKickClipBook.empty.add(_clip(1))!.add(_clip(2))!.add(_clip(3))!;
      await pumpPage(tester, book, width: 320);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('free-kick-clip-3')));
      await tester.pumpAndSettle();
      expect(find.text('player'), findsOneWidget);
    });

    testWidgets('o player toca o replay até o fim e "Assistir de novo"', (tester) async {
      final clip = _clip(1);
      await tester.pumpWidget(_app(FreeKickClipPlayerPage(clip: clip)));
      expect(find.byKey(const ValueKey('free-kick-replay')), findsOneWidget);
      // Começa com a bola parada na marca.
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 32));
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<FreeKickPainter>()
          .single;
      expect((painter.scene.ball - clip.setup.ball).length, lessThan(1e-9));
      for (var i = 0; i < 400 && find.byKey(const ValueKey('free-kick-clip-again')).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      expect(find.byKey(const ValueKey('free-kick-clip-again')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-clip-again')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.byKey(const ValueKey('free-kick-replay')), findsOneWidget);
      expect((painter.scene.ball - clip.setup.ball).length, lessThan(1e-9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a folha "cheio" devolve o lance escolhido', (tester) async {
      final book = FreeKickClipBook.empty.add(_clip(1))!.add(_clip(2))!.add(_clip(3))!;
      int? chosen = -1;
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => chosen = await showFreeKickClipsFullSheet(context, book: book),
          child: const Text('abrir'),
        ),
      )));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-clips-full')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-clip-replace-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Substituir').last);
      await tester.pumpAndSettle();
      expect(chosen, 2);
    });
  });

  group('prévias PNG', () {
    final enabled = Platform.environment['FREE_KICK_CLIPS_PREVIEW'] == '1';

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/free_kick_clips_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    testWidgets('lances', (tester) async {
      await tester.runAsync(_fonts);
      FreeKickAds.adsOnForTest = true;
      final key = GlobalKey();
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = PreferencesService();
      final book = FreeKickClipBook.empty.add(_clip(1, level: 3, seed: 4))!.add(_clip(2, level: 9, seed: 7))!;
      await tester.runAsync(() => SaveFreeKickClipsUseCase(prefs)('u', book.watchedVideo(3)));
      final cubit = FreeKickClipsCubit(GetFreeKickClipsUseCase(prefs), SaveFreeKickClipsUseCase(prefs), uid: 'u');
      addTearDown(cubit.close);
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(BlocProvider.value(value: cubit, child: const FreeKickClipsPage())),
      ));
      await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      await tester.runAsync(() => shot(key, '1_meus_lances'));

      // Celular estreito.
      tester.view.physicalSize = const Size(320, 820);
      await tester.pump();
      await tester.runAsync(() => shot(key, '1b_meus_lances_320'));
      tester.view.physicalSize = const Size(390, 820);
      await tester.pump();

      // Folha "cheio".
      final full = book.add(_clip(3, level: 11, seed: 2))!;
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: _app(Builder(
          builder: (context) => TextButton(
            onPressed: () => showFreeKickClipsFullSheet(context, book: full),
            child: const Text('abrir'),
          ),
        )),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, '2_cheio'));
      await tester.tap(find.byKey(const ValueKey('free-kick-clips-full-cancel')));
      await tester.pumpAndSettle();

      // Player no meio e no fim.
      await tester.pumpWidget(
          RepaintBoundary(key: key, child: _app(FreeKickClipPlayerPage(clip: _clip(2, level: 9, seed: 7)))));
      // A bola deixando a marca (0,8 s parada + um pouco da saída lenta).
      for (var i = 0; i < 33; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.runAsync(() => shot(key, '0_player_saida'));
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.runAsync(() => shot(key, '3_player'));
      for (var i = 0; i < 400 && find.byKey(const ValueKey('free-kick-clip-again')).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => shot(key, '4_player_fim'));

      // Botão no replay do gol.
      final game = _gameCubit(prefs);
      addTearDown(game.close);
      await tester.pumpWidget(RepaintBoundary(
          key: key, child: _app(BlocProvider.value(value: game, child: const FreeKickGamePage(immersive: false)))));
      await tester.pump();
      game.shoot(_goalShot(game.state.setup));
      for (var i = 0; i < 200 && find.byKey(const ValueKey('free-kick-replay')).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.runAsync(() => shot(key, '5_botao_no_replay'));
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
    }, skip: !enabled);
  });
}
