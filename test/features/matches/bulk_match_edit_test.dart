import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/datasources/matches_datasource.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/bulk_update_match_info_usecase.dart';

class _Repo implements IMatchesRepository {
  final calls = <Map<String, BulkMatchChange>>[];
  bool fail = false;

  @override
  Future<Either<Failure, void>> bulkUpdateMatchInfo(Map<String, BulkMatchChange> changes, {String? season}) async {
    calls.add(changes);
    if (fail) return Left(ErrorWithMessage('sem permissão'));
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _withYear = MatchDTO(
  id: 'a',
  homeTeam: 'Lava Jato',
  awayTeam: 'Volta',
  date: '15/11/2026',
  time: '18:00',
  venue: 'Campo do Ipê',
  championshipId: 7,
  matchday: 2,
);

const _noYear = MatchDTO(
  id: 'b',
  homeTeam: 'Leões',
  awayTeam: 'Tigres',
  date: '15/11',
  time: '16:00',
  venue: 'Campo do Vale',
  championshipId: 7,
);

const _friendly = MatchDTO(id: 'c', homeTeam: 'X', awayTeam: 'Y', date: '20/11', time: '16:00');

void main() {
  group('BulkMatchEdit.fieldsFor', () {
    test('só o que muda, com a data no formato de cada partida', () {
      const edit = BulkMatchEdit(date: '22/11/2026', time: '16:00', venue: ' Campo do Vale ');
      expect(
        edit.fieldsFor(_withYear),
        const BulkMatchChange(date: '22/11/2026', time: '16:00', venue: 'Campo do Vale'),
      );
      // Já estava às 16:00 no Campo do Vale: só a data, sem o ano.
      expect(edit.fieldsFor(_noYear), const BulkMatchChange(date: '22/11'));
    });

    test('a definir: data e horário vazios', () {
      const edit = BulkMatchEdit(date: '', time: '');
      expect(edit.fieldsFor(_noYear), const BulkMatchChange(date: '', time: ''));
      expect(edit.fieldsFor(_noYear.copyWith(date: '', time: '')).isEmpty, isTrue);
    });

    test('rodada: 0 apaga, igual não grava, amistoso não recebe', () {
      expect(const BulkMatchEdit(matchday: 0).fieldsFor(_withYear), const BulkMatchChange(matchday: 0));
      expect(const BulkMatchEdit(matchday: 0).fieldsFor(_noYear).isEmpty, isTrue);
      expect(const BulkMatchEdit(matchday: 2).fieldsFor(_withYear).isEmpty, isTrue);
      expect(const BulkMatchEdit(matchday: 3).fieldsFor(_noYear), const BulkMatchChange(matchday: 3));
      expect(const BulkMatchEdit(matchday: 3).fieldsFor(_friendly).isEmpty, isTrue);
    });

    test('início automático e duração', () {
      const edit = BulkMatchEdit(manualStart: true, durationMinutes: 90);
      // Duração já é 90 (padrão): só o início.
      expect(edit.fieldsFor(_withYear), const BulkMatchChange(manualStart: true));
      expect(edit.fieldsFor(_withYear.copyWith(manualStart: true)).isEmpty, isTrue);
      expect(
        const BulkMatchEdit(manualStart: false).fieldsFor(_withYear.copyWith(manualStart: true)),
        const BulkMatchChange(manualStart: false),
      );
    });

    test('nada muda', () {
      expect(const BulkMatchEdit().isEmpty, isTrue);
      expect(const BulkMatchEdit(time: '18:00', venue: 'Campo do Ipê').fieldsFor(_withYear).isEmpty, isTrue);
    });
  });

  test('applicable: só as partidas em que algo muda', () {
    const edit = BulkMatchEdit(time: '16:00');
    expect(edit.applicable([_withYear, _noYear, _friendly]).keys, ['a']);
  });

  test('matchdayApplies: só com todas de competição', () {
    expect(BulkMatchEdit.matchdayApplies([_withYear, _noYear]), isTrue);
    expect(BulkMatchEdit.matchdayApplies([_withYear, _friendly]), isFalse);
    expect(BulkMatchEdit.matchdayApplies(const []), isFalse);
  });

  test('startedCount: ao vivo, jogada e encerrada contam; antes do jogo não', () {
    // 15/11/2026 às 18:30 em Brasília (21:30 UTC).
    final now = DateTime.utc(2026, 11, 15, 21, 30);
    final upcoming = _withYear.copyWith(date: '20/11/2026');
    final live = _withYear; // 18:00 + 90 min
    final finished = _withYear.copyWith(date: '10/11/2026');
    final undated = _withYear.copyWith(date: '', time: '');
    expect(BulkMatchEdit.startedCount([upcoming, live, finished, undated], now), 2);
  });

  test('datasource: campos do lote (rodada 0 e início ligado apagam)', () {
    final fields = MatchesDataSource.bulkFields(const BulkMatchChange(time: '16:00', venue: '', matchday: 4));
    expect(fields, {'horario': '16:00', 'local': '', 'rodada': 4});
    final deleted = MatchesDataSource.bulkFields(const BulkMatchChange(matchday: 0, manualStart: false));
    expect(deleted.keys, ['rodada', 'inicioManual']);
    expect(deleted.values.every((v) => v is! int && v is! bool), isTrue);
    expect(MatchesDataSource.bulkFields(const BulkMatchChange(manualStart: true)), {'inicioManual': true});
    expect(MatchesDataSource.bulkChunk, 10);
  });

  group('BulkUpdateMatchInfoUseCase', () {
    test('grava só as que mudam e devolve quantas', () async {
      final repo = _Repo();
      final result = await BulkUpdateMatchInfoUseCase(repo)(
        matches: [_withYear, _noYear, _friendly],
        edit: const BulkMatchEdit(venue: 'Campo do Vale', matchday: 5),
      );
      expect(result.right, 3);
      // O amistoso recebe o local, mas não a rodada; a 'b' já era no Campo do Vale.
      expect(repo.calls.single, {
        'a': const BulkMatchChange(venue: 'Campo do Vale', matchday: 5),
        'b': const BulkMatchChange(matchday: 5),
        'c': const BulkMatchChange(venue: 'Campo do Vale'),
      });
    });

    test('nada muda: não vai ao servidor', () async {
      final repo = _Repo();
      final result = await BulkUpdateMatchInfoUseCase(repo)(
        matches: [_withYear],
        edit: const BulkMatchEdit(time: '18:00'),
      );
      expect(result.right, 0);
      expect(repo.calls, isEmpty);
    });

    test('falha volta como Left', () async {
      final repo = _Repo()..fail = true;
      final result = await BulkUpdateMatchInfoUseCase(repo)(
        matches: [_withYear],
        edit: const BulkMatchEdit(time: '20:00'),
      );
      expect(result.isLeft, isTrue);
    });
  });
}
