import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Convocação": as duas metades nas cores dos times com o corte diagonal e
/// os escudos gigantes apagados; o confronto com os escudos grandes e o
/// placar; "QUEM FOI O CRAQUE?" em Anton (a 2ª linha gigante no destaque), a
/// faixa "VOTE AGORA", a vitrine dos participantes e o painel do QR.
class VoteCalloutArt extends StatelessWidget {
  final VoteCallArgs args;

  const VoteCalloutArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final size = args.size;
    final giant = (args.wide ? size.height : size.width) * 0.9;
    final crestTop = args.wide ? (size.height - giant) / 2 : size.height * 0.02;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: ArtSplitPainter(
            home: args.homeGround,
            away: args.awayGround,
            wide: true,
            accent: args.colors.accent,
          ),
        ),
        // Escudos gigantes apagados, sangrando das bordas (só escudo de verdade).
        if (args.match.home.crestUrl.isNotEmpty)
          Positioned(
            left: -giant * 0.45,
            top: crestTop,
            child: Opacity(
              opacity: 0.12,
              child: ArtTeamCrest(team: args.match.home, size: giant, color: args.theme.home, plain: true),
            ),
          ),
        if (args.match.away.crestUrl.isNotEmpty)
          Positioned(
            right: -giant * 0.45,
            top: crestTop,
            child: Opacity(
              opacity: 0.12,
              child: ArtTeamCrest(team: args.match.away, size: giant, color: args.theme.away, plain: true),
            ),
          ),
        // Sombra no alto, no meio (título) e no pé (painel do QR).
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: args.wide ? Alignment.centerLeft : Alignment.topCenter,
              end: args.wide ? Alignment.centerRight : Alignment.bottomCenter,
              colors: args.wide
                  ? [
                      AppColors.black.withValues(alpha: 0.5),
                      AppColors.black.withValues(alpha: 0.12),
                      AppColors.black.withValues(alpha: 0.5),
                    ]
                  : [
                      AppColors.black.withValues(alpha: 0.4),
                      AppColors.black.withValues(alpha: 0.05),
                      AppColors.black.withValues(alpha: 0.38),
                      AppColors.black.withValues(alpha: 0.72),
                    ],
              stops: args.wide ? const [0, 0.5, 1] : const [0, 0.3, 0.6, 1],
            ),
          ),
        ),
        const ArtGrain(opacity: 0.06),
        if (args.wide) _Wide(args) else _Tall(args),
      ],
    );
  }
}

/// Lado do confronto: o escudo num quadro branco e o nome.
class _Team extends StatelessWidget {
  final VoteCallArgs args;
  final ArtSide side;
  final double scale;
  final bool showName;

  const _Team({required this.args, required this.side, required this.scale, this.showName = true});

  @override
  Widget build(BuildContext context) {
    final team = args.team(side);
    final box = 78 * scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: box,
          height: box,
          padding: EdgeInsets.all(box * 0.1),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(box * 0.22),
            border: Border(bottom: BorderSide(color: args.sideColor(side), width: 4 * scale)),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.4),
                blurRadius: 16 * scale,
                offset: Offset(0, 6 * scale),
              ),
            ],
          ),
          child: ArtTeamCrest(team: team, size: box * 0.8, color: args.sideColor(side), plain: true),
        ),
        if (showName) ...[
          SizedBox(height: 8 * scale),
          SizedBox(
            height: 40 * scale,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 120 * scale),
                  child: Text(
                    team.name.toUpperCase(),
                    maxLines: 3,
                    textAlign: TextAlign.center,
                    style: ArtFonts.displayStyle(15 * scale, AppColors.white, spacing: 0.4, height: 1.08).copyWith(
                      shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.5), offset: Offset(0, 2 * scale))],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Placar no meio do confronto (antes do jogo, "VS").
class _Score extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _Score({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    // Placa escura com o filete no destaque: o placar não some no corte.
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 2 * scale),
      decoration: BoxDecoration(
        color: voteCallInk.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border(bottom: BorderSide(color: args.colors.accent, width: 3 * scale)),
        boxShadow: [
          BoxShadow(
              color: AppColors.black.withValues(alpha: 0.4), blurRadius: 12 * scale, offset: Offset(0, 4 * scale)),
        ],
      ),
      child: Text(
        voteCallScore(args.match),
        maxLines: 1,
        style: ArtFonts.displayStyle(42 * scale, AppColors.white, spacing: 1, height: 1.2),
      ),
    );
  }
}

class _Matchup extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;
  final bool showNames;

  const _Matchup({required this.args, required this.scale, this.showNames = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _Team(args: args, side: ArtSide.home, scale: scale, showName: showNames)),
        SizedBox(
          height: 78 * scale,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6 * scale),
              child: _Score(args: args, scale: scale),
            ),
          ),
        ),
        Expanded(child: _Team(args: args, side: ArtSide.away, scale: scale, showName: showNames)),
      ],
    );
  }
}

/// "QUEM FOI O" + "CRAQUE?" gigante no destaque.
class _Headline extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _Headline({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    final shadow = [
      Shadow(color: AppColors.black.withValues(alpha: 0.55), offset: Offset(0, 4 * scale), blurRadius: 10 * scale),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          args.texts.headlineTop,
          maxLines: 1,
          style:
              ArtFonts.displayStyle(30 * scale, AppColors.white, spacing: 1.5, height: 1.05).copyWith(shadows: shadow),
        ),
        Text(
          args.texts.headlineBottom,
          maxLines: 1,
          style:
              ArtFonts.displayStyle(84 * scale, args.colors.accent, spacing: 1, height: 0.98).copyWith(shadows: shadow),
        ),
      ],
    );
  }
}

/// "+8 NA DISPUTA" embaixo da vitrine.
class _Others extends StatelessWidget {
  final VoteCallArgs args;
  final double scale;

  const _Others({required this.args, required this.scale});

  @override
  Widget build(BuildContext context) {
    if (args.texts.others.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 8 * scale),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 2 * scale),
        decoration: BoxDecoration(
          color: voteCallInk.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(20 * scale),
          border: Border.all(color: args.colors.accent.withValues(alpha: 0.7)),
        ),
        child: Text(
          args.texts.others,
          style: ArtFonts.textStyle(10 * scale, AppColors.white, weight: FontWeight.w800, spacing: 1.2),
        ),
      ),
    );
  }
}

/// Painel escuro do QR, com o filete no destaque.
class _ScanPanel extends StatelessWidget {
  final VoteCallArgs args;
  final double qrSize;
  final double scale;

  const _ScanPanel({required this.args, required this.qrSize, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 10 * scale),
      decoration: BoxDecoration(
        color: voteCallInk.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border(top: BorderSide(color: args.colors.accent, width: 3 * scale)),
      ),
      child: Center(child: VoteCallScan(args: args, qrSize: qrSize, center: args.qr == null)),
    );
  }
}

class _Tall extends StatelessWidget {
  final VoteCallArgs args;

  const _Tall(this.args);

  @override
  Widget build(BuildContext context) {
    final story = args.story;
    final square = args.square;
    final k = story ? 1.2 : (square ? 0.82 : 1.0);
    final width = args.size.width - 36;
    final perRow = story && args.data.athletes.length > 3 ? 3 : 6;
    final avatar = story ? 66.0 : (square ? 40.0 : 46.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(18, story ? 54 : (square ? 14 : 20), 18, story ? 40 : (square ? 12 : 16)),
      child: Column(
        children: [
          VoteCallCompetition(args: args, scale: story ? 1.15 : (square ? 0.86 : 1)),
          SizedBox(height: square ? 8 : 14),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: width,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Matchup(args: args, scale: k, showNames: !square),
                      SizedBox(height: (story ? 34 : (square ? 6 : 14)) * k),
                      _Headline(args: args, scale: story ? 1.12 : (square ? 0.74 : 0.94)),
                      SizedBox(height: (story ? 14 : 8) * k),
                      VoteCallTape(args: args, scale: story ? 1.15 : (square ? 0.86 : 1)),
                      if (args.data.athletes.isNotEmpty) ...[
                        SizedBox(height: story ? 34 : (square ? 12 : 18)),
                        VoteCallAvatarGrid(args: args, size: avatar, perRow: perRow, gap: story ? 16 : 12),
                      ],
                      _Others(args: args, scale: story ? 1.15 : 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: square ? 8 : 14),
          _ScanPanel(args: args, qrSize: story ? 84 : (square ? 50 : 62), scale: story ? 1.15 : (square ? 0.8 : 1)),
        ],
      ),
    );
  }
}

class _Wide extends StatelessWidget {
  final VoteCallArgs args;

  const _Wide(this.args);

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(16 * s, 12 * s, 16 * s, 12 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 52,
            child: Column(
              children: [
                VoteCallCompetition(args: args, scale: 0.72 * s),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 200 * s,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Matchup(args: args, scale: 0.62 * s, showNames: false),
                            SizedBox(height: 6 * s),
                            _Headline(args: args, scale: 0.62 * s),
                            SizedBox(height: 6 * s),
                            VoteCallTape(args: args, scale: 0.7 * s),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 14 * s),
          Expanded(
            flex: 48,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VoteCallAvatarGrid(args: args, size: 36 * s, perRow: 3, gap: 10 * s),
                          _Others(args: args, scale: 0.8 * s),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8 * s),
                _ScanPanel(args: args, qrSize: 46 * s, scale: 0.7 * s),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
