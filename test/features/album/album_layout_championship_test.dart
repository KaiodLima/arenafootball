import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';

String _title(int n) => 'Página $n';
String _name(int n) => 'Figurinha $n';

const _event = AlbumEventDTO(
  id: 'ev',
  title: 'Copa',
  kind: AlbumKind.championship,
  championshipDocId: 'c1',
  championshipTitle: 'Copa Floresta',
  championshipLogo: 'https://logo',
  pages: [AlbumPageDef(id: 'p1', title: 'Artilheiros'), AlbumPageDef(id: 'p2', title: 'Goleiros')],
  perPage: 3,
);

StickerDTO _s(String id, String page, int order) =>
    StickerDTO(id: id, pageId: page, name: id, order: order, imageUrl: 'https://$id');

void main() {
  test('DTO: o tipo campeonato vai e volta pelo mapa; o por times não grava os campos novos', () {
    final map = _event.toMap();
    expect(map['tipo'], 'campeonato');
    expect(map['paginas'], [
      {'id': 'p1', 'titulo': 'Artilheiros'},
      {'id': 'p2', 'titulo': 'Goleiros'},
    ]);
    final back = AlbumEventDTO.fromMap('ev', map);
    expect(back.isChampionship, isTrue);
    expect(back.pages, _event.pages);
    expect(back.perPage, 3);
    expect(back.championshipLogo, 'https://logo');

    final teams = const AlbumEventDTO(title: 'Times').toMap();
    expect(teams.containsKey('tipo'), isFalse);
    expect(AlbumEventDTO.fromMap('x', teams).isChampionship, isFalse);

    final sticker = _s('a', 'p1', 1).copyWith(caption: 'Atacante');
    expect(sticker.toMap()['idPagina'], 'p1');
    expect(sticker.toMap()['legenda'], 'Atacante');
    expect(sticker.pageKey, 'p1');
    expect(sticker.subtitle, 'Atacante');
    expect(const StickerDTO(teamId: 't1', team: 'Alfa').pageKey, 't1');
    expect(const StickerDTO(teamId: 't1', team: 'Alfa').toMap().containsKey('idPagina'), isFalse);
  });

  test('páginas na ordem do evento, pela chave da página; vazias só no editor', () {
    final stickers = [_s('b', 'p2', 1), _s('a', 'p1', 2), _s('c', 'p1', 1)];
    final pages = AlbumLayout.pages(_event, stickers);
    expect(pages.map((p) => p.team), ['Artilheiros', 'Goleiros']);
    expect(pages.first.stickers.map((s) => s.id), ['c', 'a']);

    final onlyFirst = AlbumLayout.pages(_event, [_s('a', 'p1', 1)]);
    expect(onlyFirst.map((p) => p.teamId), ['p1']);
    expect(AlbumLayout.pages(_event, [_s('a', 'p1', 1)], includeEmpty: true).map((p) => p.teamId), ['p1', 'p2']);

    // Numeração em sequência, página por página.
    final renumbered = AlbumLayout.renumber(_event, stickers);
    expect({for (final s in renumbered) s.id: s.number}, {'c': 1, 'a': 2, 'b': 3});
  });

  test('pageDefs: mantém as que existem, acrescenta com id novo e corta do fim', () {
    final more = ChampionshipAlbumLayout.pageDefs(4, _event.pages, defaultTitle: _title);
    expect(more.map((p) => p.id), ['p1', 'p2', 'p3', 'p4']);
    expect(more[2].title, 'Página 3');
    expect(more.first.title, 'Artilheiros');
    final less = ChampionshipAlbumLayout.pageDefs(1, _event.pages, defaultTitle: _title);
    expect(less, [_event.pages.first]);
    // Id já usado (página do meio cortada antes) não se repete.
    final gap = ChampionshipAlbumLayout.pageDefs(2, const [AlbumPageDef(id: 'p2', title: 'X')], defaultTitle: _title);
    expect(gap.map((p) => p.id), ['p2', 'p1']);
    expect(ChampionshipAlbumLayout.pageDefs(99, const [], defaultTitle: _title).length, AlbumEventDTO.maxPages);
  });

  test('reduzir: não corta página com figurinha nem baixa as vagas abaixo do que a página tem', () {
    final stickers = [_s('a', 'p1', 1), _s('b', 'p1', 2), _s('c', 'p2', 1)];
    expect(ChampionshipAlbumLayout.blockingPage(_event, stickers, 2, 3), isNull);
    expect(ChampionshipAlbumLayout.blockingPage(_event, stickers, 1, 3)?.id, 'p2');
    expect(ChampionshipAlbumLayout.blockingPage(_event, stickers, 2, 1)?.id, 'p1');
    expect(ChampionshipAlbumLayout.blockingPage(_event, [_s('a', 'p1', 1)], 1, 1), isNull);
  });

  test('fotos: preenchem só as vagas livres, em ordem, com o nome da vaga', () {
    final existing = [_s('a', 'p1', 4)];
    expect(ChampionshipAlbumLayout.freeSlots('p1', existing, 3), 2);
    final added = ChampionshipAlbumLayout.fromPhotos(
      pageId: 'p1',
      imageUrls: ['u1', 'u2', 'u3'],
      existing: existing,
      perPage: 3,
      defaultName: _name,
    );
    expect(added.map((s) => s.imageUrl), ['u1', 'u2']);
    expect(added.map((s) => s.name), ['Figurinha 2', 'Figurinha 3']);
    expect(added.map((s) => s.order), [5, 6]);
    expect(added.every((s) => s.pageId == 'p1' && s.teamId.isEmpty), isTrue);
    expect(
      ChampionshipAlbumLayout.fromPhotos(
          pageId: 'p1', imageUrls: ['u'], existing: [...existing, ...added], perPage: 3, defaultName: _name),
      isEmpty,
    );
  });
}
