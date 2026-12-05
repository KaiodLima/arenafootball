import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/vote_call_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_ballot_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_callout_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_spotlight_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes "Vote no craque" (divulgar a votação aberta): o QR e o texto levam ao
// `/votacao/...`. Mesma superfície de tamanho fixo das outras artes: medidas
// proporcionais ([VoteCallArgs.s]), fontes Anton + Barlow Condensed.

/// Modelos da arte da votação.
enum VoteCallArtTemplate { callout, spotlight, ballot }

/// Paletas: "Times" (cores dos dois times, padrão) e as fixas.
const List<ArtPalette> voteCallArtPalettes = ArtPalette.values;

/// Tinta escura das peças (placas, painéis).
const voteCallInk = Color(0xFF0E1114);

/// A arte no [template] e no [format] pedidos.
class VoteCallArt extends StatelessWidget {
  final VoteCallArtData data;
  final VoteCallArtTemplate template;
  final ArtFormat format;
  final ArtPalette palette;
  final bool showQr;

  const VoteCallArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    this.palette = ArtPalette.teams,
    this.showQr = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final theme = ArtTheme.of(data.match.home, data.match.away);
    final args = VoteCallArgs(
      data: data,
      format: format,
      theme: theme,
      palette: palette,
      colors: palette.resolve(theme),
      qr: showQr && data.link.isNotEmpty ? data.link : null,
      texts: VoteCallTexts.of(AppLocalizations.of(context), data),
    );
    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: switch (template) {
          VoteCallArtTemplate.callout => VoteCalloutArt(args),
          VoteCallArtTemplate.spotlight => VoteSpotlightArt(args),
          VoteCallArtTemplate.ballot => VoteBallotArt(args),
        },
      ),
    );
  }
}

/// O que os modelos recebem.
class VoteCallArgs {
  final VoteCallArtData data;
  final ArtFormat format;
  final ArtTheme theme;
  final ArtPalette palette;
  final ArtColors colors;
  final String? qr;
  final VoteCallTexts texts;

  const VoteCallArgs({
    required this.data,
    required this.format,
    required this.theme,
    required this.palette,
    required this.colors,
    required this.qr,
    required this.texts,
  });

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;
  bool get teamColors => palette == ArtPalette.teams;
  ResultArtData get match => data.match;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Cor do time (anéis, faixas e escudos ficam sempre na cor do time).
  Color sideColor(ArtSide side) => theme.sideColor(side);

  ArtTeam team(ArtSide side) => side == ArtSide.home ? match.home : match.away;

  /// Fundo de cada metade: a cor do time na paleta "Times"; senão, a paleta.
  Color get homeGround => teamColors ? artHalfColor(theme.home) : colors.base;
  Color get awayGround => teamColors ? artHalfColor(theme.away) : colors.deep;
}

/// Textos prontos (idioma do app).
class VoteCallTexts {
  final String headlineTop;
  final String headlineBottom;
  final String headline;
  final String voteNow;
  final String scan;
  final String youChooseTop;
  final String youChooseBottom;
  final String ballot;
  final String ballotHint;
  final String stamp;
  final String noQr;

  /// "COPA VERDE" / "AMISTOSO".
  final String championship;

  /// "AO VIVO", "FIM DE JOGO"...
  final String status;

  /// "+8 NA DISPUTA" (vazio sem sobra).
  final String others;

  const VoteCallTexts({
    required this.headlineTop,
    required this.headlineBottom,
    required this.headline,
    required this.voteNow,
    required this.scan,
    required this.youChooseTop,
    required this.youChooseBottom,
    required this.ballot,
    required this.ballotHint,
    required this.stamp,
    required this.noQr,
    required this.championship,
    required this.status,
    required this.others,
  });

  factory VoteCallTexts.of(AppLocalizations l10n, VoteCallArtData data) => VoteCallTexts(
        headlineTop: l10n.voteArtHeadlineTop.toUpperCase(),
        headlineBottom: l10n.voteArtHeadlineBottom.toUpperCase(),
        headline: l10n.voteArtHeadline.toUpperCase(),
        voteNow: l10n.voteArtVoteNow.toUpperCase(),
        scan: l10n.voteArtScan.toUpperCase(),
        youChooseTop: l10n.voteArtYouChooseTop.toUpperCase(),
        youChooseBottom: l10n.voteArtYouChooseBottom.toUpperCase(),
        ballot: l10n.voteArtBallot.toUpperCase(),
        ballotHint: l10n.voteArtBallotHint.toUpperCase(),
        stamp: l10n.voteArtStamp.toUpperCase(),
        noQr: l10n.voteArtNoQr.toUpperCase(),
        championship:
            (data.match.championship.isEmpty ? l10n.resultCardFriendly : data.match.championship).toUpperCase(),
        status: ArtStatusChip.labelOf(l10n, data.match.status).toUpperCase(),
        others: data.others > 0 ? l10n.voteArtOthers(data.others).toUpperCase() : '',
      );
}

/// Placar "2 – 1" (antes do jogo, "VS").
String voteCallScore(ResultArtData match, {String separator = '–'}) =>
    match.status == ArtMatchStatus.notStarted ? 'VS' : '${match.homeGoals} $separator ${match.awayGoals}';

/// Foto do atleta num círculo com o anel na cor do time (sem foto, as
/// iniciais) e o selo de gols na partida.
class VoteCallAvatar extends StatelessWidget {
  final VoteCallAthlete athlete;
  final double size;
  final Color ring;
  final Color accent;
  final bool goalBadge;

  const VoteCallAvatar({
    super.key,
    required this.athlete,
    required this.size,
    required this.ring,
    required this.accent,
    this.goalBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final ringWidth = size * 0.065;
    final badge = size * 0.36;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(ringWidth),
            decoration: BoxDecoration(
              color: ring,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: size * 0.025),
              boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: size * 0.14)],
            ),
            child: ClipOval(
              child: ArtPlayerPhoto(url: athlete.photoUrl, initials: athlete.initials, color: ring),
            ),
          ),
          if (goalBadge && athlete.goals > 0)
            Positioned(
              right: -badge * 0.12,
              bottom: -badge * 0.06,
              child: Container(
                height: badge,
                constraints: BoxConstraints(minWidth: badge),
                padding: EdgeInsets.symmetric(horizontal: badge * 0.16),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(badge),
                  border: Border.all(color: voteCallInk, width: badge * 0.08),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sports_soccer_rounded, size: badge * 0.62, color: voteCallInk),
                    if (athlete.goals > 1)
                      Text('${athlete.goals}', style: ArtFonts.displayStyle(badge * 0.62, voteCallInk, height: 1.1)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grade da vitrine: fotos com o anel do time e o nome curto embaixo,
/// [perRow] por linha, centralizadas.
class VoteCallAvatarGrid extends StatelessWidget {
  final VoteCallArgs args;
  final double size;
  final int perRow;
  final Color nameColor;
  final double gap;

  const VoteCallAvatarGrid({
    super.key,
    required this.args,
    required this.size,
    required this.perRow,
    this.nameColor = AppColors.white,
    this.gap = 8,
  });

  @override
  Widget build(BuildContext context) {
    final athletes = args.data.athletes;
    if (athletes.isEmpty) return const SizedBox.shrink();
    final rows = <List<VoteCallAthlete>>[
      for (var i = 0; i < athletes.length; i += perRow) athletes.sublist(i, (i + perRow).clamp(0, athletes.length)),
    ];
    final cell = size + gap;
    // Encolhe inteira se a linha não couber na largura.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) SizedBox(height: size * 0.18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final a in row)
                  Container(
                    width: cell,
                    padding: EdgeInsets.symmetric(horizontal: gap * 0.25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VoteCallAvatar(
                            athlete: a, size: size, ring: args.sideColor(a.side), accent: args.colors.accent),
                        SizedBox(height: size * 0.1),
                        Text(
                          a.shortName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: ArtFonts.textStyle(size * 0.19, nameColor, weight: FontWeight.w800, spacing: 0.3),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloco do QR: o código grande com "APONTE A CÂMERA E VOTE" e a marca; sem
/// QR, a chamada para votar no app e a marca.
class VoteCallScan extends StatelessWidget {
  final VoteCallArgs args;
  final double qrSize;
  final Color color;
  final bool center;

  const VoteCallScan({
    super.key,
    required this.args,
    required this.qrSize,
    this.color = AppColors.white,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = qrSize / 64;
    final qr = args.qr;
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            qr == null ? args.texts.noQr : args.texts.scan,
            maxLines: 1,
            style: ArtFonts.displayStyle(17 * s, color, spacing: 0.6, height: 1.15),
          ),
        ),
        SizedBox(height: 5 * s),
        ArtBranding(
          color: color,
          scale: 0.95 * s,
          alignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
        ),
      ],
    );
    if (qr == null) return caption;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(qrSize * 0.12),
            boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.3), blurRadius: qrSize * 0.12)],
          ),
          child: ArtQrCode(data: qr, size: qrSize),
        ),
        SizedBox(width: 12 * s),
        Flexible(child: caption),
      ],
    );
  }
}

/// Pílula da competição: logos (até 2) e o nome; amistoso, só o nome.
class VoteCallCompetition extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;
  final bool showStatus;

  const VoteCallCompetition({super.key, required this.args, required this.scale, this.showStatus = true});

  @override
  Widget build(BuildContext context) {
    final logos = args.match.championshipLogos;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          logos.isEmpty ? 14 * scale : 5 * scale,
          5 * scale,
          showStatus ? 6 * scale : 14 * scale,
          5 * scale,
        ),
        decoration: BoxDecoration(
          color: voteCallInk.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(40 * scale),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (logos.isNotEmpty) ...[
              ArtChampionshipLogos(urls: logos, height: 26 * scale),
              SizedBox(width: 8 * scale),
            ],
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 220 * scale),
              child: Text(
                args.texts.championship,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ArtFonts.displayStyle(14 * scale, AppColors.white, spacing: 0.8, height: 1.2),
              ),
            ),
            if (showStatus) ...[
              SizedBox(width: 8 * scale),
              ArtStatusChip(status: args.match.status, scale: scale),
            ],
          ],
        ),
      ),
    );
  }
}

/// Faixa dourada "VOTE AGORA", levemente inclinada, com as estrelas.
class VoteCallTape extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;
  final double angle;

  const VoteCallTape({super.key, required this.args, required this.scale, this.angle = -0.04});

  @override
  Widget build(BuildContext context) {
    final accent = args.colors.accent;
    final ink = artOn(accent);
    return Transform.rotate(
      angle: angle,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 3 * scale),
          decoration: BoxDecoration(
            color: accent,
            boxShadow: [
              BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.35), blurRadius: 10 * scale, offset: Offset(0, 4 * scale))
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star_rounded, size: 16 * scale, color: ink),
              SizedBox(width: 6 * scale),
              Text(args.texts.voteNow, style: ArtFonts.displayStyle(21 * scale, ink, spacing: 2.2, height: 1.25)),
              SizedBox(width: 6 * scale),
              Icon(Icons.star_rounded, size: 16 * scale, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}
