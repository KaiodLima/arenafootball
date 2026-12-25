import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_promo.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_promo_form_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_promo_form_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_promo_card.dart';
import 'package:arena_soccer/features/home/presentation/widgets/admin_publish_sheet.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/create_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_usecase.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_region_preferences_usecase.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/regions/domain/usecases/save_region_usecase.dart';
import 'package:arena_soccer/features/regions/domain/usecases/save_season_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/seasons/domain/usecases/get_seasons_config_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _NewsRepository implements INewsRepository {
  NewsDTO? created;
  NewsDTO? updated;

  @override
  Future<Either<Failure, void>> createNews(NewsDTO news) async {
    created = news;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> updateNews(NewsDTO news) async {
    updated = news;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements StorageUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetRegions implements GetRegionsCacheFirstUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetPrefs implements GetRegionPreferencesUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SaveRegion implements SaveRegionUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SaveSeason implements SaveSeasonUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetSeasons implements GetSeasonsConfigCacheFirstUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Região escolhida fixa (sem carregar nada).
class _RegionCubit extends RegionCubit {
  _RegionCubit() : super(_GetRegions(), _GetPrefs(), _SaveRegion(), _SaveSeason(), _GetSeasons()) {
    emit(const RegionState(selectedRegion: 'Floresta'));
  }
}

const _draft = FreeKickPromoDraft(title: 'Desafio de Falta', text: 'Bata o seu recorde!');

Widget _app(Widget child, {Map<String, WidgetBuilder> routes = const {}}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routes: routes,
      home: child,
    );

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
  setUp(() => RegionRegistry.configure(const [
        RegionRef(id: 'r1', name: 'Floresta'),
        RegionRef(id: 'r2', name: 'Santo inacio'),
      ]));
  tearDown(RegionRegistry.reset);

  group('rascunho', () {
    test('valida título e frase', () {
      expect(_draft.validate(), isNull);
      expect(_draft.copyWith(title: '  ').validate(), FreeKickPromoError.title);
      expect(_draft.copyWith(title: 'x' * 61).validate(), FreeKickPromoError.title);
      expect(_draft.copyWith(text: 'x' * 141).validate(), FreeKickPromoError.text);
      expect(_draft.copyWith(text: '').validate(), isNull);
    });

    test('vira o card do feed em todas as regiões; editar mantém o id', () {
      final news = _draft.copyWith(title: ' Desafio ').toNews(region: 'Floresta', regionIds: ['r1', 'r2', 'r1']);
      expect(news.tag, NewsDTO.freeKickTag);
      expect(news.isFreeKickPromo, isTrue);
      expect(news.isSpecialCard, isTrue);
      expect(news.title, 'Desafio');
      expect(news.isVisible, isTrue);
      expect(news.regionIds, ['r1', 'r2']);
      expect(news.toMap()['idsRegioes'], ['r1', 'r2']);
      expect(news.toMap()['idRegiao'], 'r1');
      final edited = _draft.toNews(base: news.copyWith(id: 'n1'), region: 'Floresta', regionIds: ['r1']);
      expect(edited.id, 'n1');
      expect(FreeKickPromoDraft.of(edited), _draft);
    });
  });

  group('card', () {
    testWidgets('mostra o recorde ou o convite e abre o jogo', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(_app(SingleChildScrollView(
        child: FreeKickPromoCard(
          title: 'Desafio de Falta',
          text: 'Bata o seu recorde!',
          stats: const FreeKickStats(best: 1250, bestLevel: 5, games: 3),
          onTap: () => tapped++,
        ),
      )));
      expect(find.text('Seu recorde: 1250 pts'), findsOneWidget);
      expect(find.text('Chegou à fase 5'), findsOneWidget);
      expect(find.text('Jogar agora'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('free-kick-promo-card')));
      expect(tapped, 1);

      await tester.pumpWidget(_app(const SingleChildScrollView(
        child: FreeKickPromoCard(title: 'Desafio', text: '', stats: FreeKickStats.empty),
      )));
      expect(find.text('Você ainda não jogou'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('320 px sem estouro', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const SingleChildScrollView(
        child: FreeKickPromoCard(
          title: 'Desafio de Falta com um título bem comprido para quebrar',
          text: 'Passe da barreira, acerte o ângulo e bata o seu recorde!',
          stats: FreeKickStats(best: 123450, bestLevel: 12, games: 30),
        ),
      )));
      expect(tester.takeException(), isNull);
    });
  });

  group('admin', () {
    testWidgets('"Publicar" do admin tem a opção; o do parceiro não', (tester) async {
      await tester.pumpWidget(_app(const Material(child: SingleChildScrollView(child: AdminPublishSheet()))));
      expect(find.text('Desafio de Falta'), findsOneWidget);
      await tester.pumpWidget(_app(const Material(
        child: SingleChildScrollView(child: AdminPublishSheet(partner: PartnerPermissions())),
      )));
      expect(find.text('Desafio de Falta'), findsNothing);
    });

    Future<_NewsRepository> pumpForm(WidgetTester tester, {NewsDTO? editing}) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _NewsRepository();
      await tester.pumpWidget(BlocProvider<RegionCubit>(
        create: (_) => _RegionCubit(),
        child: _app(
          const Scaffold(),
          routes: {
            AppRoutes.freeKickPromoFormPage: (_) => BlocProvider(
                  create: (_) => FreeKickPromoFormCubit(
                    CreateNewsUseCase(repository, _Storage()),
                    UpdateNewsUseCase(repository, _Storage()),
                    initial: _draft,
                    editing: editing,
                  ),
                  child: const FreeKickPromoFormPage(),
                ),
          },
        ),
      ));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.pushNamed(AppRoutes.freeKickPromoFormPage);
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('publica o card em todas as regiões', (tester) async {
      final repository = await pumpForm(tester);
      expect(find.text('Publicar'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('free-kick-promo-title')), 'Novo desafio');
      await tester.tap(find.text('Publicar'));
      await tester.pumpAndSettle();
      final created = repository.created!;
      expect(created.tag, NewsDTO.freeKickTag);
      expect(created.title, 'Novo desafio');
      expect(created.description, 'Bata o seu recorde!');
      expect(created.region, 'Floresta');
      expect(created.regionIds, ['r1', 'r2']);
      expect(find.byType(FreeKickPromoFormPage), findsNothing);
    });

    testWidgets('título vazio não publica e mostra o erro', (tester) async {
      final repository = await pumpForm(tester);
      await tester.enterText(find.byKey(const ValueKey('free-kick-promo-title')), '');
      await tester.tap(find.text('Publicar'));
      await tester.pumpAndSettle();
      expect(repository.created, isNull);
      expect(find.text('Escreva um título de até 60 caracteres'), findsOneWidget);
    });

    testWidgets('editar salva o mesmo card', (tester) async {
      final base = _draft.toNews(region: 'Floresta', regionIds: ['r1']).copyWith(id: 'n1');
      final repository = await pumpForm(tester, editing: base);
      expect(find.text('Salvar'), findsOneWidget);
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(repository.created, isNull);
      expect(repository.updated?.id, 'n1');
      expect(repository.updated?.regionIds, ['r1', 'r2']);
    });
  });

  group('prévias PNG', () {
    final enabled = Platform.environment['FREE_KICK_PROMO_PREVIEW'] == '1';

    Future<void> shot(GlobalKey key, String name) async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory('build/free_kick_promo_previews')..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    testWidgets('card e formulário', (tester) async {
      await tester.runAsync(_fonts);
      final key = GlobalKey();
      for (final (name, width, stats) in [
        ('card_recorde_390', 390.0, const FreeKickStats(best: 1250, bestLevel: 5, games: 3)),
        ('card_sem_recorde_390', 390.0, FreeKickStats.empty),
        ('card_recorde_320', 320.0, const FreeKickStats(best: 123450, bestLevel: 12, games: 30)),
      ]) {
        tester.view.physicalSize = Size(width, 520);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(_app(Scaffold(
          backgroundColor: const Color(0xFFF2F4F3),
          body: SingleChildScrollView(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: const Color(0xFFF2F4F3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FreeKickPromoCard(
                    title: 'Desafio de Falta',
                    text: 'Passe da barreira, acerte o ângulo e bata o seu recorde!',
                    stats: stats,
                    trailing: IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ),
        )));
        await tester.pump();
        await tester.runAsync(() => shot(key, name));
      }
      tester.view.reset();

      final repository = _NewsRepository();
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(BlocProvider<RegionCubit>(
        create: (_) => _RegionCubit(),
        child: _app(RepaintBoundary(
          key: key,
          child: BlocProvider(
            create: (_) => FreeKickPromoFormCubit(
              CreateNewsUseCase(repository, _Storage()),
              UpdateNewsUseCase(repository, _Storage()),
              initial: _draft,
            ),
            child: const FreeKickPromoFormPage(),
          ),
        )),
      ));
      await tester.pump();
      await tester.runAsync(() => shot(key, 'formulario'));
    }, skip: !enabled);
  });
}
