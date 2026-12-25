import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_keeper.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// Cores fixas da cena (como as paletas das artes: a cena é uma superfície
/// desenhada, não uma tela do app).
abstract final class _Scene {
  static const skyTop = Color(0xFF0B1E3A);
  static const skyBottom = Color(0xFF1E4C7A);
  static const stands = Color(0xFF0E1A2B);
  static const grassDark = Color(0xFF2E7D32);
  static const grassLight = Color(0xFF43A047);
  static const grassFar = Color(0xFF256B2A);
  static const line = Color(0xE6FFFFFF);
  static const skin = Color(0xFFC68B59);
  static const hair = Color(0xFF2B1B10);
  static const glove = Color(0xFFF5F5F5);
  static const shadow = Color(0x55000000);
  static const ballShade = Color(0xFFBFC7CF);
  static const panel = Color(0xFF1B1B1B);
}

/// O que a cena mostra neste quadro (preenchido pela tela a cada quadro).
class FreeKickScene {
  FreeKickSetup setup;
  FreeKickTheme theme;

  /// Bola, giro, rastro, goleiro e o tempo desde o chute.
  Vec3 ball;
  double rotation = 0;
  List<Vec3> trail = const [];
  KeeperPose? keeper;
  double flightTime = 0;

  /// Mira: prévia do voo, o arrasto na tela e a força (0..1).
  List<Vec3> preview = const [];
  Offset? dragTo;
  double power = 0;

  /// Relógio da tela (pulso do alvo, confete, rede).
  double clock = 0;

  /// Gol: quando foi (relógio), onde cruzou e se foi no alvo.
  double? goalAt;
  double goalX = 0;
  double goalY = 0;
  bool targetGoal = false;

  /// Esconde o alvo (depois de decidida a cobrança sem acertar).
  bool showTarget = true;

  /// Câmera própria (replay); nula = a de sempre.
  FreeKickCamera? cameraOverride;

  FreeKickScene({required this.setup, required this.theme}) : ball = setup.ball;

  void reset(FreeKickSetup next) {
    setup = next;
    ball = next.ball;
    rotation = 0;
    trail = const [];
    keeper = null;
    flightTime = 0;
    preview = const [];
    dragTo = null;
    power = 0;
    goalAt = null;
    targetGoal = false;
    showTarget = true;
    cameraOverride = null;
  }
}

class FreeKickPainter extends CustomPainter {
  final FreeKickScene scene;

  FreeKickPainter(this.scene, {super.repaint});

  /// Barreira mais perto que isto da câmera não é desenhada.
  static const double minWallDepth = 3.5;

  /// Câmera da cena (a mesma para a tela achar a bola no toque).
  static FreeKickCamera cameraFor(FreeKickScene scene, Size size) => FreeKickCamera.behind(
        scene.setup.ball,
        width: size.width,
        height: size.height,
        ballNow: scene.ball,
        follow: 0.14,
      );

  /// Onde está a bola parada na tela e o raio dela.
  static (Offset, double)? ballOnScreen(FreeKickScene scene, Size size) {
    final p = cameraFor(scene, size).project(scene.setup.ball);
    if (p == null) return null;
    return (Offset(p.x, p.y), FreeKickField.ballRadius * p.scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cam = scene.cameraOverride ?? cameraFor(scene, size);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _sky(canvas, size, cam);
    _stands(canvas, size, cam);
    _grass(canvas, size, cam);
    _lines(canvas, cam);
    _net(canvas, cam);
    final ball = scene.ball;
    if (ball.z < 0) _ball(canvas, cam);
    _goalFrame(canvas, cam);
    if (scene.showTarget) _target(canvas, cam);
    if (ball.z >= 0 && ball.z < FreeKickField.keeperLine) _ball(canvas, cam);
    _keeper(canvas, cam);
    // Barreira e bola na ordem da profundidade.
    final wallDepth = (scene.setup.wallCenter - cam.eye).dot(cam.forward);
    final ballDepth = (ball - cam.eye).dot(cam.forward);
    final ballAfterKeeper = ball.z >= FreeKickField.keeperLine;
    if (ballAfterKeeper && ballDepth > wallDepth) _ball(canvas, cam);
    _wall(canvas, cam);
    if (ballAfterKeeper && ballDepth <= wallDepth) _ball(canvas, cam);
    _aim(canvas, cam);
    _confetti(canvas, cam);
    canvas.restore();
  }

  Offset? _pt(FreeKickCamera cam, Vec3 p) {
    final r = cam.project(p);
    return r == null ? null : Offset(r.x, r.y);
  }

  Path? _poly(FreeKickCamera cam, List<Vec3> points) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = _pt(cam, points[i]);
      if (p == null) return null;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  void _sky(Canvas canvas, Size size, FreeKickCamera cam) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_Scene.skyTop, _Scene.skyBottom],
        ).createShader(rect),
    );
    // Refletores.
    for (final x in [-0.18, 1.18]) {
      final c = Offset(size.width * x.clamp(0.04, 0.96), size.height * 0.05);
      canvas.drawCircle(
        c,
        size.width * 0.35,
        Paint()
          ..shader = RadialGradient(
            colors: [AppColors.white.withValues(alpha: 0.28), AppColors.white.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.35)),
      );
    }
  }

  void _stands(Canvas canvas, Size size, FreeKickCamera cam) {
    const near = -7.0;
    const far = -26.0;
    final path = _poly(cam, const [Vec3(-70, 0, near), Vec3(70, 0, near), Vec3(70, 16, far), Vec3(-70, 16, far)]);
    if (path == null) return;
    canvas.drawPath(path, Paint()..color = _Scene.stands);
    // Torcida: pontos nas cores do time do coração.
    final colors = [
      scene.theme.primary.withValues(alpha: 0.9),
      scene.theme.secondary.withValues(alpha: 0.75),
      scene.theme.primary.withValues(alpha: 0.5),
      AppColors.white.withValues(alpha: 0.35),
      _Scene.stands,
    ];
    final rnd = math.Random(7);
    for (var row = 0; row < 22; row++) {
      final t = (row + 0.5) / 22;
      final z = near + (far - near) * t;
      final y = 16 * t + 0.4;
      for (var col = 0; col < 110; col++) {
        final x = -66 + col * 1.2 + (row.isOdd ? 0.6 : 0);
        final p = cam.project(Vec3(x, y + rnd.nextDouble() * 0.3, z));
        if (p == null) continue;
        final bob = math.sin(scene.clock * 6 + col * 0.7 + row) * 0.12 * (scene.goalAt != null ? 3 : 1);
        canvas.drawCircle(
          Offset(p.x, p.y - bob * p.scale),
          math.max(0.7, 0.17 * p.scale),
          Paint()..color = colors[rnd.nextInt(colors.length)],
        );
      }
    }
    // Sombra da cobertura no alto da arquibancada.
    final shade = Rect.fromLTRB(0, 0, size.width, size.height * 0.4);
    canvas.drawRect(
      shade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_Scene.skyTop.withValues(alpha: 0.85), _Scene.skyTop.withValues(alpha: 0)],
        ).createShader(shade),
    );
    // Placas de publicidade na cor do time.
    final boards = _poly(cam, const [Vec3(-40, 0, -6), Vec3(40, 0, -6), Vec3(40, 0.9, -6), Vec3(-40, 0.9, -6)]);
    if (boards != null) {
      canvas.drawPath(boards, Paint()..color = scene.theme.primary);
      final stripe =
          _poly(cam, const [Vec3(-40, 0.62, -6), Vec3(40, 0.62, -6), Vec3(40, 0.72, -6), Vec3(-40, 0.72, -6)]);
      if (stripe != null) canvas.drawPath(stripe, Paint()..color = scene.theme.secondary);
    }
  }

  void _grass(Canvas canvas, Size size, FreeKickCamera cam) {
    final horizon = _pt(cam, const Vec3(0, 0, -6));
    final top = horizon?.dy ?? size.height * 0.3;
    final rect = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_Scene.grassFar, _Scene.grassDark],
        ).createShader(rect),
    );
    // Escurece embaixo (profundidade).
    final vignette = Rect.fromLTRB(0, size.height * 0.6, size.width, size.height);
    final maxZ = scene.setup.ball.z + 8;
    for (var z = -6.0; z < maxZ; z += 5) {
      final stripe = _poly(cam, [Vec3(-70, 0, z), Vec3(70, 0, z), Vec3(70, 0, z + 2.5), Vec3(-70, 0, z + 2.5)]);
      if (stripe != null) canvas.drawPath(stripe, Paint()..color = _Scene.grassLight.withValues(alpha: 0.7));
    }
    canvas.drawRect(
      vignette,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.black.withValues(alpha: 0), AppColors.black.withValues(alpha: 0.28)],
        ).createShader(vignette),
    );
  }

  void _segment(Canvas canvas, FreeKickCamera cam, Vec3 a, Vec3 b, Paint paint, {int steps = 1}) {
    for (var i = 0; i < steps; i++) {
      final p = _pt(cam, a.lerp(b, i / steps));
      final q = _pt(cam, a.lerp(b, (i + 1) / steps));
      if (p != null && q != null) canvas.drawLine(p, q, paint);
    }
  }

  void _lines(Canvas canvas, FreeKickCamera cam) {
    final paint = Paint()
      ..color = _Scene.line
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    _segment(canvas, cam, const Vec3(-40, 0, 0), const Vec3(40, 0, 0), paint);
    for (final half in [9.16, 20.16]) {
      final depth = half < 10 ? 5.5 : 16.5;
      _segment(canvas, cam, Vec3(-half, 0, 0), Vec3(-half, 0, depth), paint, steps: 6);
      _segment(canvas, cam, Vec3(half, 0, 0), Vec3(half, 0, depth), paint, steps: 6);
      _segment(canvas, cam, Vec3(-half, 0, depth), Vec3(half, 0, depth), paint, steps: 6);
    }
    final spot = cam.project(const Vec3(0, 0, 11));
    if (spot != null) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(spot.x, spot.y), width: 0.22 * spot.scale, height: 0.07 * spot.scale),
        paint,
      );
    }
    // Meia-lua da área.
    Offset? last;
    for (var a = -0.95; a <= 0.95; a += 0.05) {
      final p = Vec3(9.15 * math.sin(a), 0, 11 + 9.15 * math.cos(a));
      final q = p.z >= 16.5 ? _pt(cam, p) : null;
      if (q != null && last != null) canvas.drawLine(last, q, paint);
      last = q;
    }
  }

  /// Onda da rede no gol.
  double _bulge(double x, double y) {
    final at = scene.goalAt;
    if (at == null) return 0;
    final t = scene.clock - at;
    if (t < 0 || t > 1.4) return 0;
    final dx = x - scene.goalX;
    final dy = y - scene.goalY;
    final envelope = math.exp(-t * 3) * math.sin(t * 16 + 1.2);
    return 0.55 * envelope * math.exp(-(dx * dx + dy * dy) / 1.4);
  }

  void _net(Canvas canvas, FreeKickCamera cam) {
    const half = FreeKickField.goalHalfWidth;
    const top = FreeKickField.goalHeight;
    const back = -FreeKickField.netDepth;
    const backTop = top * 0.85;
    final inner = _poly(cam, const [
      Vec3(-half, 0, back),
      Vec3(half, 0, back),
      Vec3(half, backTop, back),
      Vec3(-half, backTop, back),
    ]);
    if (inner != null) canvas.drawPath(inner, Paint()..color = AppColors.black.withValues(alpha: 0.22));
    final paint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.42)
      ..strokeWidth = 0.8;
    const step = 0.3;
    // Fundo (com a onda do gol).
    for (var x = -half; x <= half + 0.01; x += step) {
      Offset? last;
      for (var y = 0.0; y <= backTop + 0.01; y += step) {
        final p = _pt(cam, Vec3(x, y, back - _bulge(x, y)));
        if (p != null && last != null) canvas.drawLine(last, p, paint);
        last = p;
      }
    }
    for (var y = 0.0; y <= backTop + 0.01; y += step) {
      Offset? last;
      for (var x = -half; x <= half + 0.01; x += step) {
        final p = _pt(cam, Vec3(x, y, back - _bulge(x, y)));
        if (p != null && last != null) canvas.drawLine(last, p, paint);
        last = p;
      }
    }
    // Teto e laterais.
    for (var x = -half; x <= half + 0.01; x += step) {
      _segment(canvas, cam, Vec3(x, top, 0), Vec3(x, backTop, back), paint);
    }
    for (final side in [-half, half]) {
      for (var y = 0.0; y <= top; y += step) {
        _segment(canvas, cam, Vec3(side, y, 0), Vec3(side, math.min(y, backTop), back), paint);
      }
    }
  }

  void _goalFrame(Canvas canvas, FreeKickCamera cam) {
    const half = FreeKickField.goalHalfWidth;
    const top = FreeKickField.goalHeight;
    final p = cam.project(const Vec3(0, top, 0));
    final width = math.max(2.5, FreeKickField.postRadius * 2 * (p?.scale ?? 40));
    final paint = Paint()
      ..color = AppColors.white
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    _segment(canvas, cam, const Vec3(-half, 0, 0), const Vec3(-half, top, 0), paint);
    _segment(canvas, cam, const Vec3(half, 0, 0), const Vec3(half, top, 0), paint);
    _segment(canvas, cam, const Vec3(-half, top, 0), const Vec3(half, top, 0), paint);
  }

  void _target(Canvas canvas, FreeKickCamera cam) {
    final target = scene.setup.target;
    final p = cam.project(Vec3(target.x, target.y, 0.02));
    if (p == null) return;
    final pulse = 0.5 + 0.5 * math.sin(scene.clock * 4);
    final r = target.radius * p.scale;
    final c = Offset(p.x, p.y);
    canvas.drawCircle(c, r, Paint()..color = AppColors.gold.withValues(alpha: 0.18 + 0.12 * pulse));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, 0.06 * p.scale)
        ..color = AppColors.gold.withValues(alpha: 0.75 + 0.25 * pulse),
    );
    canvas.drawCircle(
      c,
      r * (0.55 + 0.1 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, 0.03 * p.scale)
        ..color = AppColors.gold.withValues(alpha: 0.6),
    );
  }

  /// Pessoa estilizada: pés em [feet], cabeça na direção [up] (unitário,
  /// no plano x-y), [height] em metros, braços até [hands] (opcional).
  void _person(
    Canvas canvas,
    FreeKickCamera cam, {
    required Vec3 feet,
    required Vec3 head,
    required Color jersey,
    required Color shorts,
    Vec3? handA,
    Vec3? handB,
    Color? gloves,
  }) {
    final axis = head - feet;
    final hip = feet + axis * 0.47;
    final shoulder = feet + axis * 0.8;
    final neck = feet + axis * 0.86;
    final pf = cam.project(feet);
    if (pf == null) return;
    final unit = pf.scale;
    Offset o(Vec3 v) => _pt(cam, v) ?? Offset(pf.x, pf.y);
    final side = Vec3(-axis.y, axis.x, 0).normalized;

    // Sombra no chão.
    final ground = cam.project(Vec3(feet.x, 0, feet.z));
    if (ground != null) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ground.x, ground.y), width: 0.8 * ground.scale, height: 0.18 * ground.scale),
        Paint()..color = _Scene.shadow,
      );
    }
    final limb = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // Pernas.
    limb
      ..color = _Scene.skin
      ..strokeWidth = math.max(2, 0.16 * unit);
    for (final s in [-1.0, 1.0]) {
      canvas.drawLine(o(feet + side * (0.12 * s)), o(hip + side * (0.1 * s)), limb);
    }
    // Calção.
    limb
      ..color = shorts
      ..strokeWidth = math.max(3, 0.42 * unit);
    canvas.drawLine(o(hip), o(feet + axis * 0.38), limb);
    // Tronco (camisa).
    limb
      ..color = jersey
      ..strokeWidth = math.max(4, 0.5 * unit);
    canvas.drawLine(o(hip + axis * 0.02), o(shoulder), limb);
    // Braços.
    limb
      ..color = jersey
      ..strokeWidth = math.max(2, 0.15 * unit);
    final a = handA ?? (hip + side * 0.12 + axis * 0.05);
    final b = handB ?? (hip - side * 0.12 + axis * 0.05);
    canvas.drawLine(o(shoulder + side * 0.2), o(a), limb);
    canvas.drawLine(o(shoulder - side * 0.2), o(b), limb);
    if (gloves != null) {
      final glovePaint = Paint()..color = gloves;
      canvas.drawCircle(o(a), math.max(2, 0.1 * unit), glovePaint);
      canvas.drawCircle(o(b), math.max(2, 0.1 * unit), glovePaint);
    }
    // Cabeça.
    final headCenter = neck + axis.normalized * 0.13;
    canvas.drawCircle(o(headCenter), math.max(2.5, 0.12 * unit), Paint()..color = _Scene.skin);
    canvas.drawCircle(o(headCenter + axis.normalized * 0.05), math.max(2, 0.105 * unit), Paint()..color = _Scene.hair);
  }

  /// Goleiro desenhado exatamente pelo esqueleto da colisão: tronco e
  /// luvas com os mesmos raios usados para defender.
  void _keeper(Canvas canvas, FreeKickCamera cam) {
    final pose = scene.keeper ?? FreeKickKeeper.standing(scene.setup);
    const z = FreeKickField.keeperLine;
    Vec3 v(P2 p) => Vec3(p.x, p.y, z);
    final pf = cam.project(v(pose.feet));
    if (pf == null) return;
    final unit = pf.scale;
    Offset o(P2 p) => _pt(cam, v(p)) ?? Offset(pf.x, pf.y);
    final axis = (pose.headTop - pose.feet).normalized;
    final side = axis.perp;

    // Sombra no chão, sob o corpo.
    final mid = pose.feet.lerp(pose.shoulder, 0.5);
    final ground = cam.project(Vec3(mid.x, 0, z));
    if (ground != null) {
      final lying = pose.dive;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(ground.x, ground.y),
          width: (0.8 + 1.2 * lying) * ground.scale,
          height: 0.18 * ground.scale,
        ),
        Paint()..color = _Scene.shadow,
      );
    }
    final limb = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // Pernas.
    limb
      ..color = _Scene.skin
      ..strokeWidth = math.max(2, 0.16 * unit);
    for (final s in [-1.0, 1.0]) {
      canvas.drawLine(o(pose.feet + side * (0.12 * s)), o(pose.hip + side * (0.1 * s)), limb);
    }
    // Calção.
    limb
      ..color = _Scene.panel
      ..strokeWidth = math.max(3, 0.42 * unit);
    canvas.drawLine(o(pose.hip), o(pose.feet.lerp(pose.hip, 0.75)), limb);
    // Tronco: largura = o diâmetro da colisão.
    limb
      ..color = scene.theme.keeper
      ..strokeWidth = math.max(4, FreeKickKeeper.torsoRadius * 2 * unit);
    canvas.drawLine(o(pose.hip), o(pose.shoulder), limb);
    // Braços até as luvas.
    limb.strokeWidth = math.max(2, FreeKickKeeper.armRadius * 2 * unit * 0.8);
    canvas.drawLine(o(pose.shoulder + side * 0.16), o(pose.gloveA), limb);
    canvas.drawLine(o(pose.shoulder - side * 0.16), o(pose.gloveB), limb);
    // Cabeça.
    final headR = math.max(2.5, FreeKickKeeper.headRadius * unit);
    canvas.drawCircle(o(pose.head), headR, Paint()..color = _Scene.skin);
    canvas.drawCircle(o(pose.head + axis * 0.05), headR * 0.85, Paint()..color = _Scene.hair);
    // Luvas com o raio da colisão.
    final glovePaint = Paint()..color = _Scene.glove;
    final gloveR = math.max(2.5, FreeKickKeeper.gloveRadius * unit);
    canvas.drawCircle(o(pose.gloveA), gloveR, glovePaint);
    canvas.drawCircle(o(pose.gloveB), gloveR, glovePaint);
  }

  void _wall(Canvas canvas, FreeKickCamera cam) {
    final setup = scene.setup;
    final lift = setup.wallHeightAt(scene.flightTime) - setup.wallHeight;
    // Do mais longe ao mais perto da câmera.
    final players = [
      for (final o in setup.wallOffsets) setup.wallCenter + setup.wallAcross * o,
    ]..sort((a, b) => (b - cam.eye).dot(cam.forward).compareTo((a - cam.eye).dot(cam.forward)));
    for (final base in players) {
      // No replay a câmera chega perto da barreira: quem fica colado na lente
      // sai do quadro (não tampa o lance).
      if ((base - cam.eye).dot(cam.forward) < minWallDepth) continue;
      final feet = Vec3(base.x, lift, base.z);
      _person(
        canvas,
        cam,
        feet: feet,
        head: feet + const Vec3(0, 1.82, 0),
        jersey: scene.theme.wall,
        shorts: scene.theme.wallShorts,
      );
    }
  }

  void _ball(Canvas canvas, FreeKickCamera cam) {
    final ball = scene.ball;
    // Sombra.
    final ground = cam.project(Vec3(ball.x, 0, ball.z));
    if (ground != null) {
      final fade = (1 - ball.y / 6).clamp(0.15, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(ground.x, ground.y),
          width: 0.28 * ground.scale,
          height: 0.1 * ground.scale,
        ),
        Paint()..color = _Scene.shadow.withValues(alpha: 0.35 * fade),
      );
    }
    // Rastro.
    for (var i = 0; i < scene.trail.length; i++) {
      final p = cam.project(scene.trail[i]);
      if (p == null) continue;
      final a = (i + 1) / scene.trail.length;
      canvas.drawCircle(
        Offset(p.x, p.y),
        math.max(1, FreeKickField.ballRadius * p.scale * 0.7 * a),
        Paint()..color = AppColors.white.withValues(alpha: 0.28 * a),
      );
    }
    final p = cam.project(ball);
    if (p == null) return;
    final r = math.max(3.0, FreeKickField.ballRadius * p.scale);
    final c = Offset(p.x, p.y);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: const [AppColors.white, _Scene.ballShade],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Gomos girando: o efeito aparece no giro.
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    for (var k = 0; k < 5; k++) {
      final angle = scene.rotation + k * 2 * math.pi / 5;
      final depth = math.cos(angle);
      if (depth < -0.2) continue;
      final pos = c + Offset(math.sin(angle) * r * 0.62, (k.isEven ? -0.3 : 0.35) * r);
      canvas.drawCircle(
        pos,
        r * 0.26 * (0.5 + 0.5 * depth),
        Paint()..color = (k == 0 ? scene.theme.primary : _Scene.panel).withValues(alpha: 0.85),
      );
    }
    canvas.restore();
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, r * 0.06)
        ..color = AppColors.black.withValues(alpha: 0.25),
    );
  }

  void _aim(Canvas canvas, FreeKickCamera cam) {
    final drag = scene.dragTo;
    final start = cam.project(scene.setup.ball);
    if (start == null) return;
    final ballAt = Offset(start.x, start.y);
    // Prévia: só o começo do voo, em pontos que somem.
    for (var i = 0; i < scene.preview.length; i++) {
      final p = cam.project(scene.preview[i]);
      if (p == null) continue;
      final a = 1 - i / scene.preview.length;
      canvas.drawCircle(
        Offset(p.x, p.y),
        math.max(1.6, 0.05 * p.scale),
        Paint()..color = AppColors.white.withValues(alpha: 0.85 * a),
      );
    }
    if (drag == null) return;
    final color = scene.power < 0.5
        ? Color.lerp(AppColors.success, AppColors.warning, scene.power * 2)!
        : Color.lerp(AppColors.warning, AppColors.danger, (scene.power - 0.5) * 2)!;
    // Elástico até o dedo.
    canvas.drawLine(
      ballAt,
      drag,
      Paint()
        ..color = color.withValues(alpha: 0.9)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(drag, 10, Paint()..color = color.withValues(alpha: 0.35));
    canvas.drawCircle(
      drag,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  void _confetti(Canvas canvas, FreeKickCamera cam) {
    final at = scene.goalAt;
    if (at == null || !scene.targetGoal) return;
    final t = scene.clock - at;
    if (t < 0 || t > 2.2) return;
    final colors = [AppColors.gold, scene.theme.primary, scene.theme.secondary, AppColors.white];
    final rnd = math.Random(11);
    for (var i = 0; i < 90; i++) {
      final vx = (rnd.nextDouble() - 0.5) * 9;
      final vy = 2 + rnd.nextDouble() * 6;
      final x = scene.goalX + vx * t;
      final y = scene.goalY + vy * t - 3.2 * t * t;
      final p = cam.project(Vec3(x, math.max(0.05, y), -0.3 + rnd.nextDouble()));
      if (p == null) continue;
      final size = math.max(2.0, 0.09 * p.scale);
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(t * (4 + i % 5));
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size, height: size * 0.5),
        Paint()..color = colors[i % colors.length].withValues(alpha: (1 - t / 2.2).clamp(0, 1)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant FreeKickPainter oldDelegate) => true;
}
