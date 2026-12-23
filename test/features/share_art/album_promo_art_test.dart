import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/page/album_promo_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Prévia em PNG fora do CI:
// ALBUM_PROMO_ART_PREVIEW=1 flutter test test/features/share_art/album_promo_art_test.dart
// → build/album_promo_art_previews/<caso>_<modelo>_<formato>.png (ART_PALETTE muda a paleta)

const _theme = ArtTheme(
  brandDark: AppColors.primaryDark,
  brand: AppColors.primary,
  accent: AppColors.gold,
  home: AppColors.primary,
  away: AppColors.primaryDark,
);

const _teams = ['t1', 't2', 't3'];
const _teamNames = ['Tigres do Sertão', 'Leões FC', 'Unidos da Vila'];
const _colors = [Color(0xFFC62828), Color(0xFF1565C0), Color(0xFF2E7D32)];
const _names = [
  'João Pedro Silva',
  'Carlos Eduardo',
  'Bruno Henrique Souza',
  'Neymar',
  'Lucas Andrade',
  'Rafael Lima',
  'Mateus Rocha',
  'Diego Alves',
  'Pedro Paulo',
  'Thiago',
  'Gabriel Barbosa',
  'Renato Augusto',
];

/// Álbum por times: um escudo + 4 atletas por time, 2 raras, um sem foto.
List<StickerDTO> _stickers({bool photos = true}) {
  final list = <StickerDTO>[];
  var number = 1;
  for (var t = 0; t < _teams.length; t++) {
    list.add(StickerDTO(
      id: 'c$t',
      number: number++,
      kind: StickerKind.crest,
      name: _teamNames[t],
      teamId: _teams[t],
      team: _teamNames[t],
      imageUrl: 'https://x/crest_$t.png',
    ));
    for (var i = 0; i < 4; i++) {
      final n = t * 4 + i;
      list.add(StickerDTO(
        id: 'a$n',
        number: number++,
        name: _names[n],
        teamId: _teams[t],
        team: _teamNames[t],
        imageUrl: photos && n != 5 ? 'https://x/photo_$n.png' : '',
        rare: n == 6 || n == 9,
      ));
    }
  }
  return list;
}

AlbumPromoStyle _styleOf(String teamId) {
  final i = _teams.indexOf(teamId).clamp(0, 2);
  return AlbumPromoStyle(
      accent: _colors[i], second: Color.lerp(_colors[i], Colors.black, 0.35)!, crestUrl: 'https://x/crest_$i.png');
}

AlbumPromoArtData _data({
  bool photos = true,
  bool trade = true,
  String title = 'Copa Floresta 2026',
  List<StickerDTO>? stickers,
}) =>
    AlbumPromoArtData.of(
      event: AlbumEventDTO(
        id: 'e1',
        title: title,
        active: true,
        teamIds: _teams,
        teams: _teamNames,
        total: 240,
        tradeSize: trade ? 5 : 0,
      ),
      stickers: stickers ?? _stickers(photos: photos),
      styleOf: _styleOf,
    );

AlbumPromoArtData _championship() => AlbumPromoArtData.of(
      event: const AlbumEventDTO(
        id: 'e2',
        title: 'Álbum da Copa Verde de Futebol Amador Intermunicipal',
        active: true,
        kind: AlbumKind.championship,
        championshipLogo: 'https://x/logo.png',
        pages: [AlbumPageDef(id: 'p1', title: 'Abertura'), AlbumPageDef(id: 'p2', title: 'Finais')],
        total: 40,
        perPack: 4,
      ),
      stickers: [
        for (var i = 0; i < 6; i++)
          StickerDTO(
              id: 's$i',
              number: i + 1,
              name: _names[i],
              pageId: i < 3 ? 'p1' : 'p2',
              imageUrl: 'https://x/photo_$i.png'),
      ],
      styleOf: (_) => const AlbumPromoStyle(
          accent: AppColors.primary, second: AppColors.primaryDark, crestUrl: 'https://x/logo.png'),
    );

final _cases = {
  'times': _data(),
  'campeonato': _championship(),
  'semfoto': _data(photos: false, trade: false),
  'vazio': _data(stickers: const [], title: 'Álbum Relâmpago'),
};

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Future<MemoryImage> _image(int w, int h, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(bytes!.buffer.asUint8List());
}

Widget _app(Widget child, {Key? boundary}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: Center(child: RepaintBoundary(key: boundary, child: child))),
    );

void main() {
  test('dados: vitrine com raras primeiro, depois atletas alternando os times; números', () {
    final data = _cases['times']!;
    final ids = data.featured.map((f) => f.sticker.id).toList();
    expect(ids.take(2), ['a6', 'a9']);
    // Atletas com foto, um de cada time por volta (o a5 não tem foto).
    expect(ids.skip(2).take(3), ['a0', 'a4', 'a8']);
    expect(ids, hasLength(AlbumPromoArtData.maxFeatured));
    expect(ids, isNot(contains('a5')));
    expect(data.featured.first.style.accent, _colors[1]);
    expect((data.total, data.groups, data.rares, data.perPack, data.tradeOn), (240, 3, 2, 5, true));
    expect(data.availableTemplates, AlbumPromoArtTemplate.values);

    final champ = _cases['campeonato']!;
    expect((champ.isChampionship, champ.groups, champ.logoUrl, champ.perPack), (true, 2, 'https://x/logo.png', 4));

    // Sem foto nenhuma: os escudos entram; sem figurinhas, sem a vitrine.
    expect(_cases['semfoto']!.featured.every((f) => f.sticker.kind == StickerKind.crest), isTrue);
    expect(_cases['vazio']!.availableTemplates, [AlbumPromoArtTemplate.launch, AlbumPromoArtTemplate.pack]);
  });

  test('texto: figurinhas, pacotinho grátis, troca só ligada e o link', () {
    final l10n = AppLocalizationsPt();
    final text = albumPromoShareText(l10n, _cases['times']!);
    expect(text, contains('"Copa Floresta 2026"'));
    expect(text, contains('240 figurinhas'));
    expect(text, contains('Troque 5 repetidas por 1 pacotinho.'));
    expect(text, endsWith('/album'));
    expect(albumPromoShareText(l10n, _cases['semfoto']!), isNot(contains('Troque')));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in AlbumPromoArtTemplate.values) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(_app(AlbumPromoArt(
            data: entry.value,
            template: template,
            format: format,
            colors: ArtPalette.arena.resolve(_theme),
          )));
          final error = tester.takeException();
          if (error != null) failures.add('${entry.key} ${template.name} ${format.name}: $error');
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(AlbumPromoArt(
      data: _cases['times']!,
      template: AlbumPromoArtTemplate.launch,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(_theme),
    )));
    expect(find.text('O ÁLBUM CHEGOU!'), findsOneWidget);
    expect(find.text('240 FIGURINHAS'), findsOneWidget);
    expect(find.text('1 PACOTINHO GRÁTIS POR DIA'), findsOneWidget);
  });

  testWidgets('prévias', (tester) async {
    await tester.runAsync(() async {
      await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
      await _font('BarlowCondensed', [
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-SemiBold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-Bold.ttf',
      ]);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    final crest = (await tester.runAsync(() => _image(256, 256, (c) {
          c.drawCircle(const Offset(128, 128), 120, Paint()..color = const Color(0xFF111111));
          c.drawCircle(const Offset(128, 128), 104, Paint()..color = const Color(0xFFF9A825));
          c.drawRect(const Rect.fromLTWH(108, 30, 40, 196), Paint()..color = const Color(0xFFFFFFFF));
        })))!;
    final logo = (await tester.runAsync(() => _image(128, 128, (c) {
          c.drawCircle(const Offset(64, 64), 62, Paint()..color = const Color(0xFFC9A227));
          c.drawCircle(const Offset(64, 64), 52, Paint()..color = const Color(0xFF1B5E20));
        })))!;
    final photo = MemoryImage(File('test/fixtures/athlete_cutout.png').readAsBytesSync());
    final previous = AlbumPromoArt.providerFor;
    AlbumPromoArt.providerFor = (url) => url.contains('crest') ? crest : (url.contains('logo') ? logo : photo);
    addTearDown(() => AlbumPromoArt.providerFor = previous);
    final palette = ArtPalette.values.firstWhere((p) => p.name == (Platform.environment['ART_PALETTE'] ?? 'arena'));
    Directory('build/album_promo_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in entry.value.availableTemplates) {
        for (final format in ArtFormat.values) {
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            AlbumPromoArt(data: entry.value, template: template, format: format, colors: palette.resolve(_theme)),
            boundary: key,
          ));
          await tester.runAsync(() async {
            for (final element in find.byType(Image).evaluate()) {
              await precacheImage((element.widget as Image).image, element);
            }
          });
          await tester.pump();
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/album_promo_art_previews/${entry.key}_${template.name}_${format.name}.png')
              .writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['ALBUM_PROMO_ART_PREVIEW'] != '1');
}
