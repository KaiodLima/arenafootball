import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/delete_highlight_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_all_highlights_usecase.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/news/domain/usecases/delete_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/pending_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/watch_author_news_usecase.dart';
import 'package:arena_soccer/features/news/presentation/widgets/hidden_news_badge.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/cancel_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/get_partner_slots_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/partner_highlight_links_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/submit_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/page/partner_request_page.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

const _approved = PartnerRequestDTO(
    userId: 'parc', userName: 'Parceiro', name: 'Loja', region: 'Floresta', status: PlayerRequestStatus.approved);

const _hiddenNews = NewsDTO(id: 'not0_parc', title: 'Peneira no sábado', isVisible: false, authorId: 'parc');
const _ad = NewsDTO(id: 'pub0_parc', tag: NewsDTO.adTag, title: 'Promoção da loja', isVisible: true, authorId: 'parc');

class _WatchMine implements WatchMyPartnerRequestUseCase {
  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) => Stream.value(const Right(_approved));
}

class _Regions implements GetRegionsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<String>>> names({bool force = false}) async => const Right(['Floresta']);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Slots implements GetPartnerSlotsUseCase {
  @override
  Future<Either<Failure, PartnerSlotUsage>> call(PartnerRequestDTO partner, {DateTime? now}) async =>
      const Right(PartnerSlotUsage(highlightIds: [], adIds: [], newsIds: []));
}

class _AllHighlights implements WatchAllHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => Stream.value(const Right([]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Pending implements PendingNewsUseCase {
  @override
  Stream<Either<Failure, List<PendingNewsDTO>>> watchMine(String authorId) => Stream.value(const Right([]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthorNews implements WatchAuthorNewsUseCase {
  final asked = <String>[];

  @override
  Stream<Either<Failure, List<NewsDTO>>> call(String authorId, {int limit = 30}) {
    asked.add(authorId);
    return Stream.value(const Right([_hiddenNews, _ad]));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DeleteNews implements DeleteNewsUseCase {
  final deleted = <String>[];

  @override
  Future<Either<Failure, void>> call(String id) async {
    deleted.add(id);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Qualquer chamada falha o teste.
mixin _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => fail('não deveria chamar ${invocation.memberName}');
}

class _UnusedSubmit with _Unused implements SubmitPartnerRequestUseCase {}

class _UnusedCancel with _Unused implements CancelPartnerRequestUseCase {}

class _UnusedDeleteHighlight with _Unused implements DeleteHighlightUseCase {}

class _UnusedLinks with _Unused implements PartnerHighlightLinksUseCase {}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const AuthenticatedSessionState(user: UserDTO(id: 'parc', name: 'Parceiro', email: 'p@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Partner extends Cubit<PartnerState> implements PartnerCubit {
  _Partner() : super(const PartnerState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PartnerRequestCubit _build(_AuthorNews authorNews, _DeleteNews deleteNews) => PartnerRequestCubit(
      _WatchMine(),
      _UnusedSubmit(),
      _UnusedCancel(),
      _Regions(),
      _Slots(),
      _AllHighlights(),
      _UnusedDeleteHighlight(),
      _UnusedLinks(),
      _Pending(),
      authorNews,
      deleteNews,
    );

void main() {
  test('cubit: aprovado, lista as publicações do parceiro (as ocultas também) e apaga', () async {
    final authorNews = _AuthorNews();
    final deleteNews = _DeleteNews();
    final cubit = _build(authorNews, deleteNews);
    await cubit.start(userId: 'parc', userName: 'Parceiro', email: 'p@x.com', initialRegion: 'Floresta');
    await Future<void>.delayed(Duration.zero);
    expect(authorNews.asked, ['parc']);
    expect(cubit.state.myNews.map((n) => n.id), ['not0_parc', 'pub0_parc']);

    await cubit.deleteNews(_hiddenNews);
    expect(deleteNews.deleted, ['not0_parc']);
    await cubit.close();
  });

  testWidgets('aba "Publicações": ficha, selo "Oculta", editar abre o formulário e apagar pede confirmação',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final authorNews = _AuthorNews();
    final deleteNews = _DeleteNews();
    final pushed = <String?>[];
    final arguments = <Object?>[];
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session()),
        BlocProvider<PartnerCubit>(create: (_) => _Partner()),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
        BlocProvider<PartnerRequestCubit>(create: (_) => _build(authorNews, deleteNews)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: const PartnerRequestPage(),
        onGenerateRoute: (settings) {
          pushed.add(settings.name);
          arguments.add(settings.arguments);
          return MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(), body: const Text('rota')));
        },
      ),
    ));
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsPt();

    // Painel + abas: as publicações ficam na aba "Publicações" (com a contagem).
    expect(find.byKey(const ValueKey('partner-dashboard')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-tab-posts')), matching: find.text('2')),
        findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-stat-posts')), matching: find.text('1 oculta')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    expect(find.text('Peneira no sábado'), findsOneWidget);
    expect(find.text('Promoção da loja'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('my-news-not0_parc')), matching: find.text(l10n.partnerNewsKindNews)),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('my-news-pub0_parc')), matching: find.text(l10n.partnerNewsKindAd)),
        findsOneWidget);
    expect(find.byType(HiddenNewsBadge), findsOneWidget, reason: 'só a oculta leva o selo');
    expect(
      find.descendant(of: find.byKey(const ValueKey('my-news-not0_parc')), matching: find.byType(HiddenNewsBadge)),
      findsOneWidget,
    );

    // Editar a publicidade: o formulário de publicidade com a notícia.
    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey('my-news-pub0_parc')),
      matching: find.byIcon(Icons.edit_outlined),
    ));
    await tester.pumpAndSettle();
    expect(pushed.last, AppRoutes.publishAdPage);
    expect((arguments.last as Map)['news'], _ad);
    Navigator.of(tester.element(find.text('rota'))).pop();
    await tester.pumpAndSettle();

    // Editar a notícia: o formulário de notícia.
    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey('my-news-not0_parc')),
      matching: find.byIcon(Icons.edit_outlined),
    ));
    await tester.pumpAndSettle();
    expect(pushed.last, AppRoutes.registerNewsPage);
    Navigator.of(tester.element(find.text('rota'))).pop();
    await tester.pumpAndSettle();

    // Apagar: pede confirmação; desistir não apaga.
    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey('my-news-not0_parc')),
      matching: find.byIcon(Icons.delete_outline_rounded),
    ));
    await tester.pumpAndSettle();
    expect(find.text(l10n.partnerNewsDeleteTitle('Peneira no sábado')), findsOneWidget);
    expect(deleteNews.deleted, isEmpty);
    await tester.tap(find.text(l10n.commonDelete).last);
    await tester.pumpAndSettle();
    expect(deleteNews.deleted, ['not0_parc']);
    expect(find.text(l10n.partnerNewsDeleted), findsOneWidget);
  });
}
