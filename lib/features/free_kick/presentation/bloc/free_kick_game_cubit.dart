import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_life_heart.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';

/// Momento da partida.
enum FreeKickPhase { aiming, flying, result, over }

class FreeKickGameState extends Equatable {
  final FreeKickPhase phase;
  final FreeKickCareer career;
  final FreeKickSetup setup;

  /// Cobrança atual (conta as cobranças da partida; muda a cada uma).
  final int kick;
  final FreeKickKickResult? result;

  /// Coração dentro do alvo nesta cobrança (gol no alvo = vida inteira).
  final bool heart;

  /// Fim de jogo: números guardados e se bateu o recorde.
  final FreeKickStats? stats;
  final bool newRecord;

  const FreeKickGameState({
    required this.phase,
    required this.career,
    required this.setup,
    this.kick = 0,
    this.result,
    this.heart = false,
    this.stats,
    this.newRecord = false,
  });

  @override
  List<Object?> get props => [phase, career, setup.seed, setup.level, kick, result, heart, stats, newRecord];
}

/// Partida da carreira: gera as cobranças, recebe o chute, acompanha a
/// simulação (o `Ticker` da tela chama [tick]; o cubit só emite nas mudanças
/// de momento, não a cada quadro) e guarda o recorde no fim.
class FreeKickGameCubit extends Cubit<FreeKickGameState> {
  final GetFreeKickStatsUseCase getStats;
  final SaveFreeKickStatsUseCase saveStats;
  final String uid;
  int _baseSeed;

  FreeKickSim? _sim;

  /// Números de antes desta partida: o recorde é refeito a partir deles no fim
  /// da partida continuada (sem contar a partida duas vezes).
  FreeKickStats? _statsBefore;

  FreeKickGameCubit(this.getStats, this.saveStats, {required this.uid, int? seed})
      : _baseSeed = seed ?? math.Random().nextInt(1 << 30),
        super(FreeKickGameState(
          phase: FreeKickPhase.aiming,
          career: const FreeKickCareer(),
          setup: FreeKickSetup.forLevel(1, seed ?? 0),
        )) {
    if (seed == null) emit(_fresh());
  }

  /// Simulação do chute atual (nula mirando).
  FreeKickSim? get sim => _sim;

  int _seedFor(int kick) => _baseSeed + kick * 7919;

  FreeKickGameState _fresh() => FreeKickGameState(
        phase: FreeKickPhase.aiming,
        career: const FreeKickCareer(),
        setup: FreeKickSetup.forLevel(1, _seedFor(0)),
      );

  /// Nova partida (o "Jogar de novo").
  void restart() {
    _sim = null;
    _statsBefore = null;
    _baseSeed = math.Random(_baseSeed).nextInt(1 << 30);
    emit(_fresh());
  }

  /// Segunda chance (vídeo do fim de jogo): a próxima cobrança na mesma fase,
  /// com 3 corações e os pontos da partida.
  void continueRun() {
    if (state.phase != FreeKickPhase.over || !state.career.canContinue) return;
    _sim = null;
    final career = state.career.continueRun();
    final kick = state.kick + 1;
    emit(FreeKickGameState(
      phase: FreeKickPhase.aiming,
      career: career,
      setup: FreeKickSetup.forLevel(career.level, _seedFor(kick)),
      kick: kick,
      heart: FreeKickLifeHeart.offered(seed: _seedFor(kick), career: career),
    ));
  }

  /// Vida extra do vídeo: só mirando a 1ª cobrança e uma vez por partida.
  void grantExtraLife() {
    if (state.phase != FreeKickPhase.aiming || state.kick != 0 || !state.career.canGetExtraLife) return;
    emit(_copy(career: state.career.withExtraLife()));
  }

  void shoot(FreeKickShot shot) {
    if (state.phase != FreeKickPhase.aiming) return;
    _sim = FreeKickSim(state.setup, shot);
    emit(_copy(phase: FreeKickPhase.flying));
  }

  /// Avança a simulação; devolve os eventos do passo (vibração e efeitos).
  List<FreeKickEvent> tick(double seconds) {
    final sim = _sim;
    if (sim == null || state.phase == FreeKickPhase.over) return const [];
    sim.advance(seconds);
    final events = sim.drainEvents();
    if (state.phase == FreeKickPhase.flying && sim.outcome != null) {
      final (career, result) = state.career.apply(
        sim.outcome!,
        goal: sim.goal,
        strongCurve: sim.shot.strongCurve,
        heart: state.heart,
      );
      emit(_copy(phase: FreeKickPhase.result, career: career, result: result));
    }
    return events;
  }

  /// Depois do resultado: a próxima cobrança ou o fim de jogo.
  Future<void> next() async {
    if (state.phase != FreeKickPhase.result) return;
    if (state.career.over) {
      await finish();
      return;
    }
    _sim = null;
    final kick = state.kick + 1;
    emit(FreeKickGameState(
      phase: FreeKickPhase.aiming,
      career: state.career,
      setup: FreeKickSetup.forLevel(state.career.level, _seedFor(kick)),
      kick: kick,
      heart: FreeKickLifeHeart.offered(seed: _seedFor(kick), career: state.career),
    ));
  }

  /// Fim de jogo (vidas acabaram ou o jogador saiu): grava os números.
  Future<void> finish() async {
    if (state.phase == FreeKickPhase.over) return;
    final career = state.career;
    final before = _statsBefore ??= await getStats(uid);
    var stats = before;
    var record = false;
    if (career.kicks > 0) {
      (stats, record) = stats.withRun(
        score: career.score,
        level: career.level,
        goals: career.goals,
        streak: career.bestStreak,
      );
      await saveStats(uid, stats);
    }
    if (isClosed) return;
    emit(_copy(phase: FreeKickPhase.over, stats: stats, newRecord: record));
  }

  FreeKickGameState _copy({
    FreeKickPhase? phase,
    FreeKickCareer? career,
    FreeKickKickResult? result,
    FreeKickStats? stats,
    bool? newRecord,
  }) =>
      FreeKickGameState(
        phase: phase ?? state.phase,
        career: career ?? state.career,
        setup: state.setup,
        kick: state.kick,
        result: result ?? state.result,
        heart: state.heart,
        stats: stats ?? state.stats,
        newRecord: newRecord ?? state.newRecord,
      );
}
