import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';

/// Modelos da arte de divulgação do álbum.
enum AlbumPromoArtTemplate { launch, pack, showcase }

/// Cores e escudo da figurinha na arte (os mesmos da capa do álbum).
class AlbumPromoStyle extends Equatable {
  final Color accent;
  final Color second;
  final String crestUrl;

  const AlbumPromoStyle({required this.accent, required this.second, this.crestUrl = ''});

  @override
  List<Object?> get props => [accent, second, crestUrl];
}

/// Uma figurinha da vitrine com as cores dela.
class AlbumPromoSticker extends Equatable {
  final StickerDTO sticker;
  final AlbumPromoStyle style;

  const AlbumPromoSticker(this.sticker, this.style);

  @override
  List<Object?> get props => [sticker, style];
}

/// "Divulgar álbum" (admin): o evento do álbum com os números e as
/// figurinhas em destaque, montado do que a capa já carregou (sem leitura).
class AlbumPromoArtData extends Equatable {
  /// Figurinhas da vitrine (no máximo).
  static const int maxFeatured = 9;

  final String title;
  final String description;

  /// Logo do campeonato (álbum por campeonato); vazia = sem logo.
  final String logoUrl;
  final bool isChampionship;
  final int total;

  /// Times (por times) ou páginas (por campeonato).
  final int groups;
  final int rares;
  final int perPack;
  final bool tradeOn;
  final int tradeSize;
  final List<AlbumPromoSticker> featured;
  final String link;

  const AlbumPromoArtData({
    required this.title,
    this.description = '',
    this.logoUrl = '',
    this.isChampionship = false,
    this.total = 0,
    this.groups = 0,
    this.rares = 0,
    this.perPack = AlbumEventDTO.defaultPerPack,
    this.tradeOn = false,
    this.tradeSize = 0,
    this.featured = const [],
    this.link = albumLink,
  });

  /// Do [event] e das [stickers] da capa, com as cores de cada página pelo
  /// [styleOf] (id do time ou da página). Vitrine: as raras com foto, depois
  /// os atletas com foto alternando os times e, por fim, os escudos.
  factory AlbumPromoArtData.of({
    required AlbumEventDTO event,
    required List<StickerDTO> stickers,
    required AlbumPromoStyle Function(String teamId) styleOf,
  }) {
    bool hasPhoto(StickerDTO s) => s.imageUrl.isNotEmpty;
    final ordered = [...stickers]..sort((a, b) => a.number.compareTo(b.number));
    final picked = <StickerDTO>[];
    void add(StickerDTO s) {
      if (picked.length < maxFeatured && !picked.contains(s)) picked.add(s);
    }

    for (final s in ordered.where((s) => s.rare && hasPhoto(s))) {
      add(s);
    }
    // Atletas com foto, um de cada página por volta (variedade de times).
    final byPage = <String, List<StickerDTO>>{};
    for (final s in ordered.where((s) => s.kind == StickerKind.athlete && hasPhoto(s) && !s.rare)) {
      byPage.putIfAbsent(s.pageKey, () => []).add(s);
    }
    final queues = byPage.values.toList();
    for (var round = 0; picked.length < maxFeatured; round++) {
      var any = false;
      for (final queue in queues) {
        if (round < queue.length) {
          add(queue[round]);
          any = true;
        }
      }
      if (!any) break;
    }
    for (final s in ordered.where((s) => s.kind == StickerKind.crest && hasPhoto(s))) {
      add(s);
    }

    final pages = event.isChampionship
        ? (event.pages.isNotEmpty ? event.pages.length : stickers.map((s) => s.pageKey).toSet().length)
        : (event.teamIds.isNotEmpty ? event.teamIds.length : stickers.map((s) => s.teamId).toSet().length);
    return AlbumPromoArtData(
      title: event.title,
      description: event.description.trim(),
      logoUrl: event.isChampionship ? event.championshipLogo : '',
      isChampionship: event.isChampionship,
      total: event.total > 0 ? event.total : stickers.length,
      groups: pages,
      rares: stickers.where((s) => s.rare).length,
      perPack: event.perPack,
      tradeOn: event.tradeOn,
      tradeSize: event.tradeSize,
      featured: [for (final s in picked) AlbumPromoSticker(s, styleOf(s.pageKey))],
    );
  }

  /// Vitrine só com figurinhas para mostrar.
  List<AlbumPromoArtTemplate> get availableTemplates => [
        AlbumPromoArtTemplate.launch,
        AlbumPromoArtTemplate.pack,
        if (featured.isNotEmpty) AlbumPromoArtTemplate.showcase,
      ];

  /// URLs para pré-carregar (fotos, escudos e a logo).
  Set<String> get imageUrls => {
        if (logoUrl.isNotEmpty) logoUrl,
        for (final f in featured) ...[
          if (f.sticker.imageUrl.isNotEmpty) f.sticker.imageUrl,
          if (f.style.crestUrl.isNotEmpty) f.style.crestUrl,
        ],
      };

  @override
  List<Object?> get props =>
      [title, description, logoUrl, isChampionship, total, groups, rares, perPack, tradeOn, tradeSize, featured, link];
}
