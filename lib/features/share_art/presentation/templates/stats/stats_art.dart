import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_photo_framing.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player/player_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_leader_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_podium_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_table_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes da artilharia e das assistências. Mesma superfície de tamanho fixo
// das outras artes: medidas proporcionais ([StatsArtLayout.s]), fontes Anton
// + Barlow Condensed e o fundo da arte do evento.

/// Modelos da arte do ranking.
enum StatsArtTemplate { leader, podium, table }

/// Paletas: "Times" (cores do líder e do 2º) e as fixas.
const List<ArtPalette> statsArtPalettes = ArtPalette.values;

/// Tema da paleta "Times": o time do líder e o do 2º.
ArtTheme statsArtTheme(StatsArtData data) {
  final rows = data.rows;
  if (rows.isEmpty) {
    return const ArtTheme(
      brandDark: AppColors.primaryDark,
      brand: AppColors.primary,
      accent: AppColors.gold,
      home: AppColors.primary,
      away: AppColors.primaryDark,
    );
  }
  return ArtTheme.of(rows.first.team, rows.length > 1 ? rows[1].team : rows.first.team);
}

/// "gols"/"assistências" para o número [count].
String statsArtUnit(AppLocalizations l10n, StatsArtData data, int count) =>
    data.isGoals ? l10n.statsArtGoalsUnit(count) : l10n.statsArtAssistsUnit(count);

/// "ARTILHEIRO(S)" / "REI(S) DAS ASSISTÊNCIAS".
String statsArtLeaderTitle(AppLocalizations l10n, StatsArtData data) => data.isGoals
    ? (data.tied ? l10n.statsArtTopScorers : l10n.statsArtTopScorer)
    : (data.tied ? l10n.statsArtTopAssists : l10n.statsArtTopAssist);

/// A arte no [template] e no [format] pedidos. Pódio com menos de 2 atletas
/// vira o Líder.
class StatsArt extends StatelessWidget {
  final StatsArtData data;
  final StatsArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const StatsArt({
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
    final layout = StatsArtLayout(
      data: data,
      format: format,
      colors: colors,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    final effective = template == StatsArtTemplate.podium && data.rows.length < 2 ? StatsArtTemplate.leader : template;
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
            switch (effective) {
              StatsArtTemplate.leader => StatsLeaderArt(layout),
              StatsArtTemplate.podium => StatsPodiumArt(layout),
              StatsArtTemplate.table => StatsTableArt(layout),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class StatsArtLayout {
  final StatsArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const StatsArtLayout({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Cor do time na arte (sem cor = um tom da paleta).
  Color teamColor(StatsArtRow row) => ArtTheme.teamColor(row.team, Color.lerp(colors.base, AppColors.white, 0.15)!);

  /// Ouro, prata e bronze pela posição.
  Color medalOf(int position) => eventMedalColors[(position - 1).clamp(0, 2)];
}

/// Cabeçalho: logos da competição, selo "ARTILHARIA"/"ASSISTÊNCIAS", a
/// competição (ou "GERAL") em Anton e a região · temporada embaixo.
class StatsArtHeader extends StatelessWidget {
  final StatsArtLayout layout;
  final double titleSize;
  final bool alignStart;

  const StatsArtHeader(this.layout, {super.key, required this.titleSize, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final data = layout.data;
    final subtitle = [data.region, data.season].where((t) => t.isNotEmpty).join('  ·  ');
    final align = alignStart ? TextAlign.start : TextAlign.center;
    final seal = data.isGoals ? l10n.matchesTopScorers : l10n.matchesAssists;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (data.logoUrls.isNotEmpty) ...[
          ArtChampionshipLogos(urls: data.logoUrls, height: (layout.square || layout.wide ? 24 : 32) * s),
          SizedBox(height: 6 * s),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
            decoration: BoxDecoration(color: layout.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  data.isGoals ? Icons.sports_soccer_rounded : Icons.assistant_rounded,
                  size: 11 * s,
                  color: AppColors.black,
                ),
                SizedBox(width: 4 * s),
                Text(
                  seal.toUpperCase(),
                  style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5 * s),
        // Nome longo encolhe até caber (em vez de cortar com "…").
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignStart ? Alignment.centerLeft : Alignment.center,
          child: Text(
            (data.isGeneral ? l10n.statsGeneral : data.championship).toUpperCase(),
            textAlign: align,
            maxLines: 1,
            style: ArtFonts.displayStyle(titleSize * s, AppColors.white, height: 1.02, spacing: 0.4).copyWith(
              shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
            ),
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          SizedBox(height: 2 * s),
          Text(
            subtitle.toUpperCase(),
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(11 * s, layout.colors.accent, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ],
      ],
    );
  }
}

/// Rodapé: a marca (com o QR do app).
class StatsArtFooter extends StatelessWidget {
  final StatsArtLayout layout;
  final MainAxisAlignment alignment;

  const StatsArtFooter(this.layout, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) =>
      ArtBranding(color: AppColors.white, scale: layout.s, qrData: layout.qr, alignment: alignment);
}

/// Foto do atleta num círculo com aro (sem foto, as iniciais na cor do time).
class StatsArtPhoto extends StatelessWidget {
  final StatsArtLayout layout;
  final StatsArtRow row;
  final double size;
  final Color ring;
  final double ringWidth;

  const StatsArtPhoto({
    super.key,
    required this.layout,
    required this.row,
    required this.size,
    required this.ring,
    this.ringWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    final inner = math.max(0.0, size - 2 * ringWidth * layout.s);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth * layout.s),
      decoration: BoxDecoration(
        color: ring,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: size * 0.12)],
      ),
      child: ClipOval(
        child: SizedBox(
          width: inner,
          height: inner,
          child: ArtPhotoFramingScope(
            framing: ArtPhotoFraming.centered,
            child: ArtPlayerPhoto(url: row.photoUrl, initials: row.initials, color: layout.teamColor(row)),
          ),
        ),
      ),
    );
  }
}

/// Sigla da posição do atleta ("ATA"); vazio sem posição.
String statsArtPositionAbbr(AppLocalizations l10n, StatsArtRow row) {
  final position = PlayerPosition.fromKey(row.positionKey);
  return position == null ? '' : playerPositionAbbr(l10n, position);
}

/// Escudo pequeno + nome do time (encolhe para caber).
class StatsArtTeamLine extends StatelessWidget {
  final StatsArtLayout layout;
  final StatsArtRow row;
  final double size;
  final Color color;
  final bool center;

  const StatsArtTeamLine({
    super.key,
    required this.layout,
    required this.row,
    required this.size,
    this.color = AppColors.white,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final abbr = statsArtPositionAbbr(l10n, row);
    final text = [row.team.name, if (abbr.isNotEmpty) abbr].where((t) => t.isNotEmpty).join('  ·  ');
    return Row(
      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        ArtTeamCrest(team: row.team, size: size * 1.5, color: layout.teamColor(row)),
        SizedBox(width: 4 * s),
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(size, color, weight: FontWeight.w700, spacing: 0.5 * s),
          ),
        ),
      ],
    );
  }
}

/// Lista compacta: posição, foto, nome + time e o número em Anton. Cada linha
/// com a altura que cabe no espaço (até [maxRowHeight]); o 1º dourado.
class StatsArtLines extends StatelessWidget {
  final StatsArtLayout layout;
  final List<StatsArtRow> rows;
  final double maxRowHeight;

  const StatsArtLines(this.layout, {super.key, required this.rows, this.maxRowHeight = 40});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    return LayoutBuilder(builder: (context, box) {
      if (rows.isEmpty) return const SizedBox.shrink();
      final gap = 3 * s;
      final available = box.maxHeight.isFinite ? box.maxHeight : maxRowHeight * s * rows.length;
      final row = math.max(14 * s, math.min(maxRowHeight * s, (available - gap * (rows.length - 1)) / rows.length));
      final font = math.min(row * 0.36, 13 * s);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            _Line(layout: layout, row: rows[i], height: row, font: font),
          ],
        ],
      );
    });
  }
}

class _Line extends StatelessWidget {
  final StatsArtLayout layout;
  final StatsArtRow row;
  final double height;
  final double font;

  const _Line({required this.layout, required this.row, required this.height, required this.font});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final first = row.position == 1;
    final accent = layout.colors.accent;
    return LayoutBuilder(builder: (context, box) {
      // Coluna estreita (duas colunas na paisagem): sem a foto, o nome cabe.
      final photo = box.maxWidth > height * 5.5;
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: first ? accent.withValues(alpha: 0.22) : AppColors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(height * 0.24),
          border: first ? Border.all(color: accent, width: 1 * s) : null,
        ),
        padding: EdgeInsets.only(right: 8 * s),
        child: Row(
          children: [
            Container(width: 3 * s, color: layout.teamColor(row)),
            SizedBox(
              width: height * 0.85,
              child: Text(
                '${row.position}º',
                textAlign: TextAlign.center,
                maxLines: 1,
                style: ArtFonts.displayStyle(font * 1.1, first ? accent : AppColors.white),
              ),
            ),
            if (photo) ...[
              StatsArtPhoto(
                layout: layout,
                row: row,
                size: height * 0.8,
                ring: first ? accent : layout.teamColor(row),
                ringWidth: 1.5,
              ),
              SizedBox(width: 6 * s),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ArtFonts.textStyle(font, AppColors.white, weight: FontWeight.w800, spacing: 0.3 * s),
                  ),
                  if (height > 22 * s)
                    StatsArtTeamLine(
                      layout: layout,
                      row: row,
                      size: font * 0.7,
                      color: AppColors.white.withValues(alpha: 0.75),
                    ),
                ],
              ),
            ),
            SizedBox(width: 6 * s),
            Text('${row.value}', style: ArtFonts.displayStyle(font * 1.5, first ? accent : AppColors.white)),
          ],
        ),
      );
    });
  }
}
