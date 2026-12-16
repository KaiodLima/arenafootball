import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/set_team_enrollment_usecase.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championship_details_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/page/championship_details_page.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delete_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_score_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _copa = ChampionshipDTO(
  id: 'doc1',
  championshipId: 7,
  title: 'Copa Verde',
  region: 'Floresta',
  season: '2026',
  teams: ['Lava Jato'],
  teamIds: ['t1'],
  organizerId: 'org1',
);

const _lavaJato = TeamDTO(id: 't1', name: 'Lava Jato', region: 'Floresta');
const _volta = TeamDTO(id: 't2', name: 'Volta', region: 'Floresta');
const _outra = TeamDTO(id: 't3', name: 'Outra Região', region: 'Serra');

class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Times por região (nula = todas), como o cache-first.
class _Teams extends _Unused implements GetTeamsCacheFirstUseCase {
  final regions = <String?>[];

  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) {
    regions.add(region);
    final all = [_lavaJato, _volta, _outra];
    return Stream.value(Right([
      for (final t in all)
        if (region == null || t.region == region) t
    ]));
  }
}

class _Enroll extends _Unused implements SetTeamEnrollmentUseCase {
  final calls = <(String, bool)>[];

  @override
  Future<Either<Failure, ChampionshipDTO>> call({
    required ChampionshipDTO championship,
    required TeamDTO team,
    required bool enrolled,
  }) async {
    calls.add((team.id, enrolled));
    final names = [...championship.teams]..remove(team.name);
    final ids = [...championship.teamIds]..remove(team.id);
    if (enrolled) {
      names.add(team.name);
      ids.add(team.id);
    }
    return Right(championship.copyWith(teams: names, teamIds: ids));
  }
}

class _Watch extends _Unused implements WatchMatchesUseCase {}

class _Score extends _Unused implements UpdateMatchScoreUseCase {}

class _Voting extends _Unused implements ToggleMatchVotingUseCase {}

class _Delete extends _Unused implements DeleteMatchUseCase {}

class _Phase extends _Unused implements SetMatchPhaseUseCase {}

class _Delay extends _Unused implements DelayMatchUseCase {}

class _Matches extends MatchesCubit {
  _Matches() : super(_Watch(), _Score(), _Voting(), _Delete(), _Teams(), _Phase(), _Delay());

  @override
  void watch({int? championshipId, required MatchesFilter filter, required String region, required String season}) {}
}

class _Organizer extends Cubit<OrganizerModeState> implements OrganizerModeCubit {
  _Organizer() : super(const OrganizerModeState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session({bool admin = false, String uid = 'u1'})
      : super(SessionState(user: UserDTO(id: uid, name: 'Conta', email: 'c@x.com', isAdmin: admin)));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('ChampionshipDetailsCubit', () {
    test('candidates: municipal = só a sede, sem os inscritos', () async {
      final teams = _Teams();
      final cubit = ChampionshipDetailsCubit(teams);
      final result = await cubit.candidates(_copa);
      expect(teams.regions.last, 'Floresta');
      expect(result.right.map((t) => t.id), ['t2']);
      await cubit.close();
    });

    test('candidates: intermunicipal = todas as regiões', () async {
      final teams = _Teams();
      final cubit = ChampionshipDetailsCubit(teams);
      final result = await cubit.candidates(_copa.copyWith(scope: ChampionshipScope.intermunicipal));
      expect(teams.regions.last, isNull);
      expect(result.right.map((t) => t.id), ['t2', 't3']);
      await cubit.close();
    });

    test('setEnrollment devolve a competição nova e recarrega a grade', () async {
      final enroll = _Enroll();
      final cubit = ChampionshipDetailsCubit(_Teams(), setTeamEnrollmentUseCase: enroll);
      final result = await cubit.setEnrollment(_copa, _volta, enrolled: true);
      expect(enroll.calls, [('t2', true)]);
      expect(result.right.teamIds, ['t1', 't2']);
      await cubit.close();
    });
  });

  group('detalhe: ações de quem gerencia', () {
    late _Enroll enroll;

    Future<void> pump(WidgetTester tester,
        {required SessionCubit session, ChampionshipDTO championship = _copa}) async {
      tester.view.physicalSize = const Size(360, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      enroll = _Enroll();
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<SessionCubit>.value(value: session),
            BlocProvider<ChampionshipDetailsCubit>(
              create: (_) => ChampionshipDetailsCubit(_Teams(), setTeamEnrollmentUseCase: enroll),
            ),
            BlocProvider<MatchesCubit>(create: (_) => _Matches()),
            BlocProvider<OrganizerModeCubit>(create: (_) => _Organizer()),
          ],
          child: ChampionshipDetailsPage(championship: championship),
        ),
      ));
      await tester.pumpAndSettle();
    }

    // A aba Jogos fica carregando (o watch falso não responde): sem settle.
    Future<void> frames(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> openTab(WidgetTester tester, String label) async {
      await tester.tap(find.widgetWithText(Tab, label));
      await frames(tester);
    }

    testWidgets('torcedor não vê nenhuma ação', (tester) async {
      await pump(tester, session: _Session());
      expect(find.byKey(const ValueKey('championship-manage')), findsNothing);
      expect(find.byKey(const Key('championship-form-groups')), findsNothing);
      await openTab(tester, 'Jogos');
      expect(find.byKey(const Key('championship-new-match')), findsNothing);
      await openTab(tester, 'Times');
      expect(find.byKey(const Key('championship-enroll-team')), findsNothing);
      expect(find.byKey(const Key('championship-team-menu-Lava Jato')), findsNothing);
    });

    testWidgets('organizador: editar, formar grupos, nova partida, inscrever e tirar', (tester) async {
      await pump(tester, session: _Session(uid: 'org1'));
      await tester.tap(find.byKey(const ValueKey('championship-manage')));
      await tester.pumpAndSettle();
      expect(find.text('Editar campeonato'), findsOneWidget);
      await tester.tapAt(const Offset(10, 600));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('championship-form-groups')), findsOneWidget);
      await openTab(tester, 'Jogos');
      expect(find.byKey(const Key('championship-new-match')), findsOneWidget);

      await openTab(tester, 'Times');
      expect(find.byKey(const Key('championship-enroll-team')), findsOneWidget);
      await tester.tap(find.byKey(const Key('championship-team-menu-Lava Jato')));
      await frames(tester);
      await tester.tap(find.text('Tirar do campeonato').last);
      await frames(tester);
      // Confirmação.
      await tester.tap(find.text('Tirar do campeonato').last);
      await frames(tester);
      expect(enroll.calls, [('t1', false)]);
    });

    testWidgets('competição encerrada esconde Nova partida e Inscrever', (tester) async {
      await pump(tester, session: _Session(admin: true), championship: _copa.copyWith(closed: true));
      await openTab(tester, 'Jogos');
      expect(find.byKey(const Key('championship-new-match')), findsNothing);
      await openTab(tester, 'Times');
      expect(find.byKey(const Key('championship-enroll-team')), findsNothing);
      expect(find.byKey(const Key('championship-team-menu-Lava Jato')), findsNothing);
    });
  });
}
