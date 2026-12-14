import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/lineup_carry.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_report_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_report/report_lineup.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/create_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// "Agora" fixo: 29/11/2026, meio-dia em Brasília.
final _now = DateTime.utc(2026, 11, 29, 15);

const _positions = {
  'gk': 'goleiro',
  'lb': 'lateral',
  'cb1': 'zagueiro',
  'cb2': 'zagueiro',
  'rb': 'lateral',
  'v1': 'volante',
  'm1': 'meia',
  'm2': 'meia',
  'a1': 'atacante',
  'a2': 'atacante',
  'a3': 'atacante',
};

final _squad = [
  for (final e in _positions.entries) PlayerDTO(id: e.key, name: 'Atleta ${e.key}', team: 'Alfa', position: e.value),
  const PlayerDTO(id: 'r1', name: 'Reserva', team: 'Alfa', position: 'meia'),
];

/// Escalação 4-3-3 confirmada do Alfa: titulares com número e vaga + 1 reserva.
List<LineupEntry> _lineup() => [
      for (final (i, id) in _positions.keys.indexed)
        LineupEntry(playerId: id, playerName: 'Antigo $id', number: i + 1, slot: i),
      const LineupEntry(playerId: 'r1', playerName: 'Reserva', starter: false, number: 12),
    ];

MatchDTO _game({
  required String id,
  required String date,
  String time = '16:00',
  int championshipId = 7,
  bool alfaHome = true,
  bool confirmed = true,
  List<LineupEntry>? lineup,
  String opponent = 'Gama',
}) {
  final entries = lineup ?? _lineup();
  return MatchDTO(
    id: id,
    homeTeam: alfaHome ? 'Alfa' : opponent,
    awayTeam: alfaHome ? opponent : 'Alfa',
    homeTeamId: alfaHome ? 'tA' : 't-$opponent',
    awayTeamId: alfaHome ? 't-$opponent' : 'tA',
    date: date,
    time: time,
    championshipId: championshipId,
    region: 'Floresta',
    lineupConfirmed: confirmed,
    formations: {alfaHome ? MatchSide.home : MatchSide.away: '4-3-3'},
    lineup: MatchLineup(
      home: alfaHome ? entries : const [LineupEntry(playerId: 'o1', playerName: 'O1')],
      away: alfaHome ? const [LineupEntry(playerId: 'o1', playerName: 'O1')] : entries,
    ),
  );
}

const _current = MatchDTO(
  id: 'now',
  homeTeam: 'Alfa',
  awayTeam: 'Beta',
  homeTeamId: 'tA',
  awayTeamId: 'tB',
  date: '06/12',
  time: '16:00',
  championshipId: 7,
  region: 'Floresta',
);

class _Squads implements WatchTeamPlayersUseCase {
  @override
  Stream<Either<Failure, List<PlayerDTO>>> call({String teamId = '', required String teamName, String? season}) =>
      Stream.value(Right(teamId == 'tA' ? _squad : const []));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RegionMatches implements GetRegionMatchesCacheFirstUseCase {
  final List<MatchDTO> matches;
  int calls = 0;

  _RegionMatches(this.matches);

  @override
  Future<Either<Failure, List<MatchDTO>>> latest({required String region, String? season, bool force = false}) async {
    calls++;
    return Right(matches);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Save implements SaveMatchReportUseCase {
  MatchDTO? edited;

  @override
  Future<Either<Failure, ({MatchDTO match, int publishedCards})>> call({
    required MatchDTO original,
    required List<MatchGoal> goalsBefore,
    required MatchDTO edited,
    bool publishCards = true,
    String? season,
  }) async {
    this.edited = edited;
    return Right((match: edited, publishedCards: 0));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Phase implements SetMatchPhaseUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Voting implements ToggleMatchVotingUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Create implements CreatePlayerUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Delay implements DelayMatchUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LineupCarry.sourceFor', () {
    test('o confirmado mais recente da competição, como mandante ou visitante', () {
      final older = _game(id: 'g1', date: '22/11');
      final latestAway = _game(id: 'g2', date: '29/11', time: '10:00', alfaHome: false);
      final source = LineupCarry.sourceFor(_current, MatchSide.home, [older, latestAway], now: _now);
      expect(source?.match.id, 'g2');
      expect(source?.side, MatchSide.away);
    });

    test('ignora outra competição, amistoso, não confirmado, posterior e a própria', () {
      final ignored = [
        _game(id: 'other', date: '29/11', championshipId: 8),
        _game(id: 'friendly', date: '29/11', championshipId: 0),
        _game(id: 'pending', date: '29/11', confirmed: false),
        _game(id: 'later', date: '13/12'),
        _game(id: 'sameTimeLater', date: '06/12', time: '18:00'),
        _game(id: 'now', date: '29/11'),
        _game(
            id: 'noStarters',
            date: '29/11',
            lineup: const [LineupEntry(playerId: 'r1', playerName: 'R', starter: false)]),
      ];
      expect(LineupCarry.sourceFor(_current, MatchSide.home, ignored, now: _now), isNull);
      final valid = _game(id: 'ok', date: '15/11');
      expect(LineupCarry.sourceFor(_current, MatchSide.home, [...ignored, valid], now: _now)?.match.id, 'ok');
    });

    test('amistoso não copia e time sem jogo anterior fica sem origem', () {
      final friendly = _current.copyWith(championshipId: 0);
      expect(
          LineupCarry.sourceFor(friendly, MatchSide.home, [_game(id: 'g', date: '22/11', championshipId: 0)],
              now: _now),
          isNull);
      expect(LineupCarry.sourceFor(_current, MatchSide.away, [_game(id: 'g', date: '22/11')], now: _now), isNull);
      expect(LineupCarry.sourceFor(_current, MatchSide.home, const [], now: _now), isNull);
    });

    test('doc antigo sem id: o mesmo time pelo nome', () {
      final old = _game(id: 'old', date: '22/11');
      final noIds = MatchDTO(
        id: old.id,
        homeTeam: 'alfa ',
        awayTeam: old.awayTeam,
        date: old.date,
        time: old.time,
        championshipId: 7,
        lineupConfirmed: true,
        formations: old.formations,
        lineup: old.lineup,
      );
      expect(LineupCarry.sourceFor(_current, MatchSide.home, [noIds], now: _now)?.side, MatchSide.home);
    });
  });

  group('LineupCarry.copy', () {
    test('tira quem saiu do elenco, deixa a vaga vazia e mantém formação, números e reservas', () {
      final source = _game(id: 'g1', date: '22/11', alfaHome: false);
      final squad = _squad.where((p) => p.id != 'cb1').toList();
      final copy = LineupCarry.copy(source, MatchSide.away, squad);
      expect(copy.formation, '4-3-3');
      expect(copy.entries.map((e) => e.playerId), isNot(contains('cb1')));
      expect(copy.entries.length, 11);
      final slots = {for (final e in copy.entries) e.playerId: e.slot};
      expect(slots.values.whereType<int>().toSet(), {0, 1, 3, 4, 5, 6, 7, 8, 9, 10});
      final sub = copy.entries.firstWhere((e) => e.playerId == 'r1');
      expect(sub.starter, isFalse);
      expect(sub.number, 12);
      expect(copy.entries.firstWhere((e) => e.playerId == 'a1').number, 9);
      // O nome vem do elenco atual.
      expect(copy.entries.firstWhere((e) => e.playerId == 'gk').playerName, 'Atleta gk');
    });

    test('describe: adversário e "dd/MM"', () {
      final source = _game(id: 'g1', date: '22/11/2026', opponent: 'Gama', alfaHome: false);
      final carried = LineupCarry.describe(source, MatchSide.away);
      expect(carried.opponent, 'Gama');
      expect(carried.date, '22/11');
    });
  });

  group('súmula', () {
    MatchReportCubit cubit(_RegionMatches region, [_Save? save]) =>
        MatchReportCubit(_Squads(), save ?? _Save(), _Phase(), _Voting(), _Create(), _Delay(), region);

    // Partida atual sem ano: o "agora" dos testes não entra no cubit, então
    // a data vai com o ano.
    final current = _current.copyWith(date: '06/12/2026');
    final previous = _game(id: 'g1', date: '29/11/2026', time: '10:00', opponent: 'Gama');

    test('escalação vazia vem copiada, sem confirmação e com mudança', () async {
      final region = _RegionMatches([previous]);
      final c = cubit(region);
      addTearDown(c.close);
      await c.load(match: current);
      final match = c.state.match!;
      expect(region.calls, 1);
      expect(match.lineup.home.length, 12);
      expect(match.formations, {MatchSide.home: '4-3-3'});
      expect(match.lineupConfirmed, isFalse);
      expect(match.lineup.away, isEmpty);
      expect(c.state.dirty, isTrue);
      expect(c.state.carriedFrom[MatchSide.home]?.opponent, 'Gama');
      expect(c.state.carriedFrom[MatchSide.home]?.date, '29/11');
      expect(c.state.carriedFrom.containsKey(MatchSide.away), isFalse);
    });

    test('com escalação já lançada não mexe', () async {
      final region = _RegionMatches([previous]);
      final c = cubit(region);
      addTearDown(c.close);
      final launched = current.copyWith(
        lineup: const MatchLineup(home: [LineupEntry(playerId: 'gk', playerName: 'Atleta gk')]),
      );
      await c.load(match: launched);
      expect(c.state.match!.lineup.home.length, 1);
      expect(c.state.carriedFrom, isEmpty);
      expect(c.state.dirty, isFalse);
    });

    test('partida já confirmada não busca a lista', () async {
      final region = _RegionMatches([previous]);
      final c = cubit(region);
      addTearDown(c.close);
      await c.load(match: current.copyWith(lineupConfirmed: true));
      expect(region.calls, 0);
      expect(c.state.carriedFrom, isEmpty);
    });

    test('"Limpar" volta à escalação vazia e à formação Livre', () async {
      final c = cubit(_RegionMatches([previous]));
      addTearDown(c.close);
      await c.load(match: current);
      c.clearCarried(MatchSide.home);
      expect(c.state.match!.lineup.home, isEmpty);
      expect(c.state.match!.formations, isEmpty);
      expect(c.state.carriedFrom, isEmpty);
      expect(c.state.dirty, isFalse);
    });

    test('salvar grava a escalação, a formação e as vagas', () async {
      final save = _Save();
      final c = cubit(_RegionMatches([previous]), save);
      addTearDown(c.close);
      await c.load(match: current);
      await c.save();
      final written = save.edited!.toMap();
      expect(written[MatchDTO.formationsField], {'casa': '4-3-3'});
      final home = (written[MatchDTO.lineupField] as Map)['casa'] as List;
      expect(home.length, 12);
      expect(home.where((e) => (e as Map).containsKey('vaga')).length, 11);
      expect(written[MatchDTO.lineupConfirmedField], isNot(true));
      expect(c.state.carriedFrom, isEmpty);
    });
  });

  testWidgets('faixa "copiada do jogo contra X" com o "Limpar"', (tester) async {
    MatchSide? cleared;
    final state = MatchReportState(
      original: _current,
      match: _current.copyWith(lineup: MatchLineup(home: _lineup())),
      homeSquad: _squad,
      loadingSquads: false,
      carriedFrom: const {MatchSide.home: CarriedLineup(matchId: 'g1', opponent: 'Gama', date: '29/11')},
    );
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        body: ReportLineup(
          state: state,
          homeCrest: null,
          awayCrest: null,
          homeColor: Colors.green,
          awayColor: Colors.blue,
          onRole: (_, __, ___) {},
          onNumber: (_, __) {},
          onAddPlayer: (_) {},
          onConfirmLineups: () {},
          onUndoConfirmation: () {},
          onFormation: (_, __) {},
          onSlot: (_, __, ___) {},
          onFillSlot: (_, __, ___) {},
          onSuggestSlots: (_) {},
          onClearCarried: (side) => cleared = side,
        ),
      ),
    ));
    expect(find.text('Escalação copiada do jogo contra Gama (29/11)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('report-carried-clear')));
    expect(cleared, MatchSide.home);
    // O visitante não tem faixa.
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-carried-clear')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
