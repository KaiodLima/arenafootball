import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/presentation/widgets/champion_card.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/champion_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/page/champion_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI: CHAMPION_ART_PREVIEW=1 flutter test test/features/share_art/champion_art_test.dart
// → build/champion_art_previews/<modelo>_<formato>[_caso].png

NewsDTO _news({String away = 'Leões do Norte', String color = '#C62828', String team = 'Tigres FC'}) => NewsDTO(
      id: 'campeao_doc1',
      tag: 'campeao',
      homeTeam: team,
      homeColor: color,
      awayTeam: away,
      championshipTitle: 'Copa Verde',
      championshipDocId: 'doc1',
      season: '2026',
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
  '': ChampionArtData.ofNews(_news()),
  '_sem_vice': ChampionArtData.ofNews(_news(away: '')),
  '_branco': ChampionArtData.ofNews(_news(color: '#FFFFFF')),
  '_nome_longo': ChampionArtData.ofNews(
      _news(team: 'Associação Atlética Esportiva Floresta do Vale', away: 'Sociedade Esportiva Santo Inácio')),
};

void main() {
  test('dados do card: campeão, vice, competição, temporada e o link do card', () {
    final data = ChampionArtData.ofNews(_news());
    expect(data.champion.name, 'Tigres FC');
    expect(data.champion.primaryColor, '#C62828');
    expect(data.runnerUp?.name, 'Leões do Norte');
    expect(data.championship, 'Copa Verde');
    expect(data.season, '2026');
    expect(data.link, 'https://arenasoccerflutter.web.app/noticia/campeao_doc1');
    expect(ChampionArtData.ofNews(_news(away: '')).runnerUp, isNull);
  });

  test('dados do campeonato encerrado: pódio, logos das artes e o link do card de campeão', () {
    const c = ChampionshipDTO(
      id: 'doc9',
      title: 'Copa Azul',
      season: '2026',
      artLogos: ['https://x/logo.png'],
      closed: true,
      champion: ChampionshipPodiumTeam(name: 'Tigres', imageUrl: 'https://x/t.png', primaryColor: '#FFFFFF'),
      runnerUp: ChampionshipPodiumTeam(name: 'Leões'),
    );
    final data = ChampionArtData.ofChampionship(c)!;
    expect(data.champion.crestUrl, 'https://x/t.png');
    expect(data.runnerUp?.name, 'Leões');
    expect(data.logos, ['https://x/logo.png']);
    expect(data.link, 'https://arenasoccerflutter.web.app/noticia/campeao_doc9');
    expect(ChampionArtData.ofChampionship(const ChampionshipDTO(id: 'x', title: 'y')), isNull);
  });

  testWidgets('texto de compartilhar: campeão, competição, vice e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final text = championShareText(l10n, ChampionArtData.ofNews(_news()));
    expect(text, contains('Tigres FC é campeão! Copa Verde · Temporada 2026'));
    expect(text, contains('Vice: Leões do Norte'));
    expect(text, endsWith('https://arenasoccerflutter.web.app/noticia/campeao_doc1'));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro (com/sem vice, cor clara, nome longo)', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in ChampionArtTemplate.values) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(_app(ChampionTitleArt(
            data: entry.value,
            template: template,
            format: format,
            colors: ArtPalette.teams.resolve(entry.value.theme),
          )));
          final error = tester.takeException();
          if (error != null) failures.add('${template.name} ${format.name}${entry.key}: $error');
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(ChampionTitleArt(
      data: _cases['']!,
      template: ChampionArtTemplate.champion,
      format: ArtFormat.feed,
      colors: ArtPalette.teams.resolve(_cases['']!.theme),
    )));
    expect(find.text('CAMPEÃO'), findsOneWidget);
    expect(find.text('TIGRES FC'), findsOneWidget);
    expect(find.text('VICE: LEÕES DO NORTE'), findsOneWidget);
  });

  testWidgets('card de campeão: a pílula "Compartilhar" chama o onShare', (tester) async {
    var shared = 0;
    await tester.pumpWidget(_app(SingleChildScrollView(
      child: ChampionCard(news: _news(), onTap: () {}, onShare: () => shared++),
    )));
    await tester.tap(find.byKey(const ValueKey('champion-card-share-campeao_doc1')));
    expect(shared, 1);
    await tester.pumpWidget(_app(ChampionCard(news: _news(), onTap: () {})));
    expect(find.byKey(const ValueKey('champion-card-share-campeao_doc1')), findsNothing);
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
    Directory('build/champion_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in ChampionArtTemplate.values) {
        for (final format in ArtFormat.values) {
          if (entry.key.isNotEmpty && format != ArtFormat.feed) continue;
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            ChampionTitleArt(
              data: entry.value,
              template: template,
              format: format,
              colors: ArtPalette.teams.resolve(entry.value.theme),
            ),
            boundary: key,
          ));
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/champion_art_previews/${template.name}_${format.name}${entry.key}.png').writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['CHAMPION_ART_PREVIEW'] != '1');
}
