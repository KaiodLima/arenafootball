import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/edit_match_info_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';

class _Repo implements IMatchesRepository {
  final calls = <Map<String, Object>>[];

  @override
  Future<Either<Failure, void>> updateMatchInfo({
    required String matchId,
    required String date,
    required String time,
    required int durationMinutes,
    required String venue,
    MatchRound? round,
    bool writeRound = false,
    int? matchday,
    bool writeMatchday = false,
    bool? manualStart,
    String? streamUrl,
    String? season,
  }) async {
    calls.add({
      'id': matchId,
      'data': date,
      'horario': time,
      'duracao': durationMinutes,
      'local': venue,
      if (writeMatchday) 'rodada': matchday ?? 'apagar',
      if (manualStart != null) 'inicioManual': manualStart,
      if (streamUrl != null) 'transmissao': streamUrl,
    });
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _match = MatchDTO(
  id: 'm1',
  homeTeam: 'Lava Jato',
  awayTeam: 'Volta',
  date: '15/11/2026',
  time: '18:00',
  venue: 'Campo do Ipê',
);

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: home),
    );

void main() {
  test('use case: grava só data, horário, duração e local; sem mudança, não grava', () async {
    final repo = _Repo();
    final useCase = UpdateMatchInfoUseCase(repo);
    final same = await useCase(
      match: _match,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: 'Campo do Ipê',
        round: null,
        matchday: null,
        keepRound: true,
        manualStart: null,
        streamUrl: null
      ),
    );
    expect(same.right, _match);
    expect(repo.calls, isEmpty);
    final changed = await useCase(
      match: _match,
      info: (
        date: '15/11/2026',
        time: '19:30',
        durationMinutes: 80,
        venue: ' Arena Orlandão ',
        round: null,
        matchday: null,
        keepRound: true,
        manualStart: null,
        streamUrl: null
      ),
    );
    expect(repo.calls.single, {
      'id': 'm1',
      'data': '15/11/2026',
      'horario': '19:30',
      'duracao': 80,
      'local': 'Arena Orlandão',
    });
    expect((changed.right.time, changed.right.venue, changed.right.durationMinutes), ('19:30', 'Arena Orlandão', 80));
  });

  testWidgets('folha: abre com os dados da partida e devolve o que mudou', (tester) async {
    MatchInfoEdit? result;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showEditMatchInfoSheet(context, match: _match),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Editar partida'), findsOneWidget);
    expect(find.text('Campo do Ipê'), findsOneWidget);
    await tester.tap(find.text('20:00'));
    await tester.enterText(find.widgetWithText(TextField, 'Campo do Ipê'), 'Arena Orlandão');
    await tester.ensureVisible(find.byIcon(Icons.remove_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result, (
      date: '15/11/2026',
      time: '20:00',
      durationMinutes: 85,
      venue: 'Arena Orlandão',
      round: null,
      matchday: null,
      keepRound: true,
      manualStart: false,
      streamUrl: ''
    ));
  });

  testWidgets('card: quem gerencia vê "Editar partida" na engrenagem', (tester) async {
    var opened = 0;
    await tester.pumpWidget(_app(MatchCard(
      match: _match,
      isAdmin: true,
      onVotingTap: () {},
      onToggleVoting: () {},
      onEditScore: () {},
      onDelete: () {},
      onEditInfo: () => opened++,
    )));
    await tester.tap(find.byIcon(Icons.settings_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar partida'));
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('selo da fase: grupo, semifinal e a final', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [
      MatchStageBadge(round: MatchRound.group(groupId: 'gA', groupName: 'A')),
      MatchStageBadge(round: MatchRound.knockout(MatchStage.semiFinal)),
      MatchStageBadge(round: MatchRound.knockout(MatchStage.finalMatch)),
    ])));
    expect(find.text('GRUPO A'), findsOneWidget);
    expect(find.text('SEMIFINAL'), findsOneWidget);
    expect(find.text('FINAL'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
  });

  testWidgets('folha: partida de competição mostra a fase e devolve a escolhida', (tester) async {
    MatchInfoEdit? result;
    const match = MatchDTO(
      id: 'm2',
      homeTeam: 'Lava Jato',
      awayTeam: 'Volta',
      date: '15/11/2026',
      time: '18:00',
      championshipId: 7,
      round: MatchRound.knockout(MatchStage.semiFinal),
    );
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showEditMatchInfoSheet(context, match: match),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Semifinal'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('match-round-tile')));
    await tester.tap(find.byKey(const ValueKey('match-round-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('round-stage-final')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result?.round, const MatchRound.knockout(MatchStage.finalMatch));
    expect(result?.keepRound, isFalse);
  });

  test('use case: grava a rodada só quando muda; tirar a rodada apaga o campo', () async {
    final repo = _Repo();
    final useCase = UpdateMatchInfoUseCase(repo);
    const match =
        MatchDTO(id: 'm3', homeTeam: 'A', awayTeam: 'B', date: '15/11/2026', time: '18:00', championshipId: 7);
    final set = await useCase(
      match: match,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: '',
        round: null,
        matchday: 3,
        keepRound: false,
        manualStart: null,
        streamUrl: null
      ),
    );
    expect(repo.calls.single['rodada'], 3);
    expect(set.right.matchday, 3);
    await useCase(
      match: set.right,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: '',
        round: null,
        matchday: null,
        keepRound: false,
        manualStart: null,
        streamUrl: null
      ),
    );
    expect(repo.calls.last['rodada'], 'apagar');
  });

  testWidgets('folha: −/+ da rodada e o selo "RODADA 2"', (tester) async {
    MatchInfoEdit? result;
    const match =
        MatchDTO(id: 'm4', homeTeam: 'A', awayTeam: 'B', date: '15/11/2026', time: '18:00', championshipId: 7);
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Column(children: [
        const MatchdayBadge(matchday: 2),
        TextButton(
          onPressed: () async => result = await showEditMatchInfoSheet(context, match: match),
          child: const Text('abrir'),
        ),
      ]),
    )));
    expect(find.text('RODADA 2'), findsOneWidget);
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Sem rodada'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('matchday-more')));
    await tester.tap(find.byKey(const ValueKey('matchday-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('matchday-more')));
    await tester.pumpAndSettle();
    expect(find.text('2ª rodada'), findsOneWidget);
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result?.matchday, 2);
  });

  test('use case: "Início automático" grava `inicioManual` só quando muda', () async {
    final repo = _Repo();
    final useCase = UpdateMatchInfoUseCase(repo);
    final off = await useCase(
      match: _match,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: 'Campo do Ipê',
        round: null,
        matchday: null,
        keepRound: true,
        manualStart: true,
        streamUrl: null
      ),
    );
    expect(repo.calls.single['inicioManual'], isTrue);
    expect(off.right.manualStart, isTrue);
    // Nulo = não mexe; igual = não grava.
    await useCase(
      match: off.right,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: 'Campo do Ipê',
        round: null,
        matchday: null,
        keepRound: true,
        manualStart: null,
        streamUrl: null
      ),
    );
    expect(repo.calls, hasLength(1));
    await useCase(
      match: off.right,
      info: (
        date: '15/11/2026',
        time: '18:00',
        durationMinutes: 90,
        venue: 'Campo do Ipê',
        round: null,
        matchday: null,
        keepRound: true,
        manualStart: false,
        streamUrl: null
      ),
    );
    expect(repo.calls.last['inicioManual'], isFalse);
  });

  testWidgets('folha: a chave "Início automático" devolve o início manual', (tester) async {
    MatchInfoEdit? result;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showEditMatchInfoSheet(context, match: _match),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const ValueKey('edit-match-auto-start'));
    await tester.ensureVisible(toggle);
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result?.manualStart, isTrue);
  });
}
