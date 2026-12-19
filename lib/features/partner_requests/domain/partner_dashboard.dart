import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';

/// Painel da área do parceiro aprovado (regras puras): as vagas de hoje, o
/// que precisa de atenção, os números do desempenho e a ordem dos destaques.
/// Tudo sai do que o `PartnerRequestCubit` já carregou, sem leitura nova.

/// Tipo de vaga do parceiro.
enum PartnerQuotaKind { news, highlights, ads }

/// Uma vaga do parceiro: o limite e quanto já foi usado ([used] nulo = as
/// vagas ainda não carregaram; mostra só o limite).
class PartnerQuota extends Equatable {
  final PartnerQuotaKind kind;
  final int limit;
  final int? used;

  const PartnerQuota({required this.kind, required this.limit, this.used});

  /// As vagas já carregaram.
  bool get known => used != null;

  /// Sem vaga livre (com as vagas carregadas, ou limite 0).
  bool get full => known ? used! >= limit : limit <= 0;

  /// Vagas que sobram (0 sem as vagas carregadas).
  int get free => known ? (limit - used!).clamp(0, limit).toInt() : 0;

  /// Fração usada (0 a 1) para o medidor; cheio = 1.
  double get progress {
    if (full) return 1;
    if (!known || limit <= 0) return 0;
    return (used! / limit).clamp(0, 1).toDouble();
  }

  /// Notícia e publicidade voltam no dia seguinte; o destaque, ao apagar.
  bool get daily => kind != PartnerQuotaKind.highlights;

  /// Cheio não trava a notícia: as próximas vão para o admin aprovar.
  bool get blocksPublishing => full && kind != PartnerQuotaKind.news;

  @override
  List<Object?> get props => [kind, limit, used];
}

/// O que pede uma ação do parceiro.
enum PartnerAttentionKind { expired, expiring, rejected }

/// Item do "Precisa de atenção": destaque vencido/vencendo ou notícia
/// rejeitada pelo admin.
class PartnerAttention extends Equatable {
  final PartnerAttentionKind kind;
  final String id;

  /// Dias que faltam (só no vencendo).
  final int daysLeft;

  /// Vencido: vídeos que faltam para voltar.
  final int videosLeft;

  /// Fim do prazo (vencendo).
  final DateTime? until;
  final HighlightDTO? highlight;
  final PendingNewsDTO? pending;

  const PartnerAttention({
    required this.kind,
    required this.id,
    this.daysLeft = 0,
    this.videosLeft = 0,
    this.until,
    this.highlight,
    this.pending,
  });

  bool get isHighlight => highlight != null;

  @override
  List<Object?> get props => [kind, id, daysLeft, videosLeft, until, highlight, pending];
}

/// Situação do destaque no cartão da aba.
enum PartnerHighlightPhase {
  /// Vencido pelo prazo.
  expired,

  /// No ar, vence em até [PartnerDashboard.expiringDays] dias.
  expiring,

  /// No ar até a data.
  onAir,

  /// Prazo ligado, ainda sem a data (o servidor está gravando).
  scheduling,

  /// No ar, sem prazo.
  live,

  /// Oculto pelo parceiro ("Exibir" desligado).
  hidden,
}

class PartnerHighlightStatus extends Equatable {
  final PartnerHighlightPhase phase;
  final DateTime? until;
  final int daysLeft;

  const PartnerHighlightStatus({required this.phase, this.until, this.daysLeft = 0});

  /// Fora do carrossel (apagado no cartão).
  bool get dimmed => phase == PartnerHighlightPhase.expired || phase == PartnerHighlightPhase.hidden;

  @override
  List<Object?> get props => [phase, until, daysLeft];
}

/// Números do desempenho (do que está carregado).
class PartnerStats extends Equatable {
  /// Destaques no carrossel agora / todos os do parceiro.
  final int highlightsOnAir;
  final int highlightsTotal;

  /// Publicações dos últimos [PartnerDashboard.recentDays] dias (das
  /// carregadas, até 30) e quantas das carregadas estão ocultas.
  final int recentPosts;
  final int hiddenPosts;

  /// Notícias esperando o admin (as rejeitadas não contam).
  final int waiting;

  const PartnerStats({
    this.highlightsOnAir = 0,
    this.highlightsTotal = 0,
    this.recentPosts = 0,
    this.hiddenPosts = 0,
    this.waiting = 0,
  });

  @override
  List<Object?> get props => [highlightsOnAir, highlightsTotal, recentPosts, hiddenPosts, waiting];
}

/// Filtro da aba "Publicações" (no app).
enum PartnerPostFilter {
  all,
  news,
  ads,
  hidden;

  List<NewsDTO> apply(List<NewsDTO> posts) => switch (this) {
        PartnerPostFilter.all => posts,
        PartnerPostFilter.news => posts.where((p) => !p.isAd).toList(),
        PartnerPostFilter.ads => posts.where((p) => p.isAd).toList(),
        PartnerPostFilter.hidden => posts.where((p) => !p.isVisible).toList(),
      };
}

class PartnerDashboard extends Equatable {
  /// No ar e vencendo em até estes dias = "Precisa de atenção".
  static const int expiringDays = 2;

  /// Itens à vista no "Precisa de atenção"; o resto vira "+N".
  static const int maxAttention = 4;

  /// Janela do "Publicações" do desempenho.
  static const int recentDays = 30;

  /// Vagas das permissões ligadas, na ordem notícias · destaques · publicidade.
  final List<PartnerQuota> quotas;

  /// Itens à vista do "Precisa de atenção" (até [maxAttention]).
  final List<PartnerAttention> attention;

  /// Itens que passaram do [maxAttention].
  final int moreAttention;

  final PartnerStats stats;

  /// Destaques na ordem da aba: vencidos e vencendo primeiro, depois no ar,
  /// depois ocultos.
  final List<HighlightDTO> highlights;

  /// Situação de cada destaque pelo id.
  final Map<String, PartnerHighlightStatus> statuses;

  const PartnerDashboard({
    this.quotas = const [],
    this.attention = const [],
    this.moreAttention = 0,
    this.stats = const PartnerStats(),
    this.highlights = const [],
    this.statuses = const {},
  });

  factory PartnerDashboard.of({
    required PartnerPermissions permissions,
    required PartnerSlotUsage? slots,
    required List<HighlightDTO> highlights,
    required List<NewsDTO> posts,
    required List<PendingNewsDTO> pending,
    required HighlightConfigDTO config,
    required DateTime now,
  }) {
    final statuses = {for (final h in highlights) h.id: statusOf(h, config, now)};

    // Precisa de atenção: vencidos, vencendo (o mais perto primeiro) e as
    // notícias rejeitadas.
    final expired = <PartnerAttention>[];
    final expiring = <PartnerAttention>[];
    for (final highlight in highlights) {
      final status = statuses[highlight.id]!;
      if (status.phase == PartnerHighlightPhase.expired) {
        expired.add(PartnerAttention(
          kind: PartnerAttentionKind.expired,
          id: highlight.id,
          videosLeft: HighlightExpiry.of(highlight, config, now).videosLeft,
          highlight: highlight,
        ));
      } else if (status.phase == PartnerHighlightPhase.expiring) {
        expiring.add(PartnerAttention(
          kind: PartnerAttentionKind.expiring,
          id: highlight.id,
          daysLeft: status.daysLeft,
          until: status.until,
          highlight: highlight,
        ));
      }
    }
    expiring.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    final rejected = [
      for (final item in pending)
        if (item.status == PendingNewsStatus.rejected)
          PartnerAttention(kind: PartnerAttentionKind.rejected, id: item.id, pending: item),
    ];
    final allAttention = [...expired, ...expiring, ...rejected];

    final recentFrom = now.subtract(const Duration(days: recentDays));
    return PartnerDashboard(
      quotas: quotasOf(permissions, slots),
      attention: allAttention.take(maxAttention).toList(),
      moreAttention: allAttention.length > maxAttention ? allAttention.length - maxAttention : 0,
      stats: PartnerStats(
        highlightsOnAir: highlights.where((h) => highlightOnCarousel(h, config, now)).length,
        highlightsTotal: highlights.length,
        recentPosts: posts.where((p) => p.date != null && p.date!.isAfter(recentFrom)).length,
        hiddenPosts: posts.where((p) => !p.isVisible).length,
        waiting: pending.where((p) => p.isPending).length,
      ),
      highlights: ordered(highlights, statuses),
      statuses: statuses,
    );
  }

  /// Vagas das permissões ligadas; sem [slots], só o limite.
  static List<PartnerQuota> quotasOf(PartnerPermissions permissions, PartnerSlotUsage? slots) => [
        if (permissions.canNews)
          PartnerQuota(kind: PartnerQuotaKind.news, limit: permissions.newsPerDay, used: slots?.usedNews),
        if (permissions.canHighlightsNow)
          PartnerQuota(
            kind: PartnerQuotaKind.highlights,
            limit: permissions.highlightLimit,
            used: slots?.usedHighlights,
          ),
        if (permissions.canAdsNow)
          PartnerQuota(kind: PartnerQuotaKind.ads, limit: permissions.adsPerDay, used: slots?.usedAds),
      ];

  /// Situação do [highlight]: vencido e oculto pesam mais que o prazo.
  static PartnerHighlightStatus statusOf(HighlightDTO highlight, HighlightConfigDTO config, DateTime now) {
    final expiry = HighlightExpiry.of(highlight, config, now);
    if (expiry.isExpired) return PartnerHighlightStatus(phase: PartnerHighlightPhase.expired, until: expiry.until);
    if (!highlight.isVisible) return const PartnerHighlightStatus(phase: PartnerHighlightPhase.hidden);
    if (expiry.isPending) return const PartnerHighlightStatus(phase: PartnerHighlightPhase.scheduling);
    if (expiry.isActive) {
      final days = expiry.daysLeft(now);
      return PartnerHighlightStatus(
        phase: days <= expiringDays ? PartnerHighlightPhase.expiring : PartnerHighlightPhase.onAir,
        until: expiry.until,
        daysLeft: days,
      );
    }
    return const PartnerHighlightStatus(phase: PartnerHighlightPhase.live);
  }

  /// Vencidos, vencendo (o mais perto primeiro), no ar e ocultos; no empate,
  /// a ordem que veio.
  static List<HighlightDTO> ordered(List<HighlightDTO> highlights, Map<String, PartnerHighlightStatus> statuses) {
    int rank(PartnerHighlightStatus status) => switch (status.phase) {
          PartnerHighlightPhase.expired => 0,
          PartnerHighlightPhase.expiring => 1,
          PartnerHighlightPhase.onAir || PartnerHighlightPhase.scheduling || PartnerHighlightPhase.live => 2,
          PartnerHighlightPhase.hidden => 3,
        };
    final indexed = highlights.asMap().entries.toList()
      ..sort((a, b) {
        final sa = statuses[a.value.id]!;
        final sb = statuses[b.value.id]!;
        final byRank = rank(sa).compareTo(rank(sb));
        if (byRank != 0) return byRank;
        if (sa.phase == PartnerHighlightPhase.expiring) {
          final byDays = sa.daysLeft.compareTo(sb.daysLeft);
          if (byDays != 0) return byDays;
        }
        return a.key.compareTo(b.key);
      });
    return [for (final entry in indexed) entry.value];
  }

  @override
  List<Object?> get props => [quotas, attention, moreAttention, stats, highlights, statuses];
}
