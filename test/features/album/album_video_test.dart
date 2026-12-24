import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/rewarded_pack.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_cards.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_trade_widgets.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';
import 'package:arena_soccer/features/referrals/domain/usecases/referral_usecases.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _event = AlbumEventDTO(id: 'ev', active: true);

class _UseCase implements AlbumUseCase {
  final album = StreamController<Either<Failure, UserAlbumDTO>>.broadcast();

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => const Stream.empty();

  @override
  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) =>
      album.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.value(const Right([]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Referral implements WatchReferralUseCase {
  final controller = StreamController<Either<Failure, ReferralDTO>>.broadcast();

  @override
  Stream<Either<Failure, ReferralDTO>> call(String uid) => controller.stream;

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

Future<void> _tick() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<(AlbumCubit, _Referral)> _started(_Ads ads, {Duration timeout = const Duration(seconds: 30)}) async {
  final referral = _Referral();
  final cubit = AlbumCubit(_UseCase(), _Teams(), referral, ads: ads, videoGrantTimeout: timeout);
  cubit.start(event: _event, userId: 'u1');
  await _tick();
  referral.controller.add(const Right(ReferralDTO(extraPacks: 0, extraPacksEarned: 2)));
  await _tick();
  return (cubit, referral);
}

void main() {
  group('videosLeftToday', () {
    const on = AdsConfigDTO(enabled: true, videoPack: true, videosPerDay: 2);
    // 10/12/2026 12:00 UTC = 09:00 em Brasília.
    final now = DateTime.utc(2026, 12, 10, 12);

    test('desligado = 0', () {
      expect(videosLeftToday(referral: const ReferralDTO(), config: const AdsConfigDTO(enabled: true), now: now), 0);
      expect(videosLeftToday(referral: const ReferralDTO(), config: const AdsConfigDTO(videoPack: true), now: now), 0);
    });

    test('conta os do dia de Brasília; dia antigo recomeça', () {
      expect(videosLeftToday(referral: const ReferralDTO(), config: on, now: now), 2);
      const one = ReferralDTO(videoDay: '2026-12-10', videosOnDay: 1);
      expect(videosLeftToday(referral: one, config: on, now: now), 1);
      const all = ReferralDTO(videoDay: '2026-12-10', videosOnDay: 3);
      expect(videosLeftToday(referral: all, config: on, now: now), 0);
      const yesterday = ReferralDTO(videoDay: '2026-12-9', videosOnDay: 2);
      expect(videosLeftToday(referral: yesterday, config: on, now: now), 2);
    });

    test('ReferralDTO lê o videosDia', () {
      final dto = ReferralDTO.fromMap({
        'videosDia': {'dia': '2026-12-10', 'qtd': 1},
      });
      expect(dto.videoDay, '2026-12-10');
      expect(dto.videosOnDay, 1);
    });

    test('AdsConfigDTO: vídeo desligado e 2 por dia sem o campo; fora da faixa = padrão', () {
      expect(AdsConfigDTO.fromMap(null).videoPack, isFalse);
      expect(AdsConfigDTO.fromMap(null).videosPerDay, 2);
      expect(AdsConfigDTO.fromMap({'videoPacote': true, 'videosPorDia': 4}).videosPerDay, 4);
      expect(AdsConfigDTO.fromMap({'videosPorDia': 9}).videosPerDay, 2);
      final config = AdsConfigDTO.fromCache(const AdsConfigDTO(videoPack: true, videosPerDay: 3).toCache());
      expect(config.videoPack, isTrue);
      expect(config.videosPerDay, 3);
    });
  });

  group('AlbumCubit.watchVideo', () {
    test('assistiu: espera o saldo subir pelo servidor e vira "ganhou"', () async {
      final ads = _Ads(RewardedOutcome.earned);
      final (cubit, referral) = await _started(ads);
      await cubit.watchVideo();
      expect(ads.calls.single, ('u1', 'ev'));
      expect(cubit.state.videoStatus, VideoRewardStatus.waiting);

      referral.controller.add(const Right(ReferralDTO(extraPacks: 1, extraPacksEarned: 3)));
      await _tick();
      expect(cubit.state.videoStatus, VideoRewardStatus.granted);
      expect(cubit.state.extraPacks, 1);
      await cubit.close();
    });

    test('servidor demorou: aviso de que chega sozinho', () async {
      final (cubit, _) = await _started(_Ads(RewardedOutcome.earned), timeout: const Duration(milliseconds: 10));
      await cubit.watchVideo();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.videoStatus, VideoRewardStatus.slow);
      await cubit.close();
    });

    test('fechou antes do fim ou sem vídeo', () async {
      final ads = _Ads(RewardedOutcome.dismissed);
      final (cubit, _) = await _started(ads);
      await cubit.watchVideo();
      expect(cubit.state.videoStatus, VideoRewardStatus.incomplete);
      ads.outcome = RewardedOutcome.failed;
      await cubit.watchVideo();
      expect(cubit.state.videoStatus, VideoRewardStatus.failed);
      await cubit.close();
    });
  });

  group('tradeVideosLeftToday', () {
    const on = AdsConfigDTO(enabled: true, videoTrade: true, tradeVideosPerDay: 3);
    final now = DateTime.utc(2026, 12, 10, 12);

    test('desligado = 0 (o vídeo do pacotinho não liga o da troca)', () {
      const packOnly = AdsConfigDTO(enabled: true, videoPack: true);
      expect(tradeVideosLeftToday(referral: const ReferralDTO(), config: packOnly, now: now), 0);
      const adsOff = AdsConfigDTO(videoTrade: true);
      expect(tradeVideosLeftToday(referral: const ReferralDTO(), config: adsOff, now: now), 0);
    });

    test('contador próprio do dia de Brasília; dia antigo recomeça', () {
      expect(tradeVideosLeftToday(referral: const ReferralDTO(), config: on, now: now), 3);
      const two = ReferralDTO(tradeVideoDay: '2026-12-10', tradeVideosOnDay: 2, videoDay: '2026-12-10', videosOnDay: 9);
      expect(tradeVideosLeftToday(referral: two, config: on, now: now), 1);
      const all = ReferralDTO(tradeVideoDay: '2026-12-10', tradeVideosOnDay: 3);
      expect(tradeVideosLeftToday(referral: all, config: on, now: now), 0);
      const yesterday = ReferralDTO(tradeVideoDay: '2026-12-9', tradeVideosOnDay: 3);
      expect(tradeVideosLeftToday(referral: yesterday, config: on, now: now), 3);
    });

    test('ReferralDTO lê trocasExtras, trocasVideo e videosTrocaDia', () {
      final dto = ReferralDTO.fromMap({
        'trocasExtras': 1,
        'trocasVideo': 4,
        'videosTrocaDia': {'dia': '2026-12-10', 'qtd': 2},
      });
      expect(dto.extraTrades, 1);
      expect(dto.tradeVideos, 4);
      expect(dto.tradeVideoDay, '2026-12-10');
      expect(dto.tradeVideosOnDay, 2);
      expect(ReferralDTO.fromMap(const {}).extraTrades, 0);
    });
  });

  group('AlbumCubit.watchTradeVideo', () {
    test('assistiu: custom_data da troca, espera o trocasVideo subir e vira "liberada"', () async {
      final ads = _Ads(RewardedOutcome.earned);
      final (cubit, referral) = await _started(ads);
      await cubit.watchTradeVideo();
      expect(ads.calls.single, ('u1', 'troca:ev'));
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.waiting);
      expect(cubit.state.videoStatus, VideoRewardStatus.idle, reason: 'não mexe no botão do pacotinho');

      referral.controller.add(const Right(ReferralDTO(extraPacksEarned: 2, extraTrades: 1, tradeVideos: 1)));
      await _tick();
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.granted);
      expect(cubit.state.videoStatus, VideoRewardStatus.idle);
      expect(cubit.state.referral.extraTrades, 1);

      // A troca liberada foi usada: o cartão volta ao normal.
      referral.controller.add(const Right(ReferralDTO(extraPacksEarned: 2, tradeVideos: 1)));
      await _tick();
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.idle);
      await cubit.close();
    });

    test('servidor demorou: aviso de que chega sozinho', () async {
      final (cubit, _) = await _started(_Ads(RewardedOutcome.earned), timeout: const Duration(milliseconds: 10));
      await cubit.watchTradeVideo();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.slow);
      await cubit.close();
    });

    test('fechou antes do fim ou sem vídeo', () async {
      final ads = _Ads(RewardedOutcome.dismissed);
      final (cubit, _) = await _started(ads);
      await cubit.watchTradeVideo();
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.incomplete);
      ads.outcome = RewardedOutcome.failed;
      await cubit.watchTradeVideo();
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.failed);
      await cubit.close();
    });
  });

  group('vídeo de pontos de troca', () {
    final now = DateTime.utc(2026, 12, 10, 12);
    const on = AdsConfigDTO(enabled: true, videoPoints: true, pointsVideosPerDay: 3);

    test('DTOs: config, evento, álbum e o dia dos vídeos', () {
      expect(AdsConfigDTO.fromMap(null).videoPoints, isFalse);
      expect(AdsConfigDTO.fromMap(null).pointsVideosPerDay, 3);
      expect(AdsConfigDTO.fromMap({'videoPontos': true, 'pontosVideoPorDia': 7}).pointsVideosPerDay, 7);
      expect(AdsConfigDTO.fromMap({'pontosVideoPorDia': 11}).pointsVideosPerDay, 3);
      final cached = AdsConfigDTO.fromCache(const AdsConfigDTO(videoPoints: true, pointsVideosPerDay: 5).toCache());
      expect((cached.videoPoints, cached.pointsVideosPerDay), (true, 5));
      final event = AlbumEventDTO.fromMap('ev', {'pontosPorPacote': 2, 'pontosPorVideo': 5});
      expect(event.pointsPerVideo, 5);
      expect(event.pointsVideoOn, isTrue);
      expect(AlbumEventDTO.fromMap('ev', {'pontosPorVideo': 5}).pointsVideoOn, isFalse, reason: 'pontos desligados');
      expect(AlbumEventDTO.fromMap('ev', {'pontosPorPacote': 2, 'pontosPorVideo': 51}).pointsPerVideo, 0);
      expect(event.toMap()['pontosPorVideo'], 5);
      expect(UserAlbumDTO.fromMap({'pontosVideo': 3}).pointsVideos, 3);
      final dto = ReferralDTO.fromMap({
        'videosPontosDia': {'dia': '2026-12-10', 'qtd': 2},
      });
      expect((dto.pointsVideoDay, dto.pointsVideosOnDay), ('2026-12-10', 2));
    });

    test('vídeos que sobram hoje', () {
      expect(pointsVideosLeftToday(referral: const ReferralDTO(), config: const AdsConfigDTO(enabled: true), now: now), 0);
      expect(pointsVideosLeftToday(referral: const ReferralDTO(), config: on, now: now), 3);
      const two = ReferralDTO(pointsVideoDay: '2026-12-10', pointsVideosOnDay: 2);
      expect(pointsVideosLeftToday(referral: two, config: on, now: now), 1);
      const old = ReferralDTO(pointsVideoDay: '2026-12-9', pointsVideosOnDay: 3);
      expect(pointsVideosLeftToday(referral: old, config: on, now: now), 3);
    });

    test('cubit: custom_data dos pontos, espera o pontosVideo subir e vira "ganhou"', () async {
      final ads = _Ads(RewardedOutcome.earned);
      final useCase = _UseCase();
      final cubit = AlbumCubit(useCase, _Teams(), _Referral(), ads: ads);
      cubit.start(event: _event, userId: 'u1');
      await _tick();
      useCase.album.add(const Right(UserAlbumDTO(points: 4, pointsVideos: 1)));
      await _tick();
      await cubit.watchPointsVideo();
      expect(ads.calls.single, ('u1', 'pontos:ev'));
      expect(cubit.state.pointsVideoStatus, VideoRewardStatus.waiting);
      expect(cubit.state.tradeVideoStatus, VideoRewardStatus.idle);

      useCase.album.add(const Right(UserAlbumDTO(points: 9, pointsVideos: 2)));
      await _tick();
      expect(cubit.state.pointsVideoStatus, VideoRewardStatus.granted);
      expect(cubit.state.album.points, 9);
      cubit.clearPointsVideoStatus();
      expect(cubit.state.pointsVideoStatus, VideoRewardStatus.idle);

      ads.outcome = RewardedOutcome.dismissed;
      await cubit.watchPointsVideo();
      expect(cubit.state.pointsVideoStatus, VideoRewardStatus.incomplete);
      await cubit.close();
    });

    test('cubit: servidor demorou = aviso; álbum encerrado não chama o vídeo', () async {
      final ads = _Ads(RewardedOutcome.earned);
      final cubit = AlbumCubit(_UseCase(), _Teams(), _Referral(),
          ads: ads, videoGrantTimeout: const Duration(milliseconds: 10));
      cubit.start(event: _event, userId: 'u1');
      await _tick();
      await cubit.watchPointsVideo();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.pointsVideoStatus, VideoRewardStatus.slow);
      await cubit.close();

      final archived = AlbumCubit(_UseCase(), _Teams(), _Referral(), ads: ads);
      archived.start(event: _event, userId: 'u1', readOnly: true);
      await _tick();
      await archived.watchPointsVideo();
      expect(ads.calls, hasLength(1));
      await archived.close();
    });
  });

  group('AlbumTradeCard com o vídeo', () {
    Widget app(Widget child) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        );

    AlbumTradeCard card({
      int have = 3,
      int left = 0,
      int unlocked = 0,
      int videos = 2,
      VoidCallback? onWatch,
      VideoRewardStatus status = VideoRewardStatus.idle,
    }) =>
        AlbumTradeCard(
          size: 2,
          distinctDuplicates: have,
          tradesLeft: left,
          unlockedByVideo: unlocked,
          opening: false,
          onStart: () {},
          onWatchVideo: onWatch,
          tradeVideosLeft: videos,
          videoStatus: status,
        );

    testWidgets('botão só com repetidas suficientes, sem troca sobrando e vídeos restantes', (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(card(onWatch: () => taps++)));
      expect(find.text('Vídeo'), findsOneWidget);
      expect(find.text('Assista a um vídeo e libere +1 · 2 hoje'), findsOneWidget);
      expect(find.byKey(const ValueKey('album-trade-start')), findsNothing);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('album-trade-video')));
      expect(taps, 1);

      for (final other in [
        card(onWatch: () {}, videos: 0),
        card(onWatch: () {}, have: 1),
        card(onWatch: () {}, left: 1),
        card(),
      ]) {
        await tester.pumpWidget(app(other));
        expect(find.byKey(const ValueKey('album-trade-video')), findsNothing);
        expect(find.byKey(const ValueKey('rewarded-ad-info')), findsNothing);
      }
      await tester.pumpWidget(app(card()));
      expect(find.text('Trocas de hoje usadas. Volte amanhã!'), findsOneWidget);
    });

    testWidgets('liberada pelo vídeo: o "Trocar" ligado e o aviso', (tester) async {
      await tester.pumpWidget(app(card(onWatch: () {}, left: 1, unlocked: 1, status: VideoRewardStatus.granted)));
      expect(find.text('1 troca liberada pelo vídeo'), findsOneWidget);
      expect(find.byKey(const ValueKey('album-trade-video')), findsNothing);
      final button = tester.widget<FilledButton>(find.byKey(const ValueKey('album-trade-start')));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('esperando o servidor: botão ocupado e a mensagem', (tester) async {
      await tester.pumpWidget(app(card(onWatch: () {}, status: VideoRewardStatus.waiting)));
      expect(find.text('Liberando sua troca…'), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byKey(const ValueKey('album-trade-video')));
      expect(button.onPressed, isNull);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsOneWidget, reason: 'o ⓘ fica com o botão ocupado');
    });
  });

  group('PackCard', () {
    Widget app(Widget child) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        );

    PackCard card({bool available = false, int left = 1, VoidCallback? onWatch}) => PackCard(
          available: available,
          opening: false,
          onOpen: () {},
          nextPackAt: DateTime.now().add(const Duration(hours: 3)),
          onWatchVideo: onWatch,
          videosLeft: left,
        );

    testWidgets('botão do vídeo só com o do dia travado e vídeos restantes', (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(card(onWatch: () => taps++)));
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('album-watch-video')));
      expect(taps, 1);

      await tester.pumpWidget(app(card(onWatch: () {}, left: 0)));
      expect(find.byKey(const ValueKey('album-watch-video')), findsNothing);

      await tester.pumpWidget(app(card(onWatch: () {}, available: true)));
      expect(find.byKey(const ValueKey('album-watch-video')), findsNothing);

      await tester.pumpWidget(app(card()));
      expect(find.byKey(const ValueKey('album-watch-video')), findsNothing);
      expect(find.byKey(const ValueKey('rewarded-ad-info')), findsNothing);
    });
  });
}
