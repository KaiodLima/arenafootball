import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_dashboard.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';

final _now = DateTime.utc(2026, 12, 19, 15);
const _on = HighlightConfigDTO(enabled: true, reactivateVideos: 3);

HighlightDTO _highlight(String id, {DateTime? until, bool visible = true, bool expired = false, int videos = 0}) =>
    HighlightDTO(
      id: id,
      title: id,
      authorId: 'p1',
      isVisible: visible,
      expiresAt: until,
      expired: expired,
      reactivateVideos: videos,
    );

PartnerDashboard _of({
  PartnerPermissions permissions = const PartnerPermissions(),
  PartnerSlotUsage? slots,
  List<HighlightDTO> highlights = const [],
  List<NewsDTO> posts = const [],
  List<PendingNewsDTO> pending = const [],
  HighlightConfigDTO config = _on,
}) =>
    PartnerDashboard.of(
      permissions: permissions,
      slots: slots,
      highlights: highlights,
      posts: posts,
      pending: pending,
      config: config,
      now: _now,
    );

void main() {
  group('vagas', () {
    test('sem as vagas carregadas: só o limite', () {
      final quotas = _of().quotas;
      expect(quotas.map((q) => q.kind), [PartnerQuotaKind.news, PartnerQuotaKind.highlights, PartnerQuotaKind.ads]);
      expect(quotas.map((q) => q.limit), [3, 2, 1]);
      expect(quotas.every((q) => !q.known && !q.full && q.progress == 0), isTrue);
    });

    test('com as vagas: uso, livres e cheio', () {
      final slots = PartnerSlotUsage(
        newsIds: PartnerSlots.newsIds('p1', 3, _now),
        takenNews: {PartnerSlots.newsId('p1', 0, _now)},
        highlightIds: PartnerSlots.highlightIds('p1', 2),
        takenHighlights: PartnerSlots.highlightIds('p1', 2).toSet(),
        adIds: PartnerSlots.adIds('p1', 1, _now),
        takenAds: PartnerSlots.adIds('p1', 1, _now).toSet(),
      );
      final quotas = _of(slots: slots).quotas;
      final news = quotas[0];
      expect([news.used, news.free, news.full], [1, 2, false]);
      expect(news.progress, closeTo(1 / 3, 0.001));
      final highlights = quotas[1];
      expect([highlights.used, highlights.full, highlights.blocksPublishing, highlights.daily], [2, true, true, false]);
      final ads = quotas[2];
      expect([ads.full, ads.blocksPublishing, ads.daily], [true, true, true]);
    });

    test('notícia cheia não trava (vai para aprovação)', () {
      const quota = PartnerQuota(kind: PartnerQuotaKind.news, limit: 3, used: 3);
      expect(quota.full, isTrue);
      expect(quota.blocksPublishing, isFalse);
      expect(quota.progress, 1);
    });

    test('permissão desligada some', () {
      final quotas = _of(permissions: const PartnerPermissions(canNews: false, adsPerDay: 0)).quotas;
      expect(quotas.map((q) => q.kind), [PartnerQuotaKind.highlights]);
      expect(_of(permissions: const PartnerPermissions(canNews: false, canHighlights: false, canAds: false)).quotas,
          isEmpty);
    });
  });

  group('precisa de atenção', () {
    test('vencido, vencendo em até 2 dias e rejeitada, nessa ordem', () {
      final dashboard = _of(
        highlights: [
          _highlight('longe', until: _now.add(const Duration(days: 5))),
          _highlight('dois', until: _now.add(const Duration(days: 1, hours: 20))),
          _highlight('vencido', until: _now.subtract(const Duration(hours: 1)), visible: false, videos: 1),
          _highlight('um', until: _now.add(const Duration(hours: 3))),
        ],
        pending: const [
          PendingNewsDTO(news: NewsDTO(id: 'esp', title: 'Esperando')),
          PendingNewsDTO(news: NewsDTO(id: 'rej', title: 'Recusada'), status: PendingNewsStatus.rejected, reason: 'x'),
        ],
      );
      expect(dashboard.attention.map((a) => a.id), ['vencido', 'um', 'dois', 'rej']);
      expect(dashboard.attention.map((a) => a.kind), [
        PartnerAttentionKind.expired,
        PartnerAttentionKind.expiring,
        PartnerAttentionKind.expiring,
        PartnerAttentionKind.rejected,
      ]);
      expect(dashboard.attention[0].videosLeft, 2);
      expect(dashboard.attention[1].daysLeft, 1);
      expect(dashboard.attention[2].daysLeft, 2);
      expect(dashboard.moreAttention, 0);
    });

    test('3 dias ainda não pede atenção; prazo desligado também não', () {
      final three = _highlight('tres', until: _now.add(const Duration(days: 2, hours: 1)));
      expect(_of(highlights: [three]).attention, isEmpty);
      final old = _highlight('velho', until: _now.subtract(const Duration(days: 1)));
      expect(_of(highlights: [old], config: const HighlightConfigDTO()).attention, isEmpty);
    });

    test('mais de 4: os 4 primeiros e o "+N"', () {
      final dashboard = _of(highlights: [
        for (var i = 0; i < 6; i++) _highlight('v$i', expired: true, visible: false),
      ]);
      expect(dashboard.attention.length, PartnerDashboard.maxAttention);
      expect(dashboard.moreAttention, 2);
    });

    test('oculto que está vencendo não pede atenção', () {
      final hidden = _highlight('oculto', until: _now.add(const Duration(hours: 5)), visible: false);
      expect(_of(highlights: [hidden]).attention, isEmpty);
    });
  });

  test('ordem dos destaques: vencidos, vencendo, no ar e ocultos', () {
    final dashboard = _of(highlights: [
      _highlight('oculto', visible: false),
      _highlight('ar', until: _now.add(const Duration(days: 6))),
      _highlight('vence2', until: _now.add(const Duration(days: 2))),
      _highlight('pendente'),
      _highlight('vencido', expired: true, visible: false),
      _highlight('vence1', until: _now.add(const Duration(hours: 2))),
    ]);
    expect(dashboard.highlights.map((h) => h.id), ['vencido', 'vence1', 'vence2', 'ar', 'pendente', 'oculto']);
    expect(dashboard.statuses['ar']!.phase, PartnerHighlightPhase.onAir);
    expect(dashboard.statuses['pendente']!.phase, PartnerHighlightPhase.scheduling);
    expect(dashboard.statuses['oculto']!.phase, PartnerHighlightPhase.hidden);
    expect(dashboard.statuses['vencido']!.dimmed, isTrue);
    expect(PartnerDashboard.statusOf(_highlight('a'), const HighlightConfigDTO(), _now).phase,
        PartnerHighlightPhase.live);
  });

  test('desempenho: no ar, publicações dos 30 dias, ocultas e aguardando', () {
    final dashboard = _of(
      highlights: [
        _highlight('ar', until: _now.add(const Duration(days: 6))),
        _highlight('oculto', visible: false),
        _highlight('vencido', until: _now.subtract(const Duration(hours: 1))),
      ],
      posts: [
        NewsDTO(id: 'a', date: _now.subtract(const Duration(days: 2)), isVisible: true),
        NewsDTO(id: 'b', date: _now.subtract(const Duration(days: 29)), isVisible: false),
        NewsDTO(id: 'c', date: _now.subtract(const Duration(days: 40)), isVisible: false),
        const NewsDTO(id: 'd', isVisible: true),
      ],
      pending: const [
        PendingNewsDTO(news: NewsDTO(id: 'p')),
        PendingNewsDTO(news: NewsDTO(id: 'r'), status: PendingNewsStatus.rejected),
      ],
    );
    expect(dashboard.stats,
        const PartnerStats(highlightsOnAir: 1, highlightsTotal: 3, recentPosts: 2, hiddenPosts: 2, waiting: 1));
  });

  test('filtro das publicações', () {
    const posts = [
      NewsDTO(id: 'n', isVisible: true),
      NewsDTO(id: 'ad', tag: NewsDTO.adTag, isVisible: true),
      NewsDTO(id: 'oculta', isVisible: false),
    ];
    List<String> ids(PartnerPostFilter f) => f.apply(posts).map((p) => p.id).toList();
    expect(ids(PartnerPostFilter.all), ['n', 'ad', 'oculta']);
    expect(ids(PartnerPostFilter.news), ['n', 'oculta']);
    expect(ids(PartnerPostFilter.ads), ['ad']);
    expect(ids(PartnerPostFilter.hidden), ['oculta']);
  });
}
