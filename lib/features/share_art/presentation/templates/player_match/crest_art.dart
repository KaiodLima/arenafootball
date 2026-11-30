import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_parts.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

/// Cores do "Escudo": o fundo chapado do time, o pé mais escuro, a faixa na
/// 2ª cor e as tintas que aparecem sobre cada um.
class _CrestColors {
  final Color ground;
  final Color deep;
  final Color band;
  final Color onBand;
  final Color ink;
  final Color accent;
  final bool light;

  const _CrestColors({
    required this.ground,
    required this.deep,
    required this.band,
    required this.onBand,
    required this.ink,
    required this.accent,
    required this.light,
  });

  factory _CrestColors.of(PlayerMatchArtArgs args) {
    final ground = args.teamColors ? artHalfColor(args.teamColor) : args.colors.base;
    // Fundo claro (branco, amarelo...): tinta escura em tudo que fica nele.
    final light = isLightColor(ground) || ground.computeLuminance() > 0.4;
    final deep = Color.lerp(ground, AppColors.black, light ? 0.16 : 0.5)!;
    final band = args.teamColors ? playerTeamSecond(args, ground: ground) : args.colors.accent;
    // Destaque (números, "x"): o da paleta, salvo quando some no fundo.
    final accent = args.colors.accent.computeLuminance() > 0.5 && light ? const Color(0xFF14171A) : args.colors.accent;
    return _CrestColors(
      ground: ground,
      deep: deep,
      band: band,
      onBand: artOn(band),
      ink: light ? const Color(0xFF14171A) : AppColors.white,
      accent: accent,
      light: light,
    );
  }
}

/// Atleta na partida "Escudo" (post de clube): fundo chapado na cor do time
/// com o escudo gigante apagado sangrando pela borda (como no Duelo), o
/// atleta recortado grande no centro, em pé atrás da faixa forte de lado a
/// lado com o NOME DO TIME, e embaixo o nome do atleta, a posição e os
/// números, o "x ADVERSÁRIO" e a faixa da partida (ou o placar). Sem
/// recorte, a mesma composição com a foto se dissolvendo nas bordas.
class CrestArt extends StatelessWidget {
  final PlayerMatchArtArgs args;

  const CrestArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = _CrestColors.of(args);
    final size = args.size;
    final giant = (args.wide ? size.height : size.width) * 0.95;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(c.ground, AppColors.white, c.light ? 0.25 : 0.1)!, c.ground, c.deep],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        // Escudo gigante apagado, sangrando pela borda (só com escudo de verdade).
        if (args.data.team.crestUrl.isNotEmpty)
          Positioned(
            right: -giant * 0.42,
            top: args.wide ? (size.height - giant) / 2 : size.height * 0.1,
            child: Opacity(
              opacity: 0.13,
              child: ArtTeamCrest(team: args.data.team, size: giant, color: args.teamColor, plain: true),
            ),
          ),
        // Sombra no alto e no pé (cabeçalho e rodapé legíveis).
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.black.withValues(alpha: c.light ? 0.12 : 0.35),
                AppColors.black.withValues(alpha: 0),
                AppColors.black.withValues(alpha: 0),
                AppColors.black.withValues(alpha: c.light ? 0.1 : 0.4),
              ],
              stops: const [0, 0.2, 0.7, 1],
            ),
          ),
        ),
        const ArtGrain(opacity: 0.06),
        if (args.wide) _Wide(args, c) else _Tall(args, c),
      ],
    );
  }
}

/// Atleta (recorte ou foto) com o pé escondido atrás da faixa: a caixa passa
/// da faixa (corpo inteiro aparece até a coxa) e é cortada no fim dela.
class _Athlete extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;

  const _Athlete(this.args, this.colors);

  @override
  Widget build(BuildContext context) => ArtPlayerCutout(
        shadowColor: Color.lerp(colors.deep, AppColors.black, 0.6)!,
        floorShadow: false,
        fallback: PlayerFadedPhoto(args: args, top: 0.04, bottom: 0.3, sides: 0.2),
      );
}

/// Faixa de lado a lado na 2ª cor do time com o NOME DO TIME.
class _Band extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double height;

  const _Band(this.args, this.colors, {required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.band,
        border: Border(
          top: BorderSide(color: colors.onBand.withValues(alpha: 0.85), width: height * 0.05),
          bottom: BorderSide(color: AppColors.black.withValues(alpha: 0.25), width: height * 0.05),
        ),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: height * 0.3)],
      ),
      padding: EdgeInsets.symmetric(horizontal: height * 0.4, vertical: height * 0.1),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          args.texts.team,
          maxLines: 1,
          style: ArtFonts.displayStyle(height * 0.7, colors.onBand, spacing: height * 0.04, height: 1.15),
        ),
      ),
    );
  }
}

/// O destaque some no fundo (cores de luminância parecida)?
bool _clashes(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final ratio = la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
  return ratio < 1.8;
}

/// Topo: o selo da competição à esquerda e a tarja do dia (ou a situação da
/// partida) à direita.
class _Header extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double scale;

  const _Header(this.args, this.colors, {required this.scale});

  @override
  Widget build(BuildContext context) {
    final started = args.data.match.status != ArtMatchStatus.notStarted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: PlayerMatchSeal(
            args: args,
            scale: scale,
            color: colors.ink,
            accent: _clashes(args.colors.accent, colors.ground) ? colors.ink.withValues(alpha: 0.75) : colors.accent,
          ),
        ),
        SizedBox(width: 8 * scale),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: started
                ? ArtStatusChip(status: args.data.match.status, scale: scale * 1.3)
                : Padding(
                    padding: EdgeInsets.all(4 * scale),
                    child: PlayerMatchHeadline(
                      args: args,
                      scale: scale * 0.82,
                      color: _clashes(args.colors.accent, colors.ground) ? colors.band : null,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Nome do atleta (primeiro nome + SOBRENOME grande), posição e números.
class _Name extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double scale;

  const _Name(this.args, this.colors, {required this.scale});

  @override
  Widget build(BuildContext context) {
    final p = args.data.player;
    final t = args.texts.player;
    final first = p.firstName.toUpperCase();
    final ink = colors.ink;
    final shadow = colors.light ? null : [Shadow(color: AppColors.black.withValues(alpha: 0.4), blurRadius: 8 * scale)];
    final position = t.position;
    final hasNumbers = p.goals > 0 || p.assists > 0;
    const fit = Alignment.centerLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (first.isNotEmpty)
          Text(
            first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(16 * scale, ink, italic: true, spacing: 1, height: 1).copyWith(shadows: shadow),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: fit,
          child: Text(
            p.highlightName.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.displayStyle(42 * scale, ink, spacing: 0.4, height: 1.08).copyWith(shadows: shadow),
          ),
        ),
        if (position.isNotEmpty || hasNumbers)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: fit,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (position.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7 * scale, vertical: 2 * scale),
                    color: colors.band,
                    child: Text(position, style: ArtFonts.textStyle(11 * scale, colors.onBand, spacing: 2)),
                  ),
                if (position.isNotEmpty && hasNumbers) SizedBox(width: 10 * scale),
                PlayerMatchNumbers(args: args, scale: scale, color: ink, numberColor: ink),
              ],
            ),
          ),
      ],
    );
  }
}

/// "x ADVERSÁRIO": o "x" grande, o escudo e o nome do adversário.
class _Opponent extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double scale;

  const _Opponent(this.args, this.colors, {required this.scale});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('x', style: ArtFonts.displayStyle(26 * scale, colors.ink.withValues(alpha: 0.85), height: 1)),
            SizedBox(width: 6 * scale),
            ArtTeamCrest(team: args.data.opponent, size: 42 * scale, color: args.opponentColor),
          ],
        ),
        SizedBox(height: 4 * scale),
        SizedBox(
          width: 96 * scale,
          child: PlayerFitText(
            text: args.texts.opponent,
            maxSize: 13 * scale,
            minSize: 6 * scale,
            maxHeight: 2 * 13 * scale * 1.1,
            style: (size) => ArtFonts.displayStyle(size, colors.ink, spacing: 0.4, height: 1.05),
          ),
        ),
      ],
    );
  }
}

/// Rodapé: a faixa da partida (ou o placar) e a marca com o QR.
class _Footer extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double scale;
  final bool inline;

  const _Footer(this.args, this.colors, {required this.scale, this.inline = false});

  @override
  Widget build(BuildContext context) {
    final started = args.data.match.status != ArtMatchStatus.notStarted;
    final bar = started ? PlayerLiveScoreBar(args: args, scale: scale) : PlayerMatchInfoBar(args: args, scale: scale);
    final brand = ArtBranding(color: colors.ink, scale: scale * 0.9, qrData: args.qr);
    if (inline) {
      // A marca não passa de um terço: a frase encolhe, a faixa fica legível.
      return Row(
        children: [
          Expanded(child: bar),
          SizedBox(width: 10 * scale),
          ConstrainedBox(constraints: BoxConstraints(maxWidth: 110 * scale), child: brand),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [bar, SizedBox(height: 8 * scale), Center(child: brand)],
    );
  }
}

class _Tall extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors c;

  const _Tall(this.args, this.c);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    final s = args.story ? 1.08 : (args.square ? 0.8 : 0.96);
    final pad = 16.0;
    final headerTop = args.story ? 46.0 : 12.0;
    final bandH = h * (args.story ? 0.072 : (args.square ? 0.1 : 0.092));
    final bandTop = h * (args.story ? 0.6 : (args.square ? 0.5 : 0.545));
    final athleteTop = headerTop + (args.square ? 26 : 34) * s;
    final stage = bandTop - athleteTop;
    final bandBottom = bandTop + bandH;
    return Stack(
      children: [
        // Atleta grande no centro, pisando atrás da faixa.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: bandBottom,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(
                  left: w * (args.square ? 0.14 : 0.04),
                  right: w * (args.square ? 0.14 : 0.04),
                  top: athleteTop,
                  height: stage * 1.8,
                  child: _Athlete(args, c),
                ),
              ],
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: bandTop, child: _Band(args, c, height: bandH)),
        Positioned(
          left: pad,
          right: pad,
          top: headerTop,
          child: _Header(args, c, scale: s * 0.9),
        ),
        // Embaixo da faixa: nome + "x ADVERSÁRIO", a partida e a marca.
        Positioned(
          left: pad,
          right: pad,
          top: bandBottom + 8 * s,
          bottom: args.story ? 40 : 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: w - 2 * pad,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _Name(args, c, scale: s)),
                        SizedBox(width: 10 * s),
                        _Opponent(args, c, scale: s),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6 * s),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: w - 2 * pad,
                  child: _Footer(args, c, scale: s * (args.square ? 0.9 : 0.92), inline: args.square),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Paisagem: o atleta à esquerda, atrás da faixa; as informações à direita.
class _Wide extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors c;

  const _Wide(this.args, this.c);

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final w = size.width, h = size.height;
    const s = 0.56;
    final bandH = h * 0.14;
    final bandTop = h * 0.58;
    final bandBottom = bandTop + bandH;
    final left = w * 0.4;
    final infoWidth = w - left - 20;
    return Stack(
      children: [
        Positioned(
          left: 0,
          width: left + 10,
          top: 0,
          height: bandBottom,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(left: 6, right: 0, top: 8, height: (bandTop - 8) * 1.8, child: _Athlete(args, c)),
              ],
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: bandTop, child: _BandWide(args, c, height: bandH, textLeft: left)),
        // Acima da faixa: o selo/dia e o nome + "x ADVERSÁRIO".
        Positioned(
          left: left + 8,
          right: 12,
          top: 8,
          height: bandTop - 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(width: infoWidth, child: _Header(args, c, scale: s)),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: infoWidth,
                    child: Row(
                      children: [
                        Expanded(child: _Name(args, c, scale: s)),
                        SizedBox(width: 8 * s),
                        _Opponent(args, c, scale: s * 0.85),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Abaixo da faixa: a partida (ou o placar) e a marca.
        Positioned(
          left: left + 8,
          right: 12,
          top: bandBottom + 5,
          bottom: 6,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: infoWidth, child: _Footer(args, c, scale: s * 0.85, inline: true)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Faixa da paisagem: de lado a lado, o nome do time só do lado das
/// informações (o atleta fica na frente do lado esquerdo).
class _BandWide extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final _CrestColors colors;
  final double height;
  final double textLeft;

  const _BandWide(this.args, this.colors, {required this.height, required this.textLeft});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.band,
        border: Border(top: BorderSide(color: colors.onBand.withValues(alpha: 0.85), width: height * 0.05)),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: height * 0.3)],
      ),
      padding: EdgeInsets.fromLTRB(textLeft + 8, height * 0.1, 12, height * 0.1),
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          args.texts.team,
          maxLines: 1,
          style: ArtFonts.displayStyle(height * 0.7, colors.onBand, spacing: height * 0.04, height: 1.15),
        ),
      ),
    );
  }
}
