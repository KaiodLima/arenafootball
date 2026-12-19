import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:arena_soccer/features/news/presentation/page/ad_form_page.dart';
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

/// A tela de publicidade de verdade (`AdFormPage`, rota `publishAdPage`) com o
/// botão "Entrar em contato".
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

void main() {
  final l10n = AppLocalizationsPt();

  Future<_Repository> pump(WidgetTester tester, {NewsDTO? news, double width = 360}) async {
    tester.view.physicalSize = Size(width, 2400);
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
        home: AdFormPage(news: news),
      ),
    ));
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('nova publicidade: a chave aparece e, ligada, traz o contato do pedido', (tester) async {
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('news-ad-contact-switch')), findsOneWidget);
    expect(find.byKey(const Key('news-ad-whatsapp')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('news-ad-contact-switch')));
    await tester.tap(find.byKey(const Key('news-ad-contact-switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('news-ad-whatsapp')), findsOneWidget);
    expect(find.text('(68) 99999-0000'), findsOneWidget);
    expect(find.byKey(const Key('news-ad-whatsapp-message')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('número inválido: erro no campo e não envia', (tester) async {
    final repository = await pump(tester, news: _ad);
    final field = find.descendant(of: find.byKey(const Key('news-ad-whatsapp')), matching: find.byType(TextField));
    await tester.enterText(field.evaluate().isEmpty ? find.byKey(const Key('news-ad-whatsapp')) : field, '123');
    await tester.pump();
    await tester.tap(find.text(l10n.newsSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.newsAdWhatsappInvalid), findsWidgets);
    expect(repository.updated, isNull);
  });

  testWidgets('editar publicidade com número: abre ligada com o número', (tester) async {
    await pump(tester, news: _ad);
    expect(find.byKey(const Key('news-ad-whatsapp')), findsOneWidget);
    expect(find.text('68999990000'), findsOneWidget);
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
