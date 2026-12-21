import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_ranking_widgets.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_champion_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_champion_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Prévia em PNG fora do CI: FANTASY_CHAMPION_ART_PREVIEW=1 flutter test test/features/share_art/fantasy_champion_art_test.dart
// → build/fantasy_champion_art_previews/<modelo>_<formato>[_caso].png

const _theme = ArtTheme(
  brandDark: AppColors.primaryDark,
  brand: AppColors.primary,
  accent: AppColors.gold,
  home: AppColors.primary,
  away: AppColors.primaryDark,
);

const _ana = FantasyChampionDTO(uid: 'a', name: 'Ana Souza', points: 152.5);
const _entries = [
  FantasyRankingEntry(uid: 'a', name: 'Ana Souza', points: 152.5),
  FantasyRankingEntry(uid: 'b', name: 'Bruno Lima', points: 140),
  FantasyRankingEntry(uid: 'c', name: 'Carla Dias', points: 140),
  FantasyRankingEntry(uid: 'd', name: 'Davi', points: 90),
];

FantasyChampionArtData _data({
  List<FantasyChampionDTO> champions = const [_ana],
  List<FantasyRankingEntry> entries = _entries,
}) =>
    FantasyChampionArtData.of(
      champions: champions,
      entries: entries,
      championship: 'Copa Verde',
      season: '2026',
      participants: 120,
      championshipDocId: 'doc1',
    );

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Widget _app(Widget child, {Key? boundary}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: Center(child: RepaintBoundary(key: boundary, child: child))),
    );

final _cases = {
  '': _data(),
  '_empate': _data(
    champions: const [_ana, FantasyChampionDTO(uid: 'b', name: 'Bruno Lima', points: 152.5)],
  ),
  '_nome_longo': _data(
    champions: const [FantasyChampionDTO(uid: 'x', name: 'Maria Eduarda Albuquerque dos Santos Pereira', points: 88)],
    entries: const [],
  ),
  '_so_campeao': _data(entries: const [FantasyRankingEntry(uid: 'a', name: 'Ana Souza', points: 152.5)]),
};

void main() {
  test('dados: campeão, pódio sem repetir o campeão (empate = mesma colocação) e o link do Fantasy', () {
    final data = _data();
    expect(data.champions.map((c) => c.name), ['Ana Souza']);
    expect(data.podium.map((c) => c.id), ['a', 'b', 'c']);
    expect(data.podium.map((c) => c.rank), [1, 2, 2]);
    expect(data.hasPodium, isTrue);
    expect(data.link, 'https://arenasoccerflutter.web.app/fantasy/doc1');
    expect(_cases['_so_campeao']!.hasPodium, isFalse);
    final tied = _cases['_empate']!;
    expect(tied.tied, isTrue);
    expect(tied.podium.map((c) => c.id), ['a', 'b', 'c']);
    expect(tied.podium.map((c) => c.rank), [1, 1, 3]);
  });

  testWidgets('texto de compartilhar: campeão, competição, pontos e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final text = fantasyChampionShareText(l10n, _data());
    expect(text, contains('Ana Souza é campeão do Arena Fantasy · Copa Verde · Temporada 2026 com 152,5 pts'));
    expect(text, endsWith('https://arenasoccerflutter.web.app/fantasy/doc1'));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro (1, empate, nome longo, só o campeão)', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in FantasyChampionArtTemplate.values) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(_app(FantasyChampionArt(
            data: entry.value,
            template: template,
            format: format,
            colors: ArtPalette.arena.resolve(_theme),
          )));
          final error = tester.takeException();
          if (error != null) failures.add('${template.name} ${format.name}${entry.key}: $error');
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(FantasyChampionArt(
      data: _cases['']!,
      template: FantasyChampionArtTemplate.champion,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(_theme),
    )));
    expect(find.text('CAMPEÃO DO ARENA FANTASY'), findsOneWidget);
    expect(find.text('ANA SOUZA'), findsOneWidget);
    expect(find.text('152,5 PTS'), findsOneWidget);
    expect(find.text('ENTRE 120 PARTICIPANTES'), findsOneWidget);
  });

  testWidgets('cartão do campeão: o botão de compartilhar chama o onShare', (tester) async {
    var shared = 0;
    await tester.pumpWidget(_app(FantasyChampionBanner(champions: const [_ana], onShare: () => shared++)));
    await tester.tap(find.byKey(const ValueKey('fantasy-champion-share')));
    expect(shared, 1);
    await tester.pumpWidget(_app(const FantasyChampionBanner(champions: [_ana])));
    expect(find.byKey(const ValueKey('fantasy-champion-share')), findsNothing);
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
    Directory('build/fantasy_champion_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in FantasyChampionArtTemplate.values) {
        for (final format in ArtFormat.values) {
          if (entry.key.isNotEmpty && format != ArtFormat.feed) continue;
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            FantasyChampionArt(
              data: entry.value,
              template: template,
              format: format,
              colors:
                  (template == FantasyChampionArtTemplate.trophy ? ArtPalette.night : ArtPalette.arena).resolve(_theme),
            ),
            boundary: key,
          ));
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/fantasy_champion_art_previews/${template.name}_${format.name}${entry.key}.png')
              .writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['FANTASY_CHAMPION_ART_PREVIEW'] != '1');
}
