import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/art_photo_framing.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/champion/champion_title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Líder": o artilheiro (ou o rei das assistências) em destaque — recortado
/// sem fundo quando há recorte, senão a foto sangrada —, o número gigante,
/// nome e time; embaixo, os seguintes em linhas. Empate no 1º = os líderes
/// lado a lado.
class StatsLeaderArt extends StatelessWidget {
  final StatsArtLayout layout;

  const StatsLeaderArt(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final data = layout.data;
    final leaders = data.leaders;
    final restCount = layout.square ? 3 : 4;
    final rest = data.after(leaders.length).take(restCount).toList();
    final hero = leaders.isEmpty
        ? const SizedBox.shrink()
        : leaders.length > 1
            ? _TiedHero(layout: layout, leaders: leaders)
            : _SingleHero(layout: layout, row: leaders.first);

    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 16 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.size.width * 0.38,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatsArtHeader(layout, titleSize: 20, alignStart: true),
                  SizedBox(height: 8 * s),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: StatsArtLines(layout, rows: rest, maxRowHeight: 26),
                    ),
                  ),
                  SizedBox(height: 6 * s),
                  StatsArtFooter(layout, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(child: hero),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18 * s, (layout.story ? 46 : 16) * s, 18 * s, 6 * s),
            child: Column(
              children: [
                StatsArtHeader(layout, titleSize: layout.square ? 20 : 24),
                SizedBox(height: 10 * s),
                Expanded(flex: layout.story ? 7 : 6, child: hero),
                if (rest.isNotEmpty) ...[
                  SizedBox(height: 8 * s),
                  Expanded(
                    flex: layout.story ? 4 : (layout.square ? 3 : 4),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: StatsArtLines(layout, rows: rest, maxRowHeight: layout.story ? 46 : 34),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Container(
          color: AppColors.black.withValues(alpha: 0.3),
          padding: EdgeInsets.fromLTRB(16 * s, 8 * s, 16 * s, (layout.story ? 30 : 10) * s),
          width: double.infinity,
          child: StatsArtFooter(layout),
        ),
      ],
    );
  }
}

/// Fundo do cartão do líder: escuro com o brilho na cor do time.
BoxDecoration _heroDecoration(StatsArtLayout layout, Color team) => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(team, AppColors.black, 0.5)!, layout.colors.deep],
      ),
      borderRadius: BorderRadius.circular(16 * layout.s),
      border: Border.all(color: layout.colors.accent, width: 1.5 * layout.s),
      boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 14 * layout.s)],
    );

/// O número gigante com a unidade ao lado ("12 GOLS").
class _BigValue extends StatelessWidget {
  final StatsArtLayout layout;
  final int value;
  final double size;

  const _BigValue({required this.layout, required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('$value', style: artHeadlineStyle(1, size, layout.colors.accent).copyWith(height: 0.95)),
        SizedBox(width: 4 * s),
        Padding(
          padding: EdgeInsets.only(bottom: size * 0.12),
          child: Text(
            statsArtUnit(l10n, layout.data, value).toUpperCase(),
            style: ArtFonts.displayStyle(size * 0.26, AppColors.white, spacing: 0.6 * s),
          ),
        ),
      ],
    );
  }
}

/// Um líder: o atleta à direita (recorte ou foto sangrada) e, à esquerda,
/// "ARTILHEIRO", o número, o nome e o time.
class _SingleHero extends StatelessWidget {
  final StatsArtLayout layout;
  final StatsArtRow row;

  const _SingleHero({required this.layout, required this.row});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final team = layout.teamColor(row);
    final ground = Color.lerp(Color.lerp(team, AppColors.black, 0.5)!, layout.colors.deep, 0.6)!;
    final hasCutout = row.cutoutUrl.isNotEmpty;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final crest = math.min(h * 0.9, w * 0.7);
      final textWidth = w * 0.54;
      final valueSize = math.min(h * 0.36, textWidth * 0.5);
      return Container(
        decoration: _heroDecoration(layout, team),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Escudo gigante apagado atrás do atleta.
            Positioned(
              right: -crest * 0.18,
              top: -crest * 0.08,
              child: Opacity(
                opacity: 0.14,
                child: ArtTeamCrest(team: row.team, size: crest, color: team, plain: true),
              ),
            ),
            // Brilho na cor do time atrás do atleta.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.5, 0.2),
                    radius: 0.8,
                    colors: [team.withValues(alpha: 0.55), team.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: hasCutout ? h * 0.04 : 0,
              bottom: 0,
              width: w * 0.58,
              child: ArtPhotoFramingScope(
                framing: ArtPhotoFraming.centered,
                cutout: hasCutout ? row.cutoutUrl : null,
                child: ArtPlayerCutout(
                  fallback: Stack(
                    fit: StackFit.expand,
                    children: [
                      ArtBleedPhoto(
                        url: row.photoUrl,
                        initials: row.initials,
                        color: team,
                        ground: ground,
                        tint: team,
                        fadeFrom: 0.55,
                      ),
                      // Some à esquerda, sob o texto.
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            stops: const [0, 0.4],
                            colors: [ground, ground.withValues(alpha: 0)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12 * s,
              top: 10 * s,
              bottom: 10 * s,
              width: textWidth,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: textWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.workspace_premium_rounded, size: 14 * s, color: layout.colors.accent),
                          SizedBox(width: 3 * s),
                          Flexible(
                            child: Text(
                              statsArtLeaderTitle(l10n, layout.data).toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ArtFonts.textStyle(11 * s, layout.colors.accent,
                                  weight: FontWeight.w800, spacing: 1.2 * s),
                            ),
                          ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _BigValue(layout: layout, value: row.value, size: valueSize),
                      ),
                      SizedBox(height: 4 * s),
                      artBigName(s, row.name, layout.story ? 26 : 20, align: TextAlign.start, maxLines: 2),
                      SizedBox(height: 5 * s),
                      StatsArtTeamLine(layout: layout, row: row, size: 10 * s),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Empate no 1º: os líderes lado a lado (foto, nome e time) e o número.
class _TiedHero extends StatelessWidget {
  final StatsArtLayout layout;
  final List<StatsArtRow> leaders;

  const _TiedHero({required this.layout, required this.leaders});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final photo = math.min(h * 0.38, (w - 24 * s) / leaders.length * 0.72);
      return Container(
        decoration: _heroDecoration(layout, layout.teamColor(leaders.first)),
        padding: EdgeInsets.all(10 * s),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: w - 20 * s,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  statsArtLeaderTitle(l10n, layout.data).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: artHeadlineStyle(s, layout.story ? 22 : 17, layout.colors.accent),
                ),
                SizedBox(height: 8 * s),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final row in leaders)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3 * s),
                          child: Column(
                            children: [
                              StatsArtPhoto(
                                  layout: layout, row: row, size: photo, ring: layout.colors.accent, ringWidth: 3),
                              SizedBox(height: 5 * s),
                              artBigName(s, row.name, leaders.length > 2 ? 12 : 15, maxLines: 2),
                              SizedBox(height: 3 * s),
                              StatsArtTeamLine(layout: layout, row: row, size: 8 * s, center: true),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 6 * s),
                _BigValue(layout: layout, value: leaders.first.value, size: math.min(h * 0.22, 64 * s)),
              ],
            ),
          ),
        ),
      );
    });
  }
}
