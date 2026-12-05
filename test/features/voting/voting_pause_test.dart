import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_voting_paused_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_match_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/features/voting/data/dtos/vote_dto.dart';
import 'package:arena_soccer/features/voting/domain/match_vote_ref.dart';
import 'package:arena_soccer/features/voting/domain/usecases/cast_vote_usecase.dart';
import 'package:arena_soccer/features/voting/domain/usecases/get_my_vote_usecase.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/page/vote_best_player_page.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_action_bar.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';

const _open = MatchDTO(
  id: 'm1',
  homeTeam: 'Lava Jato',
  awayTeam: 'Volta',
  homeTeamId: '1',
  awayTeamId: '2',
  date: '12/11/2026',
  time: '18:00',
  isVotingOpen: true,
);
const _dudu = PlayerDTO(id: 'dudu', name: 'Dudu', team: 'Lava Jato', teamId: '1');

class _Repo implements IMatchesRepository {
  final calls = <bool>[];

  @override
  Future<Either<Failure, void>> setVotingPaused({required String matchId, required bool paused, String? season}) async {
    calls.add(paused);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> setVotingOpen({required String matchId, required bool isOpen, String? season}) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WatchMatch implements WatchMatchUseCase {
  final controller = StreamController<Either<Failure, MatchDTO?>>.broadcast();

  @override
  Stream<Either<Failure, MatchDTO?>> call({required String matchId, String? season}) => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Squads implements WatchTeamPlayersUseCase {
  @override
  Stream<Either<Failure, List<PlayerDTO>>> call({String teamId = '', required String teamName, String? season}) =>
      Stream.value(Right(teamName == 'Lava Jato' ? const [_dudu] : const []));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Cast implements CastVoteUseCase {
  final votes = <VoteDTO>[];

  @override
  Future<Either<Failure, void>> call({required MatchVoteRef ref, required VoteDTO vote}) async {
    votes.add(vote);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MyVote implements GetMyVoteUseCase {
  @override
  Future<Either<Failure, VoteDTO?>> call({required MatchVoteRef ref, required String voterId}) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: ListView(children: [child])),
    );

MatchCard _card(MatchDTO match) => MatchCard(
      match: match,
      isAdmin: true,
      now: DateTime.utc(2026, 11, 13, 18),
      onVotingTap: () {},
      onToggleVoting: () {},
      onPauseVoting: () {},
      onEditScore: () {},
      onDelete: () {},
    );

void main() {
  group('MatchDTO.votacaoPausada', () {
    test('lê, grava e passa pelo cache', () {
      final paused = _open.copyWith(isVotingPaused: true);
      expect(paused.toMap()[MatchDTO.votingPausedField], true);
      expect(_open.toMap().containsKey(MatchDTO.votingPausedField), isFalse);
      final cached = MatchDTO.fromCache(paused.toCache());
      expect(cached.isVotingPaused, isTrue);
      expect(cached, paused);
      expect(MatchDTO.fromCache(_open.toCache()).isVotingPaused, isFalse);
    });

    test('ativa = aberta e não pausada', () {
      expect(_open.isVotingActive, isTrue);
      expect(_open.copyWith(isVotingPaused: true).isVotingActive, isFalse);
      expect(_open.copyWith(isVotingOpen: false).isVotingActive, isFalse);
    });
  });

  group('SetVotingPausedUseCase', () {
    test('pausa grava true e retomar passa false (apaga o campo)', () async {
      final repo = _Repo();
      final useCase = SetVotingPausedUseCase(repo);
      final paused = await useCase(match: _open, paused: true);
      expect(paused.right.isVotingPaused, isTrue);
      final resumed = await useCase(match: paused.right, paused: false);
      expect(resumed.right.isVotingPaused, isFalse);
      expect(repo.calls, [true, false]);
    });

    test('encerrar a votação pausada tira a pausa', () async {
      final closed = await ToggleMatchVotingUseCase(_Repo())(match: _open.copyWith(isVotingPaused: true));
      expect(closed.right.isVotingOpen, isFalse);
      expect(closed.right.isVotingPaused, isFalse);
    });
  });

  group('menu e selo do card', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.settings_rounded).first);
      await tester.pumpAndSettle();
    }

    testWidgets('aberta: "Pausar votação" e "Fechar votação"', (tester) async {
      await tester.pumpWidget(_app(_card(_open)));
      await openMenu(tester);
      expect(find.text('Pausar votação'), findsOneWidget);
      expect(find.text('Fechar votação'), findsOneWidget);
      expect(find.text('Retomar votação'), findsNothing);
    });

    testWidgets('pausada: "Retomar votação" e o chip "Pausada"', (tester) async {
      await tester.pumpWidget(_app(_card(_open.copyWith(isVotingPaused: true))));
      expect(find.text('Pausada'), findsOneWidget);
      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      await openMenu(tester);
      expect(find.text('Retomar votação'), findsOneWidget);
      expect(find.text('Pausar votação'), findsNothing);
    });

    testWidgets('fechada: sem pausar', (tester) async {
      await tester.pumpWidget(_app(_card(_open.copyWith(isVotingOpen: false))));
      await openMenu(tester);
      expect(find.text('Pausar votação'), findsNothing);
      expect(find.text('Retomar votação'), findsNothing);
    });
  });

  group('tela de votação pausada', () {
    testWidgets('botão desabilitado com "Votação pausada" e a faixa', (tester) async {
      const state = ReadyVoteBestPlayerState(homePlayers: [_dudu], selected: _dudu, votingPaused: true);
      await tester.pumpWidget(_app(Column(children: [
        const VotingPausedBanner(),
        VoteActionBar(state: state, isGuest: false, onVote: () {}, onLogin: () {}),
      ])));
      expect(find.text('Votação pausada · volta em instantes'), findsOneWidget);
      expect(find.text('Votação pausada'), findsOneWidget);
      expect(tester.widget<ArenaButton>(find.byType(ArenaButton)).function, isNull);
    });

    test('a pausa chega pelo stream da partida e o voto não é enviado', () async {
      final watch = _WatchMatch();
      final cast = _Cast();
      final cubit = VoteBestPlayerCubit(_Squads(), cast, _MyVote(), _Teams(), watch);
      cubit.watch(match: _open, season: '2026', voterId: 'u1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.votingPaused, isFalse);

      watch.controller.add(Right(_open.copyWith(isVotingPaused: true)));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.votingPaused, isTrue);
      cubit.select(_dudu);
      expect(cubit.state.votingPaused, isTrue);
      await cubit.vote(voterId: 'u1');
      expect(cast.votes, isEmpty);

      watch.controller.add(const Right(_open));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.votingPaused, isFalse);
      await cubit.vote(voterId: 'u1');
      expect(cast.votes, hasLength(1));
      await cubit.close();
    });

    test('pausada pela rota já começa pausada', () async {
      final cubit = VoteBestPlayerCubit(_Squads(), _Cast(), _MyVote(), _Teams());
      cubit.watch(match: _open.copyWith(isVotingPaused: true), season: '2026', voterId: 'u1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.votingPaused, isTrue);
      await cubit.close();
    });
  });
}
