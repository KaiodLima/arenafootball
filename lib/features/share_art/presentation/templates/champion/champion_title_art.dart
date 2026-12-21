import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/champion_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_crest_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_podium_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_trophy_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

// Arte do campeão da competição (card "Campeão" do feed e o banner do detalhe
// da competição encerrada). Mesma superfície de tamanho fixo das outras
// artes: medidas proporcionais ([ChampionArtArgs.s]), fontes Anton + Barlow
// Condensed e o fundo da arte do evento (degradê, raios e grão).

/// Modelos da arte do campeão.
enum ChampionArtTemplate { champion, trophy, podium }

/// A arte no [template] e no [format] pedidos.
class ChampionTitleArt extends StatelessWidget {
  final ChampionArtData data;
  final ChampionArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const ChampionTitleArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    required this.colors,
    this.showQr = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final args = ChampionArtArgs(
      data: data,
      format: format,
      colors: colors,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventArtBackground(EventArtArgs(
              data: const EventResultArtData(eventId: '', title: ''),
              format: format,
              colors: colors,
            )),
            switch (template) {
              ChampionArtTemplate.champion => ChampionCrestArt(args),
              ChampionArtTemplate.trophy => ChampionTrophyArt(args),
              // Sem vice não há pódio: vira o "Campeão".
              ChampionArtTemplate.podium => data.runnerUp == null ? ChampionCrestArt(args) : ChampionPodiumArt(args),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class ChampionArtArgs {
  final ChampionArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const ChampionArtArgs({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;
}

/// Ouro e prata do pódio.
const Color championGold = AppColors.gold;
final Color championSilver = eventMedalColors[1];

/// Escudo do time num aro de medalha com sombra (sem escudo, o desenhado com as iniciais).
class ChampionArtCrest extends StatelessWidget {
  final ArtTeam team;
  final double size;
  final Color ring;

  const ChampionArtCrest({super.key, required this.team, required this.size, this.ring = championGold});

  @override
  Widget build(BuildContext context) {
    final color = colorOf(team);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.045),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(ring, AppColors.white, 0.35)!, ring, Color.lerp(ring, AppColors.black, 0.35)!],
        ),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.4), blurRadius: size * 0.16)],
      ),
      child: ArtTeamCrest(team: team, size: size * 0.91, color: color),
    );
  }

  /// Cor do escudo substituto.
  static Color colorOf(ArtTeam team) => colorFromHex(team.primaryColor) ?? AppColors.primaryMedium;
}

/// Logo(s) + nome da competição e a temporada.
class ChampionArtCompetition extends StatelessWidget {
  final ChampionArtArgs args;
  final CrossAxisAlignment alignment;
  final double logoHeight;

  const ChampionArtCompetition(this.args,
      {super.key, this.alignment = CrossAxisAlignment.center, this.logoHeight = 34});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    final align = alignment == CrossAxisAlignment.start ? TextAlign.start : TextAlign.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        if (data.logos.isNotEmpty) ...[
          ArtChampionshipLogos(urls: data.logos, height: logoHeight * s),
          SizedBox(height: 6 * s),
        ],
        if (data.championship.isNotEmpty)
          Text(
            data.championship.toUpperCase(),
            textAlign: align,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(14 * s, AppColors.white, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        if (data.season.isNotEmpty)
          Text(
            l10n.championCardSeason(data.season).toUpperCase(),
            textAlign: align,
            style: ArtFonts.textStyle(10.5 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1.6 * s),
          ),
      ],
    );
  }
}

/// "VICE: TIME" discreto.
class ChampionArtRunnerUp extends StatelessWidget {
  final ChampionArtArgs args;
  final TextAlign align;

  const ChampionArtRunnerUp(this.args, {super.key, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final runnerUp = args.data.runnerUp;
    if (runnerUp == null) return const SizedBox.shrink();
    return Text(
      AppLocalizations.of(context).championshipRunnerUp(runnerUp.name).toUpperCase(),
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ArtFonts.textStyle(11 * args.s, AppColors.white.withValues(alpha: 0.75),
          weight: FontWeight.w700, spacing: 1.2 * args.s),
    );
  }
}

/// Rodapé: a marca com o QR (link do card de campeão).
class ChampionArtFooter extends StatelessWidget {
  final ChampionArtArgs args;
  final MainAxisAlignment alignment;

  const ChampionArtFooter(this.args, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) =>
      ArtBranding(color: AppColors.white, scale: args.s, qrData: args.qr, alignment: alignment);
}

/// Confete (sempre o mesmo, pela semente) nas cores da paleta e branco.
class ChampionConfetti extends StatelessWidget {
  final ArtColors colors;
  final double scale;
  final int count;

  const ChampionConfetti({super.key, required this.colors, required this.scale, this.count = 46});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(painter: _ConfettiPainter(colors: colors, scale: scale, count: count)),
      );
}

class _ConfettiPainter extends CustomPainter {
  final ArtColors colors;
  final double scale;
  final int count;

  const _ConfettiPainter({required this.colors, required this.scale, required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final palette = [colors.accent, AppColors.white, colors.accent2, colors.accent];
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      // Mais confete no alto, rareando para baixo.
      final y = math.pow(random.nextDouble(), 1.6) * size.height;
      final w = (3 + random.nextDouble() * 4) * scale;
      final h = (6 + random.nextDouble() * 6) * scale;
      final paint = Paint()..color = palette[i % palette.length].withValues(alpha: 0.35 + random.nextDouble() * 0.4);
      canvas
        ..save()
        ..translate(x, y.toDouble())
        ..rotate(random.nextDouble() * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: h), Radius.circular(w / 3)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.scale != scale || oldDelegate.count != count;
}

/// Texto em Anton dourado com sombra ("CAMPEÃO", "É CAMPEÃO!").
TextStyle championHeadlineStyle(ChampionArtArgs args, double size, {Color? color}) =>
    artHeadlineStyle(args.s, size, color ?? args.colors.accent);

/// Título em Anton com sombra, na escala [s] da arte (comum às artes de campeão).
TextStyle artHeadlineStyle(double s, double size, Color color) =>
    ArtFonts.displayStyle(size * s, color, height: 1, spacing: 1.2 * s).copyWith(
      shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.45), offset: Offset(0, 3 * s), blurRadius: 6)],
    );

/// Nome do time em Anton branco (até [maxLines] linhas).
Widget championTeamName(ChampionArtArgs args, String name, double size,
        {TextAlign align = TextAlign.center, int maxLines = 3}) =>
    artBigName(args.s, name, size, align: align, maxLines: maxLines);

/// Nome em Anton branco com sombra, em maiúsculas (time, participante).
Widget artBigName(double s, String name, double size, {TextAlign align = TextAlign.center, int maxLines = 3}) => Text(
      name.toUpperCase(),
      textAlign: align,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: ArtFonts.displayStyle(size * s, AppColors.white, height: 1.04, spacing: 0.4).copyWith(
        shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
      ),
    );
