import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/sticker_name.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_visuals.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_launch_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_pack_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/album_promo/album_promo_showcase_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_images.dart';

// Artes de divulgação do álbum de figurinhas (admin, na capa do álbum).
// Mesma superfície de tamanho fixo das outras artes: medidas proporcionais
// ([AlbumPromoArtArgs.s]), fontes Anton + Barlow Condensed e o fundo da arte
// do evento; o QR abre o álbum no app.

/// Paletas fixas (as mesmas das outras artes de evento).
const List<ArtPalette> albumPromoArtPalettes = eventArtPalettes;

/// A arte no [template] e no [format] pedidos.
class AlbumPromoArt extends StatelessWidget {
  final AlbumPromoArtData data;
  final AlbumPromoArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const AlbumPromoArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    required this.colors,
    this.showQr = true,
  });

  /// Imagem das figurinhas, escudos e logo (trocável no teste, sem rede).
  static ImageProvider Function(String url) providerFor = (url) => CachedNetworkImageProvider(url);

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final args = AlbumPromoArtArgs(
      data: data,
      format: format,
      colors: colors,
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    // Vitrine sem figurinhas cai no lançamento.
    final effective = data.availableTemplates.contains(template) ? template : AlbumPromoArtTemplate.launch;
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
              AlbumPromoArtTemplate.launch => AlbumPromoLaunchArt(args),
              AlbumPromoArtTemplate.pack => AlbumPromoPackArt(args),
              AlbumPromoArtTemplate.showcase => AlbumPromoShowcaseArt(args),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class AlbumPromoArtArgs {
  final AlbumPromoArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const AlbumPromoArtArgs({required this.data, required this.format, required this.colors, this.qr});

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Margem de cima (o story deixa o espaço da barra do Instagram).
  double get topPadding => (story ? 46 : (square ? 14 : 20)) * s;

  /// Tamanho do título em Anton por formato.
  double get headlineSize => wide ? 30 : (story ? 46 : (square ? 30 : 38));
}

/// Selo dourado do alto ("NOVO ÁLBUM").
class AlbumPromoSeal extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final String text;
  final IconData icon;

  const AlbumPromoSeal(this.args, {super.key, required this.text, this.icon = Icons.collections_bookmark_rounded});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 3 * s),
        decoration: BoxDecoration(color: args.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11 * s, color: AppColors.black),
            SizedBox(width: 4 * s),
            Text(text, style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s)),
          ],
        ),
      ),
    );
  }
}

/// Título grande em Anton (encolhe para caber na largura).
class AlbumPromoHeadline extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final String text;
  final bool alignStart;

  const AlbumPromoHeadline(this.args, {super.key, required this.text, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignStart ? Alignment.centerLeft : Alignment.center,
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        style: ArtFonts.displayStyle(args.headlineSize * s, AppColors.white, height: 1.02, spacing: 0.4).copyWith(
          shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
        ),
      ),
    );
  }
}

/// Nome do álbum (com a logo do campeonato, se houver), na cor de destaque.
class AlbumPromoEventLine extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final bool alignStart;

  const AlbumPromoEventLine(this.args, {super.key, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final data = args.data;
    if (data.title.isEmpty && data.logoUrl.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignStart ? Alignment.centerLeft : Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (data.logoUrl.isNotEmpty) ...[
            Container(
              width: 24 * s,
              height: 24 * s,
              padding: EdgeInsets.all(2 * s),
              decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
              child: ClipOval(
                child: Image(
                  image: AlbumPromoArt.providerFor(data.logoUrl),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            SizedBox(width: 6 * s),
          ],
          Text(
            data.title.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.textStyle(14 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ],
      ),
    );
  }
}

/// Fichas com os números: figurinhas · times/páginas · raras (e o pacote).
class AlbumPromoStats extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final bool perPack;
  final bool alignStart;

  const AlbumPromoStats(this.args, {super.key, this.perPack = false, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    final items = [
      if (data.total > 0) (Icons.style_rounded, l10n.albumPromoStickers(data.total)),
      if (data.groups > 0)
        (
          data.isChampionship ? Icons.menu_book_rounded : Icons.shield_rounded,
          data.isChampionship ? l10n.albumPromoPages(data.groups) : l10n.albumPromoTeams(data.groups),
        ),
      if (data.rares > 0) (Icons.star_rounded, l10n.albumPromoRares(data.rares)),
      if (perPack) (Icons.inventory_2_rounded, l10n.albumPromoPerPack(data.perPack)),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignStart ? Alignment.centerLeft : Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, text) in items) ...[
            if (icon != items.first.$1) SizedBox(width: 6 * s),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8 * s, vertical: 4 * s),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.14),
                border: Border.all(color: AppColors.white.withValues(alpha: 0.25), width: 0.8 * s),
                borderRadius: BorderRadius.circular(20 * s),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12 * s, color: args.colors.accent),
                  SizedBox(width: 4 * s),
                  Text(
                    text.toUpperCase(),
                    style: ArtFonts.textStyle(11 * s, AppColors.white, weight: FontWeight.w800, spacing: 0.6 * s),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Faixa dourada "1 pacotinho GRÁTIS por dia" (e a troca, se ligada).
class AlbumPromoDailyBand extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final bool alignStart;

  const AlbumPromoDailyBand(this.args, {super.key, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final data = args.data;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignStart ? Alignment.centerLeft : Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: -0.03,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 6 * s),
              decoration: BoxDecoration(
                gradient:
                    LinearGradient(colors: [args.colors.accent, Color.lerp(args.colors.accent, AppColors.white, 0.3)!]),
                borderRadius: BorderRadius.circular(6 * s),
                boxShadow: [
                  BoxShadow(color: AppColors.black.withValues(alpha: 0.3), blurRadius: 8 * s, offset: Offset(0, 3 * s)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.card_giftcard_rounded, size: 16 * s, color: AppColors.black),
                  SizedBox(width: 6 * s),
                  Text(
                    l10n.albumPromoDailyPack.toUpperCase(),
                    style: ArtFonts.displayStyle(17 * s, AppColors.black, spacing: 0.4),
                  ),
                ],
              ),
            ),
          ),
          if (data.tradeOn) ...[
            SizedBox(height: 6 * s),
            Text(
              l10n.albumPromoTrade(data.tradeSize).toUpperCase(),
              style: ArtFonts.textStyle(11 * s, AppColors.white, weight: FontWeight.w800, spacing: 0.8 * s),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rodapé: a chamada e a marca com o QR.
class AlbumPromoFooter extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final MainAxisAlignment alignment;

  const AlbumPromoFooter(this.args, {super.key, this.alignment = MainAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final center = alignment == MainAxisAlignment.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.albumPromoCta.toUpperCase(),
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

/// Coluna de textos da paisagem: o conteúdo de cima encolhe para caber na
/// altura (a largura fica a da coluna) e o rodapé com o QR embaixo.
class AlbumPromoSideColumn extends StatelessWidget {
  final AlbumPromoArtArgs args;
  final List<Widget> children;

  const AlbumPromoSideColumn(this.args, {super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: box.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
          ),
          SizedBox(height: 8 * args.s),
          AlbumPromoFooter(args, alignment: MainAxisAlignment.start),
        ],
      ),
    );
  }
}

/// Faixa escura do rodapé nos formatos em pé.
class AlbumPromoFooterBand extends StatelessWidget {
  final AlbumPromoArtArgs args;

  const AlbumPromoFooterBand(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Container(
      color: AppColors.black.withValues(alpha: 0.35),
      padding: EdgeInsets.fromLTRB(16 * s, 10 * s, 16 * s, (args.story ? 30 : 12) * s),
      width: double.infinity,
      child: AlbumPromoFooter(args),
    );
  }
}

/// Figurinha da arte no estilo Panini: papel branco (dourado na rara), fundo
/// nas cores do time com o escudo apagado, a foto, o número, o escudo no
/// canto e a placa com o nome. Tudo proporcional à [width].
class AlbumPromoStickerCard extends StatelessWidget {
  final AlbumPromoSticker item;
  final double width;

  const AlbumPromoStickerCard({super.key, required this.item, required this.width});

  static const double ratio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final sticker = item.sticker;
    final style = item.style;
    final k = width / 100;
    final crest = sticker.kind == StickerKind.crest;
    final (first, last) = crest ? ('', sticker.name) : StickerName.split(sticker.name);
    Widget image(String url, {required BoxFit fit, Alignment alignment = Alignment.center}) => Image(
          image: AlbumPromoArt.providerFor(url),
          fit: fit,
          alignment: alignment,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        );
    return Container(
      width: width,
      height: width * ratio,
      padding: EdgeInsets.all(4 * k),
      decoration: BoxDecoration(
        color: sticker.rare ? null : AppColors.white,
        gradient: sticker.rare
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gold, AppColors.googleYellow, AppColors.teamOrange, AppColors.gold],
              )
            : null,
        borderRadius: BorderRadius.circular(8 * k),
        boxShadow: [
          BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 10 * k, offset: Offset(0, 4 * k))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6 * k),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [style.accent, style.second],
                ),
              ),
            ),
            CustomPaint(
                painter: StripesPainter(color: AppColors.white.withValues(alpha: 0.08), width: 6 * k, diagonal: true)),
            if (style.crestUrl.isNotEmpty && !crest)
              Padding(
                padding: EdgeInsets.all(14 * k),
                child: Opacity(opacity: 0.14, child: image(style.crestUrl, fit: BoxFit.contain)),
              ),
            if (sticker.imageUrl.isEmpty)
              Center(child: Icon(Icons.person_rounded, size: 46 * k, color: AppColors.white.withValues(alpha: 0.6)))
            else if (crest)
              Padding(
                padding: EdgeInsets.fromLTRB(16 * k, 18 * k, 16 * k, 30 * k),
                child: image(sticker.imageUrl, fit: BoxFit.contain),
              )
            else
              Padding(
                padding: EdgeInsets.only(top: 8 * k),
                child: image(sticker.imageUrl, fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(5 * k, 6 * k, 5 * k, 4 * k),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.transparent, AppColors.black.withValues(alpha: 0.75)],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (first.isNotEmpty)
                      Text(
                        first.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ArtFonts.textStyle(8 * k, AppColors.white.withValues(alpha: 0.85),
                            weight: FontWeight.w700, spacing: 0.4 * k),
                      ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        last.toUpperCase(),
                        maxLines: 1,
                        style: ArtFonts.displayStyle(14 * k, AppColors.white, spacing: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (sticker.number > 0)
              Positioned(
                top: 4 * k,
                left: 4 * k,
                child: Container(
                  constraints: BoxConstraints(minWidth: 17 * k),
                  height: 17 * k,
                  padding: EdgeInsets.symmetric(horizontal: 3 * k),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(9 * k)),
                  child: Text('${sticker.number}', style: ArtFonts.displayStyle(10 * k, AppColors.black)),
                ),
              ),
            if (style.crestUrl.isNotEmpty && !crest)
              Positioned(
                top: 4 * k,
                right: 4 * k,
                child: Container(
                  width: 17 * k,
                  height: 17 * k,
                  padding: EdgeInsets.all(1.5 * k),
                  decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                  child: ClipOval(child: image(style.crestUrl, fit: BoxFit.contain)),
                ),
              ),
            if (sticker.rare)
              Positioned(
                top: 24 * k,
                right: 4 * k,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4 * k, vertical: 1 * k),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.gold, AppColors.teamOrange]),
                    borderRadius: BorderRadius.circular(8 * k),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 8 * k, color: AppColors.black),
                      SizedBox(width: 1.5 * k),
                      Text(
                        AppLocalizations.of(context).albumPromoRare,
                        style: ArtFonts.textStyle(7 * k, AppColors.black, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Leque de figurinhas inclinadas (a 1ª no meio, maior), cabendo na caixa.
class AlbumPromoFan extends StatelessWidget {
  final List<AlbumPromoSticker> stickers;

  /// Figurinhas no leque (no máximo).
  final int max;

  const AlbumPromoFan({super.key, required this.stickers, this.max = 5});

  @override
  Widget build(BuildContext context) {
    final items = stickers.take(max).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final n = items.length;
        final w = box.maxWidth;
        final h = box.maxHeight;
        // Largura do card do meio: cabe na largura (os vizinhos sobrepostos)
        // e na altura (com a folga da rotação).
        final byWidth = w / (1 + (n - 1) * 0.5) * 0.96;
        final byHeight = h / AlbumPromoStickerCard.ratio / 1.12;
        final cw = math.min(math.min(byWidth, byHeight), w * 0.52);
        // Posições do meio para fora: a 1ª figurinha no centro.
        final slots = [for (var i = 0; i < n; i++) i - (n - 1) / 2]..sort((a, b) => a.abs().compareTo(b.abs()));
        final placed = [for (var i = 0; i < n; i++) (slots[i], items[i])]
          ..sort((a, b) => b.$1.abs().compareTo(a.$1.abs()));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (d, item) in placed)
              Builder(builder: (_) {
                final width = cw * (d == 0 ? 1 : 0.88);
                final height = width * AlbumPromoStickerCard.ratio;
                return Positioned(
                  left: w / 2 + d * cw * 0.5 - width / 2,
                  top: (h - height) / 2 + d.abs() * cw * 0.06,
                  child: Transform.rotate(
                    angle: d * 0.11,
                    child: AlbumPromoStickerCard(item: item, width: width),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

/// Pacotinho laminado (amarelo e laranja, bordas serrilhadas, a logo e o
/// nome do álbum), na [width] pedida.
class AlbumPromoPack extends StatelessWidget {
  final double width;
  final String title;

  const AlbumPromoPack({super.key, required this.width, this.title = ''});

  static const double ratio = 1.4;

  @override
  Widget build(BuildContext context) {
    final k = width / 100;
    final crimp = Container(height: 8 * k, color: AppColors.white.withValues(alpha: 0.45));
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: AppColors.black.withValues(alpha: 0.4), blurRadius: 14 * k, offset: Offset(0, 6 * k)),
        ],
      ),
      child: ClipPath(
        clipper: ZigzagClipper(tooth: 7 * k),
        child: SizedBox(
          width: width,
          height: width * ratio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.googleYellow, AppColors.teamOrange],
                  ),
                ),
              ),
              CustomPaint(
                  painter:
                      StripesPainter(color: AppColors.white.withValues(alpha: 0.16), width: 7 * k, diagonal: true)),
              // Brilho laminado fixo (a arte é uma imagem parada).
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      AppColors.transparent,
                      AppColors.white.withValues(alpha: 0.35),
                      AppColors.transparent,
                    ],
                    stops: const [0.3, 0.45, 0.6],
                  ),
                ),
              ),
              Column(
                children: [
                  crimp,
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10 * k),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(8 * k),
                            decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                            child: Image.asset(AppImages.logo,
                                width: 40 * k, errorBuilder: (_, __, ___) => SizedBox(width: 40 * k, height: 40 * k)),
                          ),
                          if (title.isNotEmpty) ...[
                            SizedBox(height: 8 * k),
                            Text(
                              title.toUpperCase(),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: ArtFonts.displayStyle(13 * k, AppColors.black, height: 1.05),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  crimp,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
