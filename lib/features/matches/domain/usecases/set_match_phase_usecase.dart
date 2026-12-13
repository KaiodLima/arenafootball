import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/sync_live_match_card_usecase.dart';

/// Ações do admin no andamento da partida (relógio de jogo).
enum MatchPhase {
  /// "Iniciar partida": 1º tempo a partir de agora (zera intervalo e 2º tempo).
  start,

  /// "Intervalo": fim do 1º tempo, relógio parado.
  halfTime,

  /// "Iniciar 2º tempo": o relógio volta a partir da metade da duração.
  secondHalf,

  /// "Encerrar partida".
  finish,

  /// "Pausar até começar" (atrasou sem horário novo): aguardando, sem relógio,
  /// até o admin iniciar.
  wait,
}

/// Admin muda a fase da partida na mão: grava o `status` e a hora do
/// servidor no campo do relógio da fase. Ao iniciar, cria o card "ao vivo"
/// da partida no feed (sem lance ainda); se já existe, só atualiza.
class SetMatchPhaseUseCase {
  final IMatchesRepository _repository;
  final SyncLiveMatchCardUseCase? _syncLiveCard;

  SetMatchPhaseUseCase(this._repository, [this._syncLiveCard]);

  static const String startedField = 'inicioEm';
  static const String halfTimeField = 'intervaloEm';
  static const String secondHalfField = 'segundoTempoEm';
  static const String startOffsetField = MatchDTO.startOffsetField;
  static const String secondHalfOffsetField = MatchDTO.secondHalfOffsetField;

  /// [offsetMinutes] (só no [MatchPhase.start] e no [MatchPhase.secondHalf]):
  /// minutos já jogados quando o admin tocou ("começou há X minutos"), 0 a
  /// 120, gravados no mesmo update da hora do servidor. 0 apaga o ajuste.
  Future<Either<Failure, MatchDTO>> call({
    required MatchDTO match,
    required MatchPhase phase,
    int offsetMinutes = 0,
    String? season,
  }) async {
    final offset = MatchDTO.offsetOf(offsetMinutes);
    final (status, stamp, clear) = switch (phase) {
      MatchPhase.start => (
          MatchManualStatus.live,
          startedField,
          [halfTimeField, secondHalfField, secondHalfOffsetField, if (offset == 0) startOffsetField],
        ),
      MatchPhase.halfTime => (MatchManualStatus.halfTime, halfTimeField, const <String>[]),
      MatchPhase.secondHalf => (
          MatchManualStatus.live,
          secondHalfField,
          [if (offset == 0) secondHalfOffsetField],
        ),
      MatchPhase.finish => (MatchManualStatus.finished, null, const <String>[]),
      MatchPhase.wait => (
          MatchManualStatus.waiting,
          null,
          const [startedField, halfTimeField, secondHalfField, startOffsetField, secondHalfOffsetField],
        ),
    };
    final fields = <String, Object>{
      if (phase == MatchPhase.start && offset > 0) startOffsetField: offset,
      if (phase == MatchPhase.secondHalf && offset > 0) secondHalfOffsetField: offset,
    };
    final response = await _repository.setManualStatus(
      matchId: match.id,
      status: status,
      stampField: stamp,
      clearFields: clear,
      fields: fields,
      season: season,
    );
    // Hora local até o stream trazer a do servidor.
    final now = DateTime.now();
    final result = response.map((_) => switch (phase) {
          MatchPhase.start => match.withRestartedClock(now, offsetMinutes: offset),
          MatchPhase.halfTime => match.copyWith(manualStatus: status, halfTimeAt: now),
          MatchPhase.secondHalf =>
            match.copyWith(manualStatus: status, secondHalfAt: now, secondHalfOffsetMinutes: offset),
          MatchPhase.finish => match.copyWith(manualStatus: status),
          MatchPhase.wait => match
              .withDelay(match.time, originalTime: match.originalTime, resetClock: true)
              .copyWith(manualStatus: status, statusAt: now),
        });
    final sync = _syncLiveCard;
    if (phase == MatchPhase.start && sync != null && result.isRight) {
      // Falha no card não desfaz o início.
      final synced = await sync(match: result.right, before: match, season: season, createIfMissing: true);
      if (synced.isLeft) {
        AppLogger.e('card ao vivo no início id=${match.id}', name: 'SetMatchPhaseUseCase', error: synced.left);
      }
    }
    return result;
  }
}
