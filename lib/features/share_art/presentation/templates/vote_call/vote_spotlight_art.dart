import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

const _stage = Color(0xFF050608);

/// "Holofote": palco escuro com o feixe de luz do alto e os laterais nas
/// cores dos times; no centro, a silhueta com o "?" dourado e os
/// participantes em volta, na órbita; o placar com os escudos no alto,
/// "O CRAQUE É / VOCÊ QUEM ESCOLHE" e o QR.
class VoteSpotlightArt extends StatelessWidget {
  final VoteCallArgs args;

  const VoteSpotlightArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final left = args.teamColors ? artHalfColor(args.theme.home) : args.colors.base;
    final right = args.teamColors ? artHalfColor(args.theme.away) : args.colors.accent2;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Color.lerp(_stage, args.colors.deep, args.teamColors ? 0 : 0.35)!),
        CustomPaint(
          painter: _StagePainter(
            left: left,
            right: right,
            glow: args.colors.accent,
            center: args.wide ? 0.27 : 0.5,
            floor: args.wide ? 0.82 : (args.story ? 0.6 : 0.64),
          ),
        ),
        const ArtGrain(opacity: 0.05),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// O feixe branco do alto, os dois laterais nas cores dos times e a mancha
/// de luz no chão do palco.
class _StagePainter extends CustomPainter {
  final Color left;
  final Color right;
  final Color glow;

  /// Centro do feixe (fração da largura) e a altura do chão (fração da altura).
  final double center;
  final double floor;

  const _StagePainter({
    required this.left,
    required this.right,
    required this.glow,
    required this.center,
    required this.floor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w * center;
    final floorY = h * floor;
    final rect = Offset.zero & size;

    void beam(Offset top, double topHalf, Offset bottom, double bottomHalf, Color color, double alpha) {
      final path = Path()
        ..moveTo(top.dx - topHalf, top.dy)
        ..lineTo(top.dx + topHalf, top.dy)
        ..lineTo(bottom.dx + bottomHalf, bottom.dy)
        ..lineTo(bottom.dx - bottomHalf, bottom.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
          ).createShader(Rect.fromPoints(top, bottom))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.012),
      );
    }

    // Laterais nas cores dos times (dos cantos para o centro).
    beam(Offset(0, -h * 0.02), w * 0.08, Offset(cx - w * 0.06, floorY), w * 0.2, left, 0.55);
    beam(Offset(w, -h * 0.02), w * 0.08, Offset(cx + w * 0.06, floorY), w * 0.2, right, 0.55);
    // O holofote principal.
    beam(Offset(cx, -h * 0.02), w * 0.07, Offset(cx, floorY), w * 0.36, AppColors.white, 0.2);

    // Mancha de luz no chão.
    final spot = Rect.fromCenter(center: Offset(cx, floorY), width: w * 0.8, height: w * 0.16);
    canvas.drawOval(
      spot,
      Paint()
        ..shader = RadialGradient(
          colors: [glow.withValues(alpha: 0.35), glow.withValues(alpha: 0)],
        ).createShader(spot),
    );
    // Vinheta nas bordas.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment((center - 0.5) * 2, -0.2),
          radius: 1.1,
          colors: [AppColors.black.withValues(alpha: 0), AppColors.black.withValues(alpha: 0.55)],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _StagePainter old) =>
      old.left != left || old.right != right || old.glow != glow || old.center != center || old.floor != floor;
}

/// Placar de TV: escudo, sigla, placar na placa dourada, sigla e escudo; a
/// competição e a situação embaixo.
class _ScoreBar extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _ScoreBar({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final accent = args.colors.accent;
    Widget side(ArtSide s) {
      final team = args.team(s);
      final crest = ArtTeamCrest(team: team, size: 34 * scale, color: args.sideColor(s));
      final code = Text(
        team.abbreviation,
        style: ArtFonts.displayStyle(20 * scale, AppColors.white, spacing: 1, height: 1.15),
      );
      final stripe = Container(width: 4 * scale, height: 26 * scale, color: args.sideColor(s));
      final gap = SizedBox(width: 8 * scale);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: s == ArtSide.home ? [crest, gap, stripe, gap, code] : [code, gap, stripe, gap, crest],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 6 * scale),
          decoration: BoxDecoration(
            color: voteCallInk.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(40 * scale),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              side(ArtSide.home),
              SizedBox(width: 10 * scale),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 1 * scale),
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(6 * scale)),
                child: Text(
                  voteCallScore(args.match),
                  style: ArtFonts.displayStyle(22 * scale, artOn(accent), spacing: 0.6, height: 1.2),
                ),
              ),
              SizedBox(width: 10 * scale),
              side(ArtSide.away),
            ],
          ),
        ),
        SizedBox(height: 7 * scale),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 190 * scale),
              child: Text(
                args.texts.championship,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.textStyle(11 * scale, accent, weight: FontWeight.w800, spacing: 1.6),
              ),
            ),
            SizedBox(width: 8 * scale),
            ArtStatusChip(status: args.match.status, scale: scale * 0.9),
          ],
        ),
      ],
    );
  }
}

/// A silhueta com o "?" no centro e os participantes em órbita.
class _Orbit extends StatelessWidget {
  final VoteCallArgs args;
  final bool names;

  const _Orbit({required this.args, this.names = true});

  @override
  Widget build(BuildContext context) {
    final athletes = args.data.athletes;
    final accent = args.colors.accent;
    return LayoutBuilder(builder: (context, box) {
      final m = math.min(box.maxWidth, box.maxHeight);
      final avatar = athletes.isEmpty ? 0.0 : m * (athletes.length > 4 ? 0.19 : 0.22);
      final label = names && athletes.isNotEmpty ? avatar * 0.34 : 0.0;
      final radius = athletes.isEmpty ? 0.0 : m / 2 - avatar / 2 - label;
      final core = athletes.isEmpty ? m * 0.78 : (radius - avatar * 0.62) * 2;
      final c = Offset(box.maxWidth / 2, box.maxHeight / 2);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          // Órbita tracejada.
          if (athletes.isNotEmpty)
            Positioned.fill(
              child: CustomPaint(
                painter: _OrbitPainter(center: c, radius: radius, color: AppColors.white.withValues(alpha: 0.28)),
              ),
            ),
          // O "craque" misterioso: disco com brilho, silhueta e o "?".
          Positioned(
            left: c.dx - core / 2,
            top: c.dy - core / 2,
            width: core,
            height: core,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color.lerp(accent, voteCallInk, 0.55)!, voteCallInk],
                  stops: const [0, 1],
                ),
                border: Border.all(color: accent, width: core * 0.022),
                boxShadow: [
                  BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: core * 0.22),
                  BoxShadow(color: AppColors.black.withValues(alpha: 0.6), blurRadius: core * 0.08),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: -core * 0.12,
                      child:
                          Icon(Icons.person_rounded, size: core * 1.05, color: AppColors.black.withValues(alpha: 0.5)),
                    ),
                    Text(
                      '?',
                      style: ArtFonts.displayStyle(core * 0.62, accent, height: 1.15).copyWith(
                        shadows: [
                          Shadow(color: accent.withValues(alpha: 0.8), blurRadius: core * 0.1),
                          Shadow(color: AppColors.black.withValues(alpha: 0.6), offset: Offset(0, core * 0.02)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (final (i, a) in athletes.indexed)
            () {
              // Do alto, no sentido horário, igualmente espaçados.
              final angle = -math.pi / 2 + (i - (athletes.length - 1) / 2) * _step(athletes.length);
              final p = c + Offset(math.cos(angle), math.sin(angle)) * radius;
              return Positioned(
                left: p.dx - avatar * 0.75,
                top: p.dy - avatar / 2,
                width: avatar * 1.5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VoteCallAvatar(athlete: a, size: avatar, ring: args.sideColor(a.side), accent: accent),
                    if (label > 0)
                      Padding(
                        padding: EdgeInsets.only(top: avatar * 0.06),
                        child: Text(
                          a.shortName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: ArtFonts.textStyle(avatar * 0.19, AppColors.white, weight: FontWeight.w800).copyWith(
                            shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.8), blurRadius: avatar * 0.1)],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }(),
        ],
      );
    });
  }

  /// Ângulo entre os vizinhos: o círculo todo com 5+; com menos, um arco
  /// no alto (2 = os dois lados, 3 = alto e lados).
  static double _step(int n) => switch (n) {
        1 => 0,
        2 => math.pi,
        3 => math.pi * 0.62,
        4 => math.pi * 0.5,
        _ => 2 * math.pi / n,
      };
}

class _OrbitPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color color;

  const _OrbitPainter({required this.center, required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, radius * 0.012);
    const dashes = 72;
    for (var i = 0; i < dashes; i += 2) {
      final a = 2 * math.pi * i / dashes;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), a, 2 * math.pi / dashes, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) => old.center != center || old.radius != radius || old.color != color;
}

/// "O CRAQUE É" + "VOCÊ QUEM ESCOLHE" (2ª linha grande, no destaque).
class _Claim extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;
  final double width;
  final CrossAxisAlignment alignment;

  const _Claim({
    required this.args,
    required this.scale,
    required this.width,
    this.alignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final shadow = [Shadow(color: AppColors.black.withValues(alpha: 0.6), offset: Offset(0, 3 * scale))];
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignment,
        children: [
          Text(
            args.texts.youChooseTop,
            maxLines: 1,
            style: ArtFonts.textStyle(17 * scale, AppColors.white, weight: FontWeight.w800, spacing: 4 * scale),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              args.texts.youChooseBottom,
              maxLines: 1,
              style: ArtFonts.displayStyle(44 * scale, args.colors.accent, spacing: 0.6, height: 1.08)
                  .copyWith(shadows: shadow),
            ),
          ),
        ],
      ),
    );
  }
}

/// "VOTE AGORA" num botão contornado (acima do QR).
class _VoteButton extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _VoteButton({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final accent = args.colors.accent;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18 * scale, vertical: 4 * scale),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(30 * scale),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 14 * scale)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.how_to_vote_rounded, size: 16 * scale, color: artOn(accent)),
            SizedBox(width: 6 * scale),
            Text(args.texts.voteNow, style: ArtFonts.displayStyle(17 * scale, artOn(accent), spacing: 2, height: 1.25)),
          ],
        ),
      ),
    );
  }
}

class _Tall extends StatelessWidget {
  final VoteCallArgs args;

  const _Tall(this.args);

  @override
  Widget build(BuildContext context) {
    final story = args.story;
    final square = args.square;
    final k = story ? 1.15 : (square ? 0.82 : 1.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(18, story ? 56 : (square ? 14 : 20), 18, story ? 42 : (square ? 12 : 16)),
      child: Column(
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: _ScoreBar(args: args, scale: k)),
          SizedBox(height: (story ? 18 : 6) * k),
          Expanded(child: _Orbit(args: args, names: !square)),
          SizedBox(height: (story ? 18 : 6) * k),
          _Claim(args: args, scale: story ? 1.2 : (square ? 0.78 : 1), width: args.size.width - 36),
          SizedBox(height: (story ? 22 : 10) * k),
          if (args.qr == null) ...[
            _VoteButton(args: args, scale: k),
            SizedBox(height: 10 * k),
            VoteCallScan(args: args, qrSize: 64 * k, center: true),
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ArtQrCode(data: args.qr!, size: (story ? 76 : (square ? 50 : 60)).toDouble()),
                SizedBox(width: 12 * k),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _VoteButton(args: args, scale: k),
                      SizedBox(height: 6 * k),
                      Text(
                        args.texts.scan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ArtFonts.textStyle(12 * k, AppColors.white, weight: FontWeight.w800, spacing: 1),
                      ),
                      SizedBox(height: 4 * k),
                      ArtBranding(color: AppColors.white, scale: 0.9 * k, alignment: MainAxisAlignment.start),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Wide extends StatelessWidget {
  final VoteCallArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final columnWidth = args.size.width * 0.46 - 16 * s;
    return Padding(
      padding: EdgeInsets.fromLTRB(10 * s, 10 * s, 16 * s, 12 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _Orbit(args: args, names: false)),
          SizedBox(width: 12 * s),
          SizedBox(
            width: columnWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: _ScoreBar(args: args, scale: 0.72 * s)),
                const Spacer(),
                _Claim(
                  args: args,
                  scale: 0.78 * s,
                  width: columnWidth,
                  alignment: CrossAxisAlignment.start,
                ),
                const Spacer(),
                if (args.qr == null)
                  VoteCallScan(args: args, qrSize: 48 * s)
                else
                  Row(
                    children: [
                      ArtQrCode(data: args.qr!, size: 52 * s),
                      SizedBox(width: 10 * s),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(fit: BoxFit.scaleDown, child: _VoteButton(args: args, scale: 0.72 * s)),
                            SizedBox(height: 4 * s),
                            Text(
                              args.texts.scan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ArtFonts.textStyle(9 * s, AppColors.white, weight: FontWeight.w800, spacing: 1),
                            ),
                            SizedBox(height: 3 * s),
                            ArtBranding(color: AppColors.white, scale: 0.66 * s, alignment: MainAxisAlignment.start),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
