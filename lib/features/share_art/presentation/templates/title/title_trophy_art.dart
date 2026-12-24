import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_trophy_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_parts.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Taça": fundo na cor do time com brilho de metal, raios e confete; o
/// atleta recortado grande atrás da taça dourada (prata no vice), que fica
/// embaixo, na frente; o título gigante no alto, o nome, o time e os números
/// embaixo. Sem recorte, a foto no aro de metal acima da taça.
class TitleTrophyArt extends StatelessWidget {
  final TitleArtArgs args;

  const TitleTrophyArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final team = args.teamColor;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(args.wide ? -0.45 : 0, args.wide ? 0 : -0.25),
              radius: 1.1,
              colors: [
                Color.lerp(team, args.metal, 0.35)!,
                Color.lerp(team, AppColors.black, 0.25)!,
                Color.lerp(args.ground, AppColors.black, 0.35)!,
              ],
              stops: const [0, 0.5, 1],
            ),
          ),
        ),
        TitleRays(
          color: args.metalLight.withValues(alpha: 0.16),
          center: Alignment(args.wide ? -0.45 : 0, args.wide ? -0.1 : -0.3),
        ),
        ChampionConfetti(colors: args.confetti, scale: args.wide ? 0.6 : 1, count: args.wide ? 34 : 50),
        const ArtGrain(opacity: 0.05),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// Atleta (recorte) ou, sem recorte, a foto no aro de metal.
class _Athlete extends StatelessWidget {
  final TitleArtArgs args;
  final double ringSize;

  const _Athlete(this.args, {required this.ringSize});

  @override
  Widget build(BuildContext context) => ArtPlayerCutout(
        shadowColor: Color.lerp(args.teamColor, AppColors.black, 0.7)!,
        floorShadow: false,
        fallback: Align(
          alignment: const Alignment(0, -0.35),
          child: TitleRingPhoto(args, size: ringSize),
        ),
      );
}

/// A taça com o escudo do time no bojo.
class _Trophy extends StatelessWidget {
  final TitleArtArgs args;
  final double size;

  const _Trophy(this.args, {required this.size});

  @override
  Widget build(BuildContext context) {
    final team = args.data.team;
    return ArtTrophy(
      size: size,
      gold: args.trophyGold,
      child: team.name.trim().isEmpty && team.crestUrl.isEmpty
          ? Icon(Icons.star_rounded, size: size * 0.2, color: args.metalLight)
          : ArtTeamCrest(team: team, size: size * 0.26, color: args.teamColor),
    );
  }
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
    final top = args.story ? 44.0 : 14.0;
    final headlineTop = top + (args.square ? 34 : 40) * s;
    final headlineSize = args.story ? 66.0 : (args.square ? 44.0 : 58.0);
    final athleteTop = headlineTop + headlineSize * 0.95;
    final bottomBlock = h * (args.story ? 0.25 : (args.square ? 0.3 : 0.28));
    final trophy = w * (args.square ? 0.25 : 0.3);
    final trophyBottom = bottomBlock - trophy * 0.12;
    final athleteBottom = trophyBottom + trophy * 0.42;
    final stage = h - athleteBottom - athleteTop;
    return Stack(
      children: [
        Positioned(
          left: pad,
          right: pad,
          top: top,
          child: Center(child: TitleSeal(args, scale: s)),
        ),
        Positioned(
          left: pad,
          right: pad,
          top: headlineTop,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TitleMetalText(args, args.texts.headline, size: headlineSize),
          ),
        ),
        Positioned(
          left: w * (args.square ? 0.16 : 0.06),
          right: w * (args.square ? 0.16 : 0.06),
          top: athleteTop,
          bottom: athleteBottom,
          child: _Athlete(args, ringSize: (stage * 0.85).clamp(0, w * 0.58)),
        ),
        // Brilho no pé do atleta, onde a taça fica.
        Positioned(
          left: 0,
          right: 0,
          bottom: trophyBottom - trophy * 0.1,
          height: trophy * 0.9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [args.metal.withValues(alpha: 0.35), args.metal.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        Positioned(
          left: (w - trophy) / 2,
          bottom: trophyBottom,
          child: _Trophy(args, size: trophy),
        ),
        Positioned(
          left: pad,
          right: pad,
          bottom: args.story ? 38 : 10,
          height: bottomBlock - trophy * 0.12 - (args.story ? 38 : 10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: w - 2 * pad,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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

/// Paisagem: o atleta e a taça à esquerda; o título e o nome à direita.
class _Wide extends StatelessWidget {
  final TitleArtArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    final s = args.s;
    final left = w * 0.42;
    final trophy = h * 0.42;
    return Stack(
      children: [
        Positioned(
          left: 6,
          width: left - 6,
          top: 8,
          bottom: trophy * 0.3,
          child: _Athlete(args, ringSize: h * 0.62),
        ),
        Positioned(
          left: (left - trophy) / 2 + left * 0.18,
          bottom: 4,
          child: _Trophy(args, size: trophy),
        ),
        Positioned(
          left: left + 6,
          right: 12,
          top: 10,
          bottom: 8,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: w - left - 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleSeal(args, scale: s * 1.1, alignment: CrossAxisAlignment.start),
                  SizedBox(height: 6 * s),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: TitleMetalText(args, args.texts.headline, size: 58 * s, align: TextAlign.start),
                  ),
                  SizedBox(height: 6 * s),
                  TitleName(args, scale: s * 1.1, alignment: CrossAxisAlignment.start),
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
