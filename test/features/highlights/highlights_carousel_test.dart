import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_author_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_state.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_partner_shortcut.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlights_carousel.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _general = HighlightDTO(id: 'g1', title: 'Copa', isVisible: true, priority: '000');
const _partnerVisible =
    HighlightDTO(id: 'dest0_p1', title: 'Loja', isVisible: true, priority: '900', region: 'Floresta', authorId: 'p1');
const _partnerHidden =
    HighlightDTO(id: 'dest1_p1', title: 'Promo', priority: '900', region: 'Floresta', authorId: 'p1');

/// Visíveis (`exibir == "true"`) por um controlador.
class _Visible implements WatchHighlightsUseCase {
  final controller = StreamController<Either<Failure, List<HighlightDTO>>>.broadcast();

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => controller.stream;
}

/// Destaques por autor, um controlador por autor pedido.
class _Author implements WatchAuthorHighlightsUseCase {
  final controllers = <String, StreamController<Either<Failure, List<HighlightDTO>>>>{};

  StreamController<Either<Failure, List<HighlightDTO>>> of(String authorId) =>
      controllers.putIfAbsent(authorId, () => StreamController.broadcast());

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) => of(authorId).stream;
}

/// Stream fixo: devolve [highlights] logo ao assinar.
class _FixedVisible implements WatchHighlightsUseCase {
  final List<HighlightDTO> highlights;

  _FixedVisible(this.highlights);

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => Stream.value(Right(highlights));
}

class _FixedAuthor implements WatchAuthorHighlightsUseCase {
  final List<HighlightDTO> highlights;
  final asked = <String>[];

  _FixedAuthor(this.highlights);

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) {
    asked.add(authorId);
    return Stream.value(Right(highlights.where((h) => h.authorId == authorId).toList()));
  }
}

class _WatchMine implements WatchMyPartnerRequestUseCase {
  final PartnerRequestDTO? request;

  _WatchMine(this.request);

  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) => Stream.value(Right(request));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Prazo dos destaques ligado (`config/destaques`).
class _Config extends Cubit<HighlightConfigDTO> implements HighlightConfigCubit {
  _Config() : super(const HighlightConfigDTO(enabled: true));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('HighlightsCubit', () {
    late _Visible visible;
    late _Author author;
    late HighlightsCubit cubit;

    setUp(() {
      visible = _Visible();
      author = _Author();
      cubit = HighlightsCubit(visible, author);
    });

    tearDown(() => cubit.close());

    test('junta os visíveis com os ocultos do autor, sem repetir o visível dele', () async {
      cubit.watch(authorId: 'p1');
      visible.controller.add(const Right([_general, _partnerVisible]));
      author.of('p1').add(const Right([_partnerVisible, _partnerHidden]));
      await _flush();
      expect(cubit.state, isA<SuccessHighlightsState>());
      expect(cubit.state.highlights.map((h) => h.id), ['g1', 'dest0_p1', 'dest1_p1']);
    });

    test('follow(null) volta só aos visíveis; follow(autor) traz os ocultos dele', () async {
      cubit.watch();
      visible.controller.add(const Right([_general]));
      await _flush();
      expect(cubit.state.highlights.map((h) => h.id), ['g1']);

      cubit.follow('p1');
      author.of('p1').add(const Right([_partnerHidden]));
      await _flush();
      expect(cubit.state.highlights.map((h) => h.id), ['g1', 'dest1_p1']);

      cubit.follow(null);
      await _flush();
      expect(cubit.state.highlights.map((h) => h.id), ['g1']);
      expect(author.of('p1').hasListener, isFalse);
    });

    test('falha do stream do autor mantém os visíveis', () async {
      cubit.watch(authorId: 'p1');
      visible.controller.add(const Right([_general]));
      author.of('p1').add(Left(ErrorWithMessage('sem permissão')));
      await _flush();
      expect(cubit.state, isA<SuccessHighlightsState>());
      expect(cubit.state.highlights.map((h) => h.id), ['g1']);
    });

    test('puxar para atualizar mantém o autor', () async {
      cubit.watch(authorId: 'p1');
      cubit.watch(quiet: true);
      visible.controller.add(const Right([_general]));
      author.of('p1').add(const Right([_partnerHidden]));
      await _flush();
      expect(cubit.state.highlights.map((h) => h.id), ['g1', 'dest1_p1']);
    });
  });

  testWidgets('nome longo do destaque quebra em até 2 linhas sem estourar', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('pt'),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          // Mesma altura da linha do carrossel (círculo + 2 linhas).
          child: SizedBox(
            height: AppSizes.storySize + AppSizes.s40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HighlightPartnerShortcut(),
                HighlightAvatar(imageUrl: '', title: 'Pizzaria do Zé Copa Açaí de Futsal'),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    final label = tester.widget<Text>(find.text('Pizzaria do Zé Copa Açaí de Futsal'));
    expect(label.maxLines, 2);
    expect(tester.takeException(), isNull);
  });

  group('HighlightsCarousel', () {
    late _FixedAuthor author;

    setUp(() {
      author = _FixedAuthor(const [_partnerVisible, _partnerHidden]);
      sl.registerFactory<WatchHighlightsUseCase>(() => _FixedVisible(const [_general, _partnerVisible]));
      sl.registerFactory<WatchAuthorHighlightsUseCase>(() => author);
    });

    tearDown(() => sl.reset());

    Future<void> pump(WidgetTester tester, PartnerCubit partner) async {
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<RegionCubit>(create: (_) => _Region()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('pt'),
          home: Scaffold(body: HighlightsCarousel()),
        ),
      ));
      await tester.pump();
      await tester.pump();
    }

    HighlightAvatar avatarOf(WidgetTester tester, String id) => tester.widget<HighlightAvatar>(
          find.byWidgetPredicate((w) => w is HighlightAvatar && w.heroTag == highlightHeroTag(id)),
        );

    testWidgets('parceiro dono vê o oculto dele apagado e com "Oculto"', (tester) async {
      final partner = PartnerCubit(_WatchMine(const PartnerRequestDTO(
        userId: 'p1',
        name: 'Loja',
        region: 'Floresta',
        status: PlayerRequestStatus.approved,
      )))
        ..follow('p1');
      await tester.pump();
      await pump(tester, partner);

      expect(find.byType(HighlightAvatar), findsNWidgets(3));
      expect(avatarOf(tester, 'dest1_p1').hidden, isTrue);
      expect(avatarOf(tester, 'dest0_p1').hidden, isFalse);
      expect(find.text('Oculto'), findsOneWidget);
      expect(find.text('Promo'), findsNothing);
      expect(
        find.ancestor(of: find.text('Oculto'), matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity == 0.45)),
        findsOneWidget,
      );
      await partner.close();
    });

    testWidgets('sem parceiro, o oculto não aparece', (tester) async {
      final partner = PartnerCubit(_WatchMine(null));
      await pump(tester, partner);

      expect(find.byType(HighlightAvatar), findsNWidgets(2));
      expect(find.text('Oculto'), findsNothing);
      expect(author.asked, isEmpty);
      await partner.close();
    });

    testWidgets('prévia do modo parceiro do admin: não segue autor', (tester) async {
      final partner = PartnerCubit(_WatchMine(null))..preview(userId: 'p1', userName: 'Admin', region: 'Floresta');
      await pump(tester, partner);

      expect(find.text('Oculto'), findsNothing);
      expect(author.asked, isEmpty);
      await partner.close();
    });

    testWidgets('parceiro que entra depois passa a ver o oculto (follow)', (tester) async {
      final partner = PartnerCubit(_WatchMine(const PartnerRequestDTO(
        userId: 'p1',
        name: 'Loja',
        region: 'Floresta',
        status: PlayerRequestStatus.approved,
      )));
      await pump(tester, partner);
      expect(find.text('Oculto'), findsNothing);

      partner.follow('p1');
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text('Oculto'), findsOneWidget);
      await partner.close();
    });
  });

  group('HighlightsCarousel com o prazo de exibição', () {
    // Vencido pelo relógio, mas a limpeza do servidor ainda não rodou (`exibir` "true").
    final expiredByClock = HighlightDTO(
      id: 'dest2_p1',
      title: 'Vencida',
      isVisible: true,
      priority: '900',
      region: 'Floresta',
      authorId: 'p1',
      expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
    );
    final stillUp = HighlightDTO(
      id: 'dest0_p1',
      title: 'No ar',
      isVisible: true,
      priority: '900',
      region: 'Floresta',
      authorId: 'p1',
      expiresAt: DateTime.now().add(const Duration(days: 2)),
    );

    setUp(() {
      sl.registerFactory<WatchHighlightsUseCase>(() => _FixedVisible([_general, stillUp, expiredByClock]));
      sl.registerFactory<WatchAuthorHighlightsUseCase>(() => _FixedAuthor([stillUp, expiredByClock]));
    });

    tearDown(() => sl.reset());

    Future<void> pump(WidgetTester tester, PartnerCubit partner) async {
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<RegionCubit>(create: (_) => _Region()),
          BlocProvider<HighlightConfigCubit>(create: (_) => _Config()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('pt'),
          home: Scaffold(body: HighlightsCarousel()),
        ),
      ));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('vencido pelo relógio some para os outros', (tester) async {
      final partner = PartnerCubit(_WatchMine(null));
      await pump(tester, partner);
      expect(find.text('No ar'), findsOneWidget);
      expect(find.text('Vencida'), findsNothing);
      expect(find.text('Vencido'), findsNothing);
      expect(find.byType(HighlightAvatar), findsNWidgets(2));
      await partner.close();
    });

    testWidgets('o dono vê o vencido apagado e com "Vencido"', (tester) async {
      final partner = PartnerCubit(_WatchMine(const PartnerRequestDTO(
        userId: 'p1',
        name: 'Loja',
        region: 'Floresta',
        status: PlayerRequestStatus.approved,
      )))
        ..follow('p1');
      await tester.pump();
      await pump(tester, partner);
      expect(find.byType(HighlightAvatar), findsNWidgets(3));
      expect(find.text('Vencido'), findsOneWidget);
      expect(
        find.ancestor(of: find.text('Vencido'), matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity == 0.45)),
        findsOneWidget,
      );
      await partner.close();
    });
  });

  group('HighlightsCarousel: atalho da área do parceiro', () {
    final expired = HighlightDTO(
      id: 'dest2_p1',
      title: 'Vencida',
      isVisible: true,
      priority: '900',
      region: 'Floresta',
      authorId: 'p1',
      expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
    );
    const approved = PartnerRequestDTO(
      userId: 'p1',
      name: 'Loja',
      region: 'Floresta',
      status: PlayerRequestStatus.approved,
    );
    final shortcut = find.byKey(const ValueKey('highlights-partner-shortcut'));
    final badge = find.byKey(const ValueKey('highlights-partner-shortcut-badge'));

    void register(List<HighlightDTO> visible, List<HighlightDTO> mine) {
      sl.registerFactory<WatchHighlightsUseCase>(() => _FixedVisible(visible));
      sl.registerFactory<WatchAuthorHighlightsUseCase>(() => _FixedAuthor(mine));
    }

    tearDown(() => sl.reset());

    Future<PartnerCubit> approvedPartner(WidgetTester tester) async {
      final partner = PartnerCubit(_WatchMine(approved))..follow('p1');
      await tester.pump();
      return partner;
    }

    Future<void> pump(WidgetTester tester, PartnerCubit partner) async {
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<RegionCubit>(create: (_) => _Region()),
          BlocProvider<HighlightConfigCubit>(create: (_) => _Config()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: const Scaffold(body: HighlightsCarousel()),
          routes: {AppRoutes.partnerRequestPage: (_) => const Scaffold(body: Text('partner-area'))},
        ),
      ));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('parceiro aprovado vê o atalho no início', (tester) async {
      register(const [_general, _partnerVisible], const [_partnerVisible]);
      final partner = await approvedPartner(tester);
      await pump(tester, partner);

      expect(shortcut, findsOneWidget);
      expect(find.text('Área do parceiro'), findsOneWidget);
      expect(badge, findsNothing);
      // Antes dos destaques.
      final shortcutX = tester.getTopLeft(shortcut).dx;
      for (final element in find.byType(HighlightAvatar).evaluate()) {
        expect(tester.getTopLeft(find.byWidget(element.widget)).dx, greaterThan(shortcutX));
      }
      await partner.close();
    });

    testWidgets('o toque abre a área do parceiro', (tester) async {
      register(const [_general], const []);
      final partner = await approvedPartner(tester);
      await pump(tester, partner);

      await tester.tap(shortcut);
      await tester.pumpAndSettle();
      expect(find.text('partner-area'), findsOneWidget);
      await partner.close();
    });

    testWidgets('selo com o destaque vencido do parceiro', (tester) async {
      register([_general, _partnerVisible, expired], [_partnerVisible, expired]);
      final partner = await approvedPartner(tester);
      await pump(tester, partner);

      expect(badge, findsOneWidget);
      expect(find.descendant(of: badge, matching: find.text('1')), findsOneWidget);
      expect(tester.widget<HighlightPartnerShortcut>(shortcut).expiredCount, 1);
      await partner.close();
    });

    testWidgets('sem parceiro, não aparece', (tester) async {
      register(const [_general], const []);
      final partner = PartnerCubit(_WatchMine(null));
      await pump(tester, partner);

      expect(shortcut, findsNothing);
      expect(find.byType(HighlightAvatar), findsOneWidget);
      await partner.close();
    });

    testWidgets('na prévia do modo parceiro do admin, não aparece', (tester) async {
      register(const [_general], const []);
      final partner = PartnerCubit(_WatchMine(null))..preview(userId: 'p1', userName: 'Admin', region: 'Floresta');
      await pump(tester, partner);

      expect(shortcut, findsNothing);
      await partner.close();
    });

    testWidgets('parceiro sem destaques vê a seção só com o atalho', (tester) async {
      register(const [], const []);
      final partner = await approvedPartner(tester);
      await pump(tester, partner);

      expect(find.text('Destaques'), findsOneWidget);
      expect(shortcut, findsOneWidget);
      expect(find.byType(HighlightAvatar), findsNothing);
      await partner.close();
    });

    testWidgets('sem parceiro e sem destaques, a seção some', (tester) async {
      register(const [], const []);
      final partner = PartnerCubit(_WatchMine(null));
      await pump(tester, partner);

      expect(shortcut, findsNothing);
      expect(find.text('Destaques'), findsNothing);
      await partner.close();
    });
  });
}
