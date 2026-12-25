import 'dart:math' as math;

import 'package:arena_soccer/features/free_kick/domain/free_kick_keeper.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';

/// Como terminou a cobrança.
enum FreeKickOutcome {
  goal,
  saved,
  wall,
  post,
  wide,
  over,
  short;

  bool get isGoal => this == goal;
}

/// Momentos para vibração e efeitos.
enum FreeKickEvent { woodwork, wall, save, goal, net }

/// Detalhes do gol para a pontuação.
class FreeKickGoalInfo {
  /// Onde cruzou a linha do gol.
  final double x;
  final double y;
  final bool target;

  /// Perto da trave/travessão ("na gaveta").
  final bool corner;

  /// Bateu na trave e entrou.
  final bool woodwork;

  /// Goleiro longe da bola quando ela passou.
  final bool noChance;

  const FreeKickGoalInfo({
    required this.x,
    required this.y,
    required this.target,
    required this.corner,
    required this.woodwork,
    required this.noChance,
  });
}

/// Simulação do voo da bola: gravidade, resistência do ar, efeito (Magnus)
/// e vento, com barreira, traves, goleiro e rede. Passo fixo de 1/120 s;
/// [advance] acumula o tempo real.
class FreeKickSim {
  final FreeKickSetup setup;
  final FreeKickShot shot;
  late final FreeKickKeeper keeper;

  Vec3 position;
  Vec3 velocity;
  double spin;
  double time = 0;

  /// Giro visual da bola (radianos).
  double rotation = 0;

  FreeKickOutcome? outcome;
  FreeKickGoalInfo? goal;

  /// Instante em que a cobrança foi decidida.
  double? decidedAt;

  /// Goleiro encaixou: a bola fica nas mãos.
  bool caught = false;

  /// Bola parada na rede.
  bool inNet = false;

  final List<Vec3> trail = [];
  final List<FreeKickEvent> _events = [];

  /// Menor folga entre a bola e o goleiro ao passar pela linha dele (m).
  double closestKeeper = double.infinity;

  /// Parte do goleiro que defendeu (nula sem defesa).
  KeeperPart? savedBy;

  /// Onde a bola tocou o goleiro.
  Vec3? saveSpot;

  /// Bola encaixada: posição relativa às luvas no toque.
  Vec3 _catchOffset = Vec3.zero;

  bool _passedWall = false;
  bool _passedKeeper = false;
  bool _passedGoal = false;
  bool _woodwork = false;

  static const double dt = 1 / 120;
  static const double gravity = 9.81;
  static const double airDrag = 0.0075;
  static const double spinDecay = 0.25;

  /// Atrito do gramado com a bola rolando (1/s); a rasteira tem o dela.
  static const double rollFriction = 0.9;
  static const double lowRollFriction = 0.3;

  /// Tempo de animação depois de decidida.
  static const double afterTime = 1.1;

  /// Limite do voo sem decisão.
  static const double maxTime = 5;

  double _pending = 0;

  FreeKickSim(this.setup, this.shot)
      : position = setup.ball,
        velocity = shot.velocity(setup),
        spin = shot.spin {
    keeper = FreeKickKeeper.read(setup, predictCrossing(setup, shot));
  }

  bool get finished => decidedAt != null && time - decidedAt! >= afterTime;

  /// Folga abaixo da qual o lance é "por pouco".
  static const double nearMissGap = 0.35;

  /// Lance apertado: gol rente ao goleiro ou defesa na ponta da luva.
  bool get nearMiss {
    if (outcome == FreeKickOutcome.goal) return closestKeeper < nearMissGap;
    if (outcome == FreeKickOutcome.saved) return savedBy == KeeperPart.glove;
    return false;
  }

  KeeperPose get keeperPose => keeper.poseAt(time);

  /// Eventos desde a última chamada.
  List<FreeKickEvent> drainEvents() {
    final out = List<FreeKickEvent>.of(_events);
    _events.clear();
    return out;
  }

  /// Avança [seconds] de tempo real em passos fixos.
  void advance(double seconds) {
    _pending += seconds;
    while (_pending >= dt && !finished) {
      step();
      _pending -= dt;
    }
  }

  /// Simula até decidir (e a animação acabar). Para testes e prévias.
  FreeKickOutcome run() {
    while (!finished) {
      step();
    }
    return outcome!;
  }

  static Vec3 _acceleration(Vec3 v, double spin, double wind) {
    final speed = v.length;
    final drag = v * (-airDrag * speed);
    final magnus = Vec3(-spin * v.z, 0, spin * v.x);
    return drag + magnus + Vec3(wind, -gravity, 0);
  }

  /// Onde a bola cruzaria a linha do goleiro sem efeito nem vento (o que o
  /// goleiro "lê").
  static Vec3 predictCrossing(FreeKickSetup setup, FreeKickShot shot) {
    var p = setup.ball;
    var v = shot.velocity(setup);
    for (var i = 0; i < maxTime / dt; i++) {
      final next = p + v * dt;
      if (next.z <= FreeKickField.keeperLine) {
        final f = (p.z - FreeKickField.keeperLine) / (p.z - next.z);
        return p.lerp(next, f);
      }
      v = v + _acceleration(v, 0, 0) * dt;
      p = next;
      if (shot.low) (p, v) = _onGround(p, v);
      if (v.z >= 0) break;
    }
    return p;
  }

  /// Prévia da mira: só o começo do voo ([fraction] do caminho até o gol),
  /// com efeito e vento, sem barreira nem goleiro — mostra a direção sem
  /// entregar onde a bola cai.
  /// Rasteira nas contas da mira e do goleiro: presa ao gramado.
  static (Vec3, Vec3) _onGround(Vec3 p, Vec3 v) {
    if (p.y >= FreeKickField.ballRadius) return (p, v);
    return (Vec3(p.x, FreeKickField.ballRadius, p.z), Vec3(v.x, 0, v.z));
  }

  static List<Vec3> previewPath(FreeKickSetup setup, FreeKickShot shot, {double fraction = 0.35}) {
    final points = <Vec3>[];
    var p = setup.ball;
    var v = shot.velocity(setup);
    var spin = shot.spin;
    final limit = setup.ball.z * (1 - fraction);
    for (var i = 0; i < maxTime / dt; i++) {
      if (i % 4 == 0) points.add(p);
      v = v + _acceleration(v, spin, setup.wind) * dt;
      spin *= math.exp(-spinDecay * dt);
      p = p + v * dt;
      if (shot.low) (p, v) = _onGround(p, v);
      if (p.z <= limit || v.z >= 0 || p.y < 0) break;
    }
    return points;
  }

  void _decide(FreeKickOutcome result) {
    if (outcome != null) return;
    outcome = result;
    decidedAt = time;
  }

  void step() {
    if (caught) {
      time += dt;
      // A bola fica nas luvas enquanto ele termina o movimento.
      // A bola vai junto com as luvas, puxada aos poucos para o meio delas.
      final gloves = keeper.poseAt(time).gloves;
      _catchOffset = _catchOffset * math.exp(-6 * dt);
      position = Vec3(gloves.x + _catchOffset.x, gloves.y + _catchOffset.y, FreeKickField.keeperLine + _catchOffset.z);
      return;
    }
    final previous = position;
    velocity = velocity + _acceleration(velocity, spin, outcome == null ? setup.wind : 0) * dt;
    spin *= math.exp(-spinDecay * dt);
    position = position + velocity * dt;
    time += dt;
    rotation += velocity.length * dt / FreeKickField.ballRadius * 0.35;

    _checkWall(previous);
    _checkKeeper(previous);
    _checkGoal(previous);
    _checkNet();
    _checkGround();

    if (time.remainder(1 / 30) < dt) {
      trail.add(position);
      if (trail.length > 14) trail.removeAt(0);
    }

    if (outcome == null) {
      final stopped = velocity.length < 0.6 && position.y <= FreeKickField.ballRadius + 0.01;
      if (time >= maxTime || stopped || velocity.z >= 0) _decide(FreeKickOutcome.short);
    }
  }

  void _checkWall(Vec3 previous) {
    if (_passedWall || outcome != null) return;
    final before = (Vec3(previous.x, 0, previous.z) - Vec3(setup.ball.x, 0, setup.ball.z)).dot(setup.wallForward);
    final after = (Vec3(position.x, 0, position.z) - Vec3(setup.ball.x, 0, setup.ball.z)).dot(setup.wallForward);
    if (after < FreeKickField.wallDistance) return;
    _passedWall = true;
    final f = before >= after ? 1.0 : (FreeKickField.wallDistance - before) / (after - before);
    final at = previous.lerp(position, f);
    final across = (Vec3(at.x, 0, at.z) - setup.wallCenter).dot(setup.wallAcross);
    final height = setup.wallHeightAt(time);
    final blocked = setup.wallOffsets.any(
      (o) => (across - o).abs() <= FreeKickSetup.wallPlayerHalfWidth + FreeKickField.ballRadius,
    );
    // Pulando, os pés saem do chão: a bola rasteira passa por baixo.
    final under = at.y + FreeKickField.ballRadius < setup.wallLiftAt(time);
    if (blocked && !under && at.y - FreeKickField.ballRadius <= height) {
      position = at;
      velocity = Vec3(velocity.x * 0.25, velocity.y.abs() * 0.2 + 1.5, -velocity.z * 0.22);
      spin = 0;
      _events.add(FreeKickEvent.wall);
      _decide(FreeKickOutcome.wall);
    }
  }

  /// Quanto a bola está "na linha" do goleiro (espessura do corpo).
  static const double keeperDepth = 0.3;

  /// Folga além da boca do gol em que ele ainda vai na bola.
  static const double mouthMargin = 0.25;

  void _checkKeeper(Vec3 previous) {
    if (_passedKeeper || outcome != null) return;
    const line = FreeKickField.keeperLine;
    if (position.z > line + keeperDepth) return;
    // Ponto do passo mais perto da linha do goleiro e o instante dele.
    final f = previous.z <= line
        ? 0.0
        : position.z >= line
            ? 1.0
            : (previous.z - line) / (previous.z - position.z);
    final at = previous.lerp(position, f);
    final atTime = time - dt * (1 - f);
    final pose = keeper.poseAt(atTime);
    final hit = FreeKickKeeper.contact(pose, at.x, at.y);
    if (hit.clearance < closestKeeper) closestKeeper = hit.clearance;
    if (position.z < line - keeperDepth) _passedKeeper = true;
    if (!hit.touching) return;
    // Bola que já ia para fora passa pelo goleiro.
    final inMouth =
        at.x.abs() <= FreeKickField.goalHalfWidth + mouthMargin && at.y <= FreeKickField.goalHeight + mouthMargin;
    if (!inMouth) return;
    _passedKeeper = true;
    position = at;
    savedBy = hit.part;
    saveSpot = at;
    _events.add(FreeKickEvent.save);
    if (hit.part == KeeperPart.glove && FreeKickKeeper.catches(pose, at.x, at.y, velocity.length)) {
      caught = true;
      final gloves = pose.gloves;
      _catchOffset = Vec3(at.x - gloves.x, at.y - gloves.y, at.z - line);
      velocity = Vec3.zero;
    } else {
      // Espalma: a bola sai para longe do ponto do corpo que tocou.
      final away = P2(at.x - hit.nearest.x, at.y - hit.nearest.y).normalized;
      final speed = velocity.length;
      velocity = Vec3(
        away.x * (3 + speed * 0.15) + velocity.x * 0.15,
        math.max(1.5, away.y * (3 + speed * 0.1) + velocity.y.abs() * 0.2),
        -velocity.z * 0.18,
      );
    }
    spin = 0;
    _decide(FreeKickOutcome.saved);
  }

  void _checkGoal(Vec3 previous) {
    if (_passedGoal || position.z > 0) return;
    _passedGoal = true;
    final f = previous.z <= 0 ? 0.0 : previous.z / (previous.z - position.z);
    final at = previous.lerp(position, f);
    const half = FreeKickField.goalHalfWidth;
    const bar = FreeKickField.goalHeight;
    const touch = FreeKickField.ballRadius + FreeKickField.postRadius;
    final nearPost = ((at.x.abs() - half).abs() <= touch) && at.y <= bar + touch;
    final nearBar = (at.y - bar).abs() <= touch && at.x.abs() <= half + touch;
    final inside = at.x.abs() < half && at.y < bar;

    if (outcome != null) return;
    if (nearPost || nearBar) {
      _woodwork = true;
      _events.add(FreeKickEvent.woodwork);
      if (inside) {
        velocity = Vec3(-velocity.x * 0.4, velocity.y * 0.5, velocity.z * 0.6);
      } else {
        position = Vec3(at.x, at.y, 0.05);
        velocity = nearPost
            ? Vec3(velocity.x * -0.5, velocity.y * 0.5, -velocity.z * 0.35)
            : Vec3(velocity.x * 0.6, velocity.y.abs() * 0.6 + 1, -velocity.z * 0.3);
        spin = 0;
        _decide(FreeKickOutcome.post);
        return;
      }
    }
    if (inside) {
      final keeperGap = FreeKickKeeper.contact(keeper.poseAt(time), at.x, at.y).clearance;
      goal = FreeKickGoalInfo(
        x: at.x,
        y: at.y,
        target: setup.target.hits(at.x, at.y),
        corner: at.x.abs() >= half - 0.75 || at.y >= bar - 0.55,
        woodwork: _woodwork,
        noChance: keeperGap >= 1.1,
      );
      _events.add(FreeKickEvent.goal);
      _decide(FreeKickOutcome.goal);
    } else {
      _decide(at.y >= bar ? FreeKickOutcome.over : FreeKickOutcome.wide);
    }
  }

  /// Dentro do gol a bola para na rede.
  void _checkNet() {
    if (inNet || outcome != FreeKickOutcome.goal) return;
    if (position.z > -FreeKickField.netDepth && position.y < FreeKickField.goalHeight) return;
    inNet = true;
    _events.add(FreeKickEvent.net);
    position = Vec3(
      clampDouble(position.x, -FreeKickField.goalHalfWidth + 0.15, FreeKickField.goalHalfWidth - 0.15),
      clampDouble(position.y, FreeKickField.ballRadius, FreeKickField.goalHeight - 0.15),
      -FreeKickField.netDepth + 0.05,
    );
    velocity = Vec3(velocity.x * 0.1, -1, 0.6);
  }

  void _checkGround() {
    if (position.y >= FreeKickField.ballRadius) return;
    position = Vec3(position.x, FreeKickField.ballRadius, position.z);
    final bounce = -velocity.y * 0.45;
    if (bounce.abs() < 0.6) {
      // Rolando: atrito do gramado.
      // A rasteira sai rolando: atrito menor, para chegar ao gol de longe.
      final keep = 1 - (shot.low ? lowRollFriction : rollFriction) * dt;
      velocity = Vec3(velocity.x * keep, 0, velocity.z * keep);
    } else {
      velocity = Vec3(velocity.x * 0.86, bounce, velocity.z * 0.86);
    }
    if (inNet) velocity = Vec3(velocity.x * 0.5, velocity.y, velocity.z * 0.2);
  }
}
