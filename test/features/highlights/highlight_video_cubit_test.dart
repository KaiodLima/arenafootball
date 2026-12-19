import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_video_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_expiry_actions.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _WatchHighlight implements WatchHighlightUseCase {
  final controller = StreamController<Either<Failure, HighlightDTO?>>.broadcast();

  @override
  Stream<Either<Failure, HighlightDTO?>> call(String id) => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WatchDay implements WatchHighlightVideoDayUseCase {
  final controller = StreamController<Either<Failure, HighlightVideoDay>>.broadcast();

  @override
  Stream<Either<Failure, HighlightVideoDay>> call(String userId) => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Ads implements AdsService {
  RewardedOutcome outcome;
  final calls = <(String, String)>[];

  _Ads(this.outcome);

  @override
  Future<RewardedOutcome> showRewarded({required String userId, String customData = ''}) async {
    calls.add((userId, customData));
    return outcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Config extends Cubit<HighlightConfigDTO> implements HighlightConfigCubit {
  _Config(super.config);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WatchMine implements WatchMyPartnerRequestUseCase {
  final PartnerRequestDTO? request;

  _WatchMine(this.request);

  @override
  Stream<Either<Failure, PartnerRequestDTO?>> call(String userId) => Stream.value(Right(request));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  final now = DateTime.utc(2026, 12, 19, 15); // 12:00 em Brasília
  const config = HighlightConfigDTO(enabled: true, reactivateVideos: 2, reactivateDays: 7, videosPerDay: 3);
  final active = HighlightDTO(
    id: 'dest0_p1',
    title: 'Loja',
    isVisible: true,
    authorId: 'p1',
    expiresAt: now.add(const Duration(days: 2)),
  );
  final expired = active.copyWith(isVisible: false, expired: true, expiresAt: now.subtract(const Duration(days: 1)));

  group('HighlightVideoCubit', () {
    late _WatchHighlight highlight;
    late _WatchDay day;
    late _Ads ads;

    setUp(() {
      highlight = _WatchHighlight();
      day = _WatchDay();
      ads = _Ads(RewardedOutcome.earned);
    });

    HighlightVideoCubit build(HighlightDTO initial, {Duration timeout = const Duration(seconds: 30)}) =>
        HighlightVideoCubit(highlight, day, highlight: initial, ads: ads, grantTimeout: timeout, now: () => now)
          ..start(userId: 'p1');

    test('no ar: o vídeo com destaque:<id> e o prazo que sobe = concedido', () async {
      final cubit = build(active);
      await cubit.watchVideo(config);
      expect(ads.calls, [('p1', 'destaque:dest0_p1')]);
      expect(cubit.state.status, HighlightVideoStatus.waiting);

      highlight.controller.add(Right(active.copyWith(expiresAt: active.expiresAt!.add(const Duration(days: 1)))));
      await _flush();
      expect(cubit.state.status, HighlightVideoStatus.granted);
      expect(cubit.state.highlight.expiresAt, active.expiresAt!.add(const Duration(days: 1)));
      await cubit.close();
    });

    test('vencido: o último vídeo que reativa = reactivated', () async {
      final cubit = build(expired.copyWith(reactivateVideos: 1));
      await cubit.watchVideo(config);
      highlight.controller.add(Right(expired.copyWith(
        isVisible: true,
        expired: false,
        reactivateVideos: 0,
        expiresAt: now.add(const Duration(days: 7)),
      )));
      await _flush();
      expect(cubit.state.status, HighlightVideoStatus.reactivated);
      await cubit.close();
    });

    test('vencido: um vídeo que só conta o progresso = granted', () async {
      final cubit = build(expired);
      await cubit.watchVideo(config);
      highlight.controller.add(Right(expired.copyWith(reactivateVideos: 1)));
      await _flush();
      expect(cubit.state.status, HighlightVideoStatus.granted);
      await cubit.close();
    });

    test('servidor demorou: aviso depois do tempo e concede quando chega', () async {
      final cubit = build(active, timeout: const Duration(milliseconds: 10));
      await cubit.watchVideo(config);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.status, HighlightVideoStatus.slow);
      highlight.controller.add(Right(active.copyWith(expiresAt: active.expiresAt!.add(const Duration(days: 1)))));
      await _flush();
      expect(cubit.state.status, HighlightVideoStatus.granted);
      await cubit.close();
    });

    test('limite do dia: não mostra o vídeo e avisa', () async {
      final cubit = build(active);
      day.controller.add(const Right(HighlightVideoDay(day: '2026-12-19', count: 3)));
      await _flush();
      expect(cubit.videosLeftToday(config), 0);
      await cubit.watchVideo(config);
      expect(ads.calls, isEmpty);
      expect(cubit.state.status, HighlightVideoStatus.limit);
      await cubit.close();
    });

    test('fechou antes do fim / sem vídeo', () async {
      ads.outcome = RewardedOutcome.dismissed;
      final cubit = build(active);
      await cubit.watchVideo(config);
      expect(cubit.state.status, HighlightVideoStatus.incomplete);
      ads.outcome = RewardedOutcome.failed;
      await cubit.watchVideo(config);
      expect(cubit.state.status, HighlightVideoStatus.failed);
      await cubit.close();
    });

    test('atualização do destaque sem vídeo pendente só troca o destaque', () async {
      final cubit = build(active);
      highlight.controller.add(Right(active.copyWith(title: 'Outro')));
      await _flush();
      expect(cubit.state.status, HighlightVideoStatus.idle);
      expect(cubit.state.highlight.title, 'Outro');
      await cubit.close();
    });
  });

  group('HighlightExpiryPanel', () {
    Future<void> pump(WidgetTester tester, HighlightExpiryPanel panel) => tester.pumpWidget(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(body: panel),
        ));

    HighlightExpiryPanel panel(
      HighlightDTO highlight, {
      int left = 3,
      HighlightVideoStatus status = HighlightVideoStatus.idle,
      bool videos = true,
      VoidCallback? onWatch,
    }) =>
        HighlightExpiryPanel(
          expiry: HighlightExpiry.of(highlight, config, now),
          now: now,
          config: config,
          videosLeftToday: left,
          status: status,
          videosAvailable: videos,
          onWatchVideo: onWatch ?? () {},
        );

    testWidgets('no ar: até quando, quantos dias e o "+1 dia"', (tester) async {
      var taps = 0;
      await pump(tester, panel(active, onWatch: () => taps++));
      expect(find.textContaining('faltam 2 dias'), findsOneWidget);
      expect(find.text('+1 dia · assistir vídeo'), findsOneWidget);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('highlight-expiry-video')));
      expect(taps, 1);
    });

    testWidgets('vencido: o progresso e "Assistir vídeo"', (tester) async {
      await pump(tester, panel(expired.copyWith(reactivateVideos: 1)));
      expect(find.text('Vencido · assista 2 vídeos para voltar por 7 dias (1/2)'), findsOneWidget);
      expect(find.text('Assistir vídeo'), findsOneWidget);
    });

    testWidgets('limite do dia: botão travado e "Volte amanhã"', (tester) async {
      var taps = 0;
      await pump(tester, panel(active, left: 0, onWatch: () => taps++));
      expect(find.textContaining('Volte amanhã'), findsOneWidget);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsOneWidget, reason: 'o ⓘ fica com o botão travado');
      await tester.tap(find.byKey(const ValueKey('highlight-expiry-video')));
      expect(taps, 0);
    });

    testWidgets('anúncios desligados: sem botão; vencido pede o admin', (tester) async {
      await pump(tester, panel(expired, videos: false));
      expect(find.byKey(const ValueKey('highlight-expiry-video')), findsNothing);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsNothing);
      expect(find.textContaining('fale com o admin'), findsOneWidget);
    });

    testWidgets('sem prazo (admin): nada aparece', (tester) async {
      await pump(tester, panel(const HighlightDTO(id: 'g1', isVisible: true)));
      expect(find.byKey(const ValueKey('highlight-expiry-panel')), findsNothing);
    });

    testWidgets('prazo ligado e destaque ainda sem exibeAte: "Prazo sendo definido…" sem botão', (tester) async {
      const pending = HighlightDTO(id: 'dest0_p1', isVisible: true, authorId: 'p1');
      await pump(tester, panel(pending));
      expect(find.byKey(const ValueKey('highlight-expiry-panel')), findsOneWidget);
      expect(find.text('Prazo sendo definido…'), findsOneWidget);
      expect(find.byKey(const ValueKey('highlight-expiry-video')), findsNothing);
    });

    testWidgets('status do vídeo aparece embaixo', (tester) async {
      await pump(tester, panel(active, status: HighlightVideoStatus.reactivated));
      expect(find.text('Seu destaque voltou ao carrossel!'), findsOneWidget);
    });
  });

  group('HighlightExpiryActions', () {
    setUp(() {
      sl.registerFactory<WatchHighlightUseCase>(() => _WatchHighlight());
      sl.registerFactory<WatchHighlightVideoDayUseCase>(() => _WatchDay());
      sl.registerFactory<AdsService>(() => _Ads(RewardedOutcome.earned));
    });

    tearDown(() => sl.reset());

    Future<void> pump(WidgetTester tester, PartnerCubit partner, HighlightConfigDTO config) async {
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<PartnerCubit>.value(value: partner),
          BlocProvider<HighlightConfigCubit>(create: (_) => _Config(config)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(body: HighlightExpiryActions(highlight: expired)),
        ),
      ));
      await tester.pump();
    }

    const owner = PartnerRequestDTO(userId: 'p1', name: 'Loja', region: 'Floresta', status: PlayerRequestStatus.approved);

    testWidgets('o parceiro dono vê o prazo', (tester) async {
      final partner = PartnerCubit(_WatchMine(owner))..follow('p1');
      await tester.pump();
      await pump(tester, partner, config);
      expect(find.byKey(const ValueKey('highlight-expiry-panel')), findsOneWidget);
      await partner.close();
    });

    testWidgets('prévia do modo parceiro do admin: nada (só visualização)', (tester) async {
      final partner = PartnerCubit(_WatchMine(null))..preview(userId: 'p1', userName: 'Admin', region: 'Floresta');
      await pump(tester, partner, config);
      expect(find.byKey(const ValueKey('highlight-expiry-panel')), findsNothing);
      await partner.close();
    });

    testWidgets('prazo desligado: nada', (tester) async {
      final partner = PartnerCubit(_WatchMine(owner))..follow('p1');
      await tester.pump();
      await pump(tester, partner, const HighlightConfigDTO());
      expect(find.byKey(const ValueKey('highlight-expiry-panel')), findsNothing);
      await partner.close();
    });
  });
}
