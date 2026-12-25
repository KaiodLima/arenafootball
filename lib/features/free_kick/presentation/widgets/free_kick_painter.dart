import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_camera.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_keeper.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_math.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// Cores fixas da cena (como as paletas das artes: a cena é uma superfície
/// desenhada, não uma tela do app).
abstract final class _Scene {
  static const line = Color(0xE6FFFFFF);
  static const skin = Color(0xFFC68B59);
  static const hair = Color(0xFF2B1B10);
  static const glove = Color(0xFFF5F5F5);
  static const shadow = Color(0x55000000);
  static const ballShade = Color(0xFFBFC7CF);
  static const panel = Color(0xFF1B1B1B);

  /// Azul elétrico do poder "Sem barreira".
  static const power = AppColors.freeKickPower;
}

/// Visual de cada cenário (céu, arquibancada, gramado e refletores).
class _VenueLook {
  final List<Color> sky;
  final Color stands;
  final Color grassFar;
  final Color grassDark;
  final Color grassLight;

  /// Força do brilho dos refletores (alfa do centro); 0 = sem refletores.
  final double lights;

  /// Cor das linhas do campo.
  final Color lineColor;

  /// Alfa das listras claras do gramado (0 = sem listras).
  final double stripes;

  /// Estádio com arquibancada; falso = várzea (muro, casas e alambrado).
  final bool stadium;

  const _VenueLook({
    required this.sky,
    required this.stands,
    required this.grassFar,
    required this.grassDark,
    required this.grassLight,
    required this.lights,
    this.lineColor = _Scene.line,
    this.stripes = 0.7,
    this.stadium = true,
  });

  static const sunset = _VenueLook(
    sky: [Color(0xFF2B3A67), Color(0xFFB5577A), Color(0xFFF29E4C)],
    stands: Color(0xFF2A1E2E),
    grassFar: Color(0xFF3B7A2A),
    grassDark: Color(0xFF3E8E2F),
    grassLight: Color(0xFF5BAE3E),
    lights: 0.1,
  );

  static const night = _VenueLook(
    sky: [Color(0xFF0B1E3A), Color(0xFF1E4C7A)],
    stands: Color(0xFF0E1A2B),
    grassFar: Color(0xFF256B2A),
    grassDark: Color(0xFF2E7D32),
    grassLight: Color(0xFF43A047),
    lights: 0.28,
  );

  static const rain = _VenueLook(
    sky: [Color(0xFF22282E), Color(0xFF4A545C)],
    stands: Color(0xFF161B21),
    grassFar: Color(0xFF1C5222),
    grassDark: Color(0xFF225F28),
    grassLight: Color(0xFF2E7A35),
    lights: 0.22,
  );

  static const finale = _VenueLook(
    sky: [Color(0xFF120A2E), Color(0xFF3A1F6B)],
    stands: Color(0xFF140E26),
    grassFar: Color(0xFF256B2A),
    grassDark: Color(0xFF2E7D32),
    grassLight: Color(0xFF43A047),
    lights: 0.4,
  );

  /// Terrão de várzea num dia claro: terra batida, linhas de cal.
  static const dirt = _VenueLook(
    sky: [Color(0xFF4F9AD6), Color(0xFFBFE3F7)],
    stands: Color(0xFF6E5A45),
    grassFar: Color(0xFFA9774A),
    grassDark: Color(0xFF94633A),
    grassLight: Color(0xFFB98A5C),
    lights: 0,
    lineColor: Color(0xB3F3E9D6),
    stripes: 0,
    stadium: false,
  );

  /// Terrão com lama: céu nublado claro, terra escura e úmida.
  static const dirtMud = _VenueLook(
    sky: [Color(0xFF8A97A3), Color(0xFFD2D8DC)],
    stands: Color(0xFF5E4C3A),
    grassFar: Color(0xFF8A6440),
    grassDark: Color(0xFF6F4E30),
    grassLight: Color(0xFF9A7350),
    lights: 0,
    lineColor: Color(0x99E6D8BE),
    stripes: 0,
    stadium: false,
  );

  /// Terrão com chuva: céu chumbo, terra encharcada escura e brilhante.
  static const dirtRain = _VenueLook(
    sky: [Color(0xFF2C3238), Color(0xFF5B656D)],
    stands: Color(0xFF3E3328),
    grassFar: Color(0xFF6A4D33),
    grassDark: Color(0xFF523B27),
    grassLight: Color(0xFF7A5A3D),
    lights: 0,
    lineColor: Color(0x8CDCCFB8),
    stripes: 0,
    stadium: false,
  );

  /// Gramado encharcado com lama, céu fechado.
  static const mud = _VenueLook(
    sky: [Color(0xFF2E3236), Color(0xFF66696A)],
    stands: Color(0xFF181A1C),
    grassFar: Color(0xFF2C4A22),
    grassDark: Color(0xFF33572A),
    grassLight: Color(0xFF406B33),
    lights: 0.2,
    lineColor: Color(0x99D9C9A8),
    stripes: 0.45,
  );

  /// Campo coberto de neve, linhas azuis.
  static const snow = _VenueLook(
    sky: [Color(0xFF7D8996), Color(0xFFD3DBE2)],
    stands: Color(0xFF1D2834),
    grassFar: Color(0xFFD5DEE6),
    grassDark: Color(0xFFC3CED8),
    grassLight: Color(0xFFEEF3F7),
    lights: 0.18,
    lineColor: Color(0xE62F6FD6),
    stripes: 0.55,
  );

  static _VenueLook of(FreeKickVenue venue) => switch (venue) {
        FreeKickVenue.sunset => sunset,
        FreeKickVenue.night => night,
        FreeKickVenue.rain => rain,
        FreeKickVenue.dirt => dirt,
        FreeKickVenue.dirtMud => dirtMud,
        FreeKickVenue.dirtRain => dirtRain,
        FreeKickVenue.mud => mud,
        FreeKickVenue.snow => snow,
        FreeKickVenue.finale => finale,
      };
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

  /// Mirando uma falta rasteira (dedo à frente da bola): seta, não elástico.
  bool low = false;

  /// Relógio da tela (pulso do alvo, confete, rede).
  double clock = 0;

  /// Gol: quando foi (relógio), onde cruzou e se foi no alvo.
  double? goalAt;
  double goalX = 0;
  double goalY = 0;
  bool targetGoal = false;

  /// Esconde o alvo (depois de decidida a cobrança sem acertar).
  bool showTarget = true;

  /// Coração dentro do alvo (gol no alvo = uma vida inteira).
  bool heart = false;

  /// O coração já saiu voando para as vidas (o alvo fica sem ele).
  bool heartTaken = false;

  /// Raio do poder "Sem barreira" dentro do alvo / já ganho (sai do alvo).
  bool powerUp = false;
  bool powerUpTaken = false;

  /// Barreira saindo (o poder usado): onde estavam os jogadores e quando
  /// começou (relógio).
  List<Vec3> wallFade = const [];
  double? wallFadeAt;

  /// Câmera própria (replay); nula = a de sempre.
  FreeKickCamera? cameraOverride;

  /// Cenário fixo (a chamada da tela inicial e do card); nulo = o da fase.
  final FreeKickVenue? venue;

  FreeKickScene({required this.setup, required this.theme, this.venue}) : ball = setup.ball;

  void reset(FreeKickSetup next) {
    setup = next;
    ball = next.ball;
    rotation = 0;
    trail = const [];
    keeper = null;
    flightTime = 0;
    preview = const [];
    dragTo = null;
    low = false;
    power = 0;
    goalAt = null;
    targetGoal = false;
    showTarget = true;
    heart = false;
    heartTaken = false;
    powerUp = false;
    powerUpTaken = false;
    wallFade = const [];
    wallFadeAt = null;
    cameraOverride = null;
  }
}

class FreeKickPainter extends CustomPainter {
  final FreeKickScene scene;

  FreeKickPainter(this.scene, {super.repaint});

  /// Ponto da borda de cima da arquibancada onde o sol do fim de tarde se põe.
  static const _sunEdge = Vec3(14, 16, -26);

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

  FreeKickVenue get _venue => scene.venue ?? FreeKickVenue.forLevel(scene.setup.level);
  _VenueLook get _look => _VenueLook.of(_venue);

  @override
  void paint(Canvas canvas, Size size) {
    final cam = scene.cameraOverride ?? cameraFor(scene, size);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _sky(canvas, size, cam);
    _look.stadium ? _stands(canvas, size, cam) : _varzea(canvas, size, cam);
    if (_venue == FreeKickVenue.finale) _fireworks(canvas, size);
    _grass(canvas, size, cam);
    _lines(canvas, cam);
    if (_venue == FreeKickVenue.dirt) _kickDust(canvas, cam);
    if (_venue == FreeKickVenue.dirtMud || _venue == FreeKickVenue.dirtRain) _kickSplash(canvas, cam);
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
    if (_venue == FreeKickVenue.rain || _venue == FreeKickVenue.dirtRain) _rain(canvas, size);
    if (_venue == FreeKickVenue.snow) _snow(canvas, size);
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
    final look = _look;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: look.sky,
        ).createShader(rect),
    );
    if (_venue == FreeKickVenue.sunset) {
      // Sol se pondo atrás do estádio: no céu, sobre a borda de cima da
      // arquibancada, que é pintada depois e tampa a metade de baixo.
      final edge = _pt(cam, _sunEdge);
      if (edge != null) {
        final radius = size.width * 0.075;
        final c = Offset(edge.dx, edge.dy - radius * 0.3);
        final glow = size.width * 0.55;
        canvas.drawCircle(
          c,
          glow,
          Paint()
            ..shader = RadialGradient(
              colors: [
                const Color(0xFFFFD27A).withValues(alpha: 0.85),
                const Color(0xFFF29E4C).withValues(alpha: 0.35),
                const Color(0xFFF29E4C).withValues(alpha: 0),
              ],
              stops: const [0, 0.3, 1],
            ).createShader(Rect.fromCircle(center: c, radius: glow)),
        );
        canvas.drawCircle(c, radius, Paint()..color = const Color(0xFFFFF1C9));
      }
    }
    final cloud = switch (_venue) {
      FreeKickVenue.dirt => AppColors.white.withValues(alpha: 0.75),
      FreeKickVenue.dirtMud => const Color(0xFFB4BCC3).withValues(alpha: 0.85),
      FreeKickVenue.dirtRain => const Color(0xFF3A4249).withValues(alpha: 0.9),
      _ => null,
    };
    if (cloud != null) {
      // Nuvens da várzea: brancas no dia claro, cinza na lama, chumbo na chuva.
      for (final (x, y, w) in const [(0.16, 0.2, 0.34), (0.68, 0.16, 0.42), (0.95, 0.3, 0.26)]) {
        final c = Offset(size.width * x, size.height * y);
        final paint = Paint()..color = cloud;
        canvas.drawOval(Rect.fromCenter(center: c, width: size.width * w, height: size.width * w * 0.28), paint);
        canvas.drawOval(
          Rect.fromCenter(
              center: c.translate(size.width * w * 0.12, -size.width * w * 0.08),
              width: size.width * w * 0.5,
              height: size.width * w * 0.3),
          paint,
        );
      }
    }
    if (look.lights <= 0) return;
    // Refletores.
    for (final x in [-0.18, 1.18]) {
      final c = Offset(size.width * x.clamp(0.04, 0.96), size.height * 0.05);
      canvas.drawCircle(
        c,
        size.width * 0.35,
        Paint()
          ..shader = RadialGradient(
            colors: [AppColors.white.withValues(alpha: look.lights), AppColors.white.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.35)),
      );
    }
  }

  void _stands(Canvas canvas, Size size, FreeKickCamera cam) {
    const near = -7.0;
    const far = -26.0;
    final path = _poly(cam, const [Vec3(-70, 0, near), Vec3(70, 0, near), Vec3(70, 16, far), Vec3(-70, 16, far)]);
    if (path == null) return;
    final look = _look;
    final finale = _venue == FreeKickVenue.finale;
    canvas.drawPath(path, Paint()..color = look.stands);
    // Torcida: pontos nas cores do time do coração.
    final colors = [
      scene.theme.primary.withValues(alpha: 0.9),
      scene.theme.secondary.withValues(alpha: 0.75),
      scene.theme.primary.withValues(alpha: 0.5),
      AppColors.white.withValues(alpha: 0.35),
      // Na final o estádio está lotado: sem lugares vazios.
      if (!finale) look.stands,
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
        final at = Offset(p.x, p.y - bob * p.scale);
        canvas.drawCircle(at, math.max(0.7, 0.17 * p.scale), Paint()..color = colors[rnd.nextInt(colors.length)]);
        // Final: flashes de câmera piscando na torcida.
        if (finale && (scene.clock * 3 + ((row * 131 + col * 71) % 97) * 0.37) % 4 < 0.08) {
          canvas.drawCircle(at, math.max(1.2, 0.3 * p.scale), Paint()..color = AppColors.white);
        }
      }
    }
    // Sombra da cobertura no alto da arquibancada (no fim de tarde, não: o
    // sol está no céu, logo acima dela).
    if (_venue != FreeKickVenue.sunset) {
      final shade = Rect.fromLTRB(0, 0, size.width, size.height * 0.4);
      canvas.drawRect(
        shade,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [look.sky.first.withValues(alpha: 0.85), look.sky.first.withValues(alpha: 0)],
          ).createShader(shade),
      );
    }
    if (_venue == FreeKickVenue.sunset) {
      // Luz quente do fim de tarde sobre a arquibancada.
      final horizon = _pt(cam, const Vec3(0, 0, -6));
      final warm = Rect.fromLTRB(0, 0, size.width, horizon?.dy ?? size.height * 0.4);
      canvas.drawRect(
        warm,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF29E4C).withValues(alpha: 0.45),
              const Color(0xFFB5577A).withValues(alpha: 0.18),
              const Color(0xFFF29E4C).withValues(alpha: 0.12),
            ],
          ).createShader(warm),
      );
      // Contraluz na borda de cima, logo abaixo do sol (que fica no céu).
      final edge = _pt(cam, _sunEdge);
      if (edge != null) {
        final rim = Rect.fromCenter(center: edge, width: size.width * 1.1, height: size.height * 0.2);
        canvas.drawOval(
          rim,
          Paint()
            ..shader = RadialGradient(
              colors: [const Color(0xFFFFB866).withValues(alpha: 0.4), const Color(0xFFFFB866).withValues(alpha: 0)],
            ).createShader(rim),
        );
      }
    }
    if (_venue == FreeKickVenue.rain || _venue == FreeKickVenue.snow) {
      // Névoa da chuva (ou da neve) sobre a arquibancada.
      final horizon = _pt(cam, const Vec3(0, 0, -6));
      final mist = Rect.fromLTRB(0, 0, size.width, horizon?.dy ?? size.height * 0.4);
      canvas.drawRect(
        mist,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [look.sky.last.withValues(alpha: 0.15), look.sky.last.withValues(alpha: 0.55)],
          ).createShader(mist),
      );
    }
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
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_look.grassFar, _look.grassDark],
        ).createShader(rect),
    );
    // Escurece embaixo (profundidade).
    final vignette = Rect.fromLTRB(0, size.height * 0.6, size.width, size.height);
    final maxZ = scene.setup.ball.z + 8;
    if (_look.stripes > 0) {
      for (var z = -6.0; z < maxZ; z += 5) {
        final stripe = _poly(cam, [Vec3(-70, 0, z), Vec3(70, 0, z), Vec3(70, 0, z + 2.5), Vec3(-70, 0, z + 2.5)]);
        if (stripe != null) canvas.drawPath(stripe, Paint()..color = _look.grassLight.withValues(alpha: _look.stripes));
      }
    }
    switch (_venue) {
      case FreeKickVenue.dirt:
        _dirtGround(canvas, cam, maxZ);
      case FreeKickVenue.dirtMud:
        _dirtGround(canvas, cam, maxZ, wet: true);
        _mudGround(canvas, cam, maxZ, edge: const Color(0xFF3E2A18), mud: const Color(0xFF4A3220));
      case FreeKickVenue.dirtRain:
        _dirtGround(canvas, cam, maxZ, wet: true);
        _rainPuddles(canvas, cam, maxZ);
      case FreeKickVenue.mud:
        _mudGround(canvas, cam, maxZ);
      case FreeKickVenue.snow:
        _snowBanks(canvas, cam);
      default:
        break;
    }
    if (_venue == FreeKickVenue.rain) {
      // Gramado molhado: o brilho dos refletores refletido perto do gol.
      final c = Offset(size.width / 2, top + (size.height - top) * 0.12);
      final shine = Rect.fromCenter(center: c, width: size.width * 1.4, height: (size.height - top) * 0.35);
      canvas.drawOval(
        shine,
        Paint()
          ..shader = RadialGradient(
            colors: [AppColors.white.withValues(alpha: 0.14), AppColors.white.withValues(alpha: 0)],
          ).createShader(shine),
      );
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
      ..color = _look.lineColor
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
    final power = scene.powerUp && !scene.heart;
    canvas.drawCircle(
        c, r, Paint()..color = (power ? _Scene.power : AppColors.gold).withValues(alpha: 0.18 + 0.12 * pulse));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, 0.06 * p.scale)
        ..color = (scene.heart
                ? Color.lerp(AppColors.gold, AppColors.danger, pulse)!
                : (power ? Color.lerp(AppColors.gold, _Scene.power, pulse)! : AppColors.gold))
            .withValues(alpha: 0.75 + 0.25 * pulse),
    );
    if (power) {
      if (scene.powerUpTaken) return;
      // O raio do poder, com contorno branco, pulsando.
      lifeIcon(canvas, c, r * (1.3 + 0.15 * pulse),
          icon: Icons.bolt_rounded, color: _Scene.power, outline: math.max(1.5, 0.035 * p.scale));
      return;
    }
    if (scene.heart && scene.heartTaken) return;
    if (scene.heart) {
      // O mesmo ícone das vidas do placar, com contorno branco, pulsando.
      lifeIcon(canvas, c, r * (1.3 + 0.15 * pulse), outline: math.max(1.5, 0.035 * p.scale));
      return;
    }
    canvas.drawCircle(
      c,
      r * (0.55 + 0.1 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, 0.03 * p.scale)
        ..color = AppColors.gold.withValues(alpha: 0.6),
    );
  }

  /// Ícone de vida (o `Icons.favorite_rounded` das vidas do HUD) centrado em
  /// [c], com a caixa do ícone de [size] px; [outline] > 0 = contorno branco.
  static void lifeIcon(Canvas canvas, Offset c, double size,
      {Color color = AppColors.danger, double outline = 0, IconData icon = Icons.favorite_rounded}) {
    final glyph = String.fromCharCode(icon.codePoint);
    TextPainter painterFor(TextStyle style) => TextPainter(
          text: TextSpan(text: glyph, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
    final base = TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: size, height: 1);
    if (outline > 0) {
      final stroke = painterFor(
        base.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = outline * 2
            ..strokeJoin = StrokeJoin.round
            ..color = AppColors.white,
        ),
      );
      stroke.paint(canvas, c - Offset(stroke.width / 2, stroke.height / 2));
    }
    final fill = painterFor(base.copyWith(color: color));
    fill.paint(canvas, c - Offset(fill.width / 2, fill.height / 2));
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
    final replay = scene.cameraOverride != null;
    final ballDepth = (scene.ball - cam.eye).dot(cam.forward);
    for (final base in players) {
      final depth = (base - cam.eye).dot(cam.forward);
      // No replay: transparente enquanto a bola está atrás dele e some aos
      // poucos perto da lente (não tampa o lance). No jogo, só o corte.
      final alpha = replay ? replayWallAlpha(depth: depth, ballBehind: ballDepth > depth) : 1.0;
      if (depth < minWallDepth || alpha <= 0) continue;
      final feet = Vec3(base.x, lift, base.z);
      if (alpha < 1) canvas.saveLayer(null, Paint()..color = AppColors.white.withValues(alpha: alpha));
      _person(
        canvas,
        cam,
        feet: feet,
        head: feet + const Vec3(0, 1.82, 0),
        jersey: scene.theme.wall,
        shorts: scene.theme.wallShorts,
      );
      if (alpha < 1) canvas.restore();
    }
    _wallLeaving(canvas, cam);
  }

  /// Opacidade do jogador da barreira no replay.
  static const double replayWallGhost = 0.35;

  /// Distância (m) além do [minWallDepth] em que o jogador começa a sumir.
  static const double replayWallFade = 3.0;

  /// Opacidade de um jogador da barreira no replay, a [depth] m da lente:
  /// [replayWallGhost] com a bola atrás dele ([ballBehind]) e sumindo aos
  /// poucos de [minWallDepth] + [replayWallFade] até [minWallDepth].
  @visibleForTesting
  static double replayWallAlpha({required double depth, required bool ballBehind}) {
    final fade = ((depth - minWallDepth) / replayWallFade).clamp(0.0, 1.0);
    return (ballBehind ? replayWallGhost : 1.0) * fade;
  }

  /// Duração da saída da barreira (o poder usado).
  static const double wallFadeDuration = 0.5;

  /// Barreira saindo: os jogadores encolhem para o chão e somem.
  void _wallLeaving(Canvas canvas, FreeKickCamera cam) {
    final at = scene.wallFadeAt;
    if (at == null || scene.wallFade.isEmpty) return;
    final k = (scene.clock - at) / wallFadeDuration;
    if (k < 0 || k >= 1) return;
    final alpha = (1 - k) * (1 - k);
    canvas.saveLayer(null, Paint()..color = AppColors.white.withValues(alpha: alpha));
    final replay = scene.cameraOverride != null;
    for (final base in scene.wallFade) {
      final depth = (base - cam.eye).dot(cam.forward);
      if (depth < minWallDepth) continue;
      if (replay && replayWallAlpha(depth: depth, ballBehind: false) <= 0) continue;
      _person(
        canvas,
        cam,
        feet: base,
        head: base + Vec3(0, 1.82 * (1 - 0.7 * k), 0),
        jersey: scene.theme.wall,
        shorts: scene.theme.wallShorts,
      );
    }
    canvas.restore();
    // Brilho azul no chão onde estava a barreira.
    final mid = scene.wallFade[scene.wallFade.length ~/ 2];
    final g = cam.project(mid);
    if (g != null) {
      final w = 2.6 * g.scale;
      final rect = Rect.fromCenter(center: Offset(g.x, g.y), width: w, height: w * 0.25);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [_Scene.power.withValues(alpha: 0.55 * (1 - k)), _Scene.power.withValues(alpha: 0)],
          ).createShader(rect),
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
    if (scene.low) {
      _lowArrow(canvas, ballAt, drag, color);
      return;
    }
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

  /// Rasteira: seta da bola até o dedo (a bola vai para lá, rente à grama).
  void _lowArrow(Canvas canvas, Offset from, Offset to, Color color) {
    final d = to - from;
    final length = d.distance;
    if (length < 1) return;
    final dir = d / length;
    final normal = Offset(-dir.dy, dir.dx);
    final head = math.min(22.0, length * 0.45);
    final neck = to - dir * head;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    // Traços que lembram a bola rolando.
    const dashes = 6;
    for (var i = 0; i < dashes; i++) {
      final a = from + (neck - from) * (i / dashes);
      final b = from + (neck - from) * ((i + 0.6) / dashes);
      canvas.drawLine(a, b, paint);
    }
    final arrow = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(neck.dx + normal.dx * head * 0.6, neck.dy + normal.dy * head * 0.6)
      ..lineTo(neck.dx - normal.dx * head * 0.6, neck.dy - normal.dy * head * 0.6)
      ..close();
    canvas.drawPath(arrow, Paint()..color = color);
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.white.withValues(alpha: 0.8),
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
      final alpha = (1 - t / 2.2).clamp(0.0, 1.0);
      if (scene.heart && i % 3 == 0) {
        // Vida de volta: corações no meio do confete.
        lifeIcon(canvas, Offset.zero, size * 1.9, color: AppColors.danger.withValues(alpha: alpha));
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: size, height: size * 0.5),
          Paint()..color = colors[i % colors.length].withValues(alpha: alpha),
        );
      }
      canvas.restore();
    }
  }

  /// Chuva: riscos finos na diagonal, por cima de tudo (posições fixas pela
  /// semente, andando com o relógio).
  /// Mancha no chão: elipse de raios [rx] × [rz] metros em volta de ([x], [z]).
  Path? _groundBlob(FreeKickCamera cam, double x, double z, double rx, double rz) {
    const n = 14;
    return _poly(cam, [
      for (var i = 0; i < n; i++)
        Vec3(x + rx * math.cos(i * 2 * math.pi / n), 0, z + rz * math.sin(i * 2 * math.pi / n)),
    ]);
  }

  /// Várzea: chão de terra ao fundo, casas, muro nas cores do time, a torcida
  /// em pé e o alambrado.
  void _varzea(Canvas canvas, Size size, FreeKickCamera cam) {
    final ground = _poly(cam, const [Vec3(-80, 0, -6), Vec3(80, 0, -6), Vec3(80, 0, -40), Vec3(-80, 0, -40)]);
    if (ground != null) canvas.drawPath(ground, Paint()..color = const Color(0xFF8A6A4A));
    // Casas ao fundo.
    const walls = [Color(0xFFE8D7B9), Color(0xFFF2B880), Color(0xFF9CC7D9), Color(0xFFD98C7A), Color(0xFFC9D99C)];
    final rnd = math.Random(7);
    const houseZ = -30.0;
    var x = -70.0;
    while (x < 70) {
      final w = 5 + rnd.nextDouble() * 5;
      final h = 3 + rnd.nextDouble() * 4;
      final color = walls[rnd.nextInt(walls.length)];
      final body = _poly(cam, [Vec3(x, 0, houseZ), Vec3(x + w, 0, houseZ), Vec3(x + w, h, houseZ), Vec3(x, h, houseZ)]);
      if (body != null) canvas.drawPath(body, Paint()..color = color);
      final roof = _poly(cam, [
        Vec3(x - 0.4, h, houseZ),
        Vec3(x + w + 0.4, h, houseZ),
        Vec3(x + w / 2, h + 1.6 + rnd.nextDouble(), houseZ),
      ]);
      if (roof != null) canvas.drawPath(roof, Paint()..color = const Color(0xFFA9472F));
      for (var wx = x + 1; wx < x + w - 1.2; wx += 2.2) {
        final win = _poly(cam, [
          Vec3(wx, h * 0.45, houseZ),
          Vec3(wx + 0.9, h * 0.45, houseZ),
          Vec3(wx + 0.9, h * 0.45 + 0.9, houseZ),
          Vec3(wx, h * 0.45 + 0.9, houseZ),
        ]);
        if (win != null) canvas.drawPath(win, Paint()..color = const Color(0xFF3B4B5A));
      }
      x += w + 0.6 + rnd.nextDouble() * 1.5;
    }
    if (_venue == FreeKickVenue.dirtRain) {
      // Névoa da chuva sobre as casas.
      final horizon = _pt(cam, const Vec3(0, 0, -9));
      final mist = Rect.fromLTRB(0, 0, size.width, horizon?.dy ?? size.height * 0.4);
      canvas.drawRect(
        mist,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_look.sky.last.withValues(alpha: 0.1), _look.sky.last.withValues(alpha: 0.5)],
          ).createShader(mist),
      );
    }
    // Muro pintado nas cores do time.
    const wallZ = -9.0;
    final wall =
        _poly(cam, const [Vec3(-70, 0, wallZ), Vec3(70, 0, wallZ), Vec3(70, 2.4, wallZ), Vec3(-70, 2.4, wallZ)]);
    if (wall != null) canvas.drawPath(wall, Paint()..color = scene.theme.primary);
    final band =
        _poly(cam, const [Vec3(-70, 1.7, wallZ), Vec3(70, 1.7, wallZ), Vec3(70, 2.0, wallZ), Vec3(-70, 2.0, wallZ)]);
    if (band != null) canvas.drawPath(band, Paint()..color = scene.theme.secondary);
    // Torcida em pé na frente do muro.
    final colors = [scene.theme.primary, scene.theme.secondary, AppColors.white, const Color(0xFF263238)];
    const skins = [_Scene.skin, Color(0xFF8D5A3B), Color(0xFFE0B48A)];
    final fans = math.Random(11);
    for (var fx = -34.0; fx < 34; fx += 0.7 + fans.nextDouble() * 1.6) {
      final z = -7.6 - fans.nextDouble() * 0.8;
      final h = 1.55 + fans.nextDouble() * 0.3;
      final jump = scene.goalAt != null ? (math.sin(scene.clock * 9 + fx) * 0.5 + 0.5) * 0.25 : 0.0;
      final feet = cam.project(Vec3(fx, jump, z));
      final head = cam.project(Vec3(fx, h + jump, z));
      if (feet == null || head == null) continue;
      final w = 0.5 * feet.scale;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(feet.x - w / 2, head.y + 0.15 * head.scale, feet.x + w / 2, feet.y),
          Radius.circular(w * 0.3),
        ),
        Paint()..color = colors[fans.nextInt(colors.length)],
      );
      canvas.drawCircle(
          Offset(head.x, head.y), math.max(0.8, 0.13 * head.scale), Paint()..color = skins[fans.nextInt(skins.length)]);
    }
    // Alambrado: postes, travessa e a tela em losango.
    const fenceZ = -6.6;
    const fenceH = 3.2;
    final mesh = Paint()
      ..color = const Color(0xFFCFD8DC).withValues(alpha: 0.35)
      ..strokeWidth = 0.7;
    for (var mx = -50.0; mx < 50; mx += 0.6) {
      _segment(canvas, cam, Vec3(mx, 0, fenceZ), Vec3(mx + fenceH, fenceH, fenceZ), mesh);
      _segment(canvas, cam, Vec3(mx + fenceH, 0, fenceZ), Vec3(mx, fenceH, fenceZ), mesh);
    }
    final post = Paint()
      ..color = const Color(0xFF90A4AE)
      ..strokeWidth = 2;
    for (var px = -48.0; px <= 48; px += 4) {
      _segment(canvas, cam, Vec3(px, 0, fenceZ), Vec3(px, fenceH, fenceZ), post);
    }
    _segment(canvas, cam, const Vec3(-50, fenceH, fenceZ), const Vec3(50, fenceH, fenceZ), post);
  }

  /// Terra batida: manchas mais claras e escuras e pedrinhas.
  /// Com [wet], terra molhada: manchas e pedrinhas mais escuras.
  void _dirtGround(Canvas canvas, FreeKickCamera cam, double maxZ, {bool wet = false}) {
    final rnd = math.Random(19);
    final lightSpot = wet ? const Color(0xFF8E6A47) : const Color(0xFFC49A6C);
    final darkSpot = wet ? const Color(0xFF4E3521) : const Color(0xFF7E5531);
    for (var i = 0; i < 26; i++) {
      final blob = _groundBlob(cam, -30 + rnd.nextDouble() * 60, -5 + rnd.nextDouble() * (maxZ - 1),
          1 + rnd.nextDouble() * 3, 0.6 + rnd.nextDouble() * 2);
      final light = rnd.nextBool();
      if (blob != null) {
        canvas.drawPath(
          blob,
          Paint()..color = (light ? lightSpot : darkSpot).withValues(alpha: 0.45),
        );
      }
    }
    // A área gasta na frente do gol, mais clara.
    final worn = _groundBlob(cam, 0, 3, 6, 3);
    if (worn != null) {
      canvas.drawPath(
          worn, Paint()..color = (wet ? const Color(0xFF9A7552) : const Color(0xFFC9A57B)).withValues(alpha: 0.4));
    }
    final stone = Paint()..color = (wet ? const Color(0xFF3A2818) : const Color(0xFF5E4630)).withValues(alpha: 0.7);
    for (var i = 0; i < 320; i++) {
      final p = cam.project(Vec3(-30 + rnd.nextDouble() * 60, 0, -5 + rnd.nextDouble() * (maxZ + 5)));
      if (p == null) continue;
      canvas.drawCircle(Offset(p.x, p.y), math.max(0.6, 0.03 * p.scale), stone);
    }
  }

  /// Poeira do chute no terrão (no primeiro meio segundo do voo).
  void _kickDust(Canvas canvas, FreeKickCamera cam) {
    final t = scene.flightTime;
    if (t <= 0 || t > 0.7 || scene.cameraOverride != null) return;
    final k = t / 0.7;
    final spot = scene.setup.ball;
    final rnd = math.Random(5);
    for (var i = 0; i < 9; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = 0.2 + k * (0.4 + rnd.nextDouble() * 0.5);
      final p = cam.project(Vec3(spot.x + math.cos(a) * d, 0.1 + k * 0.4 * rnd.nextDouble(), spot.z + math.sin(a) * d));
      if (p == null) continue;
      canvas.drawCircle(
        Offset(p.x, p.y),
        math.max(1.5, (0.12 + 0.25 * k) * p.scale),
        Paint()..color = const Color(0xFFD8BE96).withValues(alpha: 0.5 * (1 - k)),
      );
    }
  }

  /// Lama: manchas marrons na área, na marca da falta e em volta da bola, e
  /// poças com o reflexo do céu.
  /// [edge] e [mud]: cores da borda e do miolo das manchas (no terrão, mais
  /// marrons).
  void _mudGround(
    Canvas canvas,
    FreeKickCamera cam,
    double maxZ, {
    Color edge = const Color(0xFF4A3A22),
    Color mud = const Color(0xFF5A4127),
  }) {
    final ball = scene.setup.ball;
    final rnd = math.Random(29);
    final blobs = <(double, double, double, double)>[
      (0, 2.5, 5.5, 2.4),
      (0, 11, 1.6, 1.0),
      (ball.x * 0.9, ball.z - 2, 1.1, 0.7),
      for (var i = 0; i < 14; i++)
        (
          -22 + rnd.nextDouble() * 44,
          rnd.nextDouble() * (maxZ - 9),
          0.8 + rnd.nextDouble() * 2.6,
          0.5 + rnd.nextDouble() * 1.6
        ),
    ];
    for (final (x, z, rx, rz) in blobs) {
      final outer = _groundBlob(cam, x, z, rx * 1.15, rz * 1.15);
      if (outer != null) canvas.drawPath(outer, Paint()..color = edge.withValues(alpha: 0.45));
      final inner = _groundBlob(cam, x, z, rx, rz);
      if (inner != null) canvas.drawPath(inner, Paint()..color = mud.withValues(alpha: 0.9));
    }
    for (var i = 0; i < 5; i++) {
      final x = -16 + rnd.nextDouble() * 32;
      final z = 1 + rnd.nextDouble() * (maxZ - 4);
      final rx = 0.7 + rnd.nextDouble() * 1.4;
      final rz = 0.4 + rnd.nextDouble() * 0.8;
      final pool = _groundBlob(cam, x, z, rx, rz);
      if (pool != null) canvas.drawPath(pool, Paint()..color = const Color(0xFF5D6870).withValues(alpha: 0.9));
      final shine = _groundBlob(cam, x - rx * 0.25, z - rz * 0.2, rx * 0.45, rz * 0.3);
      if (shine != null) canvas.drawPath(shine, Paint()..color = AppColors.white.withValues(alpha: 0.28));
    }
  }

  /// Terrão com chuva: poças grandes com o reflexo do céu e anéis de gota que
  /// abrem e somem pelo relógio.
  void _rainPuddles(Canvas canvas, FreeKickCamera cam, double maxZ) {
    final ball = scene.setup.ball;
    final rnd = math.Random(41);
    final pools = <(double, double, double, double)>[
      (0, 2.8, 5, 2),
      (ball.x * 0.85, ball.z - 2.4, 1.2, 0.6),
      for (var i = 0; i < 9; i++)
        (
          -20 + rnd.nextDouble() * 40,
          rnd.nextDouble() * (maxZ - 9),
          0.9 + rnd.nextDouble() * 2.2,
          0.5 + rnd.nextDouble() * 1.2
        ),
    ];
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final (i, (x, z, rx, rz)) in pools.indexed) {
      final pool = _groundBlob(cam, x, z, rx, rz);
      if (pool != null) canvas.drawPath(pool, Paint()..color = const Color(0xFF55616A).withValues(alpha: 0.85));
      final shine = _groundBlob(cam, x - rx * 0.25, z - rz * 0.2, rx * 0.5, rz * 0.3);
      if (shine != null) canvas.drawPath(shine, Paint()..color = AppColors.white.withValues(alpha: 0.18));
      // Duas gotas por poça, defasadas, cada anel cresce em 0,8 s.
      for (var d = 0; d < 2; d++) {
        final k = (scene.clock / 0.8 + i * 0.37 + d * 0.5) % 1.0;
        final ox = math.sin(i * 3.1 + d * 1.7) * rx * 0.5;
        final oz = math.cos(i * 2.3 + d * 2.9) * rz * 0.4;
        final drop = _groundBlob(cam, x + ox, z + oz, 0.05 + k * 0.4, 0.03 + k * 0.25);
        if (drop == null) continue;
        ring.color = AppColors.white.withValues(alpha: 0.4 * (1 - k));
        canvas.drawPath(drop, ring);
      }
    }
  }

  /// Respingos do chute no terrão molhado (lama ou água), no primeiro meio
  /// segundo do voo.
  void _kickSplash(Canvas canvas, FreeKickCamera cam) {
    final t = scene.flightTime;
    if (t <= 0 || t > 0.6 || scene.cameraOverride != null) return;
    final k = t / 0.6;
    final spot = scene.setup.ball;
    final color = _venue == FreeKickVenue.dirtRain ? const Color(0xFFB7C3CC) : const Color(0xFF4A3220);
    final rnd = math.Random(9);
    for (var i = 0; i < 12; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = 0.15 + k * (0.3 + rnd.nextDouble() * 0.5);
      // Sobe e cai numa parábola.
      final h = 4 * k * (1 - k) * (0.2 + rnd.nextDouble() * 0.35);
      final p = cam.project(Vec3(spot.x + math.cos(a) * d, h, spot.z + math.sin(a) * d));
      if (p == null) continue;
      canvas.drawCircle(
        Offset(p.x, p.y),
        math.max(1.2, 0.05 * p.scale),
        Paint()..color = color.withValues(alpha: 0.85 * (1 - k * 0.6)),
      );
    }
  }

  /// Montes de neve na frente das placas e nas laterais.
  void _snowBanks(Canvas canvas, FreeKickCamera cam) {
    final paint = Paint()..color = const Color(0xFFF7FAFC);
    final shade = Paint()..color = const Color(0xFFB8C6D3);
    final rnd = math.Random(37);
    for (var x = -40.0; x < 40; x += 2.4) {
      final h = 0.35 + rnd.nextDouble() * 0.35;
      final bump = _poly(cam, [
        for (var i = 0; i <= 8; i++) Vec3(x + 3 * i / 8, h * math.sin(math.pi * i / 8), -5.7),
      ]);
      if (bump != null) {
        canvas.drawPath(bump, shade);
        canvas.drawPath(bump.shift(const Offset(0, -1)), paint);
      }
    }
    for (final side in [-1.0, 1.0]) {
      final bank = _groundBlob(cam, side * 30, 10, 4, 14);
      if (bank != null) canvas.drawPath(bank, Paint()..color = AppColors.white.withValues(alpha: 0.6));
    }
  }

  /// Flocos de neve caindo, balançando de lado.
  void _snow(Canvas canvas, Size size) {
    final rnd = math.Random(31);
    for (var i = 0; i < 120; i++) {
      final x0 = rnd.nextDouble();
      final y0 = rnd.nextDouble();
      final speed = 0.12 + rnd.nextDouble() * 0.12;
      final r = 1 + rnd.nextDouble() * 2.2;
      final t = (y0 + scene.clock * speed) % 1.0;
      final sway = math.sin(scene.clock * 1.5 + i) * 0.015;
      final at = Offset(((x0 + sway) % 1.0) * size.width, -r + t * (size.height + r * 2));
      canvas.drawCircle(at, r, Paint()..color = AppColors.white.withValues(alpha: 0.55 + rnd.nextDouble() * 0.35));
    }
  }

  void _rain(Canvas canvas, Size size) {
    final rnd = math.Random(23);
    final paint = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final length = size.height * 0.035;
    for (var i = 0; i < 140; i++) {
      final x0 = rnd.nextDouble();
      final y0 = rnd.nextDouble();
      final speed = 0.9 + rnd.nextDouble() * 0.6;
      final alpha = 0.18 + rnd.nextDouble() * 0.22;
      final t = (y0 + scene.clock * speed) % 1.0;
      final y = -length + t * (size.height + length);
      final x = ((x0 + t * 0.12) % 1.0) * size.width;
      paint.color = const Color(0xFFD6E4F0).withValues(alpha: alpha);
      canvas.drawLine(Offset(x, y), Offset(x - length * 0.25, y - length), paint);
    }
  }

  /// Fogos da final: três estouros que se revezam no alto da tela.
  void _fireworks(Canvas canvas, Size size) {
    const period = 2.4;
    const life = 1.4;
    const bursts = [(0.0, 0.22, 0.2), (0.8, 0.76, 0.24), (1.6, 0.5, 0.17)];
    final colors = [AppColors.gold, scene.theme.primary, AppColors.white, scene.theme.secondary];
    for (var b = 0; b < bursts.length; b++) {
      final (offset, fx, fy) = bursts[b];
      final age = (scene.clock + offset) % period;
      if (age > life) continue;
      final round = ((scene.clock + offset) / period).floor();
      final rnd = math.Random(b * 1000 + round);
      final c =
          Offset(size.width * (fx + (rnd.nextDouble() - 0.5) * 0.12), size.height * (fy + rnd.nextDouble() * 0.08));
      final grow = 1 - math.pow(1 - age / life, 3).toDouble();
      final radius = size.width * 0.16 * grow;
      final alpha = (1 - age / life).clamp(0.0, 1.0);
      final color = colors[(b + round) % colors.length];
      final paint = Paint()
        ..strokeWidth = math.max(1.2, size.width * 0.004)
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 18; i++) {
        final a = i / 18 * 2 * math.pi;
        final dir = Offset(math.cos(a), math.sin(a));
        final tip = c + dir * radius + Offset(0, size.height * 0.03 * grow * grow);
        final tail = c + dir * radius * 0.7 + Offset(0, size.height * 0.02 * grow * grow);
        paint.color = color.withValues(alpha: alpha * 0.6);
        canvas.drawLine(tail, tip, paint);
        canvas.drawCircle(tip, math.max(1.8, size.width * 0.007), Paint()..color = color.withValues(alpha: alpha));
      }
    }
  }

  @override
  bool shouldRepaint(covariant FreeKickPainter oldDelegate) => true;
}
