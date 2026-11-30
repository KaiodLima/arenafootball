import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_parts.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

const _night = Color(0xFF0B0E12);
const _plate = Color(0xF0101316);

/// Atleta na partida "Matchday" (pôster de dia de jogo): fundo escuro com o
/// brilho na cor do time atrás do atleta, o nome do time gigante e vazado
/// repetido em linhas (a do meio cheia na cor do time), o atleta recortado
/// grande na frente das letras, o escudo em destaque e o selo da competição
/// no alto; no pé, o nome do atleta, a placa "TIME x ADVERSÁRIO" com o dia
/// e o horário (ou o placar) e a marca com o QR. Sem recorte, a foto se
/// dissolvendo no escuro.
class CrowdArt extends StatelessWidget {
  final PlayerMatchArtArgs args;

  const CrowdArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final glow = playerTeamOnDark(args);
    final size = args.size;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: _night),
        // Brilho radial na cor do time atrás do atleta.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: args.wide ? const Alignment(-0.45, -0.1) : const Alignment(0, -0.2),
              radius: args.wide ? 0.95 : 0.8,
              colors: [
                glow.withValues(alpha: 0.6),
                glow.withValues(alpha: 0.18),
                glow.withValues(alpha: 0),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        if (args.wide)
          Positioned(left: 0, top: 0, bottom: 0, width: size.width * 0.47, child: _Lettering(args, lines: 3))
        else
          Positioned(
            left: 0,
            right: 0,
            top: size.height * (args.story ? 0.12 : 0.1),
            height: size.height * (args.story ? 0.56 : (args.square ? 0.6 : 0.58)),
            child: _Lettering(args, lines: args.story ? 5 : (args.square ? 3 : 4)),
          ),
        const ArtGrain(opacity: 0.06),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// O nome do time gigante em linhas: vazado, com a do meio cheia na cor do
/// time. Todas no mesmo tamanho (encolhem até caber na largura e na altura).
class _Lettering extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final int lines;

  const _Lettering(this.args, {required this.lines});

  @override
  Widget build(BuildContext context) {
    final name = playerBigTeamName(args.data.team.name);
    if (name.isEmpty) return const SizedBox.shrink();
    final color = playerTeamOnDark(args);
    final middle = lines ~/ 2;
    // Desenha grande (traço proporcional) e o FittedBox reduz igual em todas.
    const nominal = 100.0;
    return Column(
      children: [
        for (var i = 0; i < lines; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.contain,
                child: Text(
                  name,
                  maxLines: 1,
                  softWrap: false,
                  style: i == middle
                      ? ArtFonts.displayStyle(nominal, color.withValues(alpha: 0.95), height: 1.02, spacing: 1)
                      : ArtFonts.outlineStyle(nominal, color.withValues(alpha: i.isEven ? 0.5 : 0.36),
                          stroke: 2.2, height: 1.02, spacing: 1),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Atleta (recorte ou foto) na frente das letras; o pé some no escuro.
class _Athlete extends StatelessWidget {
  final PlayerMatchArtArgs args;

  const _Athlete(this.args);

  @override
  Widget build(BuildContext context) => ArtPlayerCutout(
        floorShadow: false,
        fallback: PlayerFadedPhoto(args: args, top: 0.1, bottom: 0.4, sides: 0.32),
      );
}

/// Escudo do time em destaque (círculo branco com o brilho do time).
class _CrestBadge extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double size;

  const _CrestBadge(this.args, {required this.size});

  @override
  Widget build(BuildContext context) {
    final glow = playerTeamOnDark(args);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(color: glow, width: size * 0.05),
        boxShadow: [
          BoxShadow(color: glow.withValues(alpha: 0.55), blurRadius: size * 0.35),
          BoxShadow(color: AppColors.black.withValues(alpha: 0.4), blurRadius: size * 0.12),
        ],
      ),
      child: ArtTeamCrest(team: args.data.team, size: size * 0.76, color: args.teamColor, plain: true),
    );
  }
}

/// Nome do atleta: primeiro nome em itálico e o SOBRENOME grande, com o
/// filete da cor do time e a posição.
class _Name extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final CrossAxisAlignment align;

  const _Name(this.args, {required this.scale, this.align = CrossAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final p = args.data.player;
    final first = p.firstName.toUpperCase();
    final glow = playerTeamOnDark(args);
    final shadow = [Shadow(color: AppColors.black.withValues(alpha: 0.7), blurRadius: 14 * scale)];
    final position = args.texts.player.position;
    final fit = align == CrossAxisAlignment.start ? Alignment.centerLeft : Alignment.center;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (first.isNotEmpty)
          Text(
            first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(17 * scale, AppColors.white, italic: true, spacing: 1.4, height: 1)
                .copyWith(shadows: shadow),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: fit,
          child: Text(
            p.highlightName.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.displayStyle(46 * scale, AppColors.white, spacing: 0.6, height: 1.08)
                .copyWith(shadows: shadow),
          ),
        ),
        SizedBox(height: 3 * scale),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 22 * scale, height: 3 * scale, color: glow),
            if (position.isNotEmpty) ...[
              SizedBox(width: 7 * scale),
              Text(position, style: ArtFonts.textStyle(11 * scale, AppColors.white, spacing: 2.4)),
              SizedBox(width: 7 * scale),
              Container(width: 22 * scale, height: 3 * scale, color: glow),
            ],
          ],
        ),
      ],
    );
  }
}

/// Placa "TIME x ADVERSÁRIO" com o dia e o horário; depois do início, o
/// placar no lugar do "x" e a situação.
class _Plate extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;

  const _Plate(this.args, {required this.scale});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    final m = args.texts.match;
    final accent = args.colors.accent;
    final glow = playerTeamOnDark(args);
    final started = d.match.status != ArtMatchStatus.notStarted;
    final mine = d.side == MatchSide.home ? d.match.homeGoals : d.match.awayGoals;
    final theirs = d.side == MatchSide.home ? d.match.awayGoals : d.match.homeGoals;
    Widget name(String text, TextAlign align) => Expanded(
          child: PlayerFitText(
            text: text,
            align: align,
            maxSize: 16 * scale,
            minSize: 7 * scale,
            maxHeight: 2 * 16 * scale * 1.08,
            style: (size) => ArtFonts.displayStyle(size, AppColors.white, spacing: 0.4, height: 1.05),
          ),
        );
    final when = [m.shortDate, m.time, m.venue].where((v) => v.isNotEmpty).join('  ·  ');
    return Container(
      decoration: BoxDecoration(
        color: _plate,
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border(left: BorderSide(color: glow, width: 5 * scale)),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.5), blurRadius: 16 * scale)],
      ),
      padding: EdgeInsets.fromLTRB(12 * scale, 9 * scale, 12 * scale, 9 * scale),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ArtTeamCrest(team: d.team, size: 30 * scale, color: args.teamColor),
              SizedBox(width: 7 * scale),
              name(args.texts.team, TextAlign.left),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                child: started
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ArtStatusChip(status: d.match.status, scale: scale * 0.85),
                          Text('$mine – $theirs',
                              style: ArtFonts.displayStyle(26 * scale, AppColors.white, height: 1.1)),
                        ],
                      )
                    : Text('x', style: ArtFonts.displayStyle(24 * scale, accent, height: 1.05)),
              ),
              name(args.texts.opponent, TextAlign.right),
              SizedBox(width: 7 * scale),
              ArtTeamCrest(team: d.opponent, size: 30 * scale, color: args.opponentColor),
            ],
          ),
          if (!started && when.isNotEmpty) ...[
            SizedBox(height: 6 * scale),
            Container(height: 1, color: AppColors.white.withValues(alpha: 0.14)),
            SizedBox(height: 6 * scale),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                when,
                maxLines: 1,
                style: ArtFonts.textStyle(12 * scale, accent, spacing: 1.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Selo da competição (esquerda) e escudo em destaque (direita).
class _Top extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;

  const _Top(this.args, {required this.scale});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerMatchSeal(args: args, scale: scale),
              SizedBox(height: 8 * scale),
              if (args.data.match.status == ArtMatchStatus.notStarted)
                PlayerMatchHeadline(args: args, scale: scale * 0.78, angle: -0.04)
              else
                ArtStatusChip(status: args.data.match.status, scale: scale * 1.2),
            ],
          ),
        ),
        SizedBox(width: 8 * scale),
        _CrestBadge(args, size: 64 * scale),
      ],
    );
  }
}

class _Tall extends StatelessWidget {
  final PlayerMatchArtArgs args;

  const _Tall(this.args);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    final s = args.story ? 1.08 : (args.square ? 0.78 : 0.95);
    const pad = 16.0;
    final top = args.story ? 46.0 : 12.0;
    final athleteTop = h * (args.story ? 0.15 : (args.square ? 0.12 : 0.12));
    final athleteBottom = h * (args.story ? 0.74 : (args.square ? 0.74 : 0.73));
    final footTop = h * (args.story ? 0.62 : (args.square ? 0.6 : 0.6));
    return Stack(
      children: [
        Positioned(
          left: w * (args.square ? 0.16 : 0.06),
          right: w * (args.square ? 0.16 : 0.06),
          top: athleteTop,
          height: athleteBottom - athleteTop,
          child: _Athlete(args),
        ),
        // O pé do atleta some no escuro antes do nome.
        Positioned(
          left: 0,
          right: 0,
          top: footTop - h * 0.12,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_night.withValues(alpha: 0), _night.withValues(alpha: 0.88), _night],
                stops: const [0, 0.42, 1],
              ),
            ),
          ),
        ),
        Positioned(left: pad, right: pad, top: top, child: _Top(args, scale: s * 0.9)),
        Positioned(
          left: pad,
          right: pad,
          top: footTop,
          bottom: args.story ? 40 : 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(width: w - 2 * pad, child: _Name(args, scale: s)),
                ),
              ),
              SizedBox(height: 8 * s),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: w - 2 * pad, child: _Plate(args, scale: s * (args.square ? 0.85 : 0.95))),
              ),
              SizedBox(height: 8 * s),
              ArtBranding(color: AppColors.white, scale: s * 0.9, qrData: args.qr),
            ],
          ),
        ),
      ],
    );
  }
}

/// Paisagem: o atleta à esquerda na frente das letras; à direita o selo, o
/// escudo, o nome, a placa e a marca.
class _Wide extends StatelessWidget {
  final PlayerMatchArtArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    const s = 0.56;
    final left = w * 0.44;
    final rightWidth = w - left - 22;
    return Stack(
      children: [
        Positioned(left: 8, width: left, top: 8, bottom: 0, child: _Athlete(args)),
        Positioned(
          left: 0,
          width: left + 20,
          bottom: 0,
          height: h * 0.25,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x000B0E12), _night],
              ),
            ),
          ),
        ),
        Positioned(
          left: left + 6,
          right: 12,
          top: 8,
          bottom: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(width: rightWidth, child: _Top(args, scale: s * 0.85)),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: rightWidth,
                    child: _Name(args, scale: s * 0.95, align: CrossAxisAlignment.start),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: rightWidth, child: _Plate(args, scale: s * 0.85)),
              ),
              const SizedBox(height: 4),
              ArtBranding(color: AppColors.white, scale: s * 0.85, qrData: args.qr),
            ],
          ),
        ),
      ],
    );
  }
}
