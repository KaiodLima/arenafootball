import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_ranking.dart';
import 'package:arena_soccer/features/share_art/domain/album_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/album_ranking_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/album_ranking_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Prévia em PNG fora do CI:
// ALBUM_RANKING_ART_PREVIEW=1 flutter test test/features/share_art/album_ranking_art_test.dart
// → build/album_ranking_art_previews/<caso>_<modelo>_<formato>.png

const _theme = ArtTheme(
  brandDark: AppColors.primaryDark,
  brand: AppColors.primary,
  accent: AppColors.gold,
  home: AppColors.primary,
  away: AppColors.primaryDark,
);

const _names = [
  'Ana Souza',
  'Bruno Lima',
  'Carlos Eduardo Pereira dos Santos',
  'Daniela Rocha',
  'Eduardo',
  'Fernanda Alves',
  'Gustavo Henrique',
  'Helena',
  'Igor Martins',
  'Joana Dark',
  'Kaio',
  'Lucas',
];
const _collected = [240, 231, 231, 198, 180, 150, 121, 99, 80, 52, 30, 12];

List<AlbumRankingEntryDTO> _top([int count = 12]) => [
      for (var i = 0; i < count; i++)
        AlbumRankingEntryDTO(
          userId: 'u$i',
          name: _names[i],
          collected: _collected[i],
          rares: i < 3 ? 3 - i : 0,
          complete: _collected[i] == 240,
        ),
    ];

AlbumRankingArtData _data({int count = 12, String userId = 'u5', AlbumRankingEntryDTO? me, int? myPosition}) =>
    AlbumRankingArtData.of(
      view: AlbumRankingView(top: _top(count), me: me, myPosition: myPosition),
      total: 240,
      eventTitle: 'Copa Floresta 2026',
      userId: userId,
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
  'normal': _data(),
  'curto': _data(count: 2, userId: 'u1'),
  'lider': _data(userId: 'u0'),
  'fora': _data(
    userId: 'zz',
    me: const AlbumRankingEntryDTO(userId: 'zz', name: 'Zeca', collected: 5),
    myPosition: 61,
  ),
};

void main() {
  test('dados: top 10, a conta destacada, completo, % e quem ela persegue', () {
    final data = _data();
    expect(data.rows.length, AlbumRankingArtData.maxRows);
    expect(data.rows.map((r) => r.position).take(3), [1, 2, 3]);
    expect(data.rows.first.complete, isTrue);
    expect(data.rows.first.fraction, 1);
    expect(data.rows[5].mine, isTrue);
    expect(data.collectors, 12);
    expect(data.collectorsCapped, isFalse);
    expect(data.mine!.position, 6);
    expect(data.mine!.collected, 150);
    expect(data.mine!.chaseName, 'Eduardo');
    expect(data.mine!.chaseGap, 31);
    expect(data.percentText(150), '62%');
    expect(data.link, 'https://arenasoccerflutter.web.app/album');
    expect(data.availableTemplates, AlbumRankingArtTemplate.values);
    expect(data.defaultTemplate, AlbumRankingArtTemplate.podium);
  });

  test('fora do top: posição da conta e persegue o último do top; líder não persegue', () {
    final out = _cases['fora']!;
    expect(out.rows.any((r) => r.mine), isFalse);
    expect(out.mine!.position, 61);
    expect(out.mine!.chaseName, 'Lucas');
    expect(out.mine!.chaseGap, 8);
    final leader = _cases['lider']!;
    expect(leader.mine!.leads, isTrue);
    expect(leader.mine!.complete, isTrue);
    // Convidado: sem "Minha posição".
    final guest = _data(userId: '');
    expect(guest.mine, isNull);
    expect(guest.availableTemplates, isNot(contains(AlbumRankingArtTemplate.mine)));
    // Poucos: sem pódio.
    final short = _cases['curto']!;
    expect(short.availableTemplates, isNot(contains(AlbumRankingArtTemplate.podium)));
    expect(short.defaultTemplate, AlbumRankingArtTemplate.table);
    final cubit = AlbumRankingArtCubit(guest);
    cubit.selectTemplate(AlbumRankingArtTemplate.mine);
    expect(cubit.state.template, AlbumRankingArtTemplate.podium);
    cubit.close();
  });

  testWidgets('texto de compartilhar: top 3 ou a posição da conta, com o link do álbum', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final top = albumRankingShareText(l10n, _data(), AlbumRankingArtTemplate.podium);
    expect(top, contains('Ranking de colecionadores do álbum Copa Floresta 2026'));
    expect(top, contains('1º Ana Souza (240/240), 2º Bruno Lima (231/240)'));
    expect(top, endsWith('https://arenasoccerflutter.web.app/album'));
    final mine = albumRankingShareText(l10n, _data(), AlbumRankingArtTemplate.mine);
    expect(mine, contains('Estou em 6º no ranking de colecionadores do álbum Copa Floresta 2026, com 150 de 240'));
  });

  testWidgets('botão "Compartilhar ranking" na aba Ranking só com o callback', (tester) async {
    var shared = 0;
    Widget section({VoidCallback? onShare}) => _app(SingleChildScrollView(
          child: AlbumRankingSection(
            view: AlbumRankingView(top: _top(4)),
            loading: false,
            total: 240,
            userId: 'u1',
            onRefresh: () {},
            onShare: onShare,
          ),
        ));
    await tester.pumpWidget(section());
    expect(find.byKey(const ValueKey('album-ranking-share-art')), findsNothing);
    await tester.pumpWidget(section(onShare: () => shared++));
    await tester.tap(find.byKey(const ValueKey('album-ranking-share-art')));
    expect(shared, 1);
  });

  testWidgets('4 modelos × 4 formatos desenham sem estouro', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in entry.value.availableTemplates) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(_app(AlbumRankingArt(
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
    await tester.pumpWidget(_app(AlbumRankingArt(
      data: _data(),
      template: AlbumRankingArtTemplate.mine,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(_theme),
    )));
    expect(find.text('6º'), findsWidgets);
    expect(find.text('150 DE 240 FIGURINHAS'), findsOneWidget);
    expect(find.text('FALTAM 31 FIGURINHAS PARA PASSAR EDUARDO'), findsOneWidget);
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
    Directory('build/album_ranking_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in entry.value.availableTemplates) {
        for (final format in ArtFormat.values) {
          if (entry.key != 'normal' && format != ArtFormat.feed) continue;
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            AlbumRankingArt(
              data: entry.value,
              template: template,
              format: format,
              colors: ArtPalette.arena.resolve(_theme),
            ),
            boundary: key,
          ));
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/album_ranking_art_previews/${entry.key}_${template.name}_${format.name}.png')
              .writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['ALBUM_RANKING_ART_PREVIEW'] != '1');
}
