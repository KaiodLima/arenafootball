import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';

/// Pontos de troca do álbum: todo pacotinho aberto dá
/// [AlbumEventDTO.pointsPerPack] pontos e o saldo compra uma figurinha que
/// ainda falta, escolhida pela conta (a rara tem o preço próprio). As mesmas
/// regras da function (`redeemRefusal` em `functions/src/album.ts`).
class AlbumPoints {
  final AlbumEventDTO event;
  final UserAlbumDTO album;

  const AlbumPoints(this.event, this.album);

  /// Os pontos estão ligados no evento.
  bool get enabled => event.pointsOn;

  /// O vídeo premiado dá pontos neste álbum (ligado no evento e álbum ainda
  /// incompleto); os vídeos do dia vêm da config dos anúncios.
  bool get canEarnByVideo => event.pointsVideoOn && !album.complete;

  /// Saldo da conta neste álbum.
  int get balance => album.points;

  /// Preço da figurinha [sticker].
  int costOf(StickerDTO sticker) => sticker.rare ? event.rareCost : event.stickerCost;

  /// Dá para resgatar [sticker]: pontos ligados, ainda não colada e saldo suficiente.
  bool canRedeem(StickerDTO sticker) => enabled && !album.has(sticker.id) && balance >= costOf(sticker);

  /// Quanto falta para a comum (0 = já dá).
  int get missingForCheapest {
    final left = event.stickerCost - balance;
    return left > 0 ? left : 0;
  }

  /// Progresso (0 a 1) até o preço da comum.
  double get progressToCheapest =>
      event.stickerCost <= 0 ? 1 : (balance / event.stickerCost).clamp(0, 1).toDouble();

  /// As que faltam, por página, na ordem do álbum (páginas sem nenhuma faltando ficam de fora).
  static List<AlbumTeamPage> missing(AlbumEventDTO event, List<StickerDTO> stickers, UserAlbumDTO album) => [
        for (final page in AlbumLayout.pages(event, stickers))
          if (page.stickers.any((s) => !album.has(s.id)))
            AlbumTeamPage(
              teamId: page.teamId,
              team: page.team,
              stickers: [
                for (final s in page.stickers)
                  if (!album.has(s.id)) s,
              ],
            ),
      ];

  /// Filtra as páginas [pages] pela busca [query] (nome, número, time ou
  /// legenda, sem acento e sem maiúsculas).
  static List<AlbumTeamPage> search(List<AlbumTeamPage> pages, String query) {
    final q = _plain(query.trim());
    if (q.isEmpty) return pages;
    return [
      for (final page in pages)
        if (_plain(page.team).contains(q))
          page
        else if (page.stickers.any((s) => _matches(s, q)))
          AlbumTeamPage(
            teamId: page.teamId,
            team: page.team,
            stickers: [
              for (final s in page.stickers)
                if (_matches(s, q)) s,
            ],
          ),
    ];
  }

  static bool _matches(StickerDTO s, String q) =>
      _plain(s.name).contains(q) || '${s.number}' == q || _plain(s.subtitle).contains(q);

  static String _plain(String value) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = value.toLowerCase();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }
}
