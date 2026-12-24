import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/page/athlete_showcase_edit_page.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';

import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:arena_soccer/features/players/domain/usecases/remove_deleted_enrollment_usecase.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../athlete_showcase/showcase_fakes.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/athlete_showcase_cubit.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/player_requests/domain/player_claim_args.dart';
import 'package:arena_soccer/features/player_requests/domain/usecases/watch_my_player_request_usecase.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_state.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_user_player_usecase.dart';
import 'package:arena_soccer/features/players/presentation/page/player_profile_page.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/players/domain/player_season_summary.dart';
import 'package:arena_soccer/features/players/domain/usecases/player_awards_cache_usecases.dart';
import 'package:arena_soccer/features/players/domain/usecases/player_season_history_cache_usecases.dart';
import 'package:arena_soccer/features/players/domain/usecases/assign_unassigned_stats_usecase.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_region_championships_cache_first_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/adjust_player_stats_usecase.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/usecases/get_player_goal_cards_cache_first_usecase.dart';
import 'package:arena_soccer/features/players/data/datasources/players_datasource.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/repositories/players_repository_interface.dart';
import 'package:arena_soccer/features/players/domain/usecases/delete_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_top_players_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/remove_player_from_squad_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/update_player_photo_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/update_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_player_usecase.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_profile_cubit.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_profile_state.dart';
import 'package:arena_soccer/features/stats/domain/ranking_entry.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/features/stats/domain/usecases/get_stats_ranking_cache_first_usecase.dart';
import 'package:arena_soccer/features/stats/domain/usecases/get_stats_ranking_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';

const _dudu = PlayerDTO(id: 'dudu', name: 'Dudu', team: 'Lava Jato', teamId: '1', goals: 3, assists: 1);

/// Artilharia de Floresta: Rafa 5, Dudu 3, Gabriel 3 (empate em 2º), Cassin 0.
const _all = [
  PlayerDTO(id: 'rafa', name: 'Rafa', team: 'Volta', teamId: '2', goals: 5),
  _dudu,
  PlayerDTO(id: 'gabriel', name: 'Gabriel', team: 'Volta', teamId: '2', goals: 3, assists: 4),
  PlayerDTO(id: 'cassin', name: 'Cassin', team: 'Lava Jato', teamId: '1'),
  PlayerDTO(id: 'fora', name: 'Fora', team: 'Riacho', teamId: '3', goals: 9),
];

class _FakePlayers implements IPlayersRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Either<Failure, PlayerDTO?>> getPlayerByUser({required String userId, String? season}) async =>
      const Right(null);
  @override
  Future<Either<Failure, void>> setChampionships(
    PlayerDTO player, {
    required String teamId,
    required String team,
    required Set<int> selected,
    required List<int> teamChampionships,
    String? season,
  }) async =>
      const Right(null);

  @override
  Stream<Either<Failure, PlayerDTO?>> watchPlayerOfUser({required String userId, String? season}) =>
      const Stream.empty();

  @override
  Future<Either<Failure, void>> enroll(PlayerDTO player, PlayerEnrollment enrollment, {String? season}) async =>
      const Right(null);

  @override
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayersInChampionship({
    required int championshipId,
    required String field,
    int limit = 50,
    String? season,
  }) async =>
      const Right([]);

  final controller = StreamController<Either<Failure, PlayerDTO?>>();
  final updated = <PlayerDTO>[];
  final deleted = <PlayerDTO>[];
  final removed = <PlayerDTO>[];
  final removedEnrollments = <int>[];

  @override
  Future<Either<Failure, void>> removeDeletedEnrollment(PlayerDTO player, int championshipId, {String? season}) async {
    removedEnrollments.add(championshipId);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> removeFromSquad(PlayerDTO player, {int? championshipId, String? season}) async {
    removed.add(player);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deletePlayer(PlayerDTO player, {String? season}) async {
    deleted.add(player);
    return const Right(null);
  }

  @override
  Stream<Either<Failure, PlayerDTO?>> watchPlayer({required String id, String? season}) => controller.stream;

  @override
  Future<Either<Failure, List<PlayerDTO>>> getPlayers({String? season}) async => const Right(_all);

  /// Como a consulta: só os times pedidos, decrescente pelo quesito, limitado.
  @override
  Future<Either<Failure, List<PlayerDTO>>> getTopPlayers({
    required List<String> teamIds,
    required String field,
    int limit = 50,
    String? season,
  }) async {
    final top = _all.where((p) => teamIds.contains(p.teamId)).toList();
    return Right(PlayersDataSource.mergeTopPlayers([top], field: field, limit: limit));
  }

  @override
  Future<Either<Failure, void>> updatePlayer(PlayerDTO player, {String? season}) async {
    updated.add(player);
    return const Right(null);
  }

  /// Fotos gravadas sozinhas (o próprio atleta): (id, url).
  final photos = <(String, String)>[];

  @override
  Future<Either<Failure, void>> updatePlayerPhoto({required String id, required String url, String? season}) async {
    photos.add((id, url));
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<PlayerDTO>>> watchTeamPlayers(
          {String teamId = '', required String teamName, String? season}) =>
      const Stream.empty();

  @override
  Future<Either<Failure, void>> createPlayer(PlayerDTO player, {String? season}) async => const Right(null);

  @override
  Future<Either<Failure, int>> repairTotals(
    Map<String, ({int goals, int assists})> friendlyCounts, {
    String? season,
    Map<String, Map<int, ChampionshipStatCount>> championshipCounts = const {},
  }) async =>
      const Right(0);

  @override
  Future<Either<Failure, void>> assignUnassigned({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    String? season,
  }) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> incrementStats({
    required String playerId,
    int goals = 0,
    int assists = 0,
    PlayerEnrollment? enrollment,
    bool friendly = false,
    String? season,
  }) async =>
      const Right(null);
}

class _FakeTeams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.fromFuture(_load(region: region, season: season));

  Future<Either<Failure, List<TeamDTO>>> _load({String? region, String? season}) async {
    const all = [
      TeamDTO(id: '1', name: 'Lava Jato', region: 'Floresta', imageUrl: 'https://img/lj.png'),
      TeamDTO(id: '2', name: 'Volta', region: 'Floresta'),
      TeamDTO(id: '3', name: 'Riacho', region: 'Santo inacio'),
    ];
    return Right(region == null ? all : all.where((t) => t.region == region).toList());
  }
}

class _FakeGoalCards implements GetPlayerGoalCardsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<NewsDTO>>> call(String playerId, {bool force = false}) =>
      Stream.fromFuture(_load(playerId));

  Future<Either<Failure, List<NewsDTO>>> _load(String playerId) async => Right([
        NewsDTO(id: 'c2', tag: NewsDTO.goalTag, date: DateTime(2026, 10, 2), scorerId: playerId, scorerName: 'Dudu'),
        NewsDTO(
            id: 'c1', tag: NewsDTO.goalTag, date: DateTime(2026, 9, 1), assistantId: playerId, assistantName: 'Dudu'),
      ]);
}

/// Ranking sem cache local: sempre o cálculo real.
class _NoCacheRanking implements GetStatsRankingCacheFirstUseCase {
  final GetStatsRankingUseCase inner;

  _NoCacheRanking(this.inner);

  @override
  Stream<Either<Failure, StatsRanking>> call({
    required StatsRankingType type,
    required String region,
    String? season,
    int? championshipId,
    bool force = false,
  }) =>
      Stream.fromFuture(inner(type: type, region: region, season: season));
}

/// Competições da temporada (nulo = a leitura falha).
class _SeasonChampionships implements GetSeasonChampionshipsCacheFirstUseCase {
  List<ChampionshipDTO>? list = const [ChampionshipDTO(id: 'c7', championshipId: 7, title: 'Copa Floresta')];

  @override
  Stream<Either<Failure, List<ChampionshipDTO>>> call(String season, {bool force = false}) =>
      Stream.value(list == null ? Left(ErrorWithMessage('falhou')) : Right(list!));

  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) =>
      call(season, force: force).last;
}

class _NoChampionships implements GetRegionChampionshipsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<ChampionshipDTO>>> call(
          {required String region, required String season, bool force = false}) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorage implements StorageUploadService {
  @override
  Future<Either<Failure, String>> uploadImage(
          {required File file, required String folder, String? fileName, ImageUploadProfile? profile}) async =>
      const Right('https://img/nova.png');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session(String uid, {bool admin = false, bool playerMode = false})
      : super(SessionState(
          user: UserDTO(id: uid, name: 'Conta', email: 'c@x.com', isAdmin: admin),
          playerMode: playerMode,
        ));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MyPlayer extends MyPlayerCubit {
  _MyPlayer(PlayerDTO? player) : super(_NoRequest(), _NoUserPlayer()) {
    emit(MyPlayerState(player: player));
  }
}

class _NoRequest implements WatchMyPlayerRequestUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoUserPlayer implements WatchUserPlayerUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Owned extends Cubit<OwnedTeamState> implements OwnedTeamCubit {
  _Owned() : super(const OwnedTeamState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(selectedSeason: '2023'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakePlayers players;
  late PlayerProfileCubit cubit;
  late _SeasonChampionships seasonChampionships;

  setUp(() {
    players = _FakePlayers();
    seasonChampionships = _SeasonChampionships();
    final teams = _FakeTeams();
    cubit = PlayerProfileCubit(
      WatchPlayerUseCase(players),
      teams,
      _NoCacheRanking(GetStatsRankingUseCase(teams, GetTopPlayersUseCase(players))),
      _FakeGoalCards(),
      UpdatePlayerUseCase(players, _FakeStorage()),
      DeletePlayerUseCase(players),
      RemovePlayerFromSquadUseCase(players),
      AdjustPlayerStatsUseCase(players),
      AssignUnassignedStatsUseCase(players),
      _NoChampionships(),
      _NoRegionMatches(),
      _NoAwards(),
      _NoHistory(),
      UpdatePlayerPhotoUseCase(players, _FakeStorage()),
      RemoveDeletedEnrollmentUseCase(players),
      seasonChampionships,
    );
  });

  tearDown(() => cubit.close());

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 10));

  final pushed = <RouteSettings>[];

  Future<void> pumpPage(
    WidgetTester tester, {
    required String uid,
    bool admin = false,
    bool playerMode = false,
    String playerUserId = 'u1',
    PlayerDTO? myPlayer,
    Map<String, ShowcaseDTO>? showcases,
    Map<String, List<ChampionshipDTO>> championships = const {},
    PlayerDTO? player,
    double width = 400,
    double height = 1400,
    GlobalKey? boundary,
    bool embedded = false,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    pushed.clear();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session(uid, admin: admin, playerMode: playerMode)),
        BlocProvider<OwnedTeamCubit>(create: (_) => _Owned()),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
        BlocProvider<MyPlayerCubit>(create: (_) => _MyPlayer(myPlayer)),
        BlocProvider<PlayerProfileCubit>.value(value: cubit),
        BlocProvider<AthleteShowcaseCubit>(
          create: (_) => fakeShowcaseCubit(showcases: showcases, championships: championships),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: (settings) {
          pushed.add(settings);
          return MaterialPageRoute(builder: (_) => const SizedBox());
        },
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: RepaintBoundary(
          key: boundary,
          child: embedded
              ? const Scaffold(
                  body: PlayerProfilePage(playerId: 'dudu', season: '2023', embedded: true, top: Text('faixa-conta')),
                )
              : const PlayerProfilePage(playerId: 'dudu', season: '2023'),
        ),
      ),
    ));
    players.controller.add(Right((player ?? _dudu).copyWith(userId: playerUserId)));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('selo de câmera da foto só para o próprio atleta', (tester) async {
    await pumpPage(tester, uid: 'u1');
    expect(find.byKey(const ValueKey('athlete-photo-change')), findsOneWidget);
    expect(find.text('Trocar minha foto'), findsNothing);
  });

  testWidgets('outra conta não vê o selo de câmera', (tester) async {
    await pumpPage(tester, uid: 'u2');
    expect(find.byKey(const ValueKey('athlete-photo-change')), findsNothing);
  });

  testWidgets('admin no modo jogador: vê como o atleta da conta (selo de câmera)', (tester) async {
    await pumpPage(tester, uid: 'u1', admin: true, playerMode: true);
    expect(find.byKey(const ValueKey('athlete-photo-change')), findsOneWidget);
  });

  testWidgets('"É você?": conta sem atleta vê no atleta sem conta e abre o "Sou jogador"', (tester) async {
    await pumpPage(tester, uid: 'u2', playerUserId: '');
    expect(find.text('É você, Dudu?'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('athlete-claim')));
    await tester.tap(find.byKey(const ValueKey('athlete-claim')));
    await tester.pumpAndSettle();
    expect(pushed.single.name, AppRoutes.playerRequestPage);
    expect(
      pushed.single.arguments,
      const PlayerClaimArgs(playerId: 'dudu', team: 'Lava Jato', teamId: '1', region: 'Floresta'),
    );
  });

  testWidgets('"É você?" some no atleta com conta', (tester) async {
    await pumpPage(tester, uid: 'u2');
    expect(find.byKey(const ValueKey('athlete-claim')), findsNothing);
  });

  testWidgets('"É você?" some para a conta que já é atleta', (tester) async {
    await pumpPage(tester, uid: 'u2', playerUserId: '', myPlayer: const PlayerDTO(id: 'x', name: 'X', team: 'Volta'));
    expect(find.byKey(const ValueKey('athlete-claim')), findsNothing);
  });

  testWidgets('"É você?" some para o admin', (tester) async {
    await pumpPage(tester, uid: 'u9', playerUserId: '', admin: true);
    expect(find.byKey(const ValueKey('athlete-claim')), findsNothing);
  });

  group('vitrine', () {
    const showcase = ShowcaseDTO(
      userId: 'u1',
      bio: 'Atacante rápido, gosto de jogar pelos lados e finalizar de primeira.',
      foot: DominantFoot.left,
      height: 178,
      city: 'Floresta',
      links: {
        ShowcaseNetwork.instagram: 'https://instagram.com/dudu',
        ShowcaseNetwork.youtube: 'https://youtube.com/@dudu',
      },
      photos: [
        ShowcasePhoto(id: 'f1', url: 'https://img/f1.jpg', caption: 'Final da Copa'),
        ShowcasePhoto(id: 'f2', url: 'https://img/f2.jpg'),
        ShowcasePhoto(id: 'f3', url: 'https://img/f3.jpg'),
        ShowcasePhoto(id: 'f4', url: 'https://img/f4.jpg'),
      ],
      videos: [
        ShowcaseVideo(id: 'v1', url: 'https://www.instagram.com/reel/abc', title: 'Golaço de bicicleta'),
        ShowcaseVideo(id: 'v2', url: 'https://youtu.be/xyz'),
      ],
      titles: [
        DeclaredTitle(id: 't1', title: 'Copa Verão', competition: 'Liga de Floresta', year: 2022),
        DeclaredTitle(id: 't2', title: 'Torneio da Praia', year: 2021, placement: DeclaredPlacement.topScorer),
      ],
    );
    const cup = ChampionshipDTO(
      id: 'cup',
      championshipId: 7,
      title: 'Copa Floresta 2023',
      closed: true,
      champion: ChampionshipPodiumTeam(teamId: '1', name: 'Lava Jato'),
    );
    const league = ChampionshipDTO(
      id: 'league',
      championshipId: 8,
      title: 'Liga Regional',
      closed: true,
      champion: ChampionshipPodiumTeam(teamId: '2', name: 'Volta'),
      runnerUp: ChampionshipPodiumTeam(teamId: '1', name: 'Lava Jato'),
    );

    Future<void> settleTabs(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('abas Vitrine · Títulos · Números; a vitrine mostra sobre, vídeos e galeria', (tester) async {
      await pumpPage(tester, uid: 'outro', showcases: {
        'u1': showcase
      }, championships: {
        '2023': [cup, league]
      });
      await settleTabs(tester);
      expect(find.text('Vitrine'), findsOneWidget);
      expect(find.text('Títulos'), findsWidgets);
      expect(find.text('Números'), findsOneWidget);
      expect(find.textContaining('Atacante rápido'), findsOneWidget);
      expect(find.text('Canhoto'), findsOneWidget);
      expect(find.text('1,78 m'), findsOneWidget);
      expect(find.text('Golaço de bicicleta'), findsOneWidget);
      expect(find.text('Ver no YouTube'), findsOneWidget);
      expect(find.byKey(const ValueKey('showcase-photo-f1')), findsOneWidget);
      // Visitante não edita.
      expect(find.text('Editar vitrine'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('aba Títulos: automáticos (campeão, vice) e os declarados com o selo', (tester) async {
      await pumpPage(tester, uid: 'outro', showcases: {
        'u1': showcase
      }, championships: {
        '2023': [cup, league]
      });
      await settleTabs(tester);
      await tester.tap(find.widgetWithText(Tab, 'Títulos'));
      await settleTabs(tester);
      expect(find.text('CAMPEÃO'), findsWidgets);
      expect(find.text('Copa Floresta 2023'), findsOneWidget);
      expect(find.text('VICE-CAMPEÃO'), findsOneWidget);
      expect(find.text('Copa Verão'), findsOneWidget);
      expect(find.text('Declarado'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('aba Títulos: o dono compartilha os automáticos (não os declarados)', (tester) async {
      await pumpPage(tester, uid: 'u1', showcases: {
        'u1': showcase
      }, championships: {
        '2023': [cup, league]
      });
      await settleTabs(tester);
      await tester.tap(find.widgetWithText(Tab, 'Títulos'));
      await settleTabs(tester);
      // Campeão e vice: um "Compartilhar" cada; os 2 declarados, nenhum.
      expect(find.text('Compartilhar'), findsNWidgets(2));
      final share = find.byKey(const ValueKey('title-share-champion-7-2023'));
      expect(share, findsOneWidget);
      await tester.ensureVisible(share);
      await tester.tap(share);
      await tester.pump();
      final route = pushed.last;
      expect(route.name, AppRoutes.titleArtPage);
      final args = route.arguments as Map<String, dynamic>;
      final title = args['title'] as AthleteTitle;
      expect((title.kind, title.championship), (AthleteTitleKind.champion, 'Copa Floresta 2023'));
      expect((args['player'] as PlayerDTO).id, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('aba Títulos: visitante não vê o "Compartilhar"', (tester) async {
      await pumpPage(tester, uid: 'outro', showcases: {
        'u1': showcase
      }, championships: {
        '2023': [cup, league]
      });
      await settleTabs(tester);
      await tester.tap(find.widgetWithText(Tab, 'Títulos'));
      await settleTabs(tester);
      expect(find.text('Compartilhar'), findsNothing);
    });

    testWidgets('o dono vê "Monte sua vitrine" e abre o "Editar vitrine"', (tester) async {
      await pumpPage(tester, uid: 'u1');
      await settleTabs(tester);
      expect(find.text('Monte sua vitrine'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('showcase-build')));
      await tester.pump();
      final route = pushed.last;
      expect(route.name, AppRoutes.athleteShowcaseEditPage);
      final args = route.arguments as ShowcaseEditArgs;
      expect((args.showcase.userId, args.asAdmin), ('u1', false));
    });

    testWidgets('visitante de vitrine vazia vê o aviso; atleta sem conta, o aviso do vínculo', (tester) async {
      await pumpPage(tester, uid: 'outro');
      await settleTabs(tester);
      expect(find.text('Dudu ainda não montou a vitrine.'), findsOneWidget);
      await pumpPage(tester, uid: 'outro', playerUserId: '');
      await settleTabs(tester);
      expect(find.textContaining('vincula a conta'), findsOneWidget);
    });

    testWidgets('o admin edita a vitrine de outra conta como admin', (tester) async {
      await pumpPage(tester, uid: 'adm', admin: true, showcases: {'u1': showcase});
      await settleTabs(tester);
      await tester.tap(find.text('Editar vitrine').first);
      await tester.pump();
      final args = pushed.last.arguments as ShowcaseEditArgs;
      expect(args.asAdmin, isTrue);
      expect(args.showcase, showcase);
    });

    testWidgets('embutido na aba Perfil: sem AppBar, faixa da conta e compartilhar na capa', (tester) async {
      await pumpPage(tester, uid: 'u1', showcases: {'u1': showcase}, embedded: true);
      await settleTabs(tester);
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('faixa-conta'), findsOneWidget);
      expect(find.byKey(const ValueKey('athlete-share')), findsOneWidget);
      expect(find.byKey(const ValueKey('athlete-link-team')), findsNothing);
      expect(find.text('Vitrine'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('embutido, admin: o "vincular" também vai para a capa', (tester) async {
      await pumpPage(tester, uid: 'adm', admin: true, embedded: true);
      await settleTabs(tester);
      expect(find.byKey(const ValueKey('athlete-link-team')), findsOneWidget);
    });

    testWidgets('320 px sem estouro', (tester) async {
      await pumpPage(tester,
          uid: 'u1',
          showcases: {'u1': showcase},
          championships: {
            '2023': [cup, league]
          },
          width: 320,
          height: 1200);
      await settleTabs(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.widgetWithText(Tab, 'Títulos'));
      await settleTabs(tester);
      expect(tester.takeException(), isNull);
    });

    const athlete = PlayerDTO(
      id: 'dudu',
      name: 'Eduardo Santos',
      team: 'Lava Jato',
      teamId: '1',
      goals: 12,
      assists: 5,
      position: 'atacante',
    );
    const previewDir = 'build/athlete_profile_previews';
    final skipPreview = Platform.environment['ATHLETE_PROFILE_PREVIEW'] != '1';

    Future<void> preview(
      WidgetTester tester,
      String name, {
      required String uid,
      Map<String, ShowcaseDTO>? showcases,
      String? tab,
      double width = 400,
      double height = 1500,
      bool embedded = false,
    }) async {
      final tmp = Directory.systemTemp.createTempSync('profile_preview');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => tmp.path,
      );
      await tester.runAsync(() async {
        await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
        await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
        final root = Platform.environment['FLUTTER_ROOT'] ?? '';
        await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
      });
      final key = GlobalKey();
      await pumpPage(tester,
          uid: uid,
          showcases: showcases,
          championships: {
            '2023': [cup, league]
          },
          player: athlete,
          boundary: key,
          width: width,
          height: height,
          embedded: embedded);
      await settleTabs(tester);
      if (tab != null) {
        await tester.tap(find.widgetWithText(Tab, tab));
        await settleTabs(tester);
      }
      Directory(previewDir).createSync(recursive: true);
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      });
      File('$previewDir/$name.png').writeAsBytesSync(png!);
      // Imagens de rede falham no teste: só importa o layout.
      tester.takeException();
    }

    testWidgets('prévia: vitrine', (tester) async {
      await preview(tester, 'vitrine', uid: 'u1', showcases: {'u1': showcase});
    }, skip: skipPreview);
    testWidgets('prévia: títulos', (tester) async {
      await preview(tester, 'titulos', uid: 'u1', showcases: {'u1': showcase}, tab: 'Títulos');
    }, skip: skipPreview);
    testWidgets('prévia: números', (tester) async {
      await preview(tester, 'numeros', uid: 'u1', showcases: {'u1': showcase}, tab: 'Números');
    }, skip: skipPreview);
    testWidgets('prévia: vazia do dono', (tester) async {
      await preview(tester, 'vazia_dono', uid: 'u1', height: 1100);
    }, skip: skipPreview);
    testWidgets('prévia: 320 px', (tester) async {
      await preview(tester, '320', uid: 'outro', showcases: {'u1': showcase}, width: 320, height: 1300);
    }, skip: skipPreview);
    testWidgets('prévia: embutido na aba Perfil', (tester) async {
      await preview(tester, 'aba_perfil', uid: 'u1', showcases: {'u1': showcase}, embedded: true, height: 1100);
    }, skip: skipPreview);
    testWidgets('prévia: 320 px títulos', (tester) async {
      await preview(tester, '320_titulos', uid: 'outro', showcases: {'u1': showcase}, tab: 'Títulos', width: 320);
    }, skip: skipPreview);
  });

  testWidgets('o admin tem o editor completo, não o botão do atleta', (tester) async {
    await pumpPage(tester, uid: 'u1', admin: true);
    expect(find.byKey(const ValueKey('athlete-photo-change')), findsNothing);
  });

  test('o próprio atleta troca a foto: grava só a foto, não o cadastro inteiro', () async {
    cubit.watch(playerId: 'dudu', season: '2023');
    players.controller.add(const Right(_dudu));
    await settle();
    await cubit.changeOwnPhoto(File('foto.jpg'));
    expect(players.photos, [('dudu', 'https://img/nova.png')]);
    expect(players.updated, isEmpty);
    expect(cubit.state.player?.imageUrl, 'https://img/nova.png');
    expect(cubit.state.saving, isFalse);
  });

  test('jogador, time, posições (empate divide) e participações', () async {
    cubit.watch(playerId: 'dudu', season: '2023');
    players.controller.add(const Right(_dudu));
    await settle();

    final state = cubit.state;
    expect(state.player, _dudu);
    expect(state.team?.imageUrl, 'https://img/lj.png');
    // Rafa 5 (1º); Dudu e Gabriel 3 (2º). "Fora" é de outra região.
    expect(state.goalsRank, 2);
    // Gabriel 4 (1º), Dudu 1 (2º).
    expect(state.assistsRank, 2);
    expect(state.participations.map((c) => c.id), ['c2', 'c1']);
  });

  test('sem gols → fora do ranking', () async {
    cubit.watch(playerId: 'cassin');
    players.controller.add(const Right(PlayerDTO(id: 'cassin', name: 'Cassin', team: 'Lava Jato')));
    await settle();
    expect(cubit.state.goalsRank, isNull);
    expect(cubit.state.assistsRank, isNull);
  });

  test('documento inexistente → notFound', () async {
    cubit.watch(playerId: 'x');
    players.controller.add(const Right(null));
    await settle();
    expect(cubit.state.notFound, isTrue);
  });

  test('admin: ajustes nunca ficam negativos; renomear exige 3 letras', () async {
    cubit.watch(playerId: 'dudu');
    players.controller.add(const Right(PlayerDTO(id: 'dudu', name: 'Dudu', team: 'Lava Jato', goals: 0, assists: 1)));
    await settle();

    await cubit.adjustGoals(-1);
    expect(players.updated.last.goals, 0);
    await cubit.adjustAssists(1);
    expect(players.updated.last.assists, 2);
    expect(cubit.state.player?.assists, 2);

    final count = players.updated.length;
    await cubit.rename('  ab ');
    expect(players.updated.length, count);
    await cubit.rename('  Dudu Silva ');
    expect(players.updated.last.name, 'Dudu Silva');
  });

  test('com inscrições, o geral (soma das competições) não se ajusta direto', () async {
    cubit.watch(playerId: 'dudu');
    players.controller.add(const Right(PlayerDTO(
      id: 'dudu',
      name: 'Dudu',
      team: 'Lava Jato',
      goals: 3,
      enrollments: [PlayerEnrollment(championshipId: 7, teamId: '1', team: 'Lava Jato', goals: 3)],
      hasEnrollmentField: true,
    )));
    await settle();

    final count = players.updated.length;
    await cubit.adjustGoals(-1);
    await cubit.adjustAssists(1);
    expect(players.updated.length, count);
    expect(cubit.state.player?.goals, 3);
  });

  test('trocar a foto envia e grava a nova URL', () async {
    cubit.watch(playerId: 'dudu');
    players.controller.add(const Right(_dudu));
    await settle();
    await cubit.changePhoto(File('foto.png'));
    expect(players.updated.last.imageUrl, 'https://img/nova.png');
    expect(cubit.state.saving, isFalse);
  });

  test('excluir apaga o jogador e avisa com nome e time', () async {
    cubit.watch(playerId: 'dudu');
    players.controller.add(const Right(_dudu));
    await settle();
    await cubit.delete();
    expect(players.deleted.single.id, _dudu.id);
    expect(
      cubit.state,
      isA<DeletedPlayerProfileState>()
          .having((s) => s.name, 'name', _dudu.name)
          .having((s) => s.teamName, 'team', _dudu.team),
    );
  });

  test('vinculado: remover do elenco mantém o jogador e avisa', () async {
    const linked = PlayerDTO(id: 'kaio', name: 'Kaio', team: 'Lava Jato', goals: 7, userId: 'AbC1');
    cubit.watch(playerId: 'kaio');
    players.controller.add(const Right(linked));
    await settle();
    await cubit.removeFromSquad();
    expect(players.removed.single.id, 'kaio');
    expect(players.deleted, isEmpty);
    expect(cubit.state, isA<RemovedFromSquadPlayerProfileState>());

    // O stream chega sem time: some o time e as posições, ficam os gols.
    players.controller.add(Right(linked.copyWith(team: '')));
    await settle();
    expect(cubit.state.team, isNull);
    expect(cubit.state.goalsRank, isNull);
    expect(cubit.state.player?.goals, 7);
  });

  test('falha do stream sem jogador → estado de erro', () async {
    cubit.watch(playerId: 'dudu');
    players.controller.add(Left(ErrorWithMessage('erro')));
    await settle();
    expect(cubit.state, isA<ErrorPlayerProfileState>());
    expect(cubit.state.player, isNull);
  });

  group('competição excluída em "Atua por"', () {
    // Inscrito na 7 (existe) e na 9 (excluída: fora da temporada).
    const enrolled = PlayerDTO(
      id: 'dudu',
      name: 'Dudu',
      team: 'Lava Jato',
      teamId: '1',
      goals: 5,
      assists: 2,
      enrollments: [
        PlayerEnrollment(championshipId: 7, teamId: '1', team: 'Lava Jato', goals: 3, assists: 1),
        PlayerEnrollment(championshipId: 9, teamId: '4', team: 'Riacho', goals: 2, assists: 1),
      ],
      hasEnrollmentField: true,
    );

    Future<void> openNumbers(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.widgetWithText(Tab, 'Números'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    test('campos: apaga a inscrição, tira os números do Geral e refaz os idsTimes', () {
      final fields = PlayersDataSource.deletedEnrollmentFields(enrolled, 9);
      expect(fields[FieldPath(const ['inscricoes', 'c9'])], isA<FieldValue>());
      expect(fields['idsTimes'], ['1']);
      expect((fields['nGols'], fields['nAssistencias']), (3, 1));
      // Nunca negativo.
      final low = PlayersDataSource.deletedEnrollmentFields(enrolled.copyWith(goals: 1, assists: 0), 9);
      expect((low['nGols'], low['nAssistencias']), (0, 0));
      // O time principal fica, e o de outra inscrição também.
      expect(PlayersDataSource.deletedEnrollmentFields(enrolled, 7)['idsTimes'], ['1', '4']);
    });

    test('estado: só é excluída com a lista da temporada carregada', () {
      expect(const PlayerProfileState().isOrphanEnrollment(9), isFalse);
      const loaded =
          PlayerProfileState(seasonChampionships: [ChampionshipDTO(id: 'c7', championshipId: 7, title: 'Copa')]);
      expect((loaded.isOrphanEnrollment(7), loaded.isOrphanEnrollment(9)), (false, true));
    });

    test('cubit: carrega os ids da temporada e remove o vínculo', () async {
      cubit.watch(playerId: 'dudu', season: '2023');
      players.controller.add(const Right(enrolled));
      await settle();
      expect(cubit.state.seasonChampionships?.map((c) => c.championshipId), [7]);
      await cubit.removeDeletedEnrollment(9);
      expect(players.removedEnrollments, [9]);
      expect(cubit.state, isA<EnrollmentRemovedPlayerProfileState>());
    });

    testWidgets('visitante não vê a competição excluída; a existente segue normal', (tester) async {
      await pumpPage(tester, uid: 'outro', player: enrolled);
      await openNumbers(tester);
      expect(find.text('Copa Floresta'), findsOneWidget);
      expect(find.text('Riacho'), findsNothing);
      expect(find.text('Competição excluída'), findsNothing);
      expect(find.byKey(const ValueKey('enrollment-remove-9')), findsNothing);
    });

    testWidgets('lista da temporada falhou: nada some', (tester) async {
      seasonChampionships.list = null;
      await pumpPage(tester, uid: 'outro', player: enrolled);
      await openNumbers(tester);
      expect(find.text('Riacho'), findsOneWidget);
      expect(find.text('Competição excluída'), findsNothing);
    });

    testWidgets('admin vê "Competição excluída" e remove o vínculo com confirmação', (tester) async {
      await pumpPage(tester, uid: 'admin', admin: true, player: enrolled);
      await openNumbers(tester);
      expect(find.text('Competição excluída'), findsOneWidget);
      expect(find.byKey(const ValueKey('enrollment-remove-7')), findsNothing);
      final remove = find.byKey(const ValueKey('enrollment-remove-9'));
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.textContaining('Os 2 gols e 1 assistências'), findsOneWidget);
      await tester.tap(find.text('Remover vínculo').last);
      await tester.pumpAndSettle();
      expect(players.removedEnrollments, [9]);
      expect(find.textContaining('com a competição excluída removido'), findsOneWidget);
    });
  });
}

class _NoRegionMatches implements GetRegionMatchesCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<MatchDTO>>> call({required String region, String? season, bool force = false}) =>
      Stream.value(const Right([]));

  @override
  Future<Either<Failure, List<MatchDTO>>> latest({required String region, String? season, bool force = false}) =>
      call(region: region, season: season).last;
}

class _NoAwards implements GetPlayerAwardsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<MatchDTO>>> call({required String playerId, String? season, bool force = false}) =>
      Stream.value(const Right([]));
}

class _NoHistory implements GetPlayerSeasonHistoryCacheFirstUseCase {
  @override
  Future<Either<Failure, List<PlayerSeasonSummary>>> call(
          {required String userId, required List<String> seasons, bool force = false}) async =>
      const Right([]);
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}
