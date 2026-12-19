import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_author_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_highlights_usecase.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/create_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_usecase.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_cubit.dart';
import 'package:arena_soccer/features/news/presentation/page/news_form_page.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/get_partner_slots_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

/// Vínculo da notícia com um destaque: o parceiro só escolhe os dele (ocultos
/// inclusive), o admin todos; a tag vai com o `idDestaque`.
const _partner = PartnerRequestDTO(
  userId: 'p1',
  name: 'Loja do Zé',
  region: 'Floresta',
  status: PlayerRequestStatus.approved,
);

const _mine = HighlightDTO(id: 'dest0_p1', title: 'Loja do Zé', isVisible: true, authorId: 'p1');
const _mineHidden = HighlightDTO(id: 'dest1_p1', title: 'Açaí', isVisible: false, authorId: 'p1');
const _admins = HighlightDTO(id: 'h1', title: 'Seleção Floresta', isVisible: true);
const _others = HighlightDTO(id: 'dest0_p2', title: 'Mercado', isVisible: true, authorId: 'p2');

class _AllHighlights implements WatchHighlightsUseCase {
  int calls = 0;

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() {
    calls++;
    return Stream.value(const Right([_admins, _others, _mine]));
  }
}

class _AuthorHighlights implements WatchAuthorHighlightsUseCase {
  final List<HighlightDTO> highlights;
  final asked = <String>[];

  _AuthorHighlights(this.highlights);

  @override
  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) {
    asked.add(authorId);
    return Stream.value(Right(highlights.where((h) => h.authorId == authorId).toList()));
  }
}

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

class _Regions implements GetRegionsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<String>>> names({bool force = false}) async => const Right(['Floresta']);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Slots implements GetPartnerSlotsUseCase {
  @override
  Future<Either<Failure, PartnerSlotUsage>> call(PartnerRequestDTO partner, {DateTime? now}) async {
    final day = DateTime.utc(2026, 12, 19, 15);
    return Right(PartnerSlotUsage(
      highlightIds: PartnerSlots.highlightIds(partner.userId, partner.permissions.highlightLimit),
      adIds: PartnerSlots.adIds(partner.userId, partner.permissions.adsPerDay, day),
      newsIds: PartnerSlots.newsIds(partner.userId, partner.permissions.newsPerDay, day),
    ));
  }
}

class _WatchPartner implements WatchMyPartnerRequestUseCase {
  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) => Stream.value(const Right(_partner));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session()
      : super(const AuthenticatedSessionState(user: UserDTO(id: 'p1', name: 'Zé', email: 'ze@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

NewsFormCubit _cubitOf(_NewsRepository repository, {_AllHighlights? all, _AuthorHighlights? author}) =>
    NewsFormCubit(
      CreateNewsUseCase(repository, _Storage()),
      UpdateNewsUseCase(repository, _Storage()),
      _Regions(),
      all ?? _AllHighlights(),
      _Slots(),
      author ?? _AuthorHighlights(const [_mine, _mineHidden, _others]),
    );

void main() {
  group('NewsFormCubit: vínculo com destaque', () {
    test('parceiro só recebe os destaques dele, o oculto inclusive', () async {
      final all = _AllHighlights();
      final author = _AuthorHighlights(const [_mine, _mineHidden, _others]);
      final cubit = _cubitOf(_NewsRepository(), all: all, author: author);
      await cubit.load(initialRegion: 'Floresta', partner: _partner);
      expect(cubit.state.form.highlights.map((h) => h.id), ['dest0_p1', 'dest1_p1']);
      expect(cubit.state.form.ownHighlightsOnly, isTrue);
      expect(author.asked, ['p1']);
      expect(all.calls, 0, reason: 'o parceiro não lê os destaques de todos');
      await cubit.close();
    });

    test('admin recebe todos os visíveis', () async {
      final all = _AllHighlights();
      final author = _AuthorHighlights(const []);
      final cubit = _cubitOf(_NewsRepository(), all: all, author: author);
      await cubit.load(initialRegion: 'Floresta');
      expect(cubit.state.form.highlights.map((h) => h.id), ['h1', 'dest0_p2', 'dest0_p1']);
      expect(cubit.state.form.ownHighlightsOnly, isFalse);
      expect(author.asked, isEmpty);
      await cubit.close();
    });

    test('prévia do admin (modo parceiro) não lê destaques', () async {
      final author = _AuthorHighlights(const [_mine]);
      final cubit = _cubitOf(_NewsRepository(), author: author);
      await cubit.load(initialRegion: 'Floresta', partner: _partner, preview: true);
      expect(author.asked, isEmpty);
      expect(cubit.state.form.highlights, isEmpty);
      expect(cubit.state.form.highlightsLoaded, isTrue);
      await cubit.close();
    });

    test('escolher grava a tag e o idDestaque; "Nenhum" apaga os dois', () async {
      final repository = _NewsRepository();
      final cubit = _cubitOf(repository);
      await cubit.load(initialRegion: 'Floresta', partner: _partner);
      cubit.changeTitle('Promoção de sábado');
      cubit.selectHighlight(cubit.state.form.highlights.last);
      expect(cubit.state.form.tag, 'Açaí');
      expect(cubit.state.form.toNews().highlightId, 'dest1_p1');
      expect(cubit.state.form.toNews().toMap()['idDestaque'], 'dest1_p1');

      cubit.selectHighlight(null);
      expect(cubit.state.form.tag, isEmpty);
      expect(cubit.state.form.highlightId, isEmpty);
      expect(cubit.state.form.toNews().toMap().containsKey('idDestaque'), isFalse);

      cubit.selectHighlight(cubit.state.form.highlights.first);
      await cubit.submit();
      expect(repository.created?.tag, 'Loja do Zé');
      expect(repository.created?.highlightId, 'dest0_p1');
      await cubit.close();
    });

    test('notícia antiga do parceiro presa a destaque alheio: salvar só depois de trocar', () async {
      final repository = _NewsRepository();
      final cubit = _cubitOf(repository);
      const old = NewsDTO(id: 'n1', title: 'Antiga', region: 'Floresta', tag: 'Seleção Floresta', authorId: 'p1');
      await cubit.load(news: old, initialRegion: 'Floresta', partner: _partner);
      expect(cubit.state.form.highlightNotYours, isTrue);
      expect(cubit.state.form.canSubmit, isFalse);

      await cubit.submit();
      expect(repository.updated, isNull, reason: 'bloqueado até trocar ou tirar');

      cubit.selectHighlight(null);
      expect(cubit.state.form.highlightNotYours, isFalse);
      await cubit.submit();
      expect(repository.updated?.tag, isEmpty);
      expect(repository.updated?.toEditMap().containsKey('idDestaque'), isFalse);
      await cubit.close();
    });

    test('notícia antiga só com a tag de um destaque dele ganha o id', () async {
      final cubit = _cubitOf(_NewsRepository());
      const old = NewsDTO(id: 'n1', title: 'Antiga', region: 'Floresta', tag: 'Loja do Zé', authorId: 'p1');
      await cubit.load(news: old, initialRegion: 'Floresta', partner: _partner);
      expect(cubit.state.form.highlightNotYours, isFalse);
      expect(cubit.state.form.toNews().highlightId, 'dest0_p1');
      await cubit.close();
    });

    test('admin editando notícia ligada a destaque oculto segue salvando', () async {
      final repository = _NewsRepository();
      final cubit = _cubitOf(repository);
      const old = NewsDTO(id: 'n1', title: 'Antiga', region: 'Floresta', tag: 'Sumido', highlightId: 'x9');
      await cubit.load(news: old, initialRegion: 'Floresta');
      expect(cubit.state.form.highlightNotYours, isFalse);
      await cubit.submit();
      expect(repository.updated?.highlightId, 'x9');
      await cubit.close();
    });
  });

  test('NewsDTO: idDestaque vai e volta', () {
    const news = NewsDTO(title: 'X', tag: 'Loja', highlightId: 'dest0_p1');
    expect(news.toMap()['idDestaque'], 'dest0_p1');
    expect(news.toEditMap()['idDestaque'], 'dest0_p1');
    expect(NewsDTO.fromCache(news.toCache()).highlightId, 'dest0_p1');
    expect(const NewsDTO(title: 'X').toMap().containsKey('idDestaque'), isFalse);
  });

  group('formulário do parceiro', () {
    Future<void> pump(WidgetTester tester, _AuthorHighlights author, {NewsDTO? news}) async {
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final partner = PartnerCubit(_WatchPartner())..follow('p1');
      addTearDown(partner.close);
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>(create: (_) => _Session()),
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<RegionCubit>(create: (_) => _Region()),
          BlocProvider<NewsFormCubit>(create: (_) => _cubitOf(_NewsRepository(), author: author)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          routes: {AppRoutes.registerHighlightPage: (_) => const Scaffold(body: Text('form-destaque'))},
          home: NewsFormPage(news: news),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('fichas só com os destaques dele', (tester) async {
      await pump(tester, _AuthorHighlights(const [_mine, _mineHidden, _others]));
      expect(find.text('Loja do Zé'), findsOneWidget);
      expect(find.text('Açaí'), findsOneWidget);
      expect(find.text('Mercado'), findsNothing);
      expect(find.text('Seleção Floresta'), findsNothing);
      expect(find.byKey(const Key('news-highlight-create')), findsNothing);
    });

    testWidgets('sem destaques: aviso e o atalho "Criar destaque"', (tester) async {
      final l10n = AppLocalizationsPt();
      await pump(tester, _AuthorHighlights(const [_others]));
      expect(find.text(l10n.newsHighlightNoneOwn), findsOneWidget);
      await tester.tap(find.byKey(const Key('news-highlight-create')));
      await tester.pumpAndSettle();
      expect(find.text('form-destaque'), findsOneWidget);
    });

    testWidgets('antiga presa a destaque alheio: ficha "Não disponível" e o aviso', (tester) async {
      final l10n = AppLocalizationsPt();
      const old = NewsDTO(id: 'n1', title: 'Antiga', region: 'Floresta', tag: 'Seleção Floresta', authorId: 'p1');
      await pump(tester, _AuthorHighlights(const [_mine]), news: old);
      expect(find.text('Seleção Floresta · ${l10n.newsHighlightUnavailable}'), findsOneWidget);
      expect(find.byKey(const Key('news-highlight-not-yours')), findsOneWidget);
    });
  });
}
