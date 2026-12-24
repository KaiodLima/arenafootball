import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Peças comuns dos modelos da arte do título.

/// Título em Anton com o degradê do metal (ouro/prata) e sombra.
class TitleMetalText extends StatelessWidget {
  final TitleArtArgs args;
  final String text;
  final double size;
  final TextAlign align;

  const TitleMetalText(this.args, this.text, {super.key, required this.size, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final style = ArtFonts.displayStyle(size, AppColors.white, height: 1, spacing: size * 0.02);
    return Stack(
      children: [
        // Sombra (o mesmo texto escuro, deslocado).
        Transform.translate(
          offset: Offset(0, size * 0.06),
          child: Text(
            text,
            textAlign: align,
            maxLines: 1,
            style: style.copyWith(color: AppColors.black.withValues(alpha: 0.45)),
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [args.metalLight, args.metal, args.metalDark],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
          child: Text(text, textAlign: align, maxLines: 1, style: style),
        ),
      ],
    );
  }
}

/// Selo da competição: a logo, o nome e a temporada (craque da partida: só a temporada).
class TitleSeal extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;
  final Color color;
  final CrossAxisAlignment alignment;

  const TitleSeal(this.args,
      {super.key, required this.scale, this.color = AppColors.white, this.alignment = CrossAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final t = args.texts;
    final logos = args.data.championshipLogos;
    final center = alignment == CrossAxisAlignment.center;
    final texts = Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (t.championship.isNotEmpty)
          Text(
            t.championship,
            maxLines: 2,
            textAlign: center ? TextAlign.center : TextAlign.start,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(13 * scale, color, spacing: 1.2 * scale, height: 1.05),
          ),
        Text(
          t.season,
          maxLines: 1,
          style: ArtFonts.textStyle(10 * scale, args.metal, spacing: 2 * scale),
        ),
      ],
    );
    if (logos.isEmpty) return texts;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ArtChampionshipLogos(urls: logos, height: 30 * scale),
        SizedBox(width: 8 * scale),
        Flexible(child: texts),
      ],
    );
  }
}

/// Nome do atleta: o primeiro nome em itálico e o resto grande em Anton.
class TitleName extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;
  final Color color;
  final CrossAxisAlignment alignment;

  const TitleName(this.args,
      {super.key, required this.scale, this.color = AppColors.white, this.alignment = CrossAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    final first = d.firstName.toUpperCase();
    final shadow = [Shadow(color: AppColors.black.withValues(alpha: 0.45), blurRadius: 8 * scale)];
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (first.isNotEmpty)
          Text(
            first,
            maxLines: 1,
            style: ArtFonts.textStyle(16 * scale, color, italic: true, spacing: 1, height: 1).copyWith(shadows: shadow),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            d.highlightName.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.displayStyle(40 * scale, color, spacing: 0.4, height: 1.08).copyWith(shadows: shadow),
          ),
        ),
      ],
    );
  }
}

/// Linha do time: o escudo, o nome e os números do título ("12 GOLS").
class TitleTeamLine extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;
  final Color color;

  const TitleTeamLine(this.args, {super.key, required this.scale, this.color = AppColors.white});

  @override
  Widget build(BuildContext context) {
    final t = args.texts;
    final team = args.data.team;
    final hasTeam = team.name.trim().isNotEmpty;
    if (!hasTeam && t.numbers.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasTeam) ...[
          ArtTeamCrest(team: team, size: 24 * scale, color: args.teamColor),
          SizedBox(width: 6 * scale),
          Flexible(
            child: Text(
              t.team,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ArtFonts.textStyle(13 * scale, color, spacing: 1 * scale),
            ),
          ),
        ],
        if (hasTeam && t.numbers.isNotEmpty) SizedBox(width: 10 * scale),
        if (t.numbers.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 3 * scale),
            decoration: BoxDecoration(color: args.metal, borderRadius: BorderRadius.circular(3 * scale)),
            child: Text(t.numbers,
                style: ArtFonts.displayStyle(12 * scale, const Color(0xFF14171A), spacing: 0.6)),
          ),
      ],
    );
  }
}

/// Marca e QR no pé.
class TitleBranding extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;
  final Color color;
  final MainAxisAlignment alignment;

  const TitleBranding(this.args,
      {super.key, required this.scale, this.color = AppColors.white, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) => ArtBranding(color: color, scale: scale, qrData: args.qr, alignment: alignment);
}

/// Foto do atleta (ou o recorte, nos modelos que usam) num círculo com o aro
/// de metal: anel em degradê, fundo na cor do time.
class TitleRingPhoto extends StatelessWidget {
  final TitleArtArgs args;
  final double size;

  /// Usa o recorte do atleta (sem fundo) sobre a cor do time.
  final bool cutout;

  const TitleRingPhoto(this.args, {super.key, required this.size, this.cutout = false});

  @override
  Widget build(BuildContext context) {
    final ring = size * 0.06;
    final photo = ArtPlayerPhoto(url: args.data.photoUrl, initials: args.data.initials, color: args.teamColor);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [args.metalLight, args.metal, args.metalDark, args.metal, args.metalLight],
        ),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.45), blurRadius: size * 0.08)],
      ),
      child: Container(
        padding: EdgeInsets.all(ring * 0.35),
        decoration: BoxDecoration(shape: BoxShape.circle, color: args.metalDark),
        child: ClipOval(
          child: cutout
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.3),
                      colors: [
                        Color.lerp(args.teamColor, AppColors.white, 0.25)!,
                        args.teamColor,
                        Color.lerp(args.teamColor, AppColors.black, 0.45)!
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(top: size * 0.1),
                    child: ArtPlayerCutout(fallback: photo, floorShadow: false),
                  ),
                )
              : photo,
        ),
      ),
    );
  }
}

/// Raios de luz saindo do [center] (fundo das artes de comemoração).
class TitleRays extends StatelessWidget {
  final Color color;
  final Alignment center;
  final int count;

  const TitleRays({super.key, required this.color, this.center = Alignment.center, this.count = 18});

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(painter: _RaysPainter(color: color, center: center, count: count)));
}

class _RaysPainter extends CustomPainter {
  final Color color;
  final Alignment center;
  final int count;

  const _RaysPainter({required this.color, required this.center, required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final c = center.alongSize(size);
    final radius = size.longestSide * 1.5;
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: c, radius: size.longestSide * 0.8));
    final step = 2 * math.pi / count;
    for (var i = 0; i < count; i++) {
      final a = i * step;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + radius * math.cos(a), c.dy + radius * math.sin(a))
        ..lineTo(c.dx + radius * math.cos(a + step * 0.45), c.dy + radius * math.sin(a + step * 0.45))
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter old) => old.color != color || old.center != center || old.count != count;
}
