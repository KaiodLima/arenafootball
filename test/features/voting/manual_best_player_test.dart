import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_craque.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_best_player_usecase.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/features/voting/data/dtos/voting_rules_dto.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';
import 'package:arena_soccer/features/voting/domain/match_vote_ref.dart';
import 'package:arena_soccer/features/voting/domain/usecases/calculate_best_player_usecase.dart';
import 'package:arena_soccer/features/voting/domain/usecases/get_elected_player_usecase.dart';
import 'package:arena_soccer/features/voting/domain/usecases/get_voting_rules_cache_first_usecase.dart';
import 'package:arena_soccer/features/voting/domain/voting_outcome.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/set_best_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/set_best_player_sheet.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_match_usecase.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/page/elected_player_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Repositório falso: guarda a última gravação do craque.
class _Repo implements IMatchesRepository {
  int calls = 0;
  MatchCraque? craque;
  bool? closeVoting;

  @override
  Future<Either<Failure, void>> setBestPlayer({
    required String matchId,
    MatchCraque? craque,
    bool closeVoting = false,
    String? season,
  }) async {
    calls++;
    this.craque = craque;
    this.closeVoting = closeVoting;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tally implements CalculateBestPlayerUseCase {
  final List<VoteTally> ranking;

  _Tally(this.ranking);

  @override
  Future<Either<Failure, List<VoteTally>>> call(MatchVoteRef ref,
          {List<PlayerDTO> players = const [], bool force = false}) async =>
      Right(ranking);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.value(const Right([TeamDTO(id: '1', name: 'Lava Jato'), TeamDTO(id: '2', name: 'Real')]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _home = [
  PlayerDTO(id: 'p1', name: 'Carlos', team: 'Lava Jato', teamId: '1', position: 'atacante'),
  PlayerDTO(id: 'p2', name: 'Beto', team: 'Lava Jato', teamId: '1', position: 'goleiro'),
];
const _away = [PlayerDTO(id: 'p3', name: 'Rui', team: 'Real', teamId: '2', position: 'meia')];

class _Players implements WatchTeamPlayersUseCase {
  @override
  Stream<Either<Failure, List<PlayerDTO>>> call({String teamId = '', required String teamName, String? season}) =>
      Stream.value(Right(teamId == '1' ? _home : _away));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Rules implements GetVotingRulesCacheFirstUseCase {
  @override
  Stream<Either<Failure, VotingRulesDTO>> call({bool force = false}) => Stream.value(const Right(VotingRulesDTO()));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const AuthenticatedSessionState(user: UserDTO(id: 'u1', name: 'Ana', email: 'a@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A partida lida pelo id (a de verdade, com o craque manual).
class _WatchMatch implements WatchMatchUseCase {
  final MatchDTO? match;

  _WatchMatch(this.match);

  @override
  Stream<Either<Failure, MatchDTO?>> call({required String matchId, String? season}) => Stream.value(Right(match));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Organizer extends Cubit<OrganizerModeState> implements OrganizerModeCubit {
  _Organizer() : super(const OrganizerModeState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _match = MatchDTO(id: 'm1', homeTeam: 'Lava Jato', awayTeam: 'Real', homeTeamId: '1', awayTeamId: '2');

BestPlayerPick _pick({int votes = 2, int total = 8}) =>
    (playerId: 'p3', playerName: 'Rui', teamId: '2', votes: votes, totalVotes: total);

void main() {
  group('SetMatchBestPlayerUseCase', () {
    test('com a votação aberta grava o craque manual e fecha a votação', () async {
      final repo = _Repo();
      final result =
          await SetMatchBestPlayerUseCase(repo)(match: _match.copyWith(isVotingOpen: true), pick: _pick(), setBy: 'u1');
      expect(repo.closeVoting, isTrue);
      expect(repo.craque?.manual, isTrue);
      expect(repo.craque?.setBy, 'u1');
      expect(repo.craque?.votes, 2);
      expect(repo.craque?.percent, 25);
      expect(repo.craque?.toManualMap()['manual'], true);
      expect(result.right.isVotingOpen, isFalse);
      expect(result.right.craque?.playerName, 'Rui');
      expect(result.right.electedPlayerId, 'p3');
    });

    test('com a votação fechada não mexe nela; sem votos = 0%', () async {
      final repo = _Repo();
      await SetMatchBestPlayerUseCase(repo)(match: _match, pick: _pick(votes: 0, total: 0), setBy: 'u1');
      expect(repo.closeVoting, isFalse);
      expect(repo.craque?.percent, 0);
    });

    test('sem conta não grava', () async {
      final repo = _Repo();
      final result = await SetMatchBestPlayerUseCase(repo)(match: _match, pick: _pick(), setBy: '');
      expect(result.isLeft, isTrue);
      expect(repo.calls, 0);
    });

    test('desfazer apaga o craque', () async {
      final repo = _Repo();
      final withCraque = _match.copyWith(craque: () => const MatchCraque(playerName: 'Rui', manual: true));
      final result = await SetMatchBestPlayerUseCase(repo).clear(match: withCraque);
      expect(repo.calls, 1);
      expect(repo.craque, isNull);
      expect(result.right.craque, isNull);
      expect(result.right.bestPlayerName, '');
    });
  });

  group('GetElectedPlayerUseCase', () {
    final tally = _Tally(const [
      VoteTally(playerName: 'Carlos', team: 'Lava Jato', teamId: '1', votes: 30),
      VoteTally(playerName: 'Rui', team: 'Real', teamId: '2', votes: 5),
    ]);

    test('prefere o craque manual (com os votos reais dele)', () async {
      final useCase = GetElectedPlayerUseCase(tally, _Teams(), _Players(), _Rules());
      final ref = MatchVoteRef.of(
        _match.copyWith(
            craque: () => const MatchCraque(playerId: 'p3', playerName: 'Rui', teamId: '2', manual: true, votes: 5)),
        '2024',
      );
      final result = (await useCase(ref)).right;
      expect(result.elected?.playerName, 'Rui');
      expect(result.elected?.team, 'Real');
      expect(result.elected?.votes, 5);
      expect(result.outcome?.reason, VotingOutcomeReason.elected);
      expect(result.outcome?.leaderPercent, 14);
    });

    test('manual mesmo sem votos', () async {
      final useCase = GetElectedPlayerUseCase(_Tally(const []), _Teams(), _Players(), _Rules());
      final ref = MatchVoteRef.of(
        _match.copyWith(craque: () => const MatchCraque(playerId: 'p2', playerName: 'Beto', teamId: '1', manual: true)),
        '2024',
      );
      final result = (await useCase(ref)).right;
      expect(result.elected?.playerName, 'Beto');
      expect(result.elected?.votes, 0);
      expect(result.ranking, isEmpty);
    });

    test('sem manual segue pelos votos (eleito pelas functions não muda nada)', () async {
      final useCase = GetElectedPlayerUseCase(tally, _Teams(), _Players(), _Rules());
      final ref = MatchVoteRef.of(
        _match.copyWith(craque: () => const MatchCraque(playerId: 'p1', playerName: 'Carlos', teamId: '1')),
        '2024',
      );
      expect(ref.manualCraque, isNull);
      final result = (await useCase(ref)).right;
      expect(result.elected?.playerName, 'Carlos');
    });
  });

  test('selo "Definido manualmente" só para quem gerencia', () {
    const manual = MatchCraque(playerName: 'Rui', manual: true);
    const elected = MatchCraque(playerName: 'Rui');
    expect(manual.manualBadgeVisible(canManage: true), isTrue);
    expect(manual.manualBadgeVisible(canManage: false), isFalse);
    expect(elected.manualBadgeVisible(canManage: true), isFalse);
  });

  test('MatchDTO lê e guarda no cache o craque inteiro', () {
    final setAt = DateTime(2026, 11, 20, 18);
    final match = _match.copyWith(
      craque: () => MatchCraque(
        playerId: 'p3',
        playerName: 'Rui',
        teamId: '2',
        votes: 4,
        percent: 40,
        manual: true,
        setBy: 'u1',
        setAt: setAt,
      ),
    );
    final back = MatchDTO.fromCache(match.toCache());
    expect(back.craque, match.craque);
    expect(back.electedPlayerId, 'p3');
    expect(back.bestPlayerName, 'Rui');
    // Doc antigo: só o nome e o id.
    final old = MatchDTO.fromCache({
      'id': 'm2',
      'craque': {'nome': 'Dudu', 'idJogador': 'p9'},
    });
    expect(old.craque?.manual, isFalse);
    expect(old.craque?.playerName, 'Dudu');
  });

  testWidgets('a folha lista os participantes por time e a escolha grava', (tester) async {
    final repo = _Repo();
    final cubit = SetBestPlayerCubit(
      _Players(),
      _Tally(const [VoteTally(playerName: 'Rui', team: 'Real', teamId: '2', votes: 3)]),
      SetMatchBestPlayerUseCase(repo),
    );
    MatchDTO? popped;
    await tester.pumpWidget(BlocProvider<SessionCubit>(
      create: (_) => _Session(),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  popped = await Navigator.of(context).push<MatchDTO>(MaterialPageRoute(
                    builder: (_) => Scaffold(
                      body: BlocProvider<SetBestPlayerCubit>.value(
                        value: cubit..load(match: _match, season: '2024'),
                        child: const SetBestPlayerSheet(match: _match),
                      ),
                    ),
                  ));
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Lava Jato'), findsOneWidget);
    expect(find.text('Real'), findsOneWidget);
    expect(find.text('Carlos'), findsOneWidget);
    expect(find.text('Beto'), findsOneWidget);
    expect(find.text('Rui'), findsOneWidget);
    expect(find.text('3 votos'), findsOneWidget);

    await tester.ensureVisible(find.text('Rui'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rui'));
    await tester.pumpAndSettle();

    expect(repo.calls, 1);
    expect(repo.craque?.playerId, 'p3');
    expect(repo.craque?.teamId, '2');
    expect(repo.craque?.votes, 3);
    expect(repo.craque?.percent, 100);
    expect(popped?.craque?.manual, isTrue);
  });

  group('tela do eleito aberta pelo card do feed (partida só com os dados do card)', () {
    final tally = _Tally(const [
      VoteTally(playerName: 'Carlos', team: 'Lava Jato', teamId: '1', votes: 30),
      VoteTally(playerName: 'Rui', team: 'Real', teamId: '2', votes: 5),
    ]);
    final real = _match.copyWith(
        craque: () => const MatchCraque(playerId: 'p3', playerName: 'Rui', teamId: '2', manual: true, votes: 5));

    test('o cubit lê a partida pelo id e apura com o craque manual', () async {
      final cubit =
          ElectedPlayerCubit(GetElectedPlayerUseCase(tally, _Teams(), _Players(), _Rules()), _WatchMatch(real));
      addTearDown(cubit.close);
      await cubit.load(match: _match, season: '2024');
      final state = cubit.state as SuccessElectedPlayerState;
      expect(state.match?.craque?.manual, isTrue);
      expect(state.result?.elected?.playerName, 'Rui');
    });

    test('partida não achada (ou sem a leitura): segue com a recebida', () async {
      final cubit =
          ElectedPlayerCubit(GetElectedPlayerUseCase(tally, _Teams(), _Players(), _Rules()), _WatchMatch(null));
      addTearDown(cubit.close);
      await cubit.load(match: _match, season: '2024');
      expect((cubit.state as SuccessElectedPlayerState).result?.elected?.playerName, 'Carlos');
    });

    testWidgets('mostra o escolhido pelo admin e não a distribuição dos votos', (tester) async {
      final cubit =
          ElectedPlayerCubit(GetElectedPlayerUseCase(tally, _Teams(), _Players(), _Rules()), _WatchMatch(real));
      addTearDown(cubit.close);
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<SessionCubit>.value(value: _Session()),
            BlocProvider<OrganizerModeCubit>.value(value: _Organizer()),
            BlocProvider<ElectedPlayerCubit>.value(value: cubit),
          ],
          child: const ElectedPlayerPage(match: _match, season: '2024'),
        ),
      ));
      // A tela tem animação contínua: avança o suficiente para carregar.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Rui'), findsWidgets);
      expect(find.text('Carlos'), findsNothing);
      expect(find.text('Votação'), findsNothing, reason: 'sem a distribuição dos votos');
    });
  });
}
