// Formulário de conquista do admin (prévia, medalha, como ganhar, publicação).
// Prévia em PNG: ACHIEVEMENT_FORM_PREVIEW=1 flutter test
// test/features/achievements/achievement_form_test.dart → build/achievement_form_previews/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/achievements/data/dtos/achievement_dto.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/domain/repositories/achievements_repository_interface.dart';
import 'package:arena_soccer/features/achievements/domain/usecases/save_achievement_usecase.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievement_form_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/page/achievement_form_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _Repo implements IAchievementsRepository {
  final saved = <AchievementDTO>[];

  @override
  Future<Either<Failure, void>> saveAchievement(AchievementDTO achievement) async {
    saved.add(achievement);
    return const Right(null);
  }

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

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  Future<AchievementFormCubit> pump(
    WidgetTester tester, {
    AchievementDTO? initial,
    double width = 400,
    double height = 2200,
    GlobalKey? boundary,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = AchievementFormCubit(SaveAchievementUseCase(repo), initial: initial);
    addTearDown(cubit.close);
    await tester.pumpWidget(RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: BlocProvider.value(value: cubit, child: const AchievementFormPage()),
      ),
    ));
    await tester.pump();
    return cubit;
  }

  Finder inStepper(String key, String part) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.byKey(ValueKey(part)));

  testWidgets('o título e o nível atualizam a prévia', (tester) async {
    final cubit = await pump(tester);
    expect(find.byKey(const ValueKey('achievement-preview-title')), findsOneWidget);
    expect(find.text('Prévia'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('achievement-title')), 'Torcedor fiel');
    await tester.pump();
    expect(find.text('Torcedor fiel'), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('achievement-tier-gold')));
    await tester.pump();
    expect(cubit.state.draft.tier, AchievementTier.gold);
    expect(
      find.descendant(
          of: find.byKey(const ValueKey('achievement-preview-tier')), matching: find.textContaining('Ouro')),
      findsOneWidget,
    );
  });

  testWidgets('a folha das métricas troca a métrica; sim/não esconde a meta', (tester) async {
    final cubit = await pump(tester);
    expect(find.byKey(const ValueKey('achievement-goal')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('achievement-metric')));
    await tester.pumpAndSettle();
    final option = find.byKey(ValueKey('achievement-metric-${AchievementMetric.favoriteTeam.name}'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(cubit.state.draft.metric, AchievementMetric.favoriteTeam);
    expect(cubit.state.draft.goal, 1);
    expect(find.byKey(const ValueKey('achievement-goal')), findsNothing);
  });

  testWidgets('−/+ respeitam os limites (XP de 5 em 5, pacotinhos até o máximo)', (tester) async {
    final cubit = await pump(tester,
        initial: const AchievementDTO(id: 'a', title: 'X', metric: AchievementMetric.votes, packs: 4, points: 0));
    await tester.ensureVisible(find.byKey(const ValueKey('achievement-packs')));
    await tester.tap(inStepper('achievement-points', 'plus'));
    await tester.pump();
    expect(cubit.state.draft.points, 5);
    await tester.tap(inStepper('achievement-packs', 'plus'));
    await tester.pump();
    expect(cubit.state.draft.packs, AchievementDTO.maxPacks);
    // No máximo, o "+" fica desligado.
    await tester.tap(inStepper('achievement-packs', 'plus'));
    await tester.pump();
    expect(cubit.state.draft.packs, AchievementDTO.maxPacks);
    expect(find.text('🎁 +5'), findsOneWidget);
  });

  testWidgets('chaves Ativa e Secreta mudam o rascunho e a prévia', (tester) async {
    final cubit = await pump(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('achievement-secret')));
    await tester.tap(find.byKey(const ValueKey('achievement-active')));
    await tester.tap(find.byKey(const ValueKey('achievement-secret')));
    await tester.pump();
    expect((cubit.state.draft.active, cubit.state.draft.secret), (false, true));
    expect(find.text('Inativa'), findsOneWidget);
    expect(find.text('Secreta'), findsNWidgets(2));
  });

  testWidgets('salvar sem título mostra o erro; com título grava', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Salvar conquista'));
    await tester.pump();
    expect(repo.saved, isEmpty);
    expect(find.text('Informe o título'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('achievement-title')), '  Craque  ');
    await tester.tap(find.text('Salvar conquista'));
    await tester.pump();
    expect(repo.saved.single.title, 'Craque');
  });

  testWidgets('320 px sem estouro', (tester) async {
    await pump(tester,
        width: 320,
        initial:
            const AchievementDTO(id: 'a', title: 'Um título bem comprido', metric: AchievementMetric.votes, packs: 3));
    expect(tester.takeException(), isNull);
  });

  group('prévias PNG', () {
    Future<void> fonts() async {
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    }

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/achievement_form_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    const gold = AchievementDTO(
      id: 'a',
      title: 'Colecionador de álbuns',
      description: 'Complete 3 álbuns de figurinhas.',
      tier: AchievementTier.gold,
      metric: AchievementMetric.votes,
      goal: 3,
      points: 150,
      packs: 2,
      secret: true,
    );

    testWidgets('nova, edição, folha e 320 px', (tester) async {
      await tester.runAsync(fonts);
      final key = GlobalKey();
      await pump(tester, height: 1900, boundary: key);
      await tester.runAsync(() => shot(key, 'nova'));
      await tester.pumpWidget(const SizedBox());
      await pump(tester, height: 1900, boundary: key, initial: gold);
      await tester.runAsync(() => shot(key, 'edicao'));
      await tester.tap(find.byKey(const ValueKey('achievement-metric')));
      await tester.pumpAndSettle();
      await tester.runAsync(() => shot(key, 'metricas'));
    });

    testWidgets('320 px', (tester) async {
      await tester.runAsync(fonts);
      final key = GlobalKey();
      await pump(tester, width: 320, height: 2000, boundary: key, initial: gold);
      await tester.runAsync(() => shot(key, '320'));
    });
  }, skip: Platform.environment['ACHIEVEMENT_FORM_PREVIEW'] != '1');
}
