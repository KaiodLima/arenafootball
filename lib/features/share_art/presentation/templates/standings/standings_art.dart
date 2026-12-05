import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_rules.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/standings_table.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_leader_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_podium_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_table_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes da classificação de um grupo. Mesma superfície de tamanho fixo das
// outras artes: medidas proporcionais ([StandingsArtLayout.s]), fontes Anton
// + Barlow Condensed e o fundo da arte do evento.

/// Modelos da arte da classificação.
enum StandingsArtTemplate { table, leader, podium }

/// Paletas: "Times" (cores do líder e do 2º) e as fixas.
const List<ArtPalette> standingsArtPalettes = ArtPalette.values;

/// Tema da paleta "Times": o líder e o 2º (o 2º só se distingue do líder).
ArtTheme standingsArtTheme(StandingsArtData data) {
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

/// A arte no [template] e no [format] pedidos.
class StandingsArt extends StatelessWidget {
  final StandingsArtData data;
  final StandingsArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const StandingsArt({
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
    final layout = StandingsArtLayout(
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
              StandingsArtTemplate.table => StandingsTableArt(layout),
              StandingsArtTemplate.leader => StandingsLeaderArt(layout),
              StandingsArtTemplate.podium => StandingsPodiumArt(layout),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class StandingsArtLayout {
  final StandingsArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const StandingsArtLayout({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Cor do time na arte (sem cor = um tom da paleta).
  Color teamColor(StandingsArtRow row) => ArtTheme.teamColor(row.team, Color.lerp(colors.base, AppColors.white, 0.15)!);

  /// Ouro, prata e bronze pela posição.
  Color medalOf(int position) => eventMedalColors[(position - 1).clamp(0, 2)];
}

/// Faixa da zona na arte (as mesmas cores da tela).
Color standingsArtZoneColor(GroupZone zone) => groupZoneColor(zone);

/// Texto da legenda de uma faixa.
String standingsArtZoneLabel(AppLocalizations l10n, GroupZone zone, String nextPhase) => switch (zone) {
      GroupZone.qualified => nextPhase.isEmpty ? l10n.standingsQualifiedLegend : l10n.standingsQualifiedFor(nextPhase),
      GroupZone.playoff => l10n.standingsPlayoffLegend,
      _ => l10n.standingsEliminatedLegend,
    };

/// Cabeçalho: logos do campeonato, selo "CLASSIFICAÇÃO", o grupo em Anton
/// e o campeonato (ou a região) embaixo.
class StandingsArtHeader extends StatelessWidget {
  final StandingsArtLayout layout;
  final double titleSize;
  final bool alignStart;

  const StandingsArtHeader(this.layout, {super.key, required this.titleSize, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final data = layout.data;
    final subtitle = [
      if (data.championship.isNotEmpty) data.championship else data.region,
      if (data.season.isNotEmpty) data.season,
    ].where((t) => t.isNotEmpty).join('  ·  ');
    final align = alignStart ? TextAlign.start : TextAlign.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (data.logoUrls.isNotEmpty) ...[
          ArtChampionshipLogos(urls: data.logoUrls, height: (layout.square || layout.wide ? 26 : 34) * s),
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
                Icon(Icons.leaderboard_rounded, size: 11 * s, color: AppColors.black),
                SizedBox(width: 4 * s),
                Text(
                  l10n.standingsArtSeal.toUpperCase(),
                  style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5 * s),
        Text(
          l10n.championshipsGroupTitle(data.group).toUpperCase(),
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ArtFonts.displayStyle(titleSize * s, AppColors.white, height: 1.02, spacing: 0.4).copyWith(
            shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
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

/// Legenda das faixas ativas (quadradinho + texto), encolhe para caber.
class StandingsArtLegend extends StatelessWidget {
  final StandingsArtLayout layout;
  final bool vertical;

  const StandingsArtLegend(this.layout, {super.key, this.vertical = false});

  @override
  Widget build(BuildContext context) {
    final zones = layout.data.zones;
    if (zones.isEmpty) return const SizedBox.shrink();
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final items = [
      for (final zone in zones)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8 * s,
              height: 8 * s,
              decoration: BoxDecoration(
                color: standingsArtZoneColor(zone),
                borderRadius: BorderRadius.circular(2 * s),
              ),
            ),
            SizedBox(width: 4 * s),
            Text(
              standingsArtZoneLabel(l10n, zone, layout.data.nextPhase).toUpperCase(),
              maxLines: 1,
              style: ArtFonts.textStyle(8.5 * s, AppColors.white.withValues(alpha: 0.85), spacing: 0.6 * s),
            ),
          ],
        ),
    ];
    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coluna estreita (paisagem): cada faixa encolhe em vez de estourar.
          for (final item in items)
            Padding(
              padding: EdgeInsets.only(bottom: 3 * s),
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: item),
            ),
        ],
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: 10 * s),
            items[i],
          ],
        ],
      ),
    );
  }
}

/// Rodapé: a marca (com o QR do app).
class StandingsArtFooter extends StatelessWidget {
  final StandingsArtLayout layout;
  final MainAxisAlignment alignment;

  const StandingsArtFooter(this.layout, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) =>
      ArtBranding(color: AppColors.white, scale: layout.s, qrData: layout.qr, alignment: alignment);
}

/// Colunas de números da tabela.
enum StandingsArtColumn { points, games, wins, draws, losses, goalDifference }

String standingsArtColumnLabel(AppLocalizations l10n, StandingsArtColumn column) => switch (column) {
      StandingsArtColumn.points => l10n.championshipsStandingsPoints,
      StandingsArtColumn.games => l10n.standingsColGames,
      StandingsArtColumn.wins => l10n.championshipsStandingsWins,
      StandingsArtColumn.draws => l10n.championshipsStandingsDraws,
      StandingsArtColumn.losses => l10n.championshipsStandingsLosses,
      StandingsArtColumn.goalDifference => l10n.championshipsStandingsGoalDifference,
    };

String standingsArtValue(StandingsArtRow row, StandingsArtColumn column) => switch (column) {
      StandingsArtColumn.points => '${row.points}',
      StandingsArtColumn.games => '${row.games}',
      StandingsArtColumn.wins => '${row.wins}',
      StandingsArtColumn.draws => '${row.draws}',
      StandingsArtColumn.losses => '${row.losses}',
      StandingsArtColumn.goalDifference => row.goalDifferenceText,
    };

/// Tabela da arte: cabeçalho das colunas e as [rows], cada linha com a altura
/// que cabe no espaço (até [maxRowHeight]), a faixa da zona à esquerda, o
/// número da posição, o escudo, o nome e as [columns].
class StandingsArtTable extends StatelessWidget {
  final StandingsArtLayout layout;
  final List<StandingsArtRow> rows;
  final List<StandingsArtColumn> columns;
  final double maxRowHeight;

  const StandingsArtTable(
    this.layout, {
    super.key,
    required this.rows,
    this.columns = StandingsArtColumn.values,
    this.maxRowHeight = 30,
  });

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) {
      // Uma linha de cabeçalho (mais baixa) + as linhas dos times com 1,5 de espaço entre elas.
      final gap = 1.5 * s;
      final available = box.maxHeight.isFinite ? box.maxHeight : maxRowHeight * s * (rows.length + 1);
      final row = math.min(maxRowHeight * s, (available - gap * rows.length) / (rows.length + 0.7));
      final header = row * 0.7;
      final font = math.min(row * 0.42, 12.5 * s);
      final cell = math.max(font * 1.9, 15 * s);
      Widget numbers(List<String> values, TextStyle Function(int i) style) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < values.length; i++)
                SizedBox(
                  width: i == 0 ? cell * 1.15 : cell,
                  child: Text(values[i], textAlign: TextAlign.center, maxLines: 1, style: style(i)),
                ),
            ],
          );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: header,
            child: Row(
              children: [
                SizedBox(width: row * 0.9 + 3 * s),
                Expanded(
                  child: Text(
                    l10n.standingsColTeam.toUpperCase(),
                    maxLines: 1,
                    style: ArtFonts.textStyle(font * 0.8, AppColors.white.withValues(alpha: 0.6), spacing: 0.8 * s),
                  ),
                ),
                numbers(
                  [for (final c in columns) standingsArtColumnLabel(l10n, c)],
                  (i) => ArtFonts.textStyle(
                    font * 0.8,
                    i == 0 ? layout.colors.accent : AppColors.white.withValues(alpha: 0.6),
                    weight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 4 * s),
              ],
            ),
          ),
          for (final r in rows) ...[
            SizedBox(height: gap),
            Container(
              height: row,
              decoration: BoxDecoration(
                color: r.position == 1
                    ? layout.colors.accent.withValues(alpha: 0.22)
                    : AppColors.white.withValues(alpha: r.position.isOdd ? 0.09 : 0.05),
                borderRadius: BorderRadius.circular(row * 0.22),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Container(
                    width: 3 * s,
                    color: r.zone == GroupZone.none ? AppColors.transparent : standingsArtZoneColor(r.zone),
                  ),
                  SizedBox(
                    width: row * 0.9,
                    child: Text(
                      '${r.position}',
                      textAlign: TextAlign.center,
                      style: ArtFonts.displayStyle(
                        font * 1.05,
                        r.position == 1 ? layout.colors.accent : AppColors.white,
                      ),
                    ),
                  ),
                  ArtTeamCrest(team: r.team, size: row * 0.74, color: layout.teamColor(r)),
                  SizedBox(width: 5 * s),
                  Expanded(
                    child: Text(
                      r.team.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ArtFonts.textStyle(font, AppColors.white, weight: FontWeight.w800, spacing: 0.3 * s),
                    ),
                  ),
                  numbers(
                    [for (final c in columns) standingsArtValue(r, c)],
                    (i) => i == 0
                        ? ArtFonts.displayStyle(font * 1.05, layout.colors.accent)
                        : ArtFonts.textStyle(font, AppColors.white.withValues(alpha: 0.9), weight: FontWeight.w700),
                  ),
                  SizedBox(width: 4 * s),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}
