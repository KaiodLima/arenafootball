import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_rules.dart';
import 'package:arena_soccer/features/championships/data/dtos/standing_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/standings_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/standings_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_art.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI: STANDINGS_ART_PREVIEW=1 flutter test test/features/share_art/standings_art_test.dart
// → build/standings_art_previews/<modelo>_<formato>_<caso>.png

const _names = [
  'Tigres do Vale',
  'Leões',
  'Associação Atlética Floresta do Vale',
  'Unidos',
  'Santo Inácio FC',
  'Real Matias',
  'Grêmio Beira-Rio',
  'Estrela',
  'Botafoguinho',
  'Atlético Serrano',
  'Vila Nova',
  'Ponte Alta',
  'Juventude',
  'Bandeirantes',
  'Cruzeirinho',
  'Palmeirinha',
  'Esporte Clube Ribeirão das Pedras',
  'Ipiranga',
  'São Bento',
  'Aliança',
];

List<StandingDTO> _standings(int n) => [
      for (var i = 0; i < n; i++)
        StandingDTO(
          id: 't$i',
          teamName: _names[i],
          wins: (n - i) ~/ 2,
          draws: i % 3,
          losses: i ~/ 2,
          goalsFor: 20 - i,
          goalsAgainst: 5 + i,
          points: 3 * ((n - i) ~/ 2) + i % 3,
        ),
    ];

StandingsArtData _data(int n, {GroupRules rules = const GroupRules(qualified: 2, playoff: 1, eliminated: 1)}) =>
    StandingsArtData.of(StandingsArtArgs(
      group: 'A',
      region: 'Floresta',
      season: '2026',
      standings: _standings(n),
      rules: rules,
    )).withTeamColors({
      't0': ('#FFD600', '#1B5E20'),
      't1': ('#C62828', '#FFFFFF'),
      't2': ('#FFFFFF', '#0D47A1'),
    });

class _Championships implements GetSeasonChampionshipsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) async => const Right([
        ChampionshipDTO(id: 'c1', championshipId: 7, title: 'Copa Verde', artLogos: ['https://x/logo.png']),
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

Widget _app(Widget child, {Key? boundary}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: Center(child: RepaintBoundary(key: boundary, child: child))),
    );

final _cases = {
  '3': _data(3, rules: const GroupRules(qualified: 2)),
  '4': _data(4),
  '8': _data(8),
  '20': _data(20, rules: const GroupRules(qualified: 4, playoff: 2, eliminated: 4, nextPhase: 'Oitavas')),
};

void main() {
  test('dados: posições, zonas, saldo e a legenda na ordem', () {
    final data = _data(8);
    expect(data.rows.map((r) => r.position), [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(data.rows.first.team.name, 'Tigres do Vale');
    expect(data.rows.first.team.primaryColor, '#FFD600');
    expect(data.rows[0].zone, GroupZone.qualified);
    expect(data.rows[2].zone, GroupZone.playoff);
    expect(data.rows[7].zone, GroupZone.eliminated);
    expect(data.rows[4].zone, GroupZone.none);
    expect(data.zones, [GroupZone.qualified, GroupZone.playoff, GroupZone.eliminated]);
    expect(data.rows.first.goalDifferenceText, '+15');
    expect(data.rows[7].goalDifferenceText, '+1');
    expect(data.championship, isEmpty);
    expect(data.link, 'https://arenasoccerflutter.web.app/app');
  });

  test('cubit: campeonato pelo cache e as cores dos times (paleta "Times")', () async {
    final cubit = StandingsArtCubit(
      _Championships(),
      _Teams(),
      StandingsArtData.of(StandingsArtArgs(group: 'A', region: 'Floresta', season: '2026', standings: _standings(4))),
    );
    addTearDown(cubit.close);
    await cubit.load(championshipId: 7);
    expect(cubit.state.data.championship, 'Copa Verde');
    expect(cubit.state.data.logoUrls, ['https://x/logo.png']);
    expect(cubit.state.data.rows.first.team.primaryColor, '#FF6F00');
    expect(cubit.state.data.rows[1].team.primaryColor, isEmpty);
    expect(cubit.state.palette, ArtPalette.teams);
  });

  testWidgets('texto de compartilhar: grupo, campeonato, líder e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final text = standingsShareText(l10n, _data(4).withChampionship('Copa Verde', const []));
    expect(text, contains('Classificação do Grupo A · Copa Verde'));
    expect(text, contains('Líder: Tigres do Vale (6 pts)'));
    expect(text, endsWith('https://arenasoccerflutter.web.app/app'));
    // Sem campeonato, a região.
    expect(standingsShareText(l10n, _data(4)), contains('Grupo A · Floresta'));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro (3, 4, 8 e 20 times)', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in StandingsArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final palette in [ArtPalette.arena, ArtPalette.teams]) {
            await tester.pumpWidget(_app(StandingsArt(
              data: entry.value,
              template: template,
              format: format,
              colors: palette.resolve(standingsArtTheme(entry.value)),
            )));
            final error = tester.takeException();
            if (error != null) failures.add('${template.name} ${format.name} ${entry.key} ${palette.name}: $error');
          }
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(StandingsArt(
      data: _cases['4']!,
      template: StandingsArtTemplate.table,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(standingsArtTheme(_cases['4']!)),
    )));
    expect(find.text('GRUPO A'), findsOneWidget);
    expect(find.text('TIGRES DO VALE'), findsOneWidget);
    expect(find.text('CLASSIFICADOS PARA A PRÓXIMA FASE'), findsOneWidget);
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
    Directory('build/standings_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in StandingsArtTemplate.values) {
        for (final format in ArtFormat.values) {
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            StandingsArt(
              data: entry.value,
              template: template,
              format: format,
              colors: ArtPalette.teams.resolve(standingsArtTheme(entry.value)),
            ),
            boundary: key,
          ));
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/standings_art_previews/${template.name}_${format.name}_${entry.key}.png').writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['STANDINGS_ART_PREVIEW'] != '1');
}
