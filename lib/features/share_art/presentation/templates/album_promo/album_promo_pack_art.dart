import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Pacotinho: o pacotinho grande com as figurinhas "saindo" dele, "ABRA SEU
/// PACOTINHO", quantas vêm por pacote, o grátis por dia e o QR.
class AlbumPromoPackArt extends StatelessWidget {
  final AlbumPromoArtArgs args;

  const AlbumPromoPackArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final stage = _PackStage(args);
    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 16 * s, 12 * s, 14 * s),
        child: Row(
          children: [
            Expanded(
              flex: 11,
              child: AlbumPromoSideColumn(
                args,
                children: [
                  AlbumPromoSeal(args, text: l10n.albumPromoSeal, icon: Icons.inventory_2_rounded),
                  SizedBox(height: 6 * s),
                  AlbumPromoHeadline(args, text: l10n.albumPromoPackHeadline, alignStart: true),
                  SizedBox(height: 4 * s),
                  AlbumPromoEventLine(args, alignStart: true),
                  SizedBox(height: 10 * s),
                  AlbumPromoStats(args, perPack: true, alignStart: true),
                  SizedBox(height: 12 * s),
                  AlbumPromoDailyBand(args, alignStart: true),
                ],
              ),
            ),
            SizedBox(width: 8 * s),
            Expanded(flex: 9, child: stage),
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
              AlbumPromoSeal(args, text: l10n.albumPromoSeal, icon: Icons.inventory_2_rounded),
              SizedBox(height: 6 * s),
              AlbumPromoHeadline(args, text: l10n.albumPromoPackHeadline),
              SizedBox(height: 4 * s),
              AlbumPromoEventLine(args),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: (args.square ? 6 : 12) * s),
            child: stage,
          ),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16 * s), child: AlbumPromoStats(args, perPack: true)),
        SizedBox(height: (args.square ? 8 : 12) * s),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16 * s), child: AlbumPromoDailyBand(args)),
        SizedBox(height: (args.square ? 8 : 14) * s),
        AlbumPromoFooterBand(args),
      ],
    );
  }
}

/// O pacotinho com até 3 figurinhas atrás, saindo pela boca, centrado na caixa.
class _PackStage extends StatelessWidget {
  final AlbumPromoArtArgs args;

  const _PackStage(this.args);

  @override
  Widget build(BuildContext context) {
    final stickers = args.data.featured.take(3).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        // Altura total = metade das figurinhas acima + o pacote.
        final peek = stickers.isEmpty ? 0.0 : 0.62 * AlbumPromoStickerCard.ratio * 0.55;
        final pw = math.min(w * 0.46, h / (AlbumPromoPack.ratio + peek));
        final ph = pw * AlbumPromoPack.ratio;
        final sw = pw * 0.62;
        final sh = sw * AlbumPromoStickerCard.ratio;
        final stageH = ph + (stickers.isEmpty ? 0 : sh * 0.55);
        final top = (h - stageH) / 2;
        final packTop = top + (stickers.isEmpty ? 0 : sh * 0.55);
        // A 1ª figurinha no meio (na frente das outras duas).
        final slots = stickers.length == 1 ? [0] : (stickers.length == 2 ? [-1, 1] : [0, -1, 1]);
        final placed = [for (var i = 0; i < stickers.length; i++) (slots[i], stickers[i])]
          ..sort((a, b) => b.$1.abs().compareTo(a.$1.abs()));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (d, item) in placed)
              Positioned(
                left: w / 2 - sw / 2 + d * pw * 0.36,
                top: top + d.abs() * sh * 0.08,
                child: Transform.rotate(
                  angle: d * 0.26,
                  child: AlbumPromoStickerCard(item: item, width: sw),
                ),
              ),
            Positioned(
              left: w / 2 - pw / 2,
              top: packTop,
              child: AlbumPromoPack(width: pw, title: args.data.title),
            ),
          ],
        );
      },
    );
  }
}
