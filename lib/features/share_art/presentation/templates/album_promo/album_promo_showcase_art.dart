import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Vitrine: "COLECIONE TODAS" com a grade das figurinhas em destaque, os
/// números e o QR.
class AlbumPromoShowcaseArt extends StatelessWidget {
  final AlbumPromoArtArgs args;

  const AlbumPromoShowcaseArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 14 * s, 14 * s),
        child: Row(
          children: [
            Expanded(
              flex: 9,
              child: AlbumPromoSideColumn(
                args,
                children: [
                  AlbumPromoSeal(args, text: l10n.albumPromoSeal),
                  SizedBox(height: 6 * s),
                  AlbumPromoHeadline(args, text: l10n.albumPromoShowcaseHeadline, alignStart: true),
                  SizedBox(height: 4 * s),
                  AlbumPromoEventLine(args, alignStart: true),
                  SizedBox(height: 10 * s),
                  AlbumPromoStats(args, alignStart: true),
                  SizedBox(height: 12 * s),
                  AlbumPromoDailyBand(args, alignStart: true),
                ],
              ),
            ),
            SizedBox(width: 10 * s),
            Expanded(flex: 11, child: _Grid(args.data.featured.take(8).toList(), gap: 7 * s, maxColumns: 4)),
          ],
        ),
      );
    }
    return Column(
      children: [
        SizedBox(height: args.topPadding),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18 * s),
          child: Column(
            children: [
              AlbumPromoSeal(args, text: l10n.albumPromoSeal),
              SizedBox(height: 6 * s),
              AlbumPromoHeadline(args, text: l10n.albumPromoShowcaseHeadline),
              SizedBox(height: 4 * s),
              AlbumPromoEventLine(args),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18 * s, vertical: (args.square ? 8 : 14) * s),
            child: _Grid(args.data.featured.take(args.square ? 6 : 9).toList(), gap: 8 * s, maxColumns: 3),
          ),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16 * s), child: AlbumPromoStats(args)),
        SizedBox(height: (args.square ? 8 : 12) * s),
        AlbumPromoFooterBand(args),
      ],
    );
  }
}

/// Grade centrada das figurinhas, o maior tamanho que cabe na caixa, cada uma
/// levemente inclinada para um lado.
class _Grid extends StatelessWidget {
  final List<AlbumPromoSticker> items;
  final double gap;
  final int maxColumns;

  const _Grid(this.items, {required this.gap, required this.maxColumns});

  @override
  Widget build(BuildContext context) {
    final n = items.length;
    if (n == 0) return const SizedBox.shrink();
    final cols = n == 4 && maxColumns == 3 ? 2 : math.min(n, maxColumns);
    final rows = (n / cols).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        final byWidth = (box.maxWidth - (cols - 1) * gap) / cols;
        final byHeight = ((box.maxHeight - (rows - 1) * gap) / rows) / AlbumPromoStickerCard.ratio;
        final cw = math.max(0.0, math.min(byWidth, byHeight) * 0.96);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var r = 0; r < rows; r++) ...[
                if (r > 0) SizedBox(height: gap),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var c = 0; c < cols && r * cols + c < n; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Transform.rotate(
                        angle: ((r * cols + c).isEven ? -1 : 1) * 0.035,
                        child: AlbumPromoStickerCard(item: items[r * cols + c], width: cw),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
