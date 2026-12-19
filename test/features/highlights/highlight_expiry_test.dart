import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';

void main() {
  final now = DateTime.utc(2026, 12, 19, 15); // 12:00 em Brasília
  const on = HighlightConfigDTO(enabled: true, reactivateVideos: 3, reactivateDays: 5, videosPerDay: 2);
  HighlightDTO partner({DateTime? until, bool visible = true, bool expired = false, int videos = 0}) => HighlightDTO(
        id: 'dest0_p1',
        title: 'Loja',
        isVisible: visible,
        authorId: 'p1',
        expiresAt: until,
        expired: expired,
        reactivateVideos: videos,
      );

  group('HighlightExpiry.of', () {
    test('sem prazo: admin ou prazo desligado', () {
      const admin = HighlightDTO(id: 'g1', isVisible: true);
      expect(HighlightExpiry.of(admin, on, now).phase, HighlightExpiryPhase.noLimit);
      expect(
        HighlightExpiry.of(partner(until: now.subtract(const Duration(days: 1))), const HighlightConfigDTO(), now)
            .phase,
        HighlightExpiryPhase.noLimit,
      );
      expect(HighlightExpiry.of(partner(), const HighlightConfigDTO(), now).phase, HighlightExpiryPhase.noLimit);
    });

    test('pendente: prazo ligado, destaque do parceiro ainda sem exibeAte', () {
      final expiry = HighlightExpiry.of(partner(), on, now);
      expect(expiry.phase, HighlightExpiryPhase.pending);
      expect(expiry.isPending, isTrue);
      expect(expiry.isExpired, isFalse);
      expect(expiry.isActive, isFalse);
      expect(expiry.hasLimit, isFalse, reason: 'sem data, sem vídeo e sem "Renovar prazo"');
      expect(expiry.daysLeft(now), 0);
      // Vencido pelo servidor continua vencido, mesmo sem exibeAte.
      expect(HighlightExpiry.of(partner(expired: true), on, now).isExpired, isTrue);
      // Continua no carrossel enquanto o prazo é gravado.
      expect(highlightOnCarousel(partner(), on, now), isTrue);
    });

    test('no ar: dias que faltam arredondados para cima', () {
      final expiry = HighlightExpiry.of(partner(until: now.add(const Duration(days: 2, hours: 1))), on, now);
      expect(expiry.isActive, isTrue);
      expect(expiry.daysLeft(now), 3);
      expect(HighlightExpiry.of(partner(until: now.add(const Duration(hours: 3))), on, now).daysLeft(now), 1);
    });

    test('vencido pelo relógio ou pelo servidor, com o progresso dos vídeos', () {
      final byClock = HighlightExpiry.of(partner(until: now, videos: 1), on, now);
      expect(byClock.isExpired, isTrue);
      expect(byClock.videosDone, 1);
      expect(byClock.videosNeeded, 3);
      expect(byClock.videosLeft, 2);
      expect(byClock.reactivateDays, 5);
      final byServer = HighlightExpiry.of(
          partner(until: now.add(const Duration(days: 1)), visible: false, expired: true, videos: 9), on, now);
      expect(byServer.isExpired, isTrue);
      expect(byServer.videosDone, 3, reason: 'nunca passa do pedido');
    });
  });

  test('highlightOnCarousel: visível e não vencido pelo relógio', () {
    expect(highlightOnCarousel(partner(until: now.add(const Duration(minutes: 1))), on, now), isTrue);
    expect(highlightOnCarousel(partner(until: now.subtract(const Duration(minutes: 1))), on, now), isFalse);
    expect(highlightOnCarousel(partner(visible: false, until: now.add(const Duration(days: 1))), on, now), isFalse);
    // Prazo desligado: o vencido pelo relógio continua.
    expect(
        highlightOnCarousel(partner(until: now.subtract(const Duration(days: 1))), const HighlightConfigDTO(), now),
        isTrue);
  });

  test('highlightVideosLeftToday: conta só o dia de Brasília', () {
    expect(highlightVideosLeftToday(perDay: 2, day: const HighlightVideoDay(), now: now), 2);
    expect(highlightVideosLeftToday(perDay: 2, day: const HighlightVideoDay(day: '2026-12-19', count: 1), now: now), 1);
    expect(highlightVideosLeftToday(perDay: 2, day: const HighlightVideoDay(day: '2026-12-19', count: 5), now: now), 0);
    expect(highlightVideosLeftToday(perDay: 2, day: const HighlightVideoDay(day: '2026-12-18', count: 2), now: now), 2);
    expect(HighlightVideoDay.fromMap({'dia': '2026-12-19', 'qtd': 3}), const HighlightVideoDay(day: '2026-12-19', count: 3));
    expect(HighlightVideoDay.fromMap(null), const HighlightVideoDay());
  });

  group('DTOs', () {
    test('toMap não grava os campos do prazo (só as functions)', () {
      final map = partner(until: now, expired: true, videos: 2).toMap();
      expect(map.containsKey('exibeAte'), isFalse);
      expect(map.containsKey('vencido'), isFalse);
      expect(map.containsKey('videosReativar'), isFalse);
    });

    test('cache guarda o prazo', () {
      final highlight = partner(until: now, expired: true, videos: 2);
      final back = HighlightDTO.fromCache(highlight.toCache());
      expect(back.expiresAt!.isAtSameMomentAs(now), isTrue);
      expect(back.expired, isTrue);
      expect(back.reactivateVideos, 2);
    });

    test('HighlightConfigDTO: sem o doc = desligado; fora da faixa = padrão', () {
      expect(HighlightConfigDTO.fromMap(null), const HighlightConfigDTO());
      final config = HighlightConfigDTO.fromMap({
        'prazoAtivo': true,
        'diasIniciais': 61,
        'videosReativar': 4,
        'diasReativar': 0,
        'diasPorVideo': 2,
        'videosPorDia': 20,
      });
      expect(config.enabled, isTrue);
      expect(config.initialDays, HighlightConfigDTO.defaultInitialDays);
      expect(config.reactivateVideos, 4);
      expect(config.reactivateDays, HighlightConfigDTO.defaultReactivateDays);
      expect(config.daysPerVideo, 2);
      expect(config.videosPerDay, 20);
      expect(HighlightConfigDTO.fromMap(config.toMap()), config);
    });
  });
}
