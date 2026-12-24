import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_parts.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pôster": a foto do atleta sangrada na arte inteira (segue o
/// enquadramento) sumindo no escuro embaixo; o título gigante com o eco
/// vazado por cima, a faixa de metal com a competição e a temporada, o nome
/// e os números.
class TitlePosterArt extends StatelessWidget {
  final TitleArtArgs args;

  const TitlePosterArt(this.args, {super.key});

  Color get _ground => Color.lerp(args.ground, AppColors.black, 0.4)!;

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: _ground),
        if (args.wide)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: args.size.width * 0.58,
            child: ArtBleedPhoto(
              url: d.photoUrl,
              initials: d.initials,
              color: args.teamColor,
              ground: _ground,
              tint: args.teamColor,
              horizontal: true,
              fadeFrom: 0.5,
            ),
          )
        else
          Positioned.fill(
            child: ArtBleedPhoto(
              url: d.photoUrl,
              initials: d.initials,
              color: args.teamColor,
              ground: _ground,
              tint: args.teamColor,
              fadeFrom: args.square ? 0.28 : 0.38,
            ),
          ),
        // Sombra no alto (selo legível).
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [AppColors.black.withValues(alpha: 0.5), AppColors.black.withValues(alpha: 0)],
            ),
          ),
        ),
        const ArtGrain(opacity: 0.07),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// O título com o eco vazado (duas linhas: o contorno em cima, o metal embaixo).
class _Headline extends StatelessWidget {
  final TitleArtArgs args;
  final double size;
  final TextAlign align;

  const _Headline(this.args, {required this.size, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final start = align == TextAlign.start;
    return Column(
      crossAxisAlignment: start ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          args.texts.headline,
          maxLines: 1,
          textAlign: align,
          style: ArtFonts.outlineStyle(size, AppColors.white.withValues(alpha: 0.55),
              stroke: size * 0.02, spacing: size * 0.02),
        ),
        Transform.translate(
          offset: Offset(0, -size * 0.3),
          child: TitleMetalText(args, args.texts.headline, size: size, align: align),
        ),
      ],
    );
  }
}

/// Faixa de metal: competição · temporada.
class _Band extends StatelessWidget {
  final TitleArtArgs args;
  final double scale;

  const _Band(this.args, {required this.scale});

  @override
  Widget build(BuildContext context) {
    final t = args.texts;
    final ink = ArtFonts.textStyle(12 * scale, const Color(0xFF14171A), spacing: 1.4 * scale);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 5 * scale),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [args.metalDark, args.metal, args.metalDark]),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.4), blurRadius: 8 * scale)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (args.data.championshipLogos.isNotEmpty) ...[
            ArtChampionshipLogos(urls: args.data.championshipLogos, height: 18 * scale),
            SizedBox(width: 6 * scale),
          ],
          // A competição encolhe com reticências; a temporada fica sempre.
          if (t.championship.isNotEmpty) ...[
            Flexible(
              child: Text(t.championship, maxLines: 1, overflow: TextOverflow.ellipsis, style: ink),
            ),
            Text('  ·  ', style: ink),
          ],
          Text(t.season, maxLines: 1, style: ink),
        ],
      ),
    );
  }
}

class _Tall extends StatelessWidget {
  final TitleArtArgs args;

  const _Tall(this.args);

  @override
  Widget build(BuildContext context) {
    final w = args.size.width;
    final s = args.s;
    const pad = 18.0;
    final team = args.data.team;
    return Stack(
      children: [
        if (team.name.trim().isNotEmpty || team.crestUrl.isNotEmpty)
          Positioned(
            right: pad,
            top: args.story ? 44 : 14,
            child: ArtTeamCrest(team: team, size: 40 * s, color: args.teamColor),
          ),
        Positioned(
          left: pad,
          right: pad,
          bottom: args.story ? 40 : 10,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: w - 2 * pad,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _Headline(args, size: args.story ? 72 : (args.square ? 50 : 62)),
                  ),
                  _Band(args, scale: s),
                  SizedBox(height: 10 * s),
                  TitleName(args, scale: s),
                  SizedBox(height: 6 * s),
                  TitleTeamLine(args, scale: s),
                  SizedBox(height: 10 * s),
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

/// Paisagem: a foto à esquerda sumindo para a direita; o texto à direita.
class _Wide extends StatelessWidget {
  final TitleArtArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final w = args.size.width;
    final s = args.s;
    final left = w * 0.46;
    return Positioned(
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
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _Headline(args, size: 64 * s, align: TextAlign.start),
              ),
              _Band(args, scale: s * 1.1),
              SizedBox(height: 8 * s),
              TitleName(args, scale: s * 1.1, alignment: CrossAxisAlignment.start),
              SizedBox(height: 6 * s),
              TitleTeamLine(args, scale: s * 1.1),
              SizedBox(height: 10 * s),
              TitleBranding(args, scale: s * 1.1, alignment: MainAxisAlignment.start),
            ],
          ),
        ),
      ),
    );
  }
}
