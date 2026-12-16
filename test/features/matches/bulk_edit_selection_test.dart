import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delete_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_score_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/bulk_edit_matches_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_list.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Watch extends _Unused implements WatchMatchesUseCase {}

class _Score extends _Unused implements UpdateMatchScoreUseCase {}

class _Voting extends _Unused implements ToggleMatchVotingUseCase {}

class _Delete extends _Unused implements DeleteMatchUseCase {}

class _Teams extends _Unused implements GetTeamsCacheFirstUseCase {}

class _Phase extends _Unused implements SetMatchPhaseUseCase {}

class _Delay extends _Unused implements DelayMatchUseCase {}

class _Matches extends MatchesCubit {
  _Matches(List<MatchDTO> matches) : super(_Watch(), _Score(), _Voting(), _Delete(), _Teams(), _Phase(), _Delay()) {
    emit(SuccessMatchesState(matches: matches));
  }

  final saved = <(List<String>, BulkMatchEdit)>[];

  @override
  void watch({int? championshipId, required MatchesFilter filter, required String region, required String season}) {}

  @override
  Future<int?> bulkUpdateInfo(List<MatchDTO> matches, BulkMatchEdit edit) async {
    saved.add(([for (final m in matches) m.id], edit));
    return edit.applicable(matches).length;
  }
}

class _Organizer extends Cubit<OrganizerModeState> implements OrganizerModeCubit {
  _Organizer(List<ChampionshipDTO> championships) : super(OrganizerModeState(championships: championships));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const SessionState(user: UserDTO(id: 'org1', name: 'Org', email: 'o@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _copa = ChampionshipDTO(id: 'doc7', championshipId: 7, title: 'Copa Verde', organizerId: 'org1');

// Datas bem no futuro: antes do jogo, qualquer que seja o relógio.
const _m1 =
    MatchDTO(id: 'm1', homeTeam: 'Lava Jato', awayTeam: 'Volta', date: '20/12/2040', time: '16:00', championshipId: 7);
const _m2 =
    MatchDTO(id: 'm2', homeTeam: 'Leões', awayTeam: 'Tigres', date: '20/12/2040', time: '18:00', championshipId: 7);
// De outra competição: o organizador não gerencia.
const _m3 =
    MatchDTO(id: 'm3', homeTeam: 'Águias', awayTeam: 'Falcões', date: '20/12/2040', time: '20:00', championshipId: 9);

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

void main() {
  group('MatchesList: modo seleção', () {
    late _Matches cubit;

    Future<void> pump(WidgetTester tester) async {
      cubit = _Matches([_m1, _m2, _m3]);
      tester.view.physicalSize = const Size(400, 900) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>(create: (_) => _Session()),
          BlocProvider<OrganizerModeCubit>(create: (_) => _Organizer([_copa])),
          BlocProvider<MatchesCubit>.value(value: cubit),
        ],
        child: const Scaffold(body: MatchesList(season: '2040', groupByDate: true, compact: true)),
      )));
      await tester.pump();
    }

    // O nome também aparece nas fichas do filtro por time: só o do card.
    Finder card(String team) => find.descendant(of: find.byType(MatchCard), matching: find.text(team));

    Finder bar() => find.byKey(const ValueKey('match-selection-bar'));

    testWidgets('segurar entra, toque marca e desmarca, Cancelar sai', (tester) async {
      await pump(tester);
      expect(bar(), findsNothing);

      await tester.longPress(card('Lava Jato'));
      await tester.pump();
      expect(bar(), findsOneWidget);
      expect(find.text('1 selecionada'), findsOneWidget);
      expect(find.byKey(const ValueKey('match-selected')), findsOneWidget);

      await tester.tap(card('Leões'));
      await tester.pump();
      expect(find.text('2 selecionadas'), findsOneWidget);

      await tester.tap(card('Leões'));
      await tester.pump();
      expect(find.text('1 selecionada'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('match-selection-cancel')));
      await tester.pump();
      expect(bar(), findsNothing);
      expect(find.byKey(const ValueKey('match-selected')), findsNothing);
    });

    testWidgets('partida que não gerencia não entra na seleção', (tester) async {
      await pump(tester);
      final other = tester.widget<MatchCard>(find.ancestor(of: card('Águias'), matching: find.byType(MatchCard)));
      expect(other.onLongPress, isNull);
      expect(other.isAdmin, isFalse);

      await tester.longPress(card('Lava Jato'));
      await tester.pump();
      await tester.tap(card('Águias'), warnIfMissed: false);
      await tester.pump();
      expect(find.text('1 selecionada'), findsOneWidget);
      // Só as duas gerenciáveis têm a marca.
      expect(find.byKey(const ValueKey('match-unselected')), findsOneWidget);
    });

    testWidgets('"Selecionar o dia" marca as gerenciáveis do dia e "Desmarcar" tira', (tester) async {
      await pump(tester);
      await tester.longPress(card('Lava Jato'));
      await tester.pump();
      await tester.tap(find.text('Selecionar o dia'));
      await tester.pump();
      expect(find.text('2 selecionadas'), findsOneWidget);
      expect(find.text('Desmarcar'), findsOneWidget);

      await tester.tap(find.text('Desmarcar'));
      await tester.pump();
      expect(find.text('Toque nas partidas para marcar'), findsOneWidget);
      // Sem nenhuma marcada, "Editar" fica desligado.
      final edit = tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('match-selection-edit')));
      expect(edit.onPressed, isNull);
    });

    testWidgets('Editar abre a folha com as selecionadas', (tester) async {
      await pump(tester);
      await tester.longPress(card('Lava Jato'));
      await tester.pump();
      await tester.tap(card('Leões'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('match-selection-edit')));
      await tester.pumpAndSettle();
      expect(find.text('Editar 2 partidas'), findsOneWidget);
      expect(find.text('Lava Jato × Volta'), findsOneWidget);
    });

    testWidgets('salvar: confirma o resumo, grava em lote e sai da seleção', (tester) async {
      await pump(tester);
      await tester.longPress(card('Lava Jato'));
      await tester.pump();
      await tester.tap(card('Leões'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('match-selection-edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bulk-edit-switch-venue')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Campo do Vale');
      await tester.tap(find.byKey(const ValueKey('bulk-edit-save')));
      await tester.pumpAndSettle();
      expect(find.text('Local → Campo do Vale em 2 partidas'), findsOneWidget);
      await tester.tap(find.text('Salvar').last);
      await tester.pumpAndSettle();
      expect(cubit.saved.single.$1, ['m1', 'm2']);
      expect(cubit.saved.single.$2.venue, 'Campo do Vale');
      expect(find.text('2 partidas atualizadas'), findsOneWidget);
      expect(bar(), findsNothing);
    });
  });

  group('folha "Editar várias"', () {
    Future<List<BulkMatchEdit?>> pump(WidgetTester tester, List<MatchDTO> matches) async {
      tester.view.physicalSize = const Size(420, 2000) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final results = <BulkMatchEdit?>[];
      await tester.pumpWidget(_app(Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(await showBulkEditMatchesSheet(context, matches: matches)),
            child: const Text('abrir'),
          ),
        ),
      )));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('Salvar desligado sem nenhum campo', (tester) async {
      final results = await pump(tester, [_m1, _m2]);
      await tester.tap(find.byKey(const ValueKey('bulk-edit-save')));
      await tester.pumpAndSettle();
      expect(results, isEmpty);
      expect(find.text('Editar 2 partidas'), findsOneWidget);
    });

    testWidgets('devolve só os campos ligados', (tester) async {
      final results = await pump(tester, [_m1, _m2]);
      await tester.tap(find.byKey(const ValueKey('bulk-edit-switch-venue')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Campo do Vale');
      await tester.tap(find.byKey(const ValueKey('bulk-edit-switch-start')));
      await tester.pumpAndSettle();
      // Desliga o início automático.
      await tester.tap(find.byKey(const ValueKey('bulk-edit-auto-start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bulk-edit-save')));
      await tester.pumpAndSettle();
      final edit = results.single!;
      expect(edit.venue, 'Campo do Vale');
      expect(edit.manualStart, isTrue);
      expect(edit.date, isNull);
      expect(edit.time, isNull);
      expect(edit.durationMinutes, isNull);
      expect(edit.matchday, isNull);
    });

    testWidgets('rodada só com todas de competição', (tester) async {
      await pump(tester, [_m1, const MatchDTO(id: 'f', homeTeam: 'A', awayTeam: 'B', date: '20/12/2040')]);
      expect(find.byKey(const ValueKey('bulk-edit-switch-matchday')), findsNothing);
      expect(find.byKey(const ValueKey('bulk-edit-switch-time')), findsOneWidget);
    });

    testWidgets('aviso das partidas já começadas', (tester) async {
      await pump(tester, [_m1, const MatchDTO(id: 'old', homeTeam: 'A', awayTeam: 'B', date: '01/01/2020')]);
      expect(find.byKey(const ValueKey('bulk-edit-started-warning')), findsOneWidget);
    });

    test('resumo do que muda', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('pt'));
      final text = bulkEditSummaryText(l10n, const BulkMatchEdit(time: '16:00', venue: 'Campo do Vale'), 6);
      expect(text, 'Horário → 16:00 · Local → Campo do Vale em 6 partidas');
    });
  });
}
