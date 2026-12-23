import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_art.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Lançamento: "NOVO ÁLBUM", "O ÁLBUM CHEGOU!", o leque de figurinhas, os
/// números, a faixa do pacotinho grátis e o QR. Sem figurinhas, o pacotinho.
class AlbumPromoLaunchArt extends StatelessWidget {
  final AlbumPromoArtArgs args;

  const AlbumPromoLaunchArt(this.args, {super.key});

  Widget _visual() {
    final featured = args.data.featured;
    if (featured.isNotEmpty) return AlbumPromoFan(stickers: featured);
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: AlbumPromoPack(
          width: (box.maxHeight / AlbumPromoPack.ratio * 0.9).clamp(0, box.maxWidth * 0.5),
          title: args.data.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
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
                  AlbumPromoSeal(args, text: l10n.albumPromoSeal),
                  SizedBox(height: 6 * s),
                  AlbumPromoHeadline(args, text: l10n.albumPromoHeadline, alignStart: true),
                  SizedBox(height: 4 * s),
                  AlbumPromoEventLine(args, alignStart: true),
                  SizedBox(height: 10 * s),
                  AlbumPromoStats(args, alignStart: true),
                  SizedBox(height: 12 * s),
                  AlbumPromoDailyBand(args, alignStart: true),
                ],
              ),
            ),
            SizedBox(width: 8 * s),
            Expanded(flex: 9, child: _visual()),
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
              AlbumPromoHeadline(args, text: l10n.albumPromoHeadline),
              SizedBox(height: 4 * s),
              AlbumPromoEventLine(args),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: (args.square ? 6 : 12) * s),
            child: _visual(),
          ),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16 * s), child: AlbumPromoStats(args)),
        SizedBox(height: (args.square ? 8 : 12) * s),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16 * s), child: AlbumPromoDailyBand(args)),
        SizedBox(height: (args.square ? 8 : 14) * s),
        AlbumPromoFooterBand(args),
      ],
    );
  }
}
