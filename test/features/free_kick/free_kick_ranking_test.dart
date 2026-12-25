import 'dart:io';
import 'dart:ui' as ui;

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/repositories/free_kick_ranking_repository.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_ranking_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_ranking_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_ranking_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repositório em memória: as linhas de cada aba e o que foi enviado.
class _FakeRepo implements IFreeKickRankingRepository {
  List<FreeKickRankingEntry> week;
  List<FreeKickRankingEntry> all;
  FreeKickRankingMine? myDoc;
  int ahead = 0;
  bool fail;
  final List<FreeKickRun> submitted = [];
  final List<String> regionQueries = [];

  _FakeRepo({this.week = const [], this.all = const [], this.fail = false});

  @override
  Future<Either<Failure, List<FreeKickRankingEntry>>> top({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    String regionId = '',
  }) async {
    regionQueries.add(regionId);
    if (fail) return Left(ErrorWithMessage('falhou'));
    final rows = scope == FreeKickRankingScope.week ? week : all;
    return Right(rows.where((e) => regionId.isEmpty || e.regionId == regionId).toList());
  }

  @override
  Future<Either<Failure, FreeKickRankingMine?>> mine(String uid) async => Right(myDoc);

  @override
  Future<Either<Failure, int>> aheadOf({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    required int points,
    String regionId = '',
  }) async =>
      Right(ahead);

  @override
  Future<Either<Failure, FreeKickRankingRecord?>> submit({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRun run,
    required DateTime now,
  }) async {
    submitted.add(run);
    return Right(FreeKickRankingUpdate.of(null, run, now));
  }

  @override
  Future<Either<Failure, CachedValue<FreeKickRankingBoard>?>> getCachedBoard(String key) async => const Right(null);

  @override
  Future<Either<Failure, void>> saveBoardCache(String key, FreeKickRankingBoard board) async => const Right(null);
}

FreeKickRankingEntry _entry(String uid, String name, int points, {String region = 'r1', int level = 3, int min = 0}) =>
    FreeKickRankingEntry(
      uid: uid,
      name: name,
      photoUrl: '',
      regionId: region,
      points: points,
      level: level,
      at: DateTime.utc(2026, 12, 21, 12, min),
    );

final _now = DateTime.utc(2026, 12, 24, 15);

List<FreeKickRankingEntry> _sample() => [
      _entry('a', 'Ana Souza', 5400, min: 1),
      _entry('b', 'Bruno Lima', 4200, region: 'r2', min: 2),
      _entry('c', 'Carla Dias', 3900, min: 3),
      _entry('u1', 'Fulano de Tal', 2500, min: 4),
      _entry('d', 'Diego Rocha', 2100, region: 'r2', min: 5),
      _entry('e', 'Eva Martins com um nome muito comprido para caber', 900, min: 6),
    ];

Widget _app(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

Widget _page(_FakeRepo repo, {String uid = 'u1', String region = 'r1'}) => _app(
      BlocProvider(
        key: UniqueKey(),
        create: (_) => FreeKickRankingCubit(GetFreeKickRankingCacheFirstUseCase(repo), now: () => _now),
        child: FreeKickRankingPage(args: FreeKickRankingArgs(uid: uid, regionId: region, regionName: 'Floresta')),
      ),
    );

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _fonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
  await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
  await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
  await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

Future<void> _preview(WidgetTester tester, String name) async {
  if (Platform.environment['FREE_KICK_RANKING_PREVIEW'] != '1') return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('preview')));
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2));
  final bytes = await tester.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  final dir = Directory('build/free_kick_ranking_previews')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  group('semana', () {
    test('começa na segunda 0h de Brasília (03:00 UTC)', () {
      // Domingo 23h59 em Brasília ainda é a semana anterior.
      expect(FreeKickWeek.startOf(DateTime.utc(2026, 12, 28, 2, 59)), DateTime.utc(2026, 12, 21, 3));
      // Segunda 0h em Brasília abre a semana.
      expect(FreeKickWeek.startOf(DateTime.utc(2026, 12, 28, 3)), DateTime.utc(2026, 12, 28, 3));
      // Virada do ano: a semana começa em dezembro.
      expect(FreeKickWeek.startOf(DateTime.utc(2027, 1, 1, 12)), DateTime.utc(2026, 12, 28, 3));
      expect(FreeKickWeek.leftOf(DateTime.utc(2026, 12, 28, 2)), const Duration(hours: 1));
    });
  });

  group('teto e atualização', () {
    test('teto por gol = o máximo do jogo (1350)', () {
      final bonuses = FreeKickBonus.values.fold<int>(0, (s, b) => s + b.points);
      expect(FreeKickRankingLimits.maxPointsPerGoal,
          ((FreeKickCareer.basePoints + bonuses) * FreeKickCareer.maxMultiplier).round());
      expect(FreeKickRankingLimits.maxPointsPerGoal, 1350);
      expect(const FreeKickRun(score: 1350, goals: 1, level: 1).plausible, isTrue);
      expect(const FreeKickRun(score: 1351, goals: 1, level: 1).plausible, isFalse);
      expect(const FreeKickRun(score: 100, goals: 0, level: 1).plausible, isFalse);
      expect(const FreeKickRun(score: 1000, goals: 501, level: 1).plausible, isFalse);
    });

    test('sobe o geral e a semana; pior = nulo; semana nova recomeça', () {
      final first = FreeKickRankingUpdate.of(null, const FreeKickRun(score: 1200, goals: 4, level: 2), _now)!;
      expect(first.best, 1200);
      expect(first.weekBest, 1200);
      expect(first.weekStart, FreeKickWeek.startOf(_now));
      expect(FreeKickRankingUpdate.of(first, const FreeKickRun(score: 800, goals: 3, level: 2), _now), isNull);
      final better = FreeKickRankingUpdate.of(first, const FreeKickRun(score: 2000, goals: 6, level: 3), _now)!;
      expect(better.best, 2000);
      expect(better.weekLevel, 3);
      // Semana seguinte: uma partida menor vale para a semana, o geral fica.
      final nextWeek = _now.add(const Duration(days: 7));
      final restart = FreeKickRankingUpdate.of(better, const FreeKickRun(score: 300, goals: 1, level: 1), nextWeek)!;
      expect(restart.best, 2000);
      expect(restart.weekBest, 300);
      expect(restart.weekStart, FreeKickWeek.startOf(nextWeek));
      expect(FreeKickRankingUpdate.of(null, const FreeKickRun(score: 9999, goals: 1, level: 1), _now), isNull);
    });

    test('posições: empate divide a posição; mais cedo fica na frente', () {
      final rows = [
        _entry('x', 'X', 500, min: 9),
        _entry('y', 'Y', 900, min: 5),
        _entry('z', 'Z', 500, min: 1),
      ]..sort(FreeKickRankingEntry.compare);
      expect(rows.map((e) => e.uid), ['y', 'z', 'x']);
      expect(freeKickRankingPositions(rows), [1, 2, 2]);
      final board = FreeKickRankingBoard(top: rows, mine: rows[2], myPosition: 2);
      final chased = board.chased('x')!;
      expect(chased.$1.uid, 'y');
      expect(chased.$2, 401);
      expect(FreeKickRankingBoard(top: rows, mine: rows[0], myPosition: 1).chased('y'), isNull);
    });
  });

  group('envio pelo jogo', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<FreeKickGameCubit> playMatch(_FakeRepo repo,
        {String uid = 'u', bool skip = false, bool score = true}) async {
      final prefs = PreferencesService();
      final cubit = FreeKickGameCubit(
        GetFreeKickStatsUseCase(prefs),
        SaveFreeKickStatsUseCase(prefs),
        uid: uid,
        seed: 2,
        submitScore: SubmitFreeKickScoreUseCase(repo),
        playerName: 'Fulano',
        regionId: 'r1',
      );
      Future<void> play(FreeKickShot shot) async {
        cubit.shoot(shot);
        while (cubit.state.phase == FreeKickPhase.flying) {
          cubit.tick(1 / 30);
        }
        await cubit.next();
      }

      if (skip) cubit.skipLevel();
      if (score) {
        FreeKickShot? goal;
        for (var yaw = -0.36; yaw <= 0.36 && goal == null; yaw += 0.01) {
          for (final c in [-1.0, 0.0, 1.0]) {
            final shot = FreeKickShot(power: 0.5, yaw: yaw, curve: c);
            if ((FreeKickSim(cubit.state.setup, shot)..run()).outcome == FreeKickOutcome.goal) {
              goal = shot;
              break;
            }
          }
        }
        await play(goal!);
      }
      while (cubit.state.phase != FreeKickPhase.over) {
        await play(const FreeKickShot(power: 0.13, yaw: 0));
      }
      await Future<void>.delayed(Duration.zero);
      return cubit;
    }

    test('fim de jogo com gol envia a pontuação', () async {
      final repo = _FakeRepo();
      final cubit = await playMatch(repo);
      addTearDown(cubit.close);
      expect(repo.submitted, hasLength(1));
      expect(repo.submitted.single.score, cubit.state.career.score);
      expect(repo.submitted.single.goals, cubit.state.career.scored);
    });

    test('convidado, sem gol ou com o "Fase +1" não envia', () async {
      final repo = _FakeRepo();
      final guest = await playMatch(repo, uid: '');
      final noGoal = await playMatch(repo, score: false);
      final skipped = await playMatch(repo, skip: true);
      addTearDown(guest.close);
      addTearDown(noGoal.close);
      addTearDown(skipped.close);
      expect(repo.submitted, isEmpty);
    });
  });

  group('tela', () {
    setUpAll(() async {
      if (Platform.environment['FREE_KICK_RANKING_PREVIEW'] == '1') await _fonts();
    });

    testWidgets('semana: pódio, "VOCÊ" e a distância para o de cima', (tester) async {
      tester.view.physicalSize = const Size(390, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _FakeRepo(week: _sample(), all: _sample());
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('preview'), child: _page(repo)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-ranking-podium')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-ranking-row-u1')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-ranking-you')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-ranking-resets')), findsOneWidget);
      expect(find.text('Faltam 1401 pts para passar Carla Dias'), findsOneWidget);
      await _preview(tester, 'semana');

      // Geral: sem a linha da semana.
      await tester.tap(find.byKey(const ValueKey('free-kick-ranking-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-ranking-resets')), findsNothing);

      // Só a região: some quem é de outra.
      await tester.tap(find.byKey(const ValueKey('free-kick-ranking-region')));
      await tester.pumpAndSettle();
      expect(repo.regionQueries.last, 'r1');
      expect(find.text('Bruno Lima'), findsNothing);
      await _preview(tester, 'geral_regiao');
    });

    testWidgets('líder vê "Você lidera"; fora do top usa a posição contada', (tester) async {
      final repo = _FakeRepo(week: _sample().where((e) => e.uid != 'u1').toList());
      repo.myDoc = FreeKickRankingMine(
        record: FreeKickRankingRecord(best: 100, bestGoals: 1, weekStart: FreeKickWeek.startOf(_now), weekBest: 100),
        week: _entry('u1', 'Fulano', 100),
        all: _entry('u1', 'Fulano', 100),
      );
      repo.ahead = 61;
      await tester.pumpWidget(_page(repo));
      await tester.pumpAndSettle();
      expect(find.text('62º'), findsOneWidget);

      final leader = _FakeRepo(week: _sample());
      await tester.pumpWidget(_page(leader, uid: 'a'));
      await tester.pumpAndSettle();
      expect(find.text('Você lidera o ranking!'), findsOneWidget);
    });

    testWidgets('convidado vê o aviso e a lista; 320 px sem estouro', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _FakeRepo(week: _sample());
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('preview'), child: _page(repo, uid: '')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-ranking-guest')), findsOneWidget);
      expect(find.byKey(const ValueKey('free-kick-ranking-mine')), findsNothing);
      expect(find.byKey(const ValueKey('free-kick-ranking-podium')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _preview(tester, 'convidado_320');
    });

    testWidgets('vazio e erro', (tester) async {
      await tester.pumpWidget(_page(_FakeRepo()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('free-kick-ranking-empty')), findsOneWidget);
      await tester.pumpWidget(_page(_FakeRepo(fail: true), uid: 'outro'));
      await tester.pumpAndSettle();
      expect(find.text('Não foi possível carregar o ranking. Puxe para tentar de novo.'), findsOneWidget);
    });
  });
}
