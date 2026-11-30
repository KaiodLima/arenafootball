import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

// Peças comuns das artes do atleta na partida.

/// Confronto: escudo do time "VS" escudo do adversário, com os nomes.
class PlayerMatchup extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final Color ink;

  const PlayerMatchup({super.key, required this.args, required this.scale, this.ink = AppColors.white});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    Widget side(String name, Widget crest) => Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              crest,
              SizedBox(height: 5 * scale),
              Text(
                name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.displayStyle(13 * scale, ink, spacing: 0.4, height: 1.1),
              ),
            ],
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        side(args.texts.team, ArtTeamCrest(team: d.team, size: 46 * scale, color: args.teamColor)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8 * scale),
          child: Text('VS', style: ArtFonts.displayStyle(20 * scale, args.colors.accent, spacing: 0.5)),
        ),
        side(args.texts.opponent, ArtTeamCrest(team: d.opponent, size: 46 * scale, color: args.opponentColor)),
      ],
    );
  }
}

/// Competição (logo + nome) numa linha.
class PlayerMatchCompetition extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final Color color;

  const PlayerMatchCompetition({super.key, required this.args, required this.scale, required this.color});

  @override
  Widget build(BuildContext context) {
    final logo = args.data.match.championshipLogoUrl;
    final logos = args.data.match.championshipLogos;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logo.isNotEmpty) ...[
          ArtChampionshipLogos(urls: logos, height: 32 * scale),
          SizedBox(width: 7 * scale),
        ],
        Flexible(
          child: Text(
            args.texts.match.championship,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(11 * scale, color, spacing: 2),
          ),
        ),
      ],
    );
  }
}

/// Tarja do título pela data ("É HOJE!", "SÁBADO"...).
class PlayerMatchHeadline extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final double angle;

  /// Cor da tarja (padrão: o destaque da paleta).
  final Color? color;

  const PlayerMatchHeadline({super.key, required this.args, required this.scale, this.angle = -0.05, this.color});

  @override
  Widget build(BuildContext context) {
    final accent = color ?? args.colors.accent;
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 2 * scale),
        decoration: BoxDecoration(
          color: accent,
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), offset: Offset(3 * scale, 3 * scale))],
        ),
        child: Text(
          args.texts.match.headline,
          maxLines: 1,
          style: ArtFonts.displayStyle(26 * scale, artOn(accent), spacing: 1, height: 1.2),
        ),
      ),
    );
  }
}

/// Selo da competição: a logo num círculo branco (ou só o escudo do time) e o
/// nome da competição com "DIA DE JOGO" embaixo.
class PlayerMatchSeal extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final Color color;

  /// Cor do "DIA DE JOGO" (padrão: o destaque da paleta).
  final Color? accent;

  const PlayerMatchSeal(
      {super.key, required this.args, required this.scale, this.color = AppColors.white, this.accent});

  @override
  Widget build(BuildContext context) {
    final logos = args.data.match.championshipLogos;
    // Um círculo por logo do campeonato (até 2, mesmo peso); sem logo, o escudo do time.
    Widget circle(Widget child) => Container(
          width: 48 * scale,
          height: 48 * scale,
          padding: EdgeInsets.all(6 * scale),
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 8 * scale)],
          ),
          child: child,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logos.isEmpty)
          circle(ArtTeamCrest(team: args.data.team, size: 36 * scale, color: args.teamColor, plain: true))
        else
          for (var i = 0; i < logos.length && i < 2; i++) ...[
            if (i > 0) SizedBox(width: 6 * scale),
            circle(ArtChampionshipLogo(url: logos[i], height: 36 * scale, plain: true)),
          ],
        SizedBox(width: 8 * scale),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                args.texts.match.championship,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.displayStyle(13 * scale, color, spacing: 0.6, height: 1.15),
              ),
              Text(
                args.texts.matchday,
                maxLines: 1,
                style: ArtFonts.textStyle(10 * scale, accent ?? args.colors.accent, spacing: 2.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Barra de placar escura: escudo · VS · escudo | horário grande e o local.
class PlayerScoreBar extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;

  const PlayerScoreBar({super.key, required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    final m = args.texts.match;
    final accent = args.colors.accent;
    final big = m.time.isNotEmpty ? m.time : m.headline;
    final small = [if (m.time.isNotEmpty) m.shortDate, m.venue].where((v) => v.isNotEmpty).join('  ·  ');
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: const Color(0xF0101316),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border(top: BorderSide(color: accent, width: 3 * scale)),
      ),
      child: Row(
        children: [
          ArtTeamCrest(team: d.team, size: 36 * scale, color: args.teamColor),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * scale),
            child: Text('VS', style: ArtFonts.displayStyle(15 * scale, accent)),
          ),
          ArtTeamCrest(team: d.opponent, size: 36 * scale, color: args.opponentColor),
          Container(
            width: 1,
            height: 34 * scale,
            margin: EdgeInsets.symmetric(horizontal: 12 * scale),
            color: AppColors.white.withValues(alpha: 0.2),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child:
                      Text(big, maxLines: 1, style: ArtFonts.displayStyle(28 * scale, AppColors.white, height: 1.05)),
                ),
                if (small.isNotEmpty)
                  Text(
                    small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ArtFonts.textStyle(10 * scale, AppColors.white.withValues(alpha: 0.7), spacing: 1.4),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Escudo grande num quadro branco com sombra (destaque do time).
class PlayerCrestTile extends StatelessWidget {
  final ArtTeam team;
  final Color color;
  final double size;

  const PlayerCrestTile({super.key, required this.team, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
              color: AppColors.black.withValues(alpha: 0.4), blurRadius: size * 0.18, offset: Offset(0, size * 0.07)),
        ],
      ),
      child: ArtTeamCrest(team: team, size: size * 0.8, color: color, plain: true),
    );
  }
}

/// Confronto em destaque: os dois escudos grandes em quadros brancos com os
/// nomes em Anton e o "VS" no losango entre eles (time do atleta à esquerda).
class PlayerBigMatchup extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final Color ink;

  const PlayerBigMatchup({super.key, required this.args, required this.scale, this.ink = AppColors.white});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    Widget side(ArtTeam team, Color color, String name) => Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerCrestTile(team: team, color: color, size: 84 * scale),
              SizedBox(height: 8 * scale),
              SizedBox(
                height: 42 * scale,
                child: Center(
                  child: Text(
                    name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: ArtFonts.displayStyle(18 * scale, ink, spacing: 0.5, height: 1.05).copyWith(
                      shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.45), offset: Offset(0, 2 * scale))],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        side(d.team, args.teamColor, args.texts.team),
        Padding(
          padding: EdgeInsets.only(top: 14 * scale),
          child: ArtVsDiamond(accent: args.colors.accent, scale: scale * 0.82),
        ),
        side(d.opponent, args.opponentColor, args.texts.opponent),
      ],
    );
  }
}

/// Faixa DATA | HORÁRIO | LOCAL da partida.
class PlayerMatchInfoBar extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;

  const PlayerMatchInfoBar({super.key, required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final m = args.texts.match;
    return ArtInfoBar(
      accent: args.colors.accent,
      scale: scale,
      date: (m.dateLabel, m.shortDate),
      time: (m.timeLabel, m.time),
      venue: (m.venueLabel, m.venue),
    );
  }
}

/// Contraste de luminância entre duas cores (1 = iguais, 21 = preto e branco).
double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// Segunda cor do time do atleta (a faixa sobre a cor do time): a secundária
/// do cadastro, a principal, o branco ou a tinta escura — a 1ª que se destaca
/// de verdade do [ground] (padrão: a cor do time na arte, [artHalfColor]).
Color playerTeamSecond(PlayerMatchArtArgs args, {Color? ground}) {
  final t = args.data.team;
  final base = ground ?? artHalfColor(args.teamColor);
  final options = [
    colorFromHex(t.secondaryColor),
    colorFromHex(t.primaryColor),
    AppColors.white,
    const Color(0xFF14171A),
  ].whereType<Color>();
  return options.firstWhere((c) => _contrast(c, base) >= 2.2, orElse: () => const Color(0xFF14171A));
}

/// Cor do time que aparece sobre fundo escuro (letras e brilhos): a do time
/// clareada quando é escura demais para o preto.
Color playerTeamOnDark(PlayerMatchArtArgs args) {
  final c = args.teamColors ? args.teamColor : args.colors.accent;
  final l = c.computeLuminance();
  if (l >= 0.09) return c;
  return Color.lerp(c, AppColors.white, l < 0.03 ? 0.38 : 0.22)!;
}

/// Palavras genéricas de nome de clube (ficam fora do nome gigante).
const _genericClubWords = {
  'associacao',
  'atletica',
  'atletico',
  'esporte',
  'esportiva',
  'esportivo',
  'clube',
  'club',
  'futebol',
  'fc',
  'ec',
  'ac',
  'aa',
  'sc',
  'se',
  'sociedade',
  'gremio',
  'recreativo',
  'recreativa',
  'social',
  'time',
  'equipe',
};

/// Conectores que não abrem nem fecham o nome ("do", "de"...).
const _connectorWords = {'de', 'do', 'da', 'dos', 'das', 'e'};

/// Nome do time para o letreiro gigante: sem as palavras genéricas
/// ("Associação Atlética", "FC") e, se ainda passar de [maxLength] letras, a
/// primeira palavra que sobra. Em maiúsculas.
String playerBigTeamName(String name, {int maxLength = 14}) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  var kept = words.where((w) => !_genericClubWords.contains(foldForSearch(w))).toList();
  while (kept.isNotEmpty && _connectorWords.contains(foldForSearch(kept.first))) {
    kept.removeAt(0);
  }
  while (kept.isNotEmpty && _connectorWords.contains(foldForSearch(kept.last))) {
    kept.removeLast();
  }
  if (kept.isEmpty) kept = words;
  if (kept.isEmpty) return '';
  final joined = kept.join(' ');
  return (joined.length <= maxLength ? joined : kept.first).toUpperCase();
}

/// Texto que encolhe até caber em [maxLines] linhas na largura disponível e
/// na altura [maxHeight], sem quebrar palavra no meio (do [maxSize] ao
/// [minSize]; abaixo disso, o [FittedBox] reduz).
class PlayerFitText extends StatelessWidget {
  final String text;
  final TextStyle Function(double size) style;
  final double maxSize;
  final double minSize;
  final double maxHeight;
  final int maxLines;
  final TextAlign align;

  const PlayerFitText({
    super.key,
    required this.text,
    required this.style,
    required this.maxSize,
    required this.maxHeight,
    this.minSize = 8,
    this.maxLines = 2,
    this.align = TextAlign.center,
  });

  bool _fits(double size, double width) {
    for (final word in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style(size)),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      if (painter.width > width) return false;
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style(size)),
      maxLines: maxLines,
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    return !painter.didExceedMaxLines && painter.height <= maxHeight;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth;
      var size = maxSize;
      while (size > minSize && !_fits(size, width)) {
        size *= 0.94;
      }
      final alignment = switch (align) {
        TextAlign.left || TextAlign.start => Alignment.centerLeft,
        TextAlign.right || TextAlign.end => Alignment.centerRight,
        _ => Alignment.center,
      };
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(
          width: width,
          child: Text(
            text,
            maxLines: maxLines,
            textAlign: align,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
            style: style(size),
          ),
        ),
      );
    });
  }
}

/// Foto do atleta (com fundo) que se dissolve nas bordas: [top], [bottom] e
/// [sides] = a fração de cada borda que some. Sem foto, a silhueta com as
/// iniciais. É o substituto do recorte nas artes "Escudo" e "Matchday".
class PlayerFadedPhoto extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double top;
  final double bottom;
  final double sides;

  const PlayerFadedPhoto({super.key, required this.args, this.top = 0, this.bottom = 0, this.sides = 0.18});

  @override
  Widget build(BuildContext context) {
    final p = args.data.player;
    Widget photo = ArtPlayerPhoto(url: p.photoUrl, initials: p.initials, color: args.teamColor);
    Shader mask(Rect rect, Alignment begin, Alignment end, double from, double to) => LinearGradient(
          begin: begin,
          end: end,
          colors: const [Color(0x00FFFFFF), AppColors.white, AppColors.white, Color(0x00FFFFFF)],
          stops: [0, from, 1 - to, 1],
        ).createShader(rect);
    if (top > 0 || bottom > 0) {
      photo = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => mask(rect, Alignment.topCenter, Alignment.bottomCenter, top, bottom),
        child: photo,
      );
    }
    if (sides > 0) {
      photo = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => mask(rect, Alignment.centerLeft, Alignment.centerRight, sides, sides),
        child: photo,
      );
    }
    return photo;
  }
}

/// Placar depois do início: o escudo e o nome do time do atleta, a situação
/// (AO VIVO, INTERVALO, FIM DE JOGO) com o placar e o adversário.
class PlayerLiveScoreBar extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;

  const PlayerLiveScoreBar({super.key, required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final d = args.data;
    final m = d.match;
    final mine = d.side == MatchSide.home ? m.homeGoals : m.awayGoals;
    final theirs = d.side == MatchSide.home ? m.awayGoals : m.homeGoals;
    final accent = args.colors.accent;
    Widget name(String text, TextAlign align) => Expanded(
          child: PlayerFitText(
            text: text,
            align: align,
            maxSize: 13 * scale,
            minSize: 6 * scale,
            maxHeight: 2 * 13 * scale * 1.12,
            style: (size) => ArtFonts.displayStyle(size, AppColors.white, spacing: 0.4, height: 1.1),
          ),
        );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: const Color(0xF0101316),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border(top: BorderSide(color: accent, width: 3 * scale)),
      ),
      child: Row(
        children: [
          ArtTeamCrest(team: d.team, size: 34 * scale, color: args.teamColor),
          SizedBox(width: 8 * scale),
          name(args.texts.team, TextAlign.left),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8 * scale),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ArtStatusChip(status: m.status, scale: scale * 0.9),
                SizedBox(height: 2 * scale),
                Text('$mine – $theirs', style: ArtFonts.displayStyle(28 * scale, AppColors.white, height: 1.1)),
              ],
            ),
          ),
          name(args.texts.opponent, TextAlign.right),
          SizedBox(width: 8 * scale),
          ArtTeamCrest(team: d.opponent, size: 34 * scale, color: args.opponentColor),
        ],
      ),
    );
  }
}

/// Números do atleta na competição ("4 GOLS  2 ASSIST."); nada sem números.
class PlayerMatchNumbers extends StatelessWidget {
  final PlayerMatchArtArgs args;
  final double scale;
  final Color color;
  final Color numberColor;

  const PlayerMatchNumbers({
    super.key,
    required this.args,
    required this.scale,
    required this.numberColor,
    this.color = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    final p = args.data.player;
    final t = args.texts.player;
    final items = [
      if (p.goals > 0) ('${p.goals}', t.goalsLabel),
      if (p.assists > 0) ('${p.assists}', t.assistsLabel),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: 10 * scale),
          Text(items[i].$1, style: ArtFonts.displayStyle(18 * scale, numberColor, height: 1.1)),
          SizedBox(width: 4 * scale),
          Text(items[i].$2, style: ArtFonts.textStyle(11 * scale, color, spacing: 1.6)),
        ],
      ],
    );
  }
}
