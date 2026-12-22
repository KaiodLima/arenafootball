import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/stats_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/stats_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/stats/domain/ranking_entry.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI: STATS_ART_PREVIEW=1 flutter test test/features/share_art/stats_art_test.dart
// → build/stats_art_previews/<modelo>_<formato>_<caso>.png (ART_PALETTE muda a paleta)

const _players = [
  ('João Pedro Silva', 'Tigres do Vale', 't0', 'atacante'),
  ('Marcos Vinícius', 'Leões', 't1', 'meia'),
  ('Carlos Eduardo dos Santos Albuquerque', 'Associação Atlética Floresta do Vale', 't2', 'atacante'),
  ('Rafa', 'Unidos', 't3', ''),
  ('Diego Souza', 'Santo Inácio FC', 't4', 'volante'),
  ('Bruno Henrique', 'Real Matias', 't5', 'lateral'),
  ('Luan', 'Estrela', 't6', 'zagueiro'),
  ('Felipe Melo', 'Leões', 't1', 'volante'),
  ('Gabriel', 'Tigres do Vale', 't0', 'atacante'),
  ('Thiago Neves', 'Vila Nova', 't7', 'meia'),
  ('Sobra', 'Vila Nova', 't7', 'meia'),
];

List<RankingEntry> _entries(List<int> values, {bool photos = true, bool cutout = false}) {
  final players = [
    for (var i = 0; i < values.length; i++)
      PlayerDTO(
        id: 'p$i',
        name: _players[i].$1,
        team: _players[i].$2,
        teamId: _players[i].$3,
        position: _players[i].$4,
        imageUrl: photos ? 'https://x/p$i.jpg' : '',
        cutoutUrl: cutout && i == 0 ? 'https://x/r$i.png' : '',
        cutoutOf: cutout && i == 0 ? 'https://x/p$i.jpg' : '',
        goals: values[i],
      ),
  ];
  return buildRanking(players, StatsRankingType.goals);
}

StatsArtData _data(List<int> values, {bool photos = true, bool cutout = false, String championship = ''}) =>
    StatsArtData.of(StatsArtArgs(
      type: StatsRankingType.goals,
      region: 'Floresta',
      season: '2026',
      entries: _entries(values, photos: photos, cutout: cutout),
      crests: {for (final p in _players) p.$2: 'https://x/${p.$3}.png'},
      championship: championship,
      logoUrls: championship.isEmpty ? const [] : const ['https://x/logo.png'],
    )).withTeamColors({
      't0': ('#FFD600', '#1B5E20'),
      't1': ('#C62828', '#FFFFFF'),
      't2': ('#FFFFFF', '#0D47A1'),
    });

class _Teams implements GetTeamsByIdsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<TeamDTO>>> call({
    required List<String> ids,
    List<String> names = const [],
    String? season,
    bool force = false,
  }) async =>
      const Right([TeamDTO(id: 't0', name: 'Tigres do Vale', primaryColor: '#FF6F00', secondaryColor: '#000000')]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

final _cases = {
  'top10': _data([12, 9, 9, 7, 6, 5, 5, 4, 3, 2, 1], championship: 'Copa Verde de Futebol Amador'),
  'recorte': _data([12, 9, 8, 7, 6], cutout: true),
  'empate': _data([8, 8, 8, 5, 4, 3]),
  'empate2': _data([8, 8, 5]),
  'semfoto': _data([3, 2, 1, 1], photos: false),
  'um': _data([4]),
};

void main() {
  test('dados: top 10, empate no 1º, pódio, escudos e só o recorte válido', () {
    final data = _cases['top10']!;
    expect(data.rows, hasLength(10));
    expect(data.rows.map((r) => r.position).take(4), [1, 2, 2, 4]);
    expect(data.leaders.single.name, 'João Pedro Silva');
    expect(data.tied, isFalse);
    expect(data.podium.map((r) => r.position), [1, 2, 2]);
    expect(data.rows.first.team.crestUrl, 'https://x/t0.png');
    expect(data.rows.first.team.primaryColor, '#FFD600');
    expect(data.isGeneral, isFalse);
    expect(data.link, 'https://arenasoccerflutter.web.app/app');

    final tied = _cases['empate']!;
    expect(tied.leaders, hasLength(3));
    expect(tied.tied, isTrue);
    expect(tied.after(3).first.position, 4);

    expect(_cases['recorte']!.rows.first.cutoutUrl, 'https://x/r0.png');
    // Recorte de outra foto não vale.
    final stale = StatsArtData.of(StatsArtArgs(
      type: StatsRankingType.goals,
      region: '',
      season: '',
      entries: [
        const RankingEntry(
          player: PlayerDTO(name: 'A', team: 'B', imageUrl: 'nova', cutoutUrl: 'r', cutoutOf: 'velha', goals: 2),
          value: 2,
          position: 1,
        ),
        const RankingEntry(player: PlayerDTO(name: 'Zero', team: 'B'), value: 0, position: 2),
      ],
    ));
    expect(stale.rows.single.cutoutUrl, isEmpty);
  });

  test('cubit: cores dos times pelo cache e a paleta "Times"', () async {
    final cubit = StatsArtCubit(
      _Teams(),
      StatsArtData.of(StatsArtArgs(
        type: StatsRankingType.goals,
        region: 'Floresta',
        season: '2026',
        entries: _entries([3, 2]),
      )),
    );
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.data.rows.first.team.primaryColor, '#FF6F00');
    expect(cubit.state.data.rows[1].team.primaryColor, isEmpty);
    expect(cubit.state.palette, ArtPalette.teams);
  });

  testWidgets('texto de compartilhar: quesito, competição, top 5 e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final text = statsShareText(l10n, _cases['top10']!);
    expect(text, startsWith('Artilharia · Copa Verde de Futebol Amador 2026'));
    expect(text, contains('1º João Pedro Silva (Tigres do Vale) – 12 gols'));
    expect(text, contains('5º Diego Souza (Santo Inácio FC) – 6 gols'));
    expect(text, isNot(contains('Bruno Henrique')));
    expect(text, endsWith('https://arenasoccerflutter.web.app/app'));
    expect(statsShareText(l10n, _cases['um']!), contains('Artilharia · Geral 2026'));
    expect(statsShareText(l10n, _cases['semfoto']!), contains('1 gol\n'));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in StatsArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final palette in [ArtPalette.arena, ArtPalette.teams]) {
            await tester.pumpWidget(_app(StatsArt(
              data: entry.value,
              template: template,
              format: format,
              colors: palette.resolve(statsArtTheme(entry.value)),
            )));
            final error = tester.takeException();
            if (error != null) failures.add('${template.name} ${format.name} ${entry.key} ${palette.name}: $error');
          }
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(StatsArt(
      data: _cases['top10']!,
      template: StatsArtTemplate.leader,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(statsArtTheme(_cases['top10']!)),
    )));
    expect(find.text('ARTILHEIRO'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('ARTILHARIA'), findsOneWidget);
    await tester.pumpWidget(_app(StatsArt(
      data: _cases['empate']!,
      template: StatsArtTemplate.leader,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(statsArtTheme(_cases['empate']!)),
    )));
    expect(find.text('ARTILHEIROS'), findsOneWidget);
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
          c.drawCircle(const Offset(128, 128), 104, Paint()..color = const Color(0xFFC62828));
          c.drawRect(const Rect.fromLTWH(108, 30, 40, 196), Paint()..color = const Color(0xFFFFFFFF));
        })))!;
    final photo = (await tester.runAsync(() => _image(300, 400, (c) {
          c.drawRect(const Rect.fromLTWH(0, 0, 300, 400), Paint()..color = const Color(0xFF9AA4AE));
          c.drawCircle(const Offset(150, 150), 70, Paint()..color = const Color(0xFFC68E6A));
          c.drawOval(const Rect.fromLTWH(30, 240, 240, 260), Paint()..color = const Color(0xFF263238));
        })))!;
    final logo = (await tester.runAsync(() => _image(128, 128, (c) {
          c.drawCircle(const Offset(64, 64), 62, Paint()..color = const Color(0xFFC9A227));
          c.drawCircle(const Offset(64, 64), 52, Paint()..color = const Color(0xFF1B5E20));
        })))!;
    final cutout = MemoryImage(File('test/fixtures/athlete_cutout.png').readAsBytesSync());
    final previous = (
      ArtTeamCrest.providerFor,
      ArtPlayerPhoto.providerFor,
      ArtChampionshipLogo.providerFor,
      ArtPlayerCutout.providerFor,
    );
    ArtTeamCrest.providerFor = (_) => crest;
    ArtPlayerPhoto.providerFor = (_) => photo;
    ArtChampionshipLogo.providerFor = (_) => logo;
    ArtPlayerCutout.providerFor = (_) => cutout;
    addTearDown(() {
      ArtTeamCrest.providerFor = previous.$1;
      ArtPlayerPhoto.providerFor = previous.$2;
      ArtChampionshipLogo.providerFor = previous.$3;
      ArtPlayerCutout.providerFor = previous.$4;
    });
    final palette = ArtPalette.values.firstWhere((p) => p.name == (Platform.environment['ART_PALETTE'] ?? 'teams'));
    Directory('build/stats_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in StatsArtTemplate.values) {
        for (final format in ArtFormat.values) {
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            StatsArt(
              data: entry.value,
              template: template,
              format: format,
              colors: palette.resolve(statsArtTheme(entry.value)),
            ),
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
          File('build/stats_art_previews/${template.name}_${format.name}_${entry.key}.png').writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['STATS_ART_PREVIEW'] != '1');
}
