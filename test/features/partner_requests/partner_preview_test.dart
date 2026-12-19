import 'dart:async';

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
import 'package:arena_soccer/features/highlights/domain/usecases/delete_highlight_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_all_highlights_usecase.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/watch_highlights_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/pending_news_usecase.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/create_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_usecase.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_cubit.dart';
import 'package:arena_soccer/features/news/presentation/page/news_form_page.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/cancel_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/get_partner_slots_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/partner_highlight_links_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/submit_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_preview_notice.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

/// Pedido real da conta (o `follow` lê este).
const _real = PartnerRequestDTO(userId: 'adm', name: 'Loja', region: 'Riacho', status: PlayerRequestStatus.rejected);

class _WatchMine implements WatchMyPartnerRequestUseCase {
  final calls = <String>[];

  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) {
    calls.add(userId);
    return Stream.value(const Right(_real));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Slots implements GetPartnerSlotsUseCase {
  final asked = <String>[];

  @override
  Future<Either<Failure, PartnerSlotUsage>> call(PartnerRequestDTO partner, {DateTime? now}) async {
    asked.add(partner.userId);
    return Right(PartnerSlotUsage(
      highlightIds: PartnerSlots.highlightIds(partner.userId, partner.permissions.highlightLimit),
      adIds: PartnerSlots.adIds(partner.userId, partner.permissions.adsPerDay, DateTime.utc(2026, 12, 19, 15)),
      newsIds: PartnerSlots.newsIds(partner.userId, partner.permissions.newsPerDay, DateTime.utc(2026, 12, 19, 15)),
    ));
  }
}

/// Qualquer chamada falha o teste (a prévia não lê o pedido nem grava).
mixin _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => fail('não deveria chamar ${invocation.memberName}');
}

class _UnusedSubmit with _Unused implements SubmitPartnerRequestUseCase {}

class _UnusedCancel with _Unused implements CancelPartnerRequestUseCase {}

class _UnusedRegions with _Unused implements GetRegionsCacheFirstUseCase {}

class _UnusedAllHighlights with _Unused implements WatchAllHighlightsUseCase {}

class _UnusedDeleteHighlight with _Unused implements DeleteHighlightUseCase {}

class _UnusedLinks with _Unused implements PartnerHighlightLinksUseCase {}

class _UnusedPending with _Unused implements PendingNewsUseCase {}

class _UnusedWatchMine with _Unused implements WatchMyPartnerRequestUseCase {}

class _NewsRepository implements INewsRepository {
  NewsDTO? created;

  @override
  Future<Either<Failure, void>> createNews(NewsDTO news) async {
    created = news;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements StorageUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Highlights implements WatchHighlightsUseCase {
  @override
  Stream<Either<Failure, List<HighlightDTO>>> call() => Stream.value(const Right([]));
}

class _NoRegions implements GetRegionsCacheFirstUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => fail('parceiro não escolhe região');
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session()
      : super(const AuthenticatedSessionState(
          user: UserDTO(id: 'adm', name: 'Admin', email: 'a@x.com', isAdmin: true),
          partnerMode: true,
        ));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('PartnerCubit.preview', () {
    test('parceiro aprovado simulado, permissões padrão, na região; nada é dele', () async {
      final watch = _WatchMine();
      final cubit = PartnerCubit(watch);
      cubit.preview(userId: 'adm', userName: 'Admin', region: 'Floresta', name: 'Prévia');
      final state = cubit.state;
      expect(state.preview, isTrue);
      expect(state.isPartner, isTrue);
      expect(state.region, 'Floresta');
      expect(state.permissions, const PartnerPermissions());
      expect(state.partner!.name, 'Prévia');
      expect(state.owns('adm'), isFalse, reason: 'o conteúdo do admin não vira do parceiro');
      expect(watch.calls, isEmpty, reason: 'a prévia não lê nada');

      // Região nova: a prévia acompanha.
      cubit.preview(userId: 'adm', userName: 'Admin', region: 'Riacho');
      expect(cubit.state.region, 'Riacho');

      // O follow sai da prévia (mesmo com o mesmo uid) e volta a ler o pedido real.
      cubit.follow('adm');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.preview, isFalse);
      expect(watch.calls, ['adm']);
      expect(cubit.state.isPartner, isFalse);
      await cubit.close();
    });
  });

  group('PartnerRequestCubit.startPreview', () {
    PartnerRequestCubit build(_Slots slots) => PartnerRequestCubit(
          _UnusedWatchMine(),
          _UnusedSubmit(),
          _UnusedCancel(),
          _UnusedRegions(),
          slots,
          _UnusedAllHighlights(),
          _UnusedDeleteHighlight(),
          _UnusedLinks(),
          _UnusedPending(),
        );

    test('área do parceiro aprovado com as vagas da conta, sem streams nem gravação', () async {
      final slots = _Slots();
      final cubit = build(slots);
      const request = PartnerRequestDTO(
        userId: 'adm',
        userName: 'Admin',
        name: 'Prévia',
        region: 'Floresta',
        status: PlayerRequestStatus.approved,
      );
      await cubit.startPreview(request);
      expect(cubit.preview, isTrue);
      expect(cubit.state, isA<ReadyPartnerRequestState>());
      expect(cubit.state.request, request);
      expect(cubit.state.showForm, isFalse);
      expect(cubit.state.highlights, isEmpty);
      expect(cubit.state.pendingNews, isEmpty);
      expect(cubit.state.slots!.usedNews, 0);
      expect(cubit.state.slots!.usedHighlights, 0);
      expect(slots.asked, ['adm']);

      // As ações que gravam não chamam nada.
      await cubit.cancelRequest();
      await cubit.submit();
      await cubit.toggleLinkRequest('h1');
      await cubit.deleteHighlight(const HighlightDTO(id: 'h1', title: 'X'));
      expect(cubit.state, isA<ReadyPartnerRequestState>());
      await cubit.close();
    });
  });

  testWidgets('formulário de notícia na prévia: aviso fixo e publicar não grava', (tester) async {
    // Tela alta: o campo do título fica à vista (a lista é preguiçosa).
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final repository = _NewsRepository();
    final partner = PartnerCubit(_WatchMine())..preview(userId: 'adm', userName: 'Admin', region: 'Floresta');
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session()),
        BlocProvider<PartnerCubit>.value(value: partner),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
        BlocProvider<NewsFormCubit>(
          create: (_) => NewsFormCubit(
            CreateNewsUseCase(repository, _Storage()),
            UpdateNewsUseCase(repository, _Storage()),
            _NoRegions(),
            _Highlights(),
            _Slots(),
          ),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: NewsFormPage(),
      ),
    ));
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsPt();
    expect(find.byType(PartnerPreviewNotice), findsOneWidget);
    expect(find.text(l10n.partnerPreviewFormNotice), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Peneira no sábado');
    await tester.pump();
    await tester.tap(find.text(l10n.newsPublish));
    await tester.pump();
    expect(find.text(l10n.partnerPreviewReadOnly), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(repository.created, isNull, reason: 'nada é publicado na prévia');
    await partner.close();
  });
}
