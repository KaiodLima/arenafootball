import 'package:arena_soccer/core/firebase/hidden_content.dart';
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

  /// Cards de gol, de resultado, de votação, ao vivo, do vermelho, de evento,
  /// de inscrição, de campeão e do Fantasy só aparecem com `exibir == "true"`.
  /// Publicidade e notícia comum com autor (`idAutor`) ocultas aparecem só para
  /// o autor e o admin (`HiddenContent`). Notícia comum sem autor (antiga)
  /// aparece sempre, como no app antigo.
  static bool _visibleInFeed(NewsDTO item) => TestContent.allows(item.isTest) && _shown(item);

  static bool _shown(NewsDTO item) {
    if (item.isVisible) return true;
    if (item.isHiddenPost) return HiddenContent.allows(item.authorId);
    // Card especial oculto e publicidade oculta sem autor: ninguém vê.
    return !item.isSpecialCard && !item.isAd;
  }
}
