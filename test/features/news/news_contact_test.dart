import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievements_cubit.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_author_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_highlights_usecase.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/news_contact.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/create_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_usecase.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_cubit.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_state.dart';
import 'package:arena_soccer/features/news/presentation/page/news_details_page.dart';
import 'package:arena_soccer/features/news/presentation/page/news_form_page.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_card.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/get_partner_slots_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

/// Botão "Entrar em contato" (WhatsApp) na notícia comum: formulário de
/// verdade (`NewsFormPage`), DTO, mensagem, card do feed e detalhe.
const _partner = PartnerRequestDTO(
  userId: 'p1',
  name: 'Loja do Zé',
  region: 'Floresta',
  contact: '(68) 99999-0000',
  status: PlayerRequestStatus.approved,
);

const _news = NewsDTO(
  id: 'not0_p1_2026-12-19',
  title: 'Promoção de sábado',
  description: 'Tudo pela metade.',
  region: 'Floresta',
  authorId: 'p1',
  isVisible: true,
  whatsapp: '68999990000',
);

void main() {
  final l10n = AppLocalizationsPt();

  group('mensagem por tipo', () {
    test('notícia cita a publicação; publicidade, o anúncio', () {
      final news = contactMessage(l10n, isAd: false, title: ' Promoção ');
      expect(news, l10n.newsWhatsappMessage('Promoção'));
      expect(news, contains('publicação "Promoção"'));
      expect(news, contains('Arena Football'));
      expect(contactMessage(l10n, isAd: false, title: ''), l10n.newsWhatsappMessageNoTitle);
      expect(contactMessage(l10n, isAd: true, title: 'Açaí'), adWhatsappMessage(l10n, 'Açaí'));
      expect(contactMessage(l10n, isAd: true, title: 'Açaí'), contains('anúncio'));
    });

    test('link da notícia leva a mensagem da publicação', () {
      final link = newsContactLink(l10n, _news);
      expect(link, startsWith('https://wa.me/5568999990000?text='));
      expect(Uri.parse(link).queryParameters['text'], newsWhatsappMessage(l10n, _news.title));
      final ad = _news.copyWith(tag: NewsDTO.adTag);
      expect(Uri.parse(newsContactLink(l10n, ad)).queryParameters['text'], adWhatsappMessage(l10n, _news.title));
    });

    test('card especial nunca tem link', () {
      expect(newsContactLink(l10n, _news.copyWith(tag: NewsDTO.goalTag)), isEmpty);
    });
  });

  group('NewsDTO', () {
    test('notícia comum grava o whatsapp (criação e edição)', () {
      expect(_news.hasContact, isTrue);
      expect(_news.toMap()['whatsapp'], '68999990000');
      expect(_news.toEditMap()['whatsapp'], '68999990000');
      expect(_news.copyWith(whatsapp: '').toMap().containsKey('whatsapp'), isFalse);
      // Vinculada a um destaque (tag = título do destaque) também.
      expect(_news.copyWith(tag: 'Loja do Zé').hasContact, isTrue);
    });

    test('cards especiais: sem botão e sem o campo', () {
      for (final tag in [NewsDTO.goalTag, NewsDTO.resultTag, NewsDTO.liveTag, NewsDTO.voteTag]) {
        final card = _news.copyWith(tag: tag);
        expect(card.hasContact, isFalse, reason: tag);
        expect(card.toMap().containsKey('whatsapp'), isFalse, reason: tag);
      }
    });

    test('notícia do formulário com número válido grava só os dígitos', () {
      const form = NewsFormData(
        title: 'Notícia',
        selectedRegion: 'Floresta',
        contactEnabled: true,
        whatsapp: '(68) 99999-0000',
      );
      expect(form.canSubmit, isTrue);
      expect(form.toNews().whatsapp, '68999990000');
      expect(form.toNews().toMap()['whatsapp'], '68999990000');
      expect(form.copyWith(whatsapp: '12').canSubmit, isFalse);
    });
  });

  group('NewsFormPage', () {
    Future<_Repository> pump(WidgetTester tester, {NewsDTO? news}) async {
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _Repository();
      final partner = PartnerCubit(_WatchPartner())..follow('p1');
      addTearDown(partner.close);
      await tester.pump();
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>(create: (_) => _Session()),
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<RegionCubit>(create: (_) => _Region()),
          BlocProvider<NewsFormCubit>(
            create: (_) => NewsFormCubit(
              CreateNewsUseCase(repository, _Storage()),
              UpdateNewsUseCase(repository, _Storage()),
              _Regions(),
              _AllHighlights(),
              _Slots(),
              _AuthorHighlights(),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: NewsFormPage(news: news),
        ),
      ));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('nova notícia: a chave aparece e, ligada, traz o contato do pedido', (tester) async {
      await pump(tester);
      expect(tester.takeException(), isNull);
      final toggle = find.byKey(const Key('news-ad-contact-switch'));
      expect(toggle, findsOneWidget);
      expect(find.text(l10n.newsContactSwitchHint), findsOneWidget);
      expect(find.byKey(const Key('news-ad-whatsapp')), findsNothing);

      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('news-ad-whatsapp')), findsOneWidget);
      expect(find.text('(68) 99999-0000'), findsOneWidget);
      // Prévia com a mensagem da notícia (sem título ainda).
      expect(find.text(l10n.newsWhatsappMessageNoTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('número inválido: erro no campo e não envia', (tester) async {
      final repository = await pump(tester, news: _news);
      await tester.enterText(find.byKey(const Key('news-ad-whatsapp')), '123');
      await tester.pump();
      await tester.tap(find.text(l10n.newsSave));
      await tester.pumpAndSettle();
      expect(find.text(l10n.newsAdWhatsappInvalid), findsWidgets);
      expect(repository.updated, isNull);
    });

    testWidgets('editar notícia com número: abre ligada com o número e a mensagem', (tester) async {
      final repository = await pump(tester, news: _news);
      expect(find.byKey(const Key('news-ad-whatsapp')), findsOneWidget);
      expect(find.text('68999990000'), findsOneWidget);
      expect(find.text(l10n.newsWhatsappMessage(_news.title)), findsOneWidget);

      await tester.tap(find.text(l10n.newsSave));
      await tester.pumpAndSettle();
      expect(repository.updated?.whatsapp, '68999990000');
    });
  });

  group('NewsCard', () {
    Widget app(Widget child) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        );

    testWidgets('com WhatsApp: a faixa chama o onContact e não abre o detalhe', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var contacts = 0;
      var taps = 0;
      await tester.pumpWidget(app(NewsCard(news: _news, onTap: () => taps++, onContact: () => contacts++)));
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.newsAdContactButton), findsOneWidget);
      await tester.tap(find.byKey(const Key('news-contact-strip')));
      expect(contacts, 1);
      expect(taps, 0, reason: 'a faixa não abre o detalhe');
      await tester.tap(find.text(_news.title));
      expect(taps, 1);
    });

    testWidgets('sem número, sem onContact ou card especial: sem faixa', (tester) async {
      await tester.pumpWidget(app(NewsCard(news: _news.copyWith(whatsapp: ''), onContact: () {})));
      expect(find.byKey(const Key('news-contact-strip')), findsNothing);
      await tester.pumpWidget(app(const NewsCard(news: _news)));
      expect(find.byKey(const Key('news-contact-strip')), findsNothing);
      await tester.pumpWidget(app(NewsCard(news: _news.copyWith(tag: NewsDTO.goalTag), onContact: () {})));
      expect(find.byKey(const Key('news-contact-strip')), findsNothing);
    });
  });

  group('NewsDetailsPage', () {
    Future<void> pump(WidgetTester tester, NewsDTO news) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(BlocProvider<AchievementsCubit>(
        create: (_) => _Achievements(),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: NewsDetailsPage(news: news),
        ),
      ));
      await tester.pump();
    }

    testWidgets('com WhatsApp: o botão verde no fim do conteúdo, sem estouro', (tester) async {
      await pump(tester, _news);
      final button = find.byKey(const Key('news-details-contact'));
      await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
      expect(button, findsOneWidget);
      expect(find.text(l10n.newsAdContactButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sem WhatsApp: sem o botão', (tester) async {
      await pump(tester, _news.copyWith(whatsapp: ''));
      expect(find.byKey(const Key('news-details-contact')), findsNothing);
    });
  });
}

class _Repository implements INewsRepository {
  NewsDTO? updated;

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
  Future<Either<Failure, String>> uploadImage(
          {required File file, required String folder, String? fileName, ImageUploadProfile? profile}) async =>
      Right('https://storage/${file.path}');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Regions implements GetRegionsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<String>>> names({bool force = false}) async => const Right(['Floresta']);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AllHighlights implements WatchHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => Stream.value(const Right([]));
}

class _AuthorHighlights implements WatchAuthorHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) => Stream.value(const Right([]));
}

class _Slots implements GetPartnerSlotsUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WatchPartner implements WatchMyPartnerRequestUseCase {
  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) => Stream.value(const Right(_partner));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const AuthenticatedSessionState(user: UserDTO(id: 'p1', name: 'Zé', email: 'ze@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Achievements extends Cubit<AchievementsState> implements AchievementsCubit {
  _Achievements() : super(const AchievementsState());

  @override
  Future<Either<Failure, void>> record(AchievementMetric metric) async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
