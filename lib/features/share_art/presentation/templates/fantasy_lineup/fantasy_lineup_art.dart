import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_labels.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_ranking_widgets.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy/fantasy_round_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_captain_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_list_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_pitch_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes da escalação do Arena Fantasy (o time da conta, com a frase de
// impacto escolhida). Mesma superfície de tamanho fixo das outras artes:
// medidas proporcionais ([FantasyLineupArtArgs.s]), fontes Anton + Barlow
// Condensed e o fundo da arte do evento; o QR abre a escalação no app.

/// Paletas fixas (as mesmas dos craques da rodada).
const List<ArtPalette> fantasyLineupArtPalettes = fantasyArtPalettes;

/// Texto da [phrase] com os dados da escalação.
String fantasyLineupPhraseText(AppLocalizations l10n, FantasyLineupArtData data, FantasyLineupArtPhrase phrase) {
  final captain = data.captain;
  return switch (phrase) {
    FantasyLineupArtPhrase.ready => l10n.fantasyLineupArtPhraseReady,
    FantasyLineupArtPhrase.dare => l10n.fantasyLineupArtPhraseDare,
    FantasyLineupArtPhrase.captainCall =>
      captain == null ? l10n.fantasyLineupArtPhraseReady : l10n.fantasyLineupArtPhraseCaptain(captain.shortName),
    FantasyLineupArtPhrase.bestTeam => l10n.fantasyLineupArtPhraseBest(data.round),
    FantasyLineupArtPhrase.join => l10n.fantasyLineupArtPhraseJoin,
    FantasyLineupArtPhrase.scored => data.totalPoints == null
        ? l10n.fantasyLineupArtPhraseReady
        : l10n.fantasyLineupArtPhraseScored(FantasyLineupArtData.pointsText(data.totalPoints!), data.round),
    FantasyLineupArtPhrase.beatMe => l10n.fantasyLineupArtPhraseBeatMe,
  };
}

/// A arte no [template] e no [format] pedidos.
class FantasyLineupArt extends StatelessWidget {
  final FantasyLineupArtData data;
  final FantasyLineupArtTemplate template;
  final FantasyLineupArtPhrase phrase;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const FantasyLineupArt({
    super.key,
    required this.data,
    required this.template,
    required this.phrase,
    required this.format,
    required this.colors,
    this.showQr = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final args = FantasyLineupArtArgs(
      data: data,
      phrase: fantasyLineupPhraseText(AppLocalizations.of(context), data, phrase),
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
              FantasyLineupArtTemplate.pitch => FantasyLineupPitchArt(args),
              FantasyLineupArtTemplate.captain => FantasyLineupCaptainArt(args),
              FantasyLineupArtTemplate.list => FantasyLineupListArt(args),
            },
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class FantasyLineupArtArgs {
  final FantasyLineupArtData data;

  /// A frase de impacto já com os dados.
  final String phrase;
  final ArtFormat format;
  final ArtColors colors;
  final String? qr;

  const FantasyLineupArtArgs({
    required this.data,
    required this.phrase,
    required this.format,
    required this.colors,
    this.qr,
  });

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Margem de cima (o story deixa o espaço da barra do Instagram).
  double get topPadding => (story ? 46 : (square ? 14 : 18)) * s;

  /// Cor do anel do atleta: a do time (ou a do destaque).
  Color teamColorOf(FantasyLineupArtPlayer player) => ArtTheme.teamColor(player.team, colors.accent);
}

/// Topo: logos + selo "ARENA FANTASY · RODADA N", a frase de impacto em Anton
/// e a assinatura "TIME DE FULANO".
class FantasyLineupArtHeader extends StatelessWidget {
  final FantasyLineupArtArgs args;
  final double phraseSize;
  final bool alignStart;

  const FantasyLineupArtHeader(this.args, {super.key, required this.phraseSize, this.alignStart = false});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final align = alignStart ? TextAlign.start : TextAlign.center;
    final logos = args.data.logoUrls.where((u) => u.isNotEmpty).toList();
    final name = args.data.userName.trim();
    final owner = name.isEmpty ? l10n.fantasyLineupArtMyTeam : l10n.fantasyLineupArtTeamOf(name);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (logos.isNotEmpty) ...[
              ArtChampionshipLogos(urls: logos, height: 22 * s),
              SizedBox(width: 8 * s),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
                  decoration: BoxDecoration(color: args.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sports_soccer_rounded, size: 11 * s, color: AppColors.black),
                      SizedBox(width: 4 * s),
                      Text(
                        l10n.fantasyCardBadge(args.data.round).toUpperCase(),
                        style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6 * s),
        Text(
          args.phrase.toUpperCase(),
          textAlign: align,
          maxLines: 3,
          style: ArtFonts.displayStyle(phraseSize * s, AppColors.white, height: 1.0, spacing: 0.3).copyWith(
            shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.45), offset: Offset(0, 3 * s))],
          ),
        ),
        SizedBox(height: 5 * s),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FantasyLineupArtAvatar(
              name: name,
              photoUrl: args.data.userPhotoUrl,
              size: 18 * s,
              ring: args.colors.accent,
              ringWidth: 1.2 * s,
              colors: args.colors,
            ),
            SizedBox(width: 5 * s),
            Flexible(
              child: Text(
                [owner, if (args.data.championship.isNotEmpty) args.data.championship].join(' · ').toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.textStyle(11 * s, args.colors.accent, weight: FontWeight.w800, spacing: 1 * s),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Selo do total da rodada ("52 PTS · TOTAL DA RODADA"; "PARCIAL" travada).
class FantasyLineupArtTotal extends StatelessWidget {
  final FantasyLineupArtArgs args;
  final double size;

  const FantasyLineupArtTotal(this.args, {super.key, this.size = 1});

  @override
  Widget build(BuildContext context) {
    final total = args.data.totalPoints;
    if (total == null) return const SizedBox.shrink();
    final s = args.s * size;
    final l10n = AppLocalizations.of(context);
    final label =
        args.data.phase == FantasyLineupArtPhase.locked ? l10n.fantasyLineupArtPartial : l10n.fantasyLineupArtTotal;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 4 * s),
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(24 * s),
          border: Border.all(color: args.colors.accent, width: 1.4 * s),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              l10n.fantasyArtPoints(FantasyLineupArtData.pointsText(total)).toUpperCase(),
              style: ArtFonts.displayStyle(22 * s, args.colors.accent),
            ),
            SizedBox(width: 8 * s),
            Text(
              label.toUpperCase(),
              style: ArtFonts.textStyle(10 * s, AppColors.white, weight: FontWeight.w800, spacing: 1.2 * s),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rodapé: a chamada "Monte o seu grátis" e a marca com o QR (abre a escalação).
class FantasyLineupArtFooter extends StatelessWidget {
  final FantasyLineupArtArgs args;
  final MainAxisAlignment alignment;

  const FantasyLineupArtFooter(this.args, {super.key, this.alignment = MainAxisAlignment.center});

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
            l10n.fantasyLineupArtCta.toUpperCase(),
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
class FantasyLineupArtFooterBand extends StatelessWidget {
  final FantasyLineupArtArgs args;

  const FantasyLineupArtFooterBand(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Container(
      color: AppColors.black.withValues(alpha: 0.35),
      padding: EdgeInsets.fromLTRB(16 * s, 10 * s, 16 * s, (args.story ? 30 : 12) * s),
      width: double.infinity,
      child: FantasyLineupArtFooter(args),
    );
  }
}

/// Foto num círculo com o aro (sem foto, as iniciais).
class FantasyLineupArtAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double size;
  final Color ring;
  final double ringWidth;
  final ArtColors colors;

  const FantasyLineupArtAvatar({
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
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: size * 0.12)],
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

/// Braçadeira "C" do capitão.
class FantasyLineupArtArmband extends StatelessWidget {
  final double size;
  final Color color;

  const FantasyLineupArtArmband({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.black.withValues(alpha: 0.6), width: size * 0.08),
      ),
      child: Text('C', style: ArtFonts.displayStyle(size * 0.62, AppColors.black)),
    );
  }
}

/// Pílula de pontos (verde/vermelha pelo sinal).
class FantasyLineupArtPoints extends StatelessWidget {
  final double points;
  final double size;

  const FantasyLineupArtPoints({super.key, required this.points, required this.size});

  @override
  Widget build(BuildContext context) {
    final negative = points < 0;
    final text = '${points > 0 ? '+' : ''}${FantasyLineupArtData.pointsText(points)}';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 0.35, vertical: size * 0.06),
      decoration: BoxDecoration(
        color: negative ? AppColors.danger : AppColors.primaryStrong,
        borderRadius: BorderRadius.circular(size),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.8), width: size * 0.06),
      ),
      child: Text(text, style: ArtFonts.displayStyle(size * 0.72, AppColors.white)),
    );
  }
}

/// Atleta no campinho: foto no anel da cor do time, escudo, "C", pontos,
/// nome curto e a sigla da vaga.
class FantasyLineupArtPlayerBadge extends StatelessWidget {
  final FantasyLineupArtArgs args;
  final FantasyLineupArtPlayer player;

  /// Diâmetro da foto (as outras medidas saem dele).
  final double photo;

  const FantasyLineupArtPlayerBadge(this.args, {super.key, required this.player, required this.photo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ring = args.teamColorOf(player);
    final points = player.points;
    return SizedBox(
      width: photo * 1.7,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: photo * 1.2,
            height: photo,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                FantasyLineupArtAvatar(
                  name: player.name,
                  photoUrl: player.photoUrl,
                  size: photo,
                  ring: ring,
                  ringWidth: photo * 0.06,
                  colors: args.colors,
                ),
                if (player.team.crestUrl.isNotEmpty || player.team.name.isNotEmpty)
                  Positioned(
                    left: 0,
                    bottom: -photo * 0.02,
                    child: ArtTeamCrest(team: player.team, size: photo * 0.36, color: ring),
                  ),
                if (player.captain)
                  Positioned(
                    right: 0,
                    top: -photo * 0.02,
                    child: FantasyLineupArtArmband(size: photo * 0.34, color: args.colors.accent),
                  ),
                if (points != null)
                  Positioned(
                    right: -photo * 0.1,
                    bottom: -photo * 0.06,
                    child: FantasyLineupArtPoints(points: points, size: photo * 0.3),
                  ),
              ],
            ),
          ),
          SizedBox(height: photo * 0.08),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              player.shortName.toUpperCase(),
              maxLines: 1,
              style: ArtFonts.displayStyle(photo * 0.24, AppColors.white).copyWith(
                shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.6), blurRadius: photo * 0.06)],
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: photo * 0.04),
            padding: EdgeInsets.symmetric(horizontal: photo * 0.1, vertical: photo * 0.01),
            decoration: BoxDecoration(
              color: fantasySlotColor(player.slot),
              borderRadius: BorderRadius.circular(photo * 0.1),
            ),
            child: Text(
              fantasySlotLabel(l10n, player.slot),
              style: ArtFonts.textStyle(photo * 0.15, AppColors.white, weight: FontWeight.w800, spacing: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
