import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/album_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy/fantasy_round_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_leader_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_mine_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_podium_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_ranking/album_ranking_table_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes do ranking de colecionadores do álbum de figurinhas (aba "Ranking"
// da capa). Mesma superfície de tamanho fixo das outras artes: medidas
// proporcionais ([AlbumRankingArtArgs.s]), fontes Anton + Barlow Condensed e
// o fundo da arte do evento; o QR abre o álbum no app.

/// Paletas fixas (as mesmas das outras artes de ranking).
const List<ArtPalette> albumRankingArtPalettes = fantasyArtPalettes;

/// A arte no [template] e no [format] pedidos.
class AlbumRankingArt extends StatelessWidget {
  final AlbumRankingArtData data;
  final AlbumRankingArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const AlbumRankingArt({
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
    final args = AlbumRankingArtArgs(
      data: data,
      format: format,
      colors: colors,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    // "Minha posição" sem a conta no ranking cai na tabela.
    final effective =
        template == AlbumRankingArtTemplate.mine && data.mine == null ? AlbumRankingArtTemplate.table : template;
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
              AlbumRankingArtTemplate.table => AlbumRankingTableArt(args),
              AlbumRankingArtTemplate.podium => AlbumRankingPodiumArt(args),
              AlbumRankingArtTemplate.leader => AlbumRankingLeaderArt(args),
              AlbumRankingArtTemplate.mine => AlbumRankingMineArt(args),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class AlbumRankingArtArgs {
  final AlbumRankingArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const AlbumRankingArtArgs({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Ouro, prata e bronze pela posição (4º em diante = nula).
  Color? medalOf(int position) => position >= 1 && position <= 3 ? eventMedalColors[position - 1] : null;

  /// Margem de cima (o story deixa o espaço da barra do Instagram).
  double get topPadding => (story ? 46 : (square ? 16 : 20)) * s;
}

/// Selo "ÁLBUM DE FIGURINHAS".
class AlbumRankingArtSeal extends StatelessWidget {
  final AlbumRankingArtArgs args;

  const AlbumRankingArtSeal(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final text = l10n.albumRankingArtSeal;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
        decoration: BoxDecoration(color: args.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.collections_bookmark_rounded, size: 11 * s, color: AppColors.black),
            SizedBox(width: 4 * s),
            Text(text, style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s)),
          ],
        ),
      ),
    );
  }
}

/// "RANKING DE COLECIONADORES" em Anton e o nome do álbum embaixo.
class AlbumRankingArtHeader extends StatelessWidget {
  final AlbumRankingArtArgs args;
  final double titleSize;
  final bool alignStart;

  const AlbumRankingArtHeader(this.args, {super.key, required this.titleSize, this.alignStart = false});

  TextStyle _titleStyle(double s) =>
      ArtFonts.displayStyle(titleSize * s, AppColors.white, height: 1.02, spacing: 0.4).copyWith(
        shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
      );

  /// "RANKING DE\nCOLECIONADORES": quebra antes da última palavra.
  static String _twoLines(String text) {
    final cut = text.lastIndexOf(' ');
    return cut <= 0 ? text : '${text.substring(0, cut)}\n${text.substring(cut + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final align = alignStart ? TextAlign.start : TextAlign.center;
    final title = l10n.albumRankingArtHeading;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        AlbumRankingArtSeal(args),
        SizedBox(height: 6 * s),
        // "COLECIONADORES" é uma palavra longa: na coluna estreita (paisagem)
        // o título vai em duas linhas fixas e encolhe para caber.
        if (alignStart)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _twoLines(title.toUpperCase()),
              textAlign: align,
              style: _titleStyle(s),
            ),
          )
        else
          Text(title.toUpperCase(), textAlign: align, maxLines: 2, style: _titleStyle(s)),
        if (args.data.eventTitle.isNotEmpty) ...[
          SizedBox(height: 2 * s),
          Text(
            args.data.eventTitle.toUpperCase(),
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(12 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ],
      ],
    );
  }
}

/// Rodapé: colecionadores, a chamada "Abra seu pacotinho grátis" e a marca com o QR.
class AlbumRankingArtFooter extends StatelessWidget {
  final AlbumRankingArtArgs args;
  final MainAxisAlignment alignment;

  const AlbumRankingArtFooter(this.args, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final count = args.data.collectors;
    final counter =
        args.data.collectorsCapped ? l10n.albumRankingArtCollectorsMore(count) : l10n.albumRankingArtCollectors(count);
    final center = alignment == MainAxisAlignment.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            [if (count > 0) counter.toUpperCase(), l10n.albumRankingArtCta.toUpperCase()].join(' · '),
            maxLines: 1,
            style: ArtFonts.textStyle(11 * s, AppColors.white, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ),
        SizedBox(height: 6 * s),
        ArtBranding(color: AppColors.white, scale: s, qrData: args.qr, alignment: alignment),
      ],
    );
  }
}

/// Faixa escura do rodapé nos formatos em pé.
class AlbumRankingArtFooterBand extends StatelessWidget {
  final AlbumRankingArtArgs args;

  const AlbumRankingArtFooterBand(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Container(
      color: AppColors.black.withValues(alpha: 0.35),
      padding: EdgeInsets.fromLTRB(16 * s, 10 * s, 16 * s, (args.story ? 30 : 12) * s),
      width: double.infinity,
      child: AlbumRankingArtFooter(args),
    );
  }
}

/// Foto num círculo com o aro (sem foto, as iniciais).
class AlbumRankingArtAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double size;
  final Color ring;
  final double ringWidth;
  final ArtColors colors;

  const AlbumRankingArtAvatar({
    super.key,
    required this.name,
    required this.photoUrl,
    required this.size,
    required this.ring,
    required this.colors,
    this.ringWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    final inner = math.max(0.0, size - 2 * ringWidth);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.base, colors.deep],
        ),
      ),
      child: Center(
        child: Text(FantasyArtPhoto.initialsOf(name), style: ArtFonts.displayStyle(size * 0.36, colors.accent)),
      ),
    );
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        color: ring,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.3), blurRadius: size * 0.12)],
      ),
      child: ClipOval(
        child: photoUrl.isEmpty
            ? fallback
            : Image(
                image: EventArtPhoto.providerFor(photoUrl),
                fit: BoxFit.cover,
                width: inner,
                height: inner,
                errorBuilder: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

/// "3 raras" (vazio sem raras).
String albumRankingArtSubtitle(AppLocalizations l10n, AlbumRankingArtRow row) =>
    row.rares > 0 ? l10n.albumRankingArtRares(row.rares) : '';

/// "184/240".
String albumRankingArtCount(AppLocalizations l10n, AlbumRankingArtData data, int collected) =>
    l10n.albumRankingArtCount(collected, data.total);

/// Linhas do ranking que se ajustam à altura: cada uma no máximo
/// [maxRowHeight] (× s); mais linhas que cabem = encolhem por igual.
class AlbumRankingArtList extends StatelessWidget {
  final AlbumRankingArtArgs args;
  final List<AlbumRankingArtRow> rows;
  final double maxRowHeight;

  const AlbumRankingArtList(this.args, {super.key, required this.rows, this.maxRowHeight = 34});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final available = box.maxHeight.isFinite ? box.maxHeight : maxRowHeight * args.s * rows.length;
        final height = math.min(maxRowHeight * args.s, available / rows.length);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final row in rows)
              SizedBox(height: height, child: AlbumRankingArtRowTile(args, row: row, height: height)),
          ],
        );
      },
    );
  }
}

/// Uma linha: posição (medalha no top 3), foto, nome (com "VOCÊ"/"COMPLETO"),
/// a barra do progresso no álbum e as coladas ("184/240").
class AlbumRankingArtRowTile extends StatelessWidget {
  final AlbumRankingArtArgs args;
  final AlbumRankingArtRow row;
  final double height;

  const AlbumRankingArtRowTile(this.args, {super.key, required this.row, required this.height});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = args.s;
    final h = height;
    final medal = args.medalOf(row.position);
    final accent = args.colors.accent;
    final tag = row.mine
        ? l10n.albumRankingArtYou
        : row.complete
            ? l10n.albumRankingArtComplete
            : '';
    final tile = Padding(
      padding: EdgeInsets.symmetric(vertical: h * 0.06),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: h * 0.22),
        decoration: BoxDecoration(
          color: row.mine ? accent.withValues(alpha: 0.22) : AppColors.black.withValues(alpha: 0.26),
          borderRadius: BorderRadius.circular(h * 0.22),
          border: Border.all(
            color: row.mine ? accent : (medal ?? AppColors.white).withValues(alpha: medal == null ? 0.1 : 0.7),
            width: math.max(0.8, 0.9 * s),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: h * 0.95,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${row.position}º',
                  style: ArtFonts.displayStyle(h * 0.46, medal ?? AppColors.white),
                ),
              ),
            ),
            SizedBox(width: h * 0.14),
            AlbumRankingArtAvatar(
              name: row.name,
              photoUrl: row.photoUrl,
              size: h * 0.7,
              ring: medal ?? (row.mine ? accent : AppColors.white.withValues(alpha: 0.6)),
              ringWidth: math.max(1, h * 0.05),
              colors: args.colors,
            ),
            SizedBox(width: h * 0.22),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          row.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ArtFonts.displayStyle(h * 0.34, AppColors.white, height: 1.1),
                        ),
                      ),
                      if (tag.isNotEmpty) ...[
                        SizedBox(width: h * 0.14),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: h * 0.12, vertical: h * 0.02),
                              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(h * 0.2)),
                              child: Text(tag,
                                  style: ArtFonts.textStyle(h * 0.2, AppColors.black, weight: FontWeight.w800)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  // A barra é o progresso no álbum (coladas / total).
                  SizedBox(height: h * 0.06),
                  _Bar(fraction: row.fraction, color: medal ?? accent, height: math.max(1.5, h * 0.08)),
                ],
              ),
            ),
            SizedBox(width: h * 0.22),
            Text(
              albumRankingArtCount(l10n, args.data, row.collected),
              style: ArtFonts.displayStyle(h * 0.4, medal ?? accent),
            ),
          ],
        ),
      ),
    );
    // Coluna estreita (paisagem): a linha encolhe inteira em vez de cortar.
    final minWidth = h * 7.5;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= minWidth
          ? tile
          : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(width: minWidth, height: h, child: tile),
            ),
    );
  }
}

/// Barra fina relativa ao líder.
class _Bar extends StatelessWidget {
  final double fraction;
  final Color color;
  final double height;

  const _Bar({required this.fraction, required this.color, required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: AppColors.white.withValues(alpha: 0.14)),
          FractionallySizedBox(
            widthFactor: fraction.clamp(0.02, 1.0),
            child: Container(height: height, color: color),
          ),
        ],
      ),
    );
  }
}
