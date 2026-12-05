import 'package:flutter/material.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/vote_call_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

const _paper = Color(0xFFF7F3E8);
const _ink = Color(0xFF16191D);
const _muted = Color(0xFF6B6F75);

/// "Cédula": a cédula de votação em papel claro sobre o fundo nas cores dos
/// times — cabeçalho escuro com a competição, o confronto com o placar,
/// "QUEM FOI O CRAQUE?", a lista dos participantes com a caixinha (foto,
/// nome e time) e o canhoto picotado com o carimbo "VOTE NO APP" e o QR.
class VoteBallotArt extends StatelessWidget {
  final VoteCallArgs args;

  const VoteBallotArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final wide = args.wide;
    final story = args.story;
    final square = args.square;
    final margin = wide
        ? EdgeInsets.fromLTRB(16 * s, 14 * s, 16 * s, 30 * s)
        : EdgeInsets.fromLTRB(20, story ? 56 : (square ? 14 : 22), 20, story ? 72 : (square ? 34 : 44));
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(args.homeGround, AppColors.black, 0.25)!,
                Color.lerp(args.awayGround, AppColors.black, 0.45)!,
              ],
            ),
          ),
        ),
        ArtSpeedStripes(color: AppColors.white.withValues(alpha: 0.05), count: 9, width: 18, gap: 26, angle: -0.5),
        const ArtGrain(opacity: 0.07),
        Padding(
          padding: margin,
          child: Transform.rotate(
            angle: wide ? -0.01 : -0.018,
            child: _Paper(args: args),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: wide ? 8 * s : (story ? 32 : (square ? 9 : 14)),
          child: ArtBranding(color: AppColors.white, scale: wide ? 0.75 * s : (story ? 1.15 : 0.95)),
        ),
      ],
    );
  }
}

/// O papel recortado (os dois semicírculos do picote) com a sombra.
class _Paper extends StatelessWidget {
  final VoteCallArgs args;

  const _Paper({required this.args});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final wide = args.wide;
    final story = args.story;
    final stub = wide ? 118 * s : (story ? 112.0 : (args.square ? 78.0 : 88.0));
    return LayoutBuilder(builder: (context, box) {
      final cut = wide ? box.maxWidth - stub : box.maxHeight - stub;
      final notch = (wide ? 9 : 10) * s;
      final clipper = _NotchClipper(at: cut, radius: notch, horizontal: wide);
      return DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: AppColors.black.withValues(alpha: 0.45), blurRadius: 24 * s, offset: Offset(0, 10 * s)),
          ],
        ),
        child: ClipPath(
          clipper: clipper,
          child: ColoredBox(
            color: _paper,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Marca d'água do escudo do mandante, bem apagada.
                CustomPaint(painter: _GuillochePainter(color: _ink.withValues(alpha: 0.035))),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _Main(args: args)),
                      _Perforation(horizontal: false, inset: notch),
                      SizedBox(width: stub - 1, child: _Stub(args: args)),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _Main(args: args)),
                      _Perforation(horizontal: true, inset: notch),
                      SizedBox(height: stub - 1, child: _Stub(args: args)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Recorta os semicírculos nas duas bordas, na altura do picote.
class _NotchClipper extends CustomClipper<Path> {
  final double at;
  final double radius;
  final bool horizontal;

  const _NotchClipper({required this.at, required this.radius, required this.horizontal});

  @override
  Path getClip(Size size) {
    final paper = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius * 0.5)));
    final holes = Path();
    if (horizontal) {
      holes
        ..addOval(Rect.fromCircle(center: Offset(at, 0), radius: radius))
        ..addOval(Rect.fromCircle(center: Offset(at, size.height), radius: radius));
    } else {
      holes
        ..addOval(Rect.fromCircle(center: Offset(0, at), radius: radius))
        ..addOval(Rect.fromCircle(center: Offset(size.width, at), radius: radius));
    }
    return Path.combine(PathOperation.difference, paper, holes);
  }

  @override
  bool shouldReclip(covariant _NotchClipper old) =>
      old.at != at || old.radius != radius || old.horizontal != horizontal;
}

/// Linhas finas onduladas de papel-moeda.
class _GuillochePainter extends CustomPainter {
  final Color color;

  const _GuillochePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (var y = -20.0; y < size.height + 20; y += 7) {
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 12) {
        path.quadraticBezierTo(x + 3, y + ((x ~/ 12).isEven ? 3 : -3), x + 6, y);
        path.quadraticBezierTo(x + 9, y + ((x ~/ 12).isEven ? -3 : 3), x + 12, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GuillochePainter old) => old.color != color;
}

/// O picote: tracejado entre os dois recortes.
class _Perforation extends StatelessWidget {
  final bool horizontal;
  final double inset;

  const _Perforation({required this.horizontal, required this.inset});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: horizontal ? double.infinity : 1,
      height: horizontal ? 1 : double.infinity,
      child: CustomPaint(painter: _DashPainter(horizontal: horizontal, inset: inset * 1.4)),
    );
  }
}

class _DashPainter extends CustomPainter {
  final bool horizontal;
  final double inset;

  const _DashPainter({required this.horizontal, required this.inset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ink.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    final length = horizontal ? size.width : size.height;
    for (var d = inset; d < length - inset; d += 7) {
      final end = (d + 4).clamp(0, length - inset).toDouble();
      if (horizontal) {
        canvas.drawLine(Offset(d, 0.5), Offset(end, 0.5), paint);
      } else {
        canvas.drawLine(Offset(0.5, d), Offset(0.5, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.horizontal != horizontal || old.inset != inset;
}

/// Corpo da cédula: cabeçalho, confronto, título e a lista.
class _Main extends StatelessWidget {
  final VoteCallArgs args;

  const _Main({required this.args});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final wide = args.wide;
    final k = wide ? 0.74 * s : (args.story ? 1.12 : (args.square ? 0.78 : 1.0));
    final pad = (wide ? 12 : 14) * k;
    final twoColumns = wide || args.square || (!args.story && args.data.athletes.length > 3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(args: args, scale: k),
        // Faixa nas cores dos dois times.
        SizedBox(
          height: 4 * k,
          child: Row(
            children: [
              Expanded(child: ColoredBox(color: args.sideColor(ArtSide.home))),
              Expanded(child: ColoredBox(color: args.sideColor(ArtSide.away))),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 10 * k, pad, 0),
          child: _Matchup(args: args, scale: k),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, (args.story ? 18 : 10) * k, pad, 2 * k),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  args.texts.headline,
                  maxLines: 1,
                  style: ArtFonts.displayStyle(32 * k, _ink, spacing: 0.6, height: 1.1),
                ),
              ),
              SizedBox(height: 2 * k),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_box_outlined, size: 12 * k, color: _muted),
                  SizedBox(width: 4 * k),
                  Text(
                    args.texts.ballotHint,
                    style: ArtFonts.textStyle(10.5 * k, _muted, weight: FontWeight.w800, spacing: 2),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, 6 * k, pad, 8 * k),
            child: _List(args: args, scale: k, columns: twoColumns ? 2 : 1),
          ),
        ),
      ],
    );
  }
}

/// Faixa escura: "CÉDULA DE VOTAÇÃO" e a competição, com as logos.
class _Header extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _Header({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final k = scale;
    final logos = args.match.championshipLogos;
    return Container(
      color: _ink,
      padding: EdgeInsets.symmetric(horizontal: 14 * k, vertical: 9 * k),
      child: Row(
        children: [
          if (logos.isNotEmpty) ...[
            ArtChampionshipLogos(urls: logos, height: 30 * k),
            SizedBox(width: 10 * k),
          ] else ...[
            Icon(Icons.how_to_vote_rounded, size: 26 * k, color: args.colors.accent),
            SizedBox(width: 10 * k),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  args.texts.ballot,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ArtFonts.textStyle(10 * k, args.colors.accent, weight: FontWeight.w800, spacing: 2.6),
                ),
                SizedBox(height: 1 * k),
                Text(
                  args.texts.championship,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ArtFonts.displayStyle(17 * k, AppColors.white, spacing: 0.6, height: 1.15),
                ),
              ],
            ),
          ),
          SizedBox(width: 8 * k),
          ArtStatusChip(status: args.match.status, scale: 0.95 * k),
        ],
      ),
    );
  }
}

/// Confronto em linha: escudo, nome, placar, nome e escudo.
class _Matchup extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _Matchup({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final k = scale;
    // Nome em até 3 linhas que encolhe inteiro (sem quebrar a palavra).
    Widget name(ArtSide side) => SizedBox(
          height: 40 * k,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: side == ArtSide.home ? Alignment.centerLeft : Alignment.centerRight,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 104 * k),
              child: Text(
                args.team(side).name.toUpperCase(),
                maxLines: 3,
                textAlign: side == ArtSide.home ? TextAlign.left : TextAlign.right,
                style: ArtFonts.displayStyle(14 * k, _ink, spacing: 0.3, height: 1.08),
              ),
            ),
          ),
        );
    Widget crest(ArtSide side) =>
        ArtTeamCrest(team: args.team(side), size: 38 * k, color: args.sideColor(side), plain: true);
    return Row(
      children: [
        crest(ArtSide.home),
        SizedBox(width: 8 * k),
        Expanded(child: name(ArtSide.home)),
        SizedBox(width: 8 * k),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10 * k, vertical: 2 * k),
          decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(6 * k)),
          child: Text(
            voteCallScore(args.match, separator: 'x'),
            style: ArtFonts.displayStyle(22 * k, AppColors.white, spacing: 0.8, height: 1.2),
          ),
        ),
        SizedBox(width: 8 * k),
        Expanded(child: name(ArtSide.away)),
        SizedBox(width: 8 * k),
        crest(ArtSide.away),
      ],
    );
  }
}

/// Lista dos candidatos (1 ou 2 colunas); sem ninguém, linhas em branco.
class _List extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;
  final int columns;

  const _List({required this.args, required this.scale, required this.columns});

  @override
  Widget build(BuildContext context) {
    final k = scale;
    final athletes = args.data.athletes;
    final slots = athletes.isEmpty ? (columns == 2 ? 4 : 3) : athletes.length;
    final perColumn = (slots / columns).ceil();
    final others = args.texts.others;
    return LayoutBuilder(builder: (context, box) {
      final footer = others.isEmpty ? 0.0 : 16 * k;
      final rowHeight = ((box.maxHeight - footer) / perColumn).clamp(0.0, 44 * k).toDouble();
      Widget column(int from) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = from; i < from + perColumn && i < slots; i++)
                SizedBox(
                  height: rowHeight,
                  child: _Row(
                    args: args,
                    athlete: athletes.isEmpty ? null : athletes[i],
                    scale: (rowHeight / (40 * k)).clamp(0.5, 1.0) * k,
                    last: i == from + perColumn - 1 || i == slots - 1,
                  ),
                ),
            ],
          );
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (columns == 1)
            column(0)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: column(0)),
                SizedBox(width: 12 * k),
                Expanded(child: column(perColumn)),
              ],
            ),
          if (others.isNotEmpty)
            SizedBox(
              height: footer,
              child: Center(
                child: Text(
                  others,
                  style: ArtFonts.textStyle(10 * k, _muted, weight: FontWeight.w800, spacing: 1.6),
                ),
              ),
            ),
        ],
      );
    });
  }
}

/// Uma linha: caixinha, foto com o anel do time, nome, posição e a sigla do
/// time na cor dele; sem atleta, a linha em branco para preencher.
class _Row extends StatelessWidget {
  final VoteCallArgs args;
  final VoteCallAthlete? athlete;
  final double scale;
  final bool last;

  const _Row({required this.args, required this.athlete, required this.scale, required this.last});

  @override
  Widget build(BuildContext context) {
    final k = scale;
    final l10n = AppLocalizations.of(context);
    final a = athlete;
    final box = Container(
      width: 17 * k,
      height: 17 * k,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: _ink, width: 1.8 * k),
        borderRadius: BorderRadius.circular(3 * k),
      ),
    );
    final Widget content;
    if (a == null) {
      content = Row(
        children: [
          box,
          SizedBox(width: 10 * k),
          Expanded(
            child: Align(
              alignment: const Alignment(0, 0.5),
              child: Container(height: 1.2, color: _ink.withValues(alpha: 0.4)),
            ),
          ),
        ],
      );
    } else {
      final color = args.sideColor(a.side);
      final team = args.team(a.side);
      final subtitle = [
        if (a.position != null) playerPositionLabel(l10n, a.position!).toUpperCase(),
        if (a.goals > 0) '⚽ ${a.goals}',
      ].join('  ·  ');
      content = Row(
        children: [
          box,
          SizedBox(width: 10 * k),
          VoteCallAvatar(athlete: a, size: 30 * k, ring: color, accent: args.colors.accent, goalBadge: false),
          SizedBox(width: 9 * k),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // O nome inteiro: encolhe em vez de cortar (coluna estreita).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    a.shortName.toUpperCase(),
                    maxLines: 1,
                    style: ArtFonts.displayStyle(15 * k, _ink, spacing: 0.3, height: 1.15),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ArtFonts.textStyle(8.5 * k, _muted, weight: FontWeight.w800, spacing: 1),
                  ),
              ],
            ),
          ),
          SizedBox(width: 6 * k),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6 * k, vertical: 1.5 * k),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4 * k),
              // Time de cor clara (branco) não some no papel.
              border: isLightColor(color) ? Border.all(color: _ink, width: 1 * k) : null,
            ),
            child:
                Text(team.abbreviation, style: ArtFonts.displayStyle(11 * k, artOn(color), spacing: 0.8, height: 1.2)),
          ),
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: _ink.withValues(alpha: 0.12))),
      ),
      child: content,
    );
  }
}

/// Canhoto: o carimbo "VOTE NO APP" e o QR com "APONTE A CÂMERA E VOTE".
class _Stub extends StatelessWidget {
  final VoteCallArgs args;

  const _Stub({required this.args});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final wide = args.wide;
    final k = wide ? 0.74 * s : (args.story ? 1.2 : (args.square ? 0.8 : 1.0));
    final stampColor = _stampColor(args);
    final stamp = Transform.rotate(
      angle: -0.16,
      child: Container(
        padding: EdgeInsets.all(2.5 * k),
        decoration: BoxDecoration(
          border: Border.all(color: stampColor.withValues(alpha: 0.85), width: 2.2 * k),
          borderRadius: BorderRadius.circular(8 * k),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10 * k, vertical: 4 * k),
          decoration: BoxDecoration(
            border: Border.all(color: stampColor.withValues(alpha: 0.85), width: 1 * k),
            borderRadius: BorderRadius.circular(5 * k),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                args.texts.stamp,
                style: ArtFonts.displayStyle(20 * k, stampColor.withValues(alpha: 0.9), spacing: 1.2, height: 1.15),
              ),
              Text(
                '★  ARENA FOOTBALL  ★',
                style: ArtFonts.textStyle(7.5 * k, stampColor.withValues(alpha: 0.9),
                    weight: FontWeight.w800, spacing: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
    final qr = args.qr;
    final scan = qr == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ArtQrCode(data: qr, size: (wide ? 62 : 64) * k),
              SizedBox(height: 4 * k),
              SizedBox(
                width: (wide ? 92 : 110) * k,
                child: Text(
                  args.texts.scan,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: ArtFonts.textStyle(8.5 * k, _ink, weight: FontWeight.w800, spacing: 0.8, height: 1.05),
                ),
              ),
            ],
          );
    final content = wide
        ? Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [stamp, if (scan != null) scan],
          )
        : Row(
            mainAxisAlignment: scan == null ? MainAxisAlignment.center : MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: stamp)),
              if (scan != null) ...[SizedBox(width: 12 * k), scan],
            ],
          );
    return Padding(
      padding: EdgeInsets.all(8 * k),
      child: FittedBox(fit: BoxFit.scaleDown, child: wide ? content : SizedBox(width: 280 * k, child: content)),
    );
  }

  /// Carimbo na cor do mandante (escura o bastante para o papel claro).
  static Color _stampColor(VoteCallArgs args) {
    for (final c in [args.theme.home, args.theme.away]) {
      if (c.computeLuminance() < 0.35) return c;
    }
    return const Color(0xFFB3261E);
  }
}
