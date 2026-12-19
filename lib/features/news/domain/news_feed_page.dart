import 'package:arena_soccer/core/firebase/test_content.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';

/// Tamanho de cada página do feed (a primeira, ao vivo, e as antigas).
const int newsFeedPageSize = 20;

/// Uma página do feed já filtrada para exibição. [lastId] é o último item
/// cru da consulta (cursor da próxima página, mesmo que esteja oculto) e
/// [hasMore] diz se a consulta veio cheia (pode haver mais).
class NewsFeedPage {
  final List<NewsDTO> news;
  final String? lastId;
  final bool hasMore;

  const NewsFeedPage({required this.news, this.lastId, this.hasMore = false});

  factory NewsFeedPage.fromRaw(List<NewsDTO> raw, {required int limit}) {
    return NewsFeedPage(
      news: raw.where(_visibleInFeed).toList(),
      lastId: raw.isEmpty ? null : raw.last.id,
      hasMore: raw.length >= limit,
    );
  }

  /// Cards de gol, de resultado, de votação, de evento, de inscrição, de campeão, do Fantasy e de publicidade só aparecem com
  /// `exibir == "true"`. Notícias comuns aparecem sempre (como no app antigo).
  static bool _visibleInFeed(NewsDTO item) => TestContent.allows(item.isTest) && _shown(item);

  static bool _shown(NewsDTO item) => (item.isGoal ||
          item.isResult ||
          item.isVoteCall ||
          item.isAd ||
          item.isLive ||
          item.isBookingCard ||
          item.isEvent ||
          item.isRegistration ||
          item.isChampion ||
          item.isFantasyRound)
      ? item.isVisible
      : true;
}
