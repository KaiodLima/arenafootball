import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_life_heart.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_power_up.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_checkpoint_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_ranking_usecases.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';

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

  /// Raio dentro do alvo nesta cobrança (gol no alvo = +1 poder).
  final bool powerUp;

  /// Poder usado nesta cobrança: sem barreira (tiro livre).
  final bool noWall;

  /// Fim de jogo: números guardados e se bateu o recorde.
  final FreeKickStats? stats;
  final bool newRecord;

  /// Ponto salvo da conta (a fase; 0 = nenhum).
  final int checkpoint;

  const FreeKickGameState({
    required this.phase,
    required this.career,
    required this.setup,
    this.kick = 0,
    this.result,
    this.heart = false,
    this.powerUp = false,
    this.noWall = false,
    this.stats,
    this.newRecord = false,
    this.checkpoint = 0,
  });

  @override
  List<Object?> get props =>
      [phase, career, setup.seed, setup.level, kick, result, heart, powerUp, noWall, stats, newRecord, checkpoint];
}

/// Partida da carreira: gera as cobranças, recebe o chute, acompanha a
/// simulação (o `Ticker` da tela chama [tick]; o cubit só emite nas mudanças
/// de momento, não a cada quadro) e guarda o recorde no fim.
class FreeKickGameCubit extends Cubit<FreeKickGameState> {
  final GetFreeKickStatsUseCase getStats;
  final SaveFreeKickStatsUseCase saveStats;

  /// Lances salvos (nulos = sem "Salvar lance", como nos testes antigos).
  final GetFreeKickClipsUseCase? getClips;
  final SaveFreeKickClipsUseCase? saveClips;

  /// Ponto salvo (nulos = sem salvar progresso, como nos testes antigos).
  final GetFreeKickCheckpointUseCase? getCheckpoint;
  final SaveFreeKickCheckpointUseCase? saveCheckpoints;

  /// Ranking (nulo = não envia, como nos testes antigos) e o que vai na linha
  /// da conta: nome, foto e a região escolhida no app.
  final SubmitFreeKickScoreUseCase? submitScore;
  final String playerName;
  final String playerPhoto;
  final String regionId;
  final String uid;
  int _baseSeed;

  /// Fase em que a partida (e o "Jogar de novo") começa: 1 ou o ponto salvo.
  int _startLevel;

  FreeKickSim? _sim;

  /// Números de antes desta partida: o recorde é refeito a partir deles no fim
  /// da partida continuada (sem contar a partida duas vezes).
  FreeKickStats? _statsBefore;

  FreeKickGameCubit(
    this.getStats,
    this.saveStats, {
    required this.uid,
    int? seed,
    int startLevel = 1,
    this.getClips,
    this.saveClips,
    this.getCheckpoint,
    this.saveCheckpoints,
    this.submitScore,
    this.playerName = '',
    this.playerPhoto = '',
    this.regionId = '',
  })  : _baseSeed = seed ?? math.Random().nextInt(1 << 30),
        _startLevel = math.max(1, startLevel),
        super(FreeKickGameState(
          phase: FreeKickPhase.aiming,
          career: FreeKickCareer.startAt(math.max(1, startLevel)),
          setup: FreeKickSetup.forLevel(math.max(1, startLevel), seed ?? 0),
          // Começou de um ponto salvo: ele já existe (sem oferecer de novo
          // antes da leitura).
          checkpoint: startLevel > 1 ? startLevel : 0,
        )) {
    if (seed == null) emit(_fresh());
    _loadCheckpoint();
  }

  /// Fase em que a partida começou.
  int get startLevel => _startLevel;

  Future<void> _loadCheckpoint() async {
    final get = getCheckpoint;
    if (get == null) return;
    final saved = await get(uid);
    if (isClosed || saved == state.checkpoint) return;
    emit(_copy(checkpoint: saved));
  }

  /// Salva a fase atual como ponto de partida (o vídeo assistido até o fim).
  /// Começou de um ponto salvo: o "Jogar de novo" passa a começar do novo.
  Future<bool> saveCheckpoint() async {
    final save = saveCheckpoints;
    final level = state.setup.level;
    if (save == null || level <= state.checkpoint) return false;
    await save(uid, level);
    if (_startLevel > 1) _startLevel = level;
    if (!isClosed) emit(_copy(checkpoint: level));
    return true;
  }

  /// Simulação do chute atual (nula mirando).
  FreeKickSim? get sim => _sim;

  int _seedFor(int kick) => _baseSeed + kick * 7919;

  /// Raio no alvo da cobrança [kick] (nunca junto do coração).
  bool _powerFor(int kick, FreeKickCareer career) => FreeKickPowerUp.offered(
        seed: _seedFor(kick),
        career: career,
        heart: FreeKickLifeHeart.offered(seed: _seedFor(kick), career: career),
      );

  FreeKickGameState _fresh() => FreeKickGameState(
        phase: FreeKickPhase.aiming,
        career: FreeKickCareer.startAt(_startLevel),
        setup: FreeKickSetup.forLevel(_startLevel, _seedFor(0)),
        powerUp: FreeKickPowerUp.offered(
          seed: _seedFor(0),
          career: FreeKickCareer.startAt(_startLevel),
          heart: false,
        ),
        checkpoint: state.checkpoint,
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
      powerUp: _powerFor(kick, career),
      checkpoint: state.checkpoint,
    ));
  }

  /// Vida extra do vídeo: só mirando a 1ª cobrança e uma vez por partida.
  void grantExtraLife() {
    if (state.phase != FreeKickPhase.aiming || state.kick != 0 || !state.career.canGetExtraLife) return;
    emit(_copy(career: state.career.withExtraLife()));
  }

  /// Usa um poder: tira a barreira desta cobrança (só mirando, com poder e
  /// com a barreira ainda em campo).
  bool usePower() {
    if (state.phase != FreeKickPhase.aiming || state.career.powers <= 0 || !state.setup.hasWall) return false;
    emit(_copy(career: state.career.usePower(), setup: state.setup.withoutWall(), noWall: true));
    return true;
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
        powerUp: state.powerUp,
      );
      emit(_copy(phase: FreeKickPhase.result, career: career, result: result));
    }
    return events;
  }

  /// "Fase +1" do admin (só mirando): a próxima cobrança já na fase seguinte.
  void skipLevel() {
    if (state.phase != FreeKickPhase.aiming) return;
    _sim = null;
    final career = state.career.skipLevel();
    final kick = state.kick + 1;
    emit(FreeKickGameState(
      phase: FreeKickPhase.aiming,
      career: career,
      setup: FreeKickSetup.forLevel(career.level, _seedFor(kick)),
      kick: kick,
      heart: FreeKickLifeHeart.offered(seed: _seedFor(kick), career: career),
      powerUp: _powerFor(kick, career),
      checkpoint: state.checkpoint,
    ));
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
      powerUp: _powerFor(kick, state.career),
      checkpoint: state.checkpoint,
    ));
  }

  /// Lance da cobrança atual (gol), para salvar em "Meus lances".
  FreeKickClip? clipOf(FreeKickTheme theme, {DateTime? now}) {
    final sim = _sim;
    final result = state.result;
    if (sim == null || result == null || !result.isGoal) return null;
    final at = now ?? DateTime.now();
    return FreeKickClip(
      id: at.millisecondsSinceEpoch,
      level: state.setup.level,
      seed: state.setup.seed,
      power: sim.shot.power,
      yaw: sim.shot.yaw,
      curve: sim.shot.curve,
      points: result.points,
      bonuses: result.bonuses,
      colors: theme.colorValues,
      teamName: theme.teamName,
      noWall: !state.setup.hasWall,
      low: sim.shot.low,
      savedAt: at,
    );
  }

  /// Salva o gol atual; [replacing] = id do lance substituído (cheio).
  Future<FreeKickClipSave> saveClip(FreeKickTheme theme, {int? replacing}) async {
    final get = getClips;
    final save = saveClips;
    final clip = clipOf(theme);
    if (get == null || save == null || clip == null) return FreeKickClipSave.failed;
    final book = await get(uid);
    final next = replacing != null ? book.replace(replacing, clip) : book.add(clip);
    if (next == null) return FreeKickClipSave.full;
    await save(uid, next);
    return FreeKickClipSave.saved;
  }

  /// Fim de jogo (vidas acabaram ou o jogador saiu): grava os números.
  Future<void> finish() async {
    if (state.phase == FreeKickPhase.over) return;
    final career = state.career;
    final before = _statsBefore ??= await getStats(uid);
    var stats = before;
    var record = false;
    // Partida em que o admin pulou fase: teste, não grava.
    if (career.kicks > 0 && !career.skipped) {
      (stats, record) = stats.withRun(
        score: career.score,
        level: career.level,
        goals: career.scored,
        streak: career.bestStreak,
      );
      await saveStats(uid, stats);
      // O ranking não segura o fim de jogo (a falha só vai para o log).
      unawaited(_submitScore(career));
    }
    if (isClosed) return;
    emit(_copy(phase: FreeKickPhase.over, stats: stats, newRecord: record));
  }

  /// Manda a partida ao ranking (conta logada e algum gol).
  Future<void> _submitScore(FreeKickCareer career) async {
    final submit = submitScore;
    if (submit == null || uid.isEmpty || career.scored <= 0) return;
    await submit(
      uid: uid,
      name: playerName,
      photoUrl: playerPhoto,
      regionId: regionId,
      run: FreeKickRun(score: career.score, goals: career.scored, level: career.level),
    );
  }

  FreeKickGameState _copy({
    FreeKickPhase? phase,
    FreeKickCareer? career,
    FreeKickKickResult? result,
    FreeKickStats? stats,
    bool? newRecord,
    int? checkpoint,
    FreeKickSetup? setup,
    bool? noWall,
  }) =>
      FreeKickGameState(
        phase: phase ?? state.phase,
        career: career ?? state.career,
        setup: setup ?? state.setup,
        kick: state.kick,
        result: result ?? state.result,
        heart: state.heart,
        powerUp: state.powerUp,
        noWall: noWall ?? state.noWall,
        stats: stats ?? state.stats,
        newRecord: newRecord ?? state.newRecord,
        checkpoint: checkpoint ?? state.checkpoint,
      );
}
