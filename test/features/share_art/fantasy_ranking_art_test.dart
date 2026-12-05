import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_score_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_ranking_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_ranking_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_ranking/fantasy_ranking_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Prévia em PNG fora do CI:
// FANTASY_RANKING_ART_PREVIEW=1 flutter test test/features/share_art/fantasy_ranking_art_test.dart
// → build/fantasy_ranking_art_previews/<tipo>_<modelo>_<formato>.png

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
const _points = <double>[82.5, 76, 76, 61, 58.5, 50, 44, 39.5, 30, 22, 10, 4];

List<FantasyRankingEntry> _entries([int count = 12]) => [
      for (var i = 0; i < count; i++) FantasyRankingEntry(uid: 'u$i', name: _names[i], points: _points[i]),
    ];

FantasyRankingArtData _round({int count = 12, String uid = 'u5', int? position = 6, double? points = 50}) =>
    FantasyRankingArtData.participants(
      kind: FantasyRankingArtKind.round,
      round: 3,
      championship: 'Copa Verde 2026',
      championshipDocId: 'doc1',
      entries: _entries(count),
      uid: uid,
      myPosition: position,
      myPoints: points,
      totalParticipants: 120,
    );

FantasyRankingArtData _overall() => FantasyRankingArtData.participants(
      kind: FantasyRankingArtKind.overall,
      round: 3,
      championship: 'Copa Verde 2026',
      championshipDocId: 'doc1',
      entries: _entries(),
      uid: 'u0',
      myPosition: 1,
      myPoints: 82.5,
      championUids: const {'u0'},
    );

FantasyRankingArtData _athletes() => FantasyRankingArtData.athletes(
      round: 3,
      championship: 'Copa Verde 2026',
      championshipDocId: 'doc1',
      athletes: [
        FantasyAthleteScoreDTO.fromMap(
            'fw', {'nome': 'Ângelo Atacante', 'time': 'Tigres', 'total': 22, 'posicao': 'ata'}),
        FantasyAthleteScoreDTO.fromMap(
            'mf', {'nome': 'Mateus Meia', 'time': 'Tigres', 'total': 18.5, 'posicao': 'mei'}),
        FantasyAthleteScoreDTO.fromMap(
            'cb', {'nome': 'Caio Zagueiro', 'time': 'Leões', 'total': 18.5, 'posicao': 'zag'}),
        FantasyAthleteScoreDTO.fromMap(
            'gk', {'nome': 'Rafael Goleiro', 'time': 'Leões', 'total': 12, 'posicao': 'gol'}),
        FantasyAthleteScoreDTO.fromMap('dm', {'nome': 'Davi Volante', 'total': 9, 'posicao': 'mei'}),
      ],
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
  'rodada': _round(),
  'rodada_curta': _round(count: 2, uid: 'u1', position: 2, points: 76),
  'geral': _overall(),
  'atletas': _athletes(),
};

void main() {
  test('rodada: top 10, empate, a conta destacada, quem ela persegue e o link', () {
    final data = _round();
    expect(data.rows.length, FantasyRankingArtData.maxRows);
    expect(data.rows.map((r) => r.position).take(4), [1, 2, 2, 4]);
    expect(data.rows[1].tied, isTrue);
    expect(data.rows[5].mine, isTrue);
    expect(data.rows.where((r) => r.mine).length, 1);
    expect(data.rows.first.fraction, 1);
    expect(data.participants, 12);
    expect(data.mine, isNotNull);
    expect(data.mine!.position, 6);
    expect(data.mine!.name, 'Fernanda Alves');
    expect(data.mine!.chaseName, 'Eduardo');
    expect(data.mine!.chaseGap, 8.5);
    expect(data.link, 'https://arenasoccerflutter.web.app/fantasy/doc1');
    expect(data.availableTemplates, FantasyRankingArtTemplate.values);
    expect(data.defaultTemplate, FantasyRankingArtTemplate.podium);
  });

  test('sem a conta (convidado ou fora) não há "Minha posição"; poucas linhas sem pódio', () {
    final guest = _round(uid: '', position: null, points: null);
    expect(guest.mine, isNull);
    expect(guest.availableTemplates, isNot(contains(FantasyRankingArtTemplate.mine)));
    final short = _round(count: 2, uid: 'u1', position: 2, points: 76);
    expect(short.availableTemplates, [
      FantasyRankingArtTemplate.table,
      FantasyRankingArtTemplate.leader,
      FantasyRankingArtTemplate.mine,
    ]);
    expect(short.defaultTemplate, FantasyRankingArtTemplate.table);
    // Pedir um modelo fora da lista não muda nada.
    final cubit = FantasyRankingArtCubit(guest);
    cubit.selectTemplate(FantasyRankingArtTemplate.mine);
    expect(cubit.state.template, FantasyRankingArtTemplate.podium);
    cubit.close();
  });

  test('geral: campeão marcado, sem rodada; atletas: posição, time e sem "Minha posição"', () {
    final overall = _overall();
    expect(overall.round, 0);
    expect(overall.rows.first.champion, isTrue);
    expect(overall.mine!.leads, isTrue);
    final athletes = _athletes();
    expect(athletes.rows.map((r) => r.position), [1, 2, 2, 4, 5]);
    expect(athletes.rows.first.team, 'Tigres');
    expect(athletes.rows.first.positionKey, 'ata');
    expect(athletes.mine, isNull);
    expect(athletes.participants, 5);
  });

  testWidgets('texto de compartilhar por tipo e no "Minha posição"', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final round = fantasyRankingShareText(l10n, _round(), FantasyRankingArtTemplate.podium);
    expect(round, contains('Ranking da rodada 3 do Arena Fantasy · Copa Verde 2026'));
    expect(round, contains('1º Ana Souza (82,5 pts), 2º Bruno Lima (76 pts), 2º Carlos Eduardo'));
    expect(round, endsWith('https://arenasoccerflutter.web.app/fantasy/doc1'));
    final mine = fantasyRankingShareText(l10n, _round(), FantasyRankingArtTemplate.mine);
    expect(mine, contains('Estou em 6º na rodada 3 do Arena Fantasy · Copa Verde 2026, com 50 pts'));
    expect(fantasyRankingShareText(l10n, _overall(), FantasyRankingArtTemplate.table),
        contains('Classificação geral do Arena Fantasy'));
    expect(
        fantasyRankingShareText(l10n, _athletes(), FantasyRankingArtTemplate.table), contains('Craques da rodada 3'));
  });

  testWidgets('4 modelos × 4 formatos desenham sem estouro (rodada, curta, geral e atletas)', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in entry.value.availableTemplates) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(_app(FantasyRankingArt(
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
    await tester.pumpWidget(_app(FantasyRankingArt(
      data: _round(),
      template: FantasyRankingArtTemplate.mine,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(_theme),
    )));
    expect(find.text('6º'), findsWidgets);
    expect(find.text('FALTAM 8,5 PTS PARA PASSAR EDUARDO'), findsOneWidget);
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
    Directory('build/fantasy_ranking_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in entry.value.availableTemplates) {
        for (final format in ArtFormat.values) {
          if (entry.key != 'rodada' && format != ArtFormat.feed) continue;
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            FantasyRankingArt(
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
          File('build/fantasy_ranking_art_previews/${entry.key}_${template.name}_${format.name}.png')
              .writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['FANTASY_RANKING_ART_PREVIEW'] != '1');
}
