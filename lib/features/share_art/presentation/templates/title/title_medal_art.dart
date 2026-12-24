import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_parts.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Medalha": fundo escuro com raios; a fita nas cores do time descendo até
/// o medalhão de aro de metal (ouro, prata no vice) com o atleta (recorte
/// sobre a cor do time, ou a foto); o selo do título, o nome em Anton, a
/// competição com a logo, o time e os números.
class TitleMedalArt extends StatelessWidget {
  final TitleArtArgs args;

  const TitleMedalArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final ground = Color.lerp(args.ground, AppColors.black, 0.35)!;
    final center = args.wide ? const Alignment(-0.52, 0.1) : Alignment(0, args.story ? -0.3 : -0.25);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: 1,
              colors: [Color.lerp(ground, args.metal, 0.28)!, ground, Color.lerp(ground, AppColors.black, 0.5)!],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
        TitleRays(color: args.metal.withValues(alpha: 0.1), center: center, count: 24),
        const ArtGrain(opacity: 0.06),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// Fita em V nas cores do time, do alto até o topo do medalhão.
class _Ribbon extends StatelessWidget {
  final TitleArtArgs args;

  /// Centro do topo do medalhão (onde a fita termina) e a largura de cada lado.
  final Offset anchor;
  final double strap;

  const _Ribbon(this.args, {required this.anchor, required this.strap});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          painter: _RibbonPainter(
            anchor: anchor,
            strap: strap,
            main: args.teamColor,
            stripe: args.teamSecond,
          ),
        ),
      );
}

class _RibbonPainter extends CustomPainter {
  final Offset anchor;
  final double strap;
  final Color main;
  final Color stripe;

  const _RibbonPainter({required this.anchor, required this.strap, required this.main, required this.stripe});

  @override
  void paint(Canvas canvas, Size size) {
    // Cada lado: um paralelogramo do alto (afastado) até o medalhão (junto).
    void side(double sign) {
      final topX = anchor.dx + sign * strap * 1.4;
      final bottomX = anchor.dx + sign * strap * 0.15;
      Path band(double from, double to) => Path()
        ..moveTo(topX - strap / 2 + strap * from, -2)
        ..lineTo(topX - strap / 2 + strap * to, -2)
        ..lineTo(bottomX - strap / 2 + strap * to, anchor.dy)
        ..lineTo(bottomX - strap / 2 + strap * from, anchor.dy)
        ..close();
      canvas.drawPath(band(0, 1), Paint()..color = main);
      canvas.drawPath(band(0.36, 0.64), Paint()..color = stripe);
      // Sombra da dobra (lado de dentro mais escuro).
      canvas.drawPath(
        band(sign > 0 ? 0 : 0.8, sign > 0 ? 0.2 : 1),
        Paint()..color = AppColors.black.withValues(alpha: 0.22),
      );
    }

    side(-1);
    side(1);
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter old) =>
      old.anchor != anchor || old.strap != strap || old.main != main || old.stripe != stripe;
}

/// Selo do título em metal ("CAMPEÃO").
class _Label extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;

  const _Label(this.args, {required this.scale});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 4 * scale),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [args.metalDark, args.metal, args.metalLight, args.metal, args.metalDark]),
          borderRadius: BorderRadius.circular(4 * scale),
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.5), blurRadius: 10 * scale)],
        ),
        child: Text(
          args.texts.label,
          maxLines: 1,
          style: ArtFonts.displayStyle(20 * scale, const Color(0xFF14171A), spacing: 1.6 * scale, height: 1.15),
        ),
      );
}

class _Tall extends StatelessWidget {
  final TitleArtArgs args;

  const _Tall(this.args);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    final s = args.s;
    const pad = 18.0;
    final medal = (args.square ? h * 0.48 : (args.story ? w * 0.8 : w * 0.6)).toDouble();
    final medalTop = h * (args.story ? 0.2 : (args.square ? 0.1 : 0.12));
    final labelTop = medalTop + medal - 14 * s;
    return Stack(
      children: [
        Positioned.fill(
          child: _Ribbon(args, anchor: Offset(w / 2, medalTop + medal * 0.12), strap: medal * 0.26),
        ),
        Positioned(left: (w - medal) / 2, top: medalTop, child: TitleRingPhoto(args, size: medal, cutout: true)),
        Positioned(left: pad, right: pad, top: labelTop, child: Center(child: _Label(args, scale: s))),
        Positioned(
          left: pad,
          right: pad,
          top: labelTop + 36 * s,
          bottom: args.story ? 40 : 10,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: args.story ? Alignment.center : Alignment.topCenter,
            child: SizedBox(
              width: w - 2 * pad,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TitleName(args, scale: args.story ? s * 1.2 : s),
                  SizedBox(height: 8 * s),
                  TitleSeal(args, scale: s),
                  SizedBox(height: 8 * s),
                  TitleTeamLine(args, scale: s),
                  SizedBox(height: 12 * s),
                  TitleBranding(args, scale: s * 0.95),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Paisagem: o medalhão com a fita à esquerda; o resto à direita.
class _Wide extends StatelessWidget {
  final TitleArtArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    final s = args.s;
    final medal = h * 0.7;
    final cx = w * 0.24;
    final medalTop = h * 0.2;
    final left = w * 0.47;
    return Stack(
      children: [
        Positioned.fill(child: _Ribbon(args, anchor: Offset(cx, medalTop + medal * 0.12), strap: medal * 0.24)),
        Positioned(left: cx - medal / 2, top: medalTop, child: TitleRingPhoto(args, size: medal, cutout: true)),
        Positioned(
          left: left,
          right: 12,
          top: 8,
          bottom: 8,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: w - left - 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label(args, scale: s * 1.1),
                  SizedBox(height: 8 * s),
                  TitleName(args, scale: s * 1.15, alignment: CrossAxisAlignment.start),
                  SizedBox(height: 8 * s),
                  TitleSeal(args, scale: s * 1.1, alignment: CrossAxisAlignment.start),
                  SizedBox(height: 6 * s),
                  TitleTeamLine(args, scale: s * 1.1),
                  SizedBox(height: 10 * s),
                  TitleBranding(args, scale: s * 1.1, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
