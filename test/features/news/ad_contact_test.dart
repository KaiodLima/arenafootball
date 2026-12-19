import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/core/utils/whatsapp.dart';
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
import 'package:arena_soccer/features/news/presentation/widgets/ad_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/ad_contact_field.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/get_partner_slots_usecase.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _partner = PartnerRequestDTO(
  userId: 'p1',
  name: 'Loja do Zé',
  region: 'Floresta',
  contact: '(68) 99999-0000',
  status: PlayerRequestStatus.approved,
);

const _ad = NewsDTO(
  id: 'pub0_p1_2026-12-19',
  title: 'Açaí em dobro',
  tag: NewsDTO.adTag,
  imageUrl: 'https://img/ad.jpg',
  region: 'Floresta',
  authorId: 'p1',
  isVisible: true,
  whatsapp: '68999990000',
);

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  final l10n = lookupAppLocalizations(const Locale('pt'));

  group('whatsapp', () {
    test('link da conversa: 55 na frente só sem o DDI', () {
      expect(whatsappChatLink('(68) 99999-0000', ''), 'https://wa.me/5568999990000');
      expect(whatsappChatLink('+55 68 99999-0000', ''), 'https://wa.me/5568999990000');
      expect(whatsappChatLink('6833334444', ''), 'https://wa.me/556833334444');
    });

    test('mensagem com aspas e acentos vai codificada', () {
      final link = whatsappChatLink('68999990000', 'Olá! "Açaí" & cia');
      expect(link, startsWith('https://wa.me/5568999990000?text='));
      expect(link, isNot(contains(' ')));
      expect(link, isNot(contains('"')));
      expect(Uri.parse(link).queryParameters['text'], 'Olá! "Açaí" & cia');
    });

    test('validação: 10 a 13 dígitos', () {
      expect(validWhatsapp('(68) 9999-0000'), isTrue);
      expect(validWhatsapp('5568999990000'), isTrue);
      expect(validWhatsapp('999990000'), isFalse);
      expect(validWhatsapp('55689999900001'), isFalse);
      expect(phoneDigits('+55 (68) 99999-0000'), '5568999990000');
    });
  });

  group('mensagem do anúncio', () {
    test('cita o título e o app', () {
      final message = adWhatsappMessage(l10n, '  Açaí em dobro ');
      expect(message, contains('"Açaí em dobro"'));
      expect(message, contains('Arena Football'));
    });

    test('sem título, a mensagem sem o nome do anúncio', () {
      expect(adWhatsappMessage(l10n, ' '), l10n.newsAdWhatsappMessageNoTitle);
      expect(adWhatsappMessage(l10n, ''), contains('Arena Football'));
    });

    test('link da publicidade; sem número (ou card especial), vazio', () {
      final link = newsContactLink(l10n, _ad);
      expect(link, startsWith('https://wa.me/5568999990000?text='));
      expect(Uri.parse(link).queryParameters['text'], adWhatsappMessage(l10n, _ad.title));
      expect(newsContactLink(l10n, _ad.copyWith(whatsapp: '')), isEmpty);
      expect(newsContactLink(l10n, _ad.copyWith(tag: NewsDTO.goalTag)), isEmpty);
    });
  });

  group('NewsDTO.whatsapp', () {
    test('vai e volta do cache; grava na publicidade e na notícia comum, nunca no card especial', () {
      expect(NewsDTO.fromCache(_ad.toCache()), _ad);
      expect(_ad.toMap()['whatsapp'], '68999990000');
      expect(_ad.hasContact, isTrue);
      expect(_ad.copyWith(whatsapp: '').toMap().containsKey('whatsapp'), isFalse);
      expect(_ad.copyWith(tag: '').toMap()['whatsapp'], '68999990000');
      expect(_ad.copyWith(tag: '').hasContact, isTrue);
      expect(_ad.copyWith(tag: NewsDTO.goalTag).toMap().containsKey('whatsapp'), isFalse);
      expect(_ad.copyWith(tag: NewsDTO.goalTag).hasContact, isFalse);
    });

    test('edição (doc inteiro) sem o número não leva a chave', () {
      expect(_ad.copyWith(whatsapp: '').toEditMap().containsKey('whatsapp'), isFalse);
      expect(_ad.toEditMap()['whatsapp'], '68999990000');
    });
  });

  group('NewsFormData', () {
    const ad = NewsFormData(tag: NewsDTO.adTag, selectedRegion: 'Floresta', original: _ad);

    test('número inválido bloqueia; válido grava só os dígitos', () {
      final on = ad.copyWith(contactEnabled: true, whatsapp: '(68) 9999');
      expect(on.whatsappInvalid, isTrue);
      expect(on.canSubmit, isFalse);
      final valid = on.copyWith(whatsapp: '(68) 99999-0000');
      expect(valid.whatsappInvalid, isFalse);
      expect(valid.canSubmit, isTrue);
      expect(valid.toNews().whatsapp, '68999990000');
    });

    test('desligado: grava sem o número, mesmo inválido', () {
      final off = ad.copyWith(contactEnabled: false, whatsapp: '12');
      expect(off.whatsappInvalid, isFalse);
      expect(off.canSubmit, isTrue);
      expect(off.toNews().whatsapp, isEmpty);
      expect(off.toNews().toMap().containsKey('whatsapp'), isFalse);
    });

    test('notícia comum também leva o número (e o inválido bloqueia)', () {
      const news = NewsFormData(title: 'Notícia', selectedRegion: 'F', contactEnabled: true, whatsapp: '12');
      expect(news.whatsappInvalid, isTrue);
      expect(news.canSubmit, isFalse);
      expect(news.copyWith(whatsapp: '68999990000').toNews().whatsapp, '68999990000');
    });
  });

  group('NewsFormCubit', () {
    late _FakeRepository repository;
    late NewsFormCubit cubit;

    setUp(() {
      repository = _FakeRepository();
      cubit = NewsFormCubit(
        CreateNewsUseCase(repository, _FakeStorage()),
        UpdateNewsUseCase(repository, _FakeStorage()),
        _FakeRegions(),
        _FakeHighlights(),
        _UnusedSlots(),
        _FakeAuthorHighlights(),
      );
    });

    tearDown(() => cubit.close());

    test('parceiro liga a chave e o número vem do pedido', () async {
      await cubit.load(initialRegion: 'Floresta', tag: NewsDTO.adTag, partner: _partner);
      expect(cubit.state.form.contactEnabled, isFalse);
      cubit.changeContactEnabled(true);
      expect(cubit.state.form.contactEnabled, isTrue);
      expect(cubit.state.form.whatsapp, '(68) 99999-0000');
      expect(cubit.state.form.toNews().whatsapp, '68999990000');
      // Apagou e ligou de novo: volta o do pedido; trocou: fica o digitado.
      cubit.changeWhatsapp('68988887777');
      cubit.changeContactEnabled(false);
      cubit.changeContactEnabled(true);
      expect(cubit.state.form.whatsapp, '68988887777');
    });

    test('número inválido bloqueia o salvar', () async {
      await cubit.load(initialRegion: 'Floresta', tag: NewsDTO.adTag, partner: _partner);
      cubit.changeContactEnabled(true);
      cubit.changeWhatsapp('123');
      expect(cubit.state.form.canSubmit, isFalse);
    });

    test('editar abre ligado; desligar grava sem o campo', () async {
      await cubit.load(news: _ad, initialRegion: 'Floresta', partner: _partner);
      expect(cubit.state.form.contactEnabled, isTrue);
      expect(cubit.state.form.whatsapp, '68999990000');
      expect(cubit.state.form.isDirty, isFalse);
      cubit.changeContactEnabled(false);
      expect(cubit.state.form.isDirty, isTrue);
      await cubit.submit();
      expect(cubit.state, isA<SuccessNewsFormState>());
      expect(repository.updated?.whatsapp, isEmpty);
      expect(repository.updated?.toEditMap().containsKey('whatsapp'), isFalse);
    });

    test('editar sem número: ligar não puxa o contato do pedido', () async {
      await cubit.load(news: _ad.copyWith(whatsapp: ''), initialRegion: 'Floresta', partner: _partner);
      expect(cubit.state.form.contactEnabled, isFalse);
      cubit.changeContactEnabled(true);
      expect(cubit.state.form.whatsapp, isEmpty);
    });
  });

  group('AdCard', () {
    testWidgets('com WhatsApp: faixa "Entrar em contato" chama o onContact', (tester) async {
      var contacts = 0;
      var taps = 0;
      await tester.pumpWidget(_app(AdCard(
        news: _ad.copyWith(imageUrl: ''),
        onTap: () => taps++,
        onContact: () => contacts++,
      )));
      expect(find.text('Entrar em contato'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ad-contact-strip')));
      expect(contacts, 1);
      expect(taps, 0, reason: 'a faixa não abre o link');
      await tester.tap(find.text('PUBLICIDADE'));
      expect(taps, 1);
    });

    testWidgets('sem número: sem faixa', (tester) async {
      await tester.pumpWidget(_app(AdCard(news: _ad.copyWith(imageUrl: '', whatsapp: ''), onContact: () {})));
      expect(find.byKey(const Key('ad-contact-strip')), findsNothing);
      await tester.pumpWidget(_app(AdCard(news: _ad.copyWith(imageUrl: ''))));
      expect(find.byKey(const Key('ad-contact-strip')), findsNothing);
    });

    testWidgets('360 px: card e campo do formulário sem estouro', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: '(68) 99999-0000');
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(Column(
        children: [
          AdCard(news: _ad.copyWith(imageUrl: ''), onContact: () {}),
          AdContactField(
            enabled: true,
            onEnabledChanged: (_) {},
            controller: controller,
            onChanged: (_) {},
            message: adWhatsappMessage(l10n, 'Um anúncio com um título bem comprido para testar a quebra'),
            errorText: l10n.newsAdWhatsappInvalid,
          ),
        ],
      )));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('news-ad-whatsapp')), findsOneWidget);
      expect(find.byKey(const Key('news-ad-whatsapp-message')), findsOneWidget);
    });

    testWidgets('chave desligada: sem o campo do número', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var toggled = false;
      await tester.pumpWidget(_app(AdContactField(
        enabled: false,
        onEnabledChanged: (value) => toggled = value,
        controller: controller,
        onChanged: (_) {},
        message: '',
      )));
      expect(find.byKey(const Key('news-ad-whatsapp')), findsNothing);
      await tester.tap(find.byKey(const Key('news-ad-contact-switch')));
      expect(toggled, isTrue);
    });
  });
}

class _FakeStorage implements StorageUploadService {
  @override
  Future<Either<Failure, String>> uploadImage(
          {required File file, required String folder, String? fileName, ImageUploadProfile? profile}) async =>
      Right('https://storage/${file.path}');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements INewsRepository {
  NewsDTO? updated;

  @override
  Future<Either<Failure, void>> updateNews(NewsDTO news) async {
    updated = news;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> createNews(NewsDTO news) async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRegions implements GetRegionsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<String>>> names({bool force = false}) async => const Right(['Floresta']);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHighlights implements WatchHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => Stream.value(const Right([]));
}

class _FakeAuthorHighlights implements WatchAuthorHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call(String authorId) => Stream.value(const Right([]));
}

class _UnusedSlots implements GetPartnerSlotsUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
