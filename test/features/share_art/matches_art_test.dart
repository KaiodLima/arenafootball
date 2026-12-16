import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/matches_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/matches_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI: MATCHES_ART_PREVIEW=1 flutter test test/features/share_art/matches_art_test.dart
// → build/matches_art_previews/<modelo>_<formato>_<caso>_<recorte>.png

/// 16/12/2026 12:00 em Brasília (UTC-3).
final _now = DateTime.utc(2026, 12, 16, 15);

const _names = [
  'Tigres do Vale',
  'Leões',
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
  'Ipiranga',
  'São Bento',
  'Aliança',
];

const _long = ['Associação Atlética Floresta do Vale', 'Esporte Clube Ribeirão das Pedras dos Santos'];

String _dm(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

/// [n] partidas: a 1ª ao vivo hoje, a 2ª sem data, metade antes do jogo (hoje
/// mais tarde e os próximos dias) e metade já jogada (dias anteriores).
List<MatchDTO> _matches(int n, {bool long = false}) {
  final today = DateTime(2026, 12, 16);
  final upcoming = (n + 1) ~/ 2;
  return [
    for (var i = 0; i < n; i++)
      () {
        final home = long ? _long[i % 2] : _names[(2 * i) % _names.length];
        final away = long ? _long[(i + 1) % 2] : _names[(2 * i + 1) % _names.length];
        final round = i % 3 == 0
            ? const MatchRound.group(groupId: 'g1', groupName: 'A')
            : (i % 5 == 0 ? const MatchRound.knockout(MatchStage.semiFinal) : null);
        if (i == 0) {
          return MatchDTO(
            id: 'm$i',
            homeTeam: home,
            awayTeam: away,
            homeTeamId: 'id-$home',
            date: _dm(today),
            time: '11:30',
            homeGoals: 1,
            venue: 'Estádio Municipal',
            round: round,
            matchday: 3,
          );
        }
        if (i == 1) {
          return MatchDTO(id: 'm$i', homeTeam: home, awayTeam: away, round: round);
        }
        if (i < upcoming) {
          final day = today.add(Duration(days: (i - 1) ~/ 2));
          return MatchDTO(
            id: 'm$i',
            homeTeam: home,
            awayTeam: away,
            date: _dm(day),
            time: i.isEven ? '16:00' : '18:30',
            venue: 'Campo do Vale',
            round: round,
            matchday: 4,
          );
        }
        final day = today.subtract(Duration(days: 1 + (i - upcoming) ~/ 2));
        return MatchDTO(
          id: 'm$i',
          homeTeam: home,
          awayTeam: away,
          date: _dm(day),
          time: '15:00',
          homeGoals: i % 4,
          awayGoals: (i + 1) % 3,
          venue: 'Arena Central',
          round: round,
          matchday: 2,
        );
      }(),
  ];
}

Map<String, String> _crests(List<MatchDTO> matches) => {
      for (final m in matches)
        for (final (i, name) in [(0, m.homeTeam), (1, m.awayTeam)]) normalizeTeamName(name): 'mem://crest${name.length % 3 + i}',
    };

const _palette = ['#C62828', '#1565C0', '#FFD600', '#2E7D32', '#FFFFFF', '#6A1B9A', '#EF6C00', '#000000'];

Map<String, String> _colors(List<MatchDTO> matches) => {
      for (final m in matches)
        for (final name in [m.homeTeam, m.awayTeam]) normalizeTeamName(name): _palette[name.length % _palette.length],
    };

MatchesArtArgs _args(List<MatchDTO> matches, {bool crests = true, String? team}) => MatchesArtArgs(
      matches: matches,
      crests: crests ? _crests(matches) : const {},
      colors: _colors(matches),
      region: 'Floresta',
      season: '2026',
      teamFilter: team,
    ).withChampionship('Copa Verde Intermunicipal', const []);

class _Championships implements GetSeasonChampionshipsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) async => const Right([
        ChampionshipDTO(id: 'c1', championshipId: 7, title: 'Copa Verde', artLogos: ['https://x/logo.png']),
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsByIdsCacheFirstUseCase {
  List<String> askedIds = [];

  @override
  Future<Either<Failure, List<TeamDTO>>> call({
    required List<String> ids,
    List<String> names = const [],
    String? season,
    bool force = false,
  }) async {
    askedIds = ids;
    return const Right([TeamDTO(id: 'id-Tigres do Vale', name: 'Tigres do Vale', secondaryColor: '#000000')]);
  }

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

Future<MemoryImage> _crestImage(Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawCircle(const Offset(32, 32), 30, Paint()..color = color);
  canvas.drawCircle(const Offset(32, 32), 14, Paint()..color = const Color(0xFFFFFFFF));
  final image = await recorder.endRecording().toImage(64, 64);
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
  '1': _args(_matches(1)),
  '5': _args(_matches(5)),
  '12': _args(_matches(12)),
  '40': _args(_matches(40)),
  'longos': _args(_matches(6, long: true), team: _long[0]),
  'semescudo': _args(_matches(8), crests: false),
};

MatchesArtData _of(MatchesArtArgs args, MatchesArtScope scope, MatchesArtTemplate template, ArtFormat format) {
  final c = matchesArtCapacity(template, format);
  return MatchesArtData.of(args, scope: scope, now: _now, capacity: c.matches, headerCost: c.headerCost);
}

void main() {
  test('recortes: próximos com ao vivo e sem data; resultados só os jogados', () {
    final args = _args(_matches(12));
    final upcoming = MatchesArtData.of(args, scope: MatchesArtScope.upcoming, now: _now);
    final results = MatchesArtData.of(args, scope: MatchesArtScope.results, now: _now);
    final all = MatchesArtData.of(args, scope: MatchesArtScope.all, now: _now);
    expect(upcoming.shownCount, 6);
    expect(results.shownCount, 6);
    expect(all.shownCount, 12);
    expect(upcoming.rows.first.status, MatchesArtStatus.live);
    expect(upcoming.rows.where((r) => r.status == MatchesArtStatus.undated), hasLength(1));
    expect(results.rows.every((r) => r.status == MatchesArtStatus.finished), isTrue);
    expect(upcoming.hiddenCount, 0);
    // Escudos e cores pelo nome normalizado.
    expect(upcoming.rows.first.home.crestUrl, startsWith('mem://'));
    expect(upcoming.rows.first.home.primaryColor, isNotEmpty);
  });

  test('ordem dos dias: próximos do mais perto ao mais longe, sem data depois; resultados do mais recente', () {
    final args = _args(_matches(12));
    final upcoming = MatchesArtData.of(args, scope: MatchesArtScope.upcoming, now: _now);
    expect(upcoming.days.map((d) => d.date), ['16/12', '17/12', '18/12', '']);
    expect(upcoming.days.first.offset, 0);
    expect(upcoming.days[1].offset, 1);
    expect(upcoming.days.last.undated, isTrue);
    // Hoje: o ao vivo (11:30) antes do das 16:00.
    expect(upcoming.days.first.rows.map((r) => r.time), ['11:30', '16:00']);
    final results = MatchesArtData.of(args, scope: MatchesArtScope.results, now: _now);
    expect(results.days.map((d) => d.date), ['15/12', '14/12', '13/12']);
    expect(results.days.first.offset, -1);
    final all = MatchesArtData.of(args, scope: MatchesArtScope.all, now: _now);
    expect(all.days.map((d) => d.date), ['16/12', '17/12', '18/12', '', '15/12', '14/12', '13/12']);
  });

  test('corte na capacidade: "+N jogos" e nunca um dia sem jogo', () {
    final args = _args(_matches(12));
    // 16/12 (cab. 0,5 + 2) + 17/12 (cab. 0,5 + 1 de 2) = 4.
    final cut = MatchesArtData.of(args, scope: MatchesArtScope.upcoming, now: _now, capacity: 4, headerCost: 0.5);
    expect(cut.shownCount, 3);
    expect(cut.hiddenCount, 3);
    expect(cut.totalCount, 6);
    expect(cut.days.every((d) => d.rows.isNotEmpty), isTrue);
    // Sobra só o espaço do cabeçalho: o dia não entra.
    final tight = MatchesArtData.of(args, scope: MatchesArtScope.upcoming, now: _now, capacity: 3, headerCost: 0.5);
    expect(tight.days, hasLength(1));
    expect(tight.shownCount, 2);
    expect(tight.hiddenCount, 4);
    // Todos os modelos/formatos com 40 jogos: cortam e contam o resto.
    for (final template in MatchesArtTemplate.values) {
      for (final format in ArtFormat.values) {
        final data = _of(_cases['40']!, MatchesArtScope.all, template, format);
        expect(data.totalCount, 40);
        expect(data.hiddenCount, greaterThan(0));
        expect(data.days.every((d) => d.rows.isNotEmpty), isTrue);
      }
    }
  });

  test('recorte padrão: próximos se houver, senão resultados', () {
    final matches = _matches(12);
    expect(MatchesArtData.defaultScope(matches, _now), MatchesArtScope.upcoming);
    final played = matches.where((m) => m.homeGoals + m.awayGoals > 0 && m.date.isNotEmpty && m.id != 'm0').toList();
    expect(MatchesArtData.defaultScope(played, _now), MatchesArtScope.results);
    expect(MatchesArtData.countIn(matches, MatchesArtScope.results, _now), 6);
  });

  test('cubit: recorte padrão, campeonato pelo cache e a cor secundária dos times', () async {
    final teams = _Teams();
    final matches = _matches(5);
    final cubit = MatchesArtCubit(
      _Championships(),
      teams,
      MatchesArtArgs(matches: matches, region: 'Floresta', season: '2026', championshipId: 7),
      now: _now,
    );
    addTearDown(cubit.close);
    expect(cubit.state.scope, MatchesArtScope.upcoming);
    await cubit.load();
    expect(cubit.state.data.championship, 'Copa Verde');
    expect(cubit.state.data.logoUrls, ['https://x/logo.png']);
    expect(cubit.state.data.rows.first.home.secondaryColor, '#000000');
    expect(teams.askedIds, contains('id-Tigres do Vale'));
    cubit.selectScope(MatchesArtScope.results);
    expect(cubit.state.data.scope, MatchesArtScope.results);
    expect(cubit.state.countOf(MatchesArtScope.all), 5);
    // Sem competição na rota, nada de campeonato.
    final plain = MatchesArtCubit(_Championships(), _Teams(), MatchesArtArgs(matches: matches, season: '2026'),
        now: _now);
    addTearDown(plain.close);
    await plain.load();
    expect(plain.state.data.championship, isEmpty);
  });

  testWidgets('texto de compartilhar: recorte, campeonato, jogos, "+N" e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final upcoming = MatchesArtData.of(_args(_matches(12)), scope: MatchesArtScope.upcoming, now: _now);
    final text = matchesShareText(l10n, upcoming);
    expect(text, startsWith('Próximos jogos · Copa Verde Intermunicipal'));
    expect(text, contains('AO VIVO · Tigres do Vale 1 x 0 Leões'));
    expect(text, contains('16/12 16:00 · Real Matias x Grêmio Beira-Rio'));
    expect(text, contains('A definir · Unidos x Santo Inácio FC'));
    expect(text, endsWith('https://arenasoccerflutter.web.app/app'));
    final results = MatchesArtData.of(_args(_matches(40)), scope: MatchesArtScope.results, now: _now);
    final resultText = matchesShareText(l10n, results);
    expect(resultText, startsWith('Resultados · Copa Verde Intermunicipal'));
    expect(resultText, contains('+10 jogos'));
    expect(RegExp(r' \d+ x \d+ ').allMatches(resultText), hasLength(10));
  });

  testWidgets('3 modelos × 4 formatos × 3 recortes desenham sem estouro', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in MatchesArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final scope in MatchesArtScope.values) {
            await tester.pumpWidget(_app(MatchesArt(
              data: _of(entry.value, scope, template, format),
              template: template,
              format: format,
              colors: ArtPalette.arena.resolve(matchesArtTheme),
            )));
            final error = tester.takeException();
            if (error != null) failures.add('${template.name} ${format.name} ${entry.key} ${scope.name}: $error');
          }
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(MatchesArt(
      data: _of(_cases['5']!, MatchesArtScope.upcoming, MatchesArtTemplate.list, ArtFormat.feed),
      template: MatchesArtTemplate.list,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(matchesArtTheme),
    )));
    expect(find.text('PRÓXIMOS JOGOS'), findsOneWidget);
    expect(find.text('COPA VERDE INTERMUNICIPAL'), findsOneWidget);
    expect(find.text('HOJE · 16/12'), findsOneWidget);
    expect(find.text('A DEFINIR'), findsOneWidget);
    expect(find.text('TIGRES DO VALE'), findsOneWidget);
    expect(find.text('1 - 0'), findsOneWidget);
  });

  testWidgets('prévias', (tester) async {
    final crests = <String, MemoryImage>{};
    await tester.runAsync(() async {
      await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
      await _font('BarlowCondensed', [
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-SemiBold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-Bold.ttf',
      ]);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
      const tones = [Color(0xFF1B5E20), Color(0xFFC62828), Color(0xFF1565C0), Color(0xFFFF8F00)];
      for (var i = 0; i < tones.length; i++) {
        crests['mem://crest$i'] = await _crestImage(tones[i]);
      }
    });
    final previous = ArtTeamCrest.providerFor;
    ArtTeamCrest.providerFor = (url) => crests[url] ?? crests['mem://crest0']!;
    addTearDown(() => ArtTeamCrest.providerFor = previous);

    final only = Platform.environment['ART_CASE'];
    final palette = ArtPalette.values.firstWhere((p) => p.name == Platform.environment['ART_PALETTE'],
        orElse: () => ArtPalette.arena);
    Directory('build/matches_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      if (only != null && only != entry.key) continue;
      for (final template in MatchesArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final scope in [MatchesArtScope.upcoming, MatchesArtScope.results]) {
            if (entry.key == '1' && scope == MatchesArtScope.results) continue;
            final key = GlobalKey();
            await tester.pumpWidget(_app(
              MatchesArt(
                data: _of(entry.value, scope, template, format),
                template: template,
                format: format,
                colors: palette.resolve(matchesArtTheme),
              ),
              boundary: key,
            ));
            await tester.runAsync(() async {
              final context = key.currentContext!;
              for (final image in crests.values) {
                await precacheImage(image, context);
              }
            });
            await tester.pump();
            final png = await tester.runAsync(() async {
              final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
              final image = await boundary.toImage(pixelRatio: 2);
              return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
            });
            File('build/matches_art_previews/${template.name}_${format.name}_${entry.key}_${scope.name}.png')
                .writeAsBytesSync(png!);
          }
        }
      }
    }
  }, skip: Platform.environment['MATCHES_ART_PREVIEW'] != '1');
}
