import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_global_results_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_match_details_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_match_details_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/page/global_results_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI:
// GLOBAL_RESULTS_PREVIEW=1 flutter test test/features/global_results/global_results_page_test.dart

/// Jogo de hoje a [minutes] do agora (negativo = já começou).
ScrapedMatchDTO _game(String league, String home, String away, int minutes, {int? hg, int? ag}) {
  final utc = DateTime.now().add(Duration(minutes: minutes)).toUtc();
  final local = utc.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return ScrapedMatchDTO(
    league: league,
    homeTeam: home,
    awayTeam: away,
    kickoffUtc: utc,
    kickoff: '${two(local.hour)}:${two(local.minute)}',
    homeGoals: hg,
    awayGoals: ag,
    detailsUrl: 'https://x/${home.hashCode}',
  );
}

/// Mantém tudo no mesmo dia local (o teste pode rodar perto da meia-noite).
int _clamp(int minutes) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day, 0, 5);
  final end = DateTime(now.year, now.month, now.day, 23, 55);
  final at = now.add(Duration(minutes: minutes));
  if (at.isBefore(start)) return start.difference(now).inMinutes;
  if (at.isAfter(end)) return end.difference(now).inMinutes;
  return minutes;
}

final _scraped = [
  _game('Albania - Abissnet Superiore', 'Laci', 'Skenderbeu Korce', _clamp(-300), hg: 1, ag: 1),
  _game('Ghana - Premier League', 'Hearts of Oak', 'Asante Kotoko', _clamp(-40), hg: 0, ag: 2),
  _game('England - Premier League', 'Arsenal', 'Chelsea', _clamp(-200), hg: 2, ag: 1),
  _game('England - Premier League', 'Liverpool', 'Manchester City', _clamp(-55), hg: 1, ag: 1),
  _game('England - Premier League', 'Leeds United', 'Everton', _clamp(90)),
  _game('Spain - La Liga', 'Real Madrid', 'Barcelona', _clamp(150)),
  _game('England - Championship', 'Leicester', 'Hull City', _clamp(-20), hg: 1, ag: 0),
  _game('Brazil - Serie A', 'Flamengo', 'Palmeiras', _clamp(240)),
  _game('Thailand - Thai League 1', 'Buriram', 'Bangkok United', _clamp(-250), hg: 3, ag: 0),
  _game('Morocco - Botola Pro', 'Raja', 'Wydad', _clamp(-260), hg: 0, ag: 0),
  _game('Iran - Pro League', 'Persepolis', 'Esteghlal', _clamp(-270), hg: 2, ag: 2),
  _game('Scotland - Championship', 'Dunfermline', 'Partick', _clamp(30)),
  _game('Portugal - Liga Portugal 2', 'Tondela', 'Feirense', _clamp(60)),
  _game('Egypt - Premier League', 'Al Ahly', 'Zamalek', _clamp(-240), hg: 1, ag: 0),
  _game('Greece - Super League', 'Olympiacos', 'PAOK', _clamp(-230), hg: 2, ag: 1),
];

const _details = ScrapedMatchDetailsDTO(
  goals: [
    ScrapedGoalDTO(homeScore: 1, awayScore: 0, scorer: 'Bukayo Saka', minute: '12', isHome: true),
    ScrapedGoalDTO(homeScore: 1, awayScore: 1, scorer: 'Cole Palmer', minute: '44', isHome: false, isPenalty: true),
    ScrapedGoalDTO(homeScore: 2, awayScore: 1, scorer: 'Martin Odegaard', minute: '90+2', isHome: true),
  ],
  homeForm: [
    ScrapedFormDTO(outcome: 'w', opponent: 'Spurs', score: '3:1', home: true),
    ScrapedFormDTO(outcome: 'w', opponent: 'Fulham', score: '0:2', home: false),
    ScrapedFormDTO(outcome: 'd', opponent: 'Villa', score: '1:1', home: true),
    ScrapedFormDTO(outcome: 'w', opponent: 'Brighton', score: '0:1', home: false),
    ScrapedFormDTO(outcome: 'l', opponent: 'Newcastle', score: '2:1', home: false),
    ScrapedFormDTO(outcome: 'w', opponent: 'Wolves', score: '4:0', home: true),
  ],
  awayForm: [
    ScrapedFormDTO(outcome: 'd', opponent: 'Brentford', score: '2:2', home: true),
    ScrapedFormDTO(outcome: 'l', opponent: 'Liverpool', score: '2:0', home: false),
    ScrapedFormDTO(outcome: 'w', opponent: 'Burnley', score: '3:0', home: true),
    ScrapedFormDTO(outcome: 'l', opponent: 'United', score: '1:0', home: false),
    ScrapedFormDTO(outcome: 'w', opponent: 'Forest', score: '1:2', home: false),
    ScrapedFormDTO(outcome: 'd', opponent: 'Palace', score: '0:0', home: true),
  ],
  homeStats: ScrapedTeamStatsDTO(
      rank: 1,
      played: 17,
      wins: 12,
      draws: 3,
      losses: 2,
      goalsFor: 35,
      goalsAgainst: 12,
      pointsPerGame: 2.29,
      bothScored: 7),
  awayStats: ScrapedTeamStatsDTO(
      rank: 6,
      played: 17,
      wins: 8,
      draws: 4,
      losses: 5,
      goalsFor: 28,
      goalsAgainst: 22,
      pointsPerGame: 1.65,
      bothScored: 11),
);

class _FakeRepository implements IGlobalResultsRepository {
  @override
  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day) async =>
      Right(day == ResultsDay.today ? _scraped : const []);

  @override
  Future<Either<Failure, CachedValue<List<ScrapedMatchDTO>>?>> getCachedMatches(ResultsDay day) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> saveMatchesCache(ResultsDay day, List<ScrapedMatchDTO> matches) async =>
      const Right(null);

  @override
  Future<Either<Failure, ScrapedMatchDetailsDTO>> getMatchDetails(String url) async => const Right(_details);

  @override
  Future<Either<Failure, CachedValue<ScrapedMatchDetailsDTO>?>> getCachedMatchDetails(String url) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> saveMatchDetailsCache(String url, ScrapedMatchDetailsDTO details) async =>
      const Right(null);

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

/// Os jogos ao vivo têm o ponto pulsando sem parar: o `pumpAndSettle` não
/// termina; avança o tempo das animações e das folhas.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  Future<void> pump(WidgetTester tester, {Key? boundary, double width = 390, double height = 1800}) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _FakeRepository();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<GlobalResultsCubit>(
          create: (_) => GlobalResultsCubit(GetGlobalResultsCacheFirstUseCase(
            GetGlobalResultsUseCase(repository),
            GetCachedGlobalResultsUseCase(repository),
            SaveGlobalResultsCacheUseCase(repository),
          )),
        ),
        BlocProvider<GlobalMatchDetailsCubit>(
          create: (_) => GlobalMatchDetailsCubit(GetMatchDetailsCacheFirstUseCase(
            GetMatchDetailsUseCase(repository),
            GetCachedMatchDetailsUseCase(repository),
            SaveMatchDetailsCacheUseCase(repository),
          )),
        ),
      ],
      child: RepaintBoundary(
        key: boundary,
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('pt'),
          home: GlobalResultsPage(),
        ),
      ),
    ));
    await _settle(tester);
  }

  testWidgets('resumo, destaques, blocos de ligas e as outras recolhidas', (tester) async {
    await pump(tester);
    expect(find.text('15'), findsOneWidget, reason: 'jogos do dia');
    expect(find.text('EM DESTAQUE'), findsOneWidget);
    expect(find.text('PRINCIPAIS LIGAS'), findsOneWidget);
    expect(find.text('OUTRAS LIGAS'), findsOneWidget);
    expect(find.textContaining('Inglaterra · Premier League', findRichText: true), findsWidgets);
    expect(find.text('1 jogo'), findsWidgets, reason: 'as outras ligas depois da 5ª começam recolhidas');
    expect(tester.takeException(), isNull);
  });

  testWidgets('favoritar põe a liga em "Suas ligas"; o país filtra', (tester) async {
    await pump(tester, height: 2600);
    await tester.tap(find.byTooltip('Favoritar liga').last);
    await _settle(tester);
    expect(find.text('SUAS LIGAS'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('globalresults-country')));
    await _settle(tester);
    expect(find.text('Filtrar por país'), findsOneWidget);
    await tester.tap(find.text('Inglaterra'));
    await _settle(tester);
    expect(find.text('Leicester'), findsWidgets);
    expect(find.text('Flamengo'), findsNothing);
    expect(find.text('EM DESTAQUE'), findsNothing, reason: 'com filtro, a faixa sai');

    await tester.tap(find.byKey(const ValueKey('globalresults-country-clear')));
    await _settle(tester);
    expect(find.text('Flamengo'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('o jogo abre o detalhe com gols, forma e comparativo', (tester) async {
    await pump(tester, height: 2000);
    await tester.tap(find.text('Arsenal').last);
    await _settle(tester);
    expect(find.text('Bukayo Saka'), findsOneWidget);
    expect(find.text('Cole Palmer (pênalti)'), findsOneWidget);
    expect(find.text('Momento dos times'), findsOneWidget);
    expect(find.text('Comparativo na liga'), findsOneWidget);
    expect(find.text('1º'), findsOneWidget);
    expect(find.text('2.29'), findsOneWidget);
    expect(find.byKey(const ValueKey('global-match-share')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 px: sem estouro na lista e no detalhe', (tester) async {
    await pump(tester, width: 320, height: 1400);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Liverpool').last);
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('prévias', (tester) async {
    await tester.runAsync(() async {
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    Directory('build/global_results_previews').createSync(recursive: true);
    Future<void> shot(String name, GlobalKey key) async {
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      });
      File('build/global_results_previews/$name.png').writeAsBytesSync(png!);
    }

    final key = GlobalKey();
    await pump(tester, boundary: key, height: 2400);
    await tester.tap(find.byTooltip('Favoritar liga').at(1));
    await _settle(tester);
    await shot('lista', key);

    await tester.tap(find.text('Arsenal').last);
    await _settle(tester);
    await shot('detalhe', key);

    final small = GlobalKey();
    await pump(tester, boundary: small, width: 320, height: 1300);
    await shot('320', small);
  }, skip: Platform.environment['GLOBAL_RESULTS_PREVIEW'] != '1');
}
