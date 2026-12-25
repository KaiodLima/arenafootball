import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/ads_visibility.dart';
import 'package:arena_soccer/features/ads/domain/feed_ad_layout.dart';
import 'package:arena_soccer/features/ads/domain/usecases/ads_config_usecases.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';

class _FakeConfig implements AdsConfigCacheFirstUseCase {
  final List<Either<Failure, AdsConfigDTO>> responses;

  _FakeConfig(this.responses);

  @override
  Stream<Either<Failure, AdsConfigDTO>> call({bool force = false}) => Stream.fromIterable(responses);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeService implements AdsService {
  final bool result;
  int starts = 0;

  _FakeService(this.result);

  @override
  Future<bool> start() async {
    starts++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<String> _describe(List<FeedSlot> slots) => [for (final s in slots) s.isAd ? 'A${s.adIndex}' : 'N${s.newsIndex}'];

void main() {
  group('feedAdLayout', () {
    test('um anúncio a cada intervalo, sempre entre duas notícias', () {
      final slots = feedAdLayout(sensitive: List.filled(7, false), interval: 3);
      expect(_describe(slots), ['N0', 'N1', 'N2', 'A0', 'N3', 'N4', 'N5', 'A1', 'N6']);
    });

    test('nunca no fim da lista', () {
      final slots = feedAdLayout(sensitive: List.filled(6, false), interval: 3);
      expect(_describe(slots), ['N0', 'N1', 'N2', 'A0', 'N3', 'N4', 'N5']);
    });

    test('lista menor que o intervalo: sem anúncio', () {
      expect(feedAdLayout(sensitive: List.filled(3, false), interval: 8).any((s) => s.isAd), isFalse);
      expect(feedAdLayout(sensitive: const [], interval: 8), isEmpty);
    });

    test('espera passar a notícia sensível (antes ou depois do espaço)', () {
      // N2 é publicidade de parceiro: nem depois dela nem antes dela.
      final slots = feedAdLayout(sensitive: [false, false, true, false, false, false], interval: 2);
      expect(_describe(slots), ['N0', 'N1', 'N2', 'N3', 'A0', 'N4', 'N5']);
    });

    test('intervalo inválido: sem anúncio', () {
      expect(feedAdLayout(sensitive: List.filled(10, false), interval: 0).any((s) => s.isAd), isFalse);
    });
  });

  group('adsVisible', () {
    const on = AdsConfigDTO(enabled: true);

    test('torcedor com anúncios ligados e SDK pronto vê', () {
      expect(adsVisible(config: on, ready: true, isAccountAdmin: false, isPartner: false), isTrue);
    });

    test('admin, parceiro, desligado ou sem consentimento não veem', () {
      expect(adsVisible(config: on, ready: true, isAccountAdmin: true, isPartner: false), isFalse);
      expect(adsVisible(config: on, ready: true, isAccountAdmin: false, isPartner: true), isFalse);
      expect(adsVisible(config: const AdsConfigDTO(), ready: true, isAccountAdmin: false, isPartner: false), isFalse);
      expect(adsVisible(config: on, ready: false, isAccountAdmin: false, isPartner: false), isFalse);
    });
  });

  group('AdsConfigDTO', () {
    test('videoFalta: só true liga, e vai no toMap', () {
      expect(AdsConfigDTO.fromMap(null).videoFreeKick, isFalse);
      expect(AdsConfigDTO.fromMap(const {'videoFalta': 'true'}).videoFreeKick, isFalse);
      final on = AdsConfigDTO.fromMap(const {'videoFalta': true});
      expect(on.videoFreeKick, isTrue);
      expect(on.toMap()['videoFalta'], isTrue);
      expect(AdsConfigDTO.fromCache(on.toCache()), on);
    });

    test('videosEspacoFalta: padrão 3, faixa 1 a 10 e vai no toMap', () {
      expect(AdsConfigDTO.fromMap(null).freeKickSlotVideos, 3);
      expect(AdsConfigDTO.fromMap(const {'videosEspacoFalta': 0}).freeKickSlotVideos, 3);
      expect(AdsConfigDTO.fromMap(const {'videosEspacoFalta': 11}).freeKickSlotVideos, 3);
      expect(AdsConfigDTO.fromMap(const {'videosEspacoFalta': '5'}).freeKickSlotVideos, 3);
      final five = AdsConfigDTO.fromMap(const {'videosEspacoFalta': 5});
      expect(five.freeKickSlotVideos, 5);
      expect(five.toMap()['videosEspacoFalta'], 5);
      expect(AdsConfigDTO.fromCache(five.toCache()), five);
    });

    test('sem o doc = desligado, intervalo 8 e banner ligado', () {
      const expected = AdsConfigDTO(enabled: false, feedInterval: 8, banner: true);
      expect(AdsConfigDTO.fromMap(null), expected);
      expect(AdsConfigDTO.fromMap(const {}), expected);
    });

    test('lê o doc e volta ao padrão com intervalo fora da faixa', () {
      expect(
        AdsConfigDTO.fromMap(const {'ativo': true, 'intervaloFeed': 12, 'banner': false}),
        const AdsConfigDTO(enabled: true, feedInterval: 12, banner: false),
      );
      expect(AdsConfigDTO.fromMap(const {'intervaloFeed': 2}).feedInterval, 8);
      expect(AdsConfigDTO.fromMap(const {'intervaloFeed': 50}).feedInterval, 8);
    });

    test('cache volta igual', () {
      const config = AdsConfigDTO(enabled: true, feedInterval: 6, banner: false);
      expect(AdsConfigDTO.fromCache(config.toCache()), config);
    });

    test('vídeo da troca: desligado e 3 por dia sem o campo; faixa de 1 a 10', () {
      expect(AdsConfigDTO.fromMap(null).videoTrade, isFalse);
      expect(AdsConfigDTO.fromMap(null).tradeVideosPerDay, 3);
      final on = AdsConfigDTO.fromMap(const {'videoTroca': true, 'trocasVideoPorDia': 10});
      expect(on.videoTrade, isTrue);
      expect(on.tradeVideosPerDay, 10);
      expect(AdsConfigDTO.fromMap(const {'trocasVideoPorDia': 0}).tradeVideosPerDay, 3);
      expect(AdsConfigDTO.fromMap(const {'trocasVideoPorDia': 11}).tradeVideosPerDay, 3);
      const config = AdsConfigDTO(videoTrade: true, tradeVideosPerDay: 5);
      expect(config.toMap()['videoTroca'], isTrue);
      expect(config.toMap()['trocasVideoPorDia'], 5);
      expect(AdsConfigDTO.fromCache(config.toCache()), config);
      expect(config.copyWith(videoTrade: false).tradeVideosPerDay, 5);
    });
  });

  group('AdsCubit', () {
    test('desligado: não pede consentimento nem inicia o SDK', () async {
      final service = _FakeService(true);
      final cubit = AdsCubit(_FakeConfig([const Right(AdsConfigDTO())]), service);
      await cubit.start();
      expect(service.starts, 0);
      expect(cubit.state.ready, isFalse);
      await cubit.close();
    });

    test('ligado: inicia o SDK e fica pronto', () async {
      final service = _FakeService(true);
      final cubit = AdsCubit(_FakeConfig([const Right(AdsConfigDTO(enabled: true, feedInterval: 10))]), service);
      await cubit.start();
      await cubit.start();
      expect(service.starts, 1);
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.config.feedInterval, 10);
      await cubit.close();
    });

    test('sem consentimento: não fica pronto', () async {
      final cubit = AdsCubit(_FakeConfig([const Right(AdsConfigDTO(enabled: true))]), _FakeService(false));
      await cubit.start();
      expect(cubit.state.ready, isFalse);
      await cubit.close();
    });

    test('falha ao ler a configuração: segue desligado', () async {
      final service = _FakeService(true);
      final cubit = AdsCubit(_FakeConfig([Left(ErrorWithMessage('erro'))]), service);
      await cubit.start();
      expect(cubit.state.config.enabled, isFalse);
      expect(service.starts, 0);
      await cubit.close();
    });
  });
}
