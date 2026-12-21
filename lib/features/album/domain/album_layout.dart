import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';

/// Uma página do álbum: um time e as figurinhas dele (escudo primeiro) ou,
/// no álbum por campeonato, uma página livre.
class AlbumTeamPage extends Equatable {
  /// Chave da página: o id do time ou, no álbum por campeonato, o id da
  /// página (`StickerDTO.pageKey`).
  final String teamId;

  /// Nome do time ou o título da página.
  final String team;
  final List<StickerDTO> stickers;

  const AlbumTeamPage({required this.teamId, required this.team, required this.stickers});

  /// Coladas desta página no álbum [album].
  int collected(UserAlbumDTO album) => stickers.where((s) => album.has(s.id)).length;

  bool isComplete(UserAlbumDTO album) => stickers.isNotEmpty && collected(album) == stickers.length;

  /// Figurinhas coladas da página, na ordem (o "folhear" da tela de detalhe).
  List<StickerDTO> collectedStickers(UserAlbumDTO album) => stickers.where((s) => album.has(s.id)).toList();

  @override
  List<Object?> get props => [teamId, team, stickers];
}

/// Organização do álbum: páginas por time, numeração e figurinhas geradas do
/// elenco (admin).
class AlbumLayout {
  const AlbumLayout._();

  /// Escudo primeiro; depois a ordem e o nome.
  static int _compare(StickerDTO a, StickerDTO b) {
    if (a.kind != b.kind) return a.kind == StickerKind.crest ? -1 : 1;
    final byOrder = a.order.compareTo(b.order);
    return byOrder != 0 ? byOrder : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  /// Páginas na ordem dos times do evento (no álbum por campeonato, as
  /// `paginas` do evento); figurinha fora delas entra numa página no fim (não
  /// some do álbum). [includeEmpty]: as páginas do campeonato sem figurinha
  /// também (o editor do admin); o torcedor só vê as que têm.
  static List<AlbumTeamPage> pages(AlbumEventDTO event, List<StickerDTO> stickers, {bool includeEmpty = false}) {
    final byTeam = <String, List<StickerDTO>>{};
    for (final sticker in stickers) {
      byTeam.putIfAbsent(sticker.pageKey, () => []).add(sticker);
    }
    final pages = <AlbumTeamPage>[];
    if (event.isChampionship) {
      for (final def in event.pages) {
        final list = (byTeam.remove(def.id) ?? [])..sort(_compare);
        if (list.isEmpty && !includeEmpty) continue;
        pages.add(AlbumTeamPage(teamId: def.id, team: def.title, stickers: list));
      }
    }
    for (final teamId in event.isChampionship ? const <String>[] : event.teamIds) {
      final list = (byTeam.remove(teamId) ?? [])..sort(_compare);
      pages.add(AlbumTeamPage(teamId: teamId, team: event.teamName(teamId), stickers: list));
    }
    for (final entry in byTeam.entries) {
      final list = entry.value..sort(_compare);
      pages.add(AlbumTeamPage(teamId: entry.key, team: list.first.team, stickers: list));
    }
    return pages;
  }

  /// Numera o álbum todo em sequência (página por página). Devolve só as
  /// figurinhas cujo número mudou (para gravar).
  static List<StickerDTO> renumber(AlbumEventDTO event, List<StickerDTO> stickers) {
    var number = 0;
    final changed = <StickerDTO>[];
    for (final page in pages(event, stickers)) {
      for (final sticker in page.stickers) {
        number++;
        if (sticker.number != number) changed.add(sticker.copyWith(number: number));
      }
    }
    return changed;
  }

  /// Elenco do time [teamId]/[team] na competição [championshipId] (nula =
  /// elenco geral): a mesma regra das chips do elenco (`PlayerDTO.playsIn`;
  /// atleta antigo, sem inscrições, conta em toda competição do time).
  static List<PlayerDTO> squadIn(
    List<PlayerDTO> players, {
    required int? championshipId,
    required String teamId,
    required String team,
  }) {
    if (championshipId == null) return players;
    return players.where((p) => p.playsIn(championshipId, teamId: teamId, teamName: team)).toList();
  }

  /// Figurinhas novas do time a partir do elenco: o escudo (se ainda não tem)
  /// e cada atleta que ainda não está no álbum (pelo id), com a foto atual.
  static List<StickerDTO> fromSquad({
    required String teamId,
    required String team,
    required String crestUrl,
    required List<PlayerDTO> players,
    required List<StickerDTO> existing,
  }) {
    final mine = existing.where((s) => s.teamId == teamId).toList();
    final hasCrest = mine.any((s) => s.kind == StickerKind.crest);
    final playerIds = {
      for (final s in mine)
        if (s.playerId.isNotEmpty) s.playerId
    };
    var order = mine.fold(0, (max, s) => s.order > max ? s.order : max);
    final sorted = [...players]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return [
      if (!hasCrest) StickerDTO(kind: StickerKind.crest, name: team, teamId: teamId, team: team, imageUrl: crestUrl),
      for (final player in sorted)
        if (!playerIds.contains(player.id))
          StickerDTO(
            kind: StickerKind.athlete,
            name: player.name,
            teamId: teamId,
            team: team,
            playerId: player.id,
            imageUrl: player.imageUrl,
            order: ++order,
          ),
    ];
  }
}

/// Montagem do álbum por campeonato: páginas livres com o mesmo número de
/// vagas, preenchidas pelas fotos que o admin sobe.
class ChampionshipAlbumLayout {
  const ChampionshipAlbumLayout._();

  /// Páginas para [count]: mantém as que existem (ids e títulos), acrescenta
  /// `p<n>` com o título [defaultTitle] e corta do fim.
  static List<AlbumPageDef> pageDefs(
    int count,
    List<AlbumPageDef> existing, {
    required String Function(int number) defaultTitle,
  }) {
    final target = count.clamp(1, AlbumEventDTO.maxPages);
    final pages = existing.take(target).toList();
    final used = existing.map((p) => p.id).toSet();
    var next = 1;
    while (pages.length < target) {
      while (used.contains('p$next')) {
        next++;
      }
      used.add('p$next');
      pages.add(AlbumPageDef(id: 'p$next', title: defaultTitle(pages.length + 1)));
    }
    return pages;
  }

  /// Figurinhas da página [pageId].
  static List<StickerDTO> onPage(String pageId, List<StickerDTO> stickers) =>
      stickers.where((s) => s.pageId == pageId).toList();

  /// Vagas livres da página [pageId] com [perPage] vagas.
  static int freeSlots(String pageId, List<StickerDTO> stickers, int perPage) =>
      (perPage - onPage(pageId, stickers).length).clamp(0, perPage);

  /// Primeira página que impede ficar com [pages] páginas de [perPage]
  /// figurinhas (uma página cortada que tem figurinhas, ou uma página com mais
  /// figurinhas que [perPage]); nula = pode.
  static AlbumPageDef? blockingPage(AlbumEventDTO event, List<StickerDTO> stickers, int pages, int perPage) {
    for (var i = 0; i < event.pages.length; i++) {
      final def = event.pages[i];
      final count = onPage(def.id, stickers).length;
      if (count == 0) continue;
      if (i >= pages || count > perPage) return def;
    }
    return null;
  }

  /// Figurinhas novas da página [pageId] para as fotos [imageUrls], até
  /// acabarem as vagas, com o nome [defaultName] (o número da vaga) e a
  /// ordem depois das que já estão lá.
  static List<StickerDTO> fromPhotos({
    required String pageId,
    required List<String> imageUrls,
    required List<StickerDTO> existing,
    required int perPage,
    required String Function(int slot) defaultName,
  }) {
    final mine = onPage(pageId, existing);
    var order = mine.fold(0, (max, s) => s.order > max ? s.order : max);
    final free = freeSlots(pageId, existing, perPage);
    final result = <StickerDTO>[];
    for (final url in imageUrls.take(free)) {
      order++;
      result.add(StickerDTO(
        kind: StickerKind.athlete,
        name: defaultName(mine.length + result.length + 1),
        pageId: pageId,
        imageUrl: url,
        order: order,
      ));
    }
    return result;
  }
}
