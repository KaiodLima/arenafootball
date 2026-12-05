import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_ranking/fantasy_ranking_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Pódio": os três primeiros em degraus ouro/prata/bronze (o 1º no centro) e
/// os seguintes em linhas embaixo (até o 8º; no story até o 10º; no quadrado
/// até o 6º; na paisagem só o pódio).
class FantasyRankingPodiumArt extends StatelessWidget {
  final FantasyRankingArtArgs args;

  const FantasyRankingPodiumArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final rows = args.data.rows;
    final top = rows.take(3).toList();
    final order = <FantasyRankingArtRow>[
      if (top.length > 1) top[1],
      if (top.isNotEmpty) top[0],
      if (top.length > 2) top[2],
    ];
    final podium = LayoutBuilder(
      builder: (context, box) => Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: box.maxWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < order.length; i++)
                  Expanded(
                      child: _Step(
                          args: args,
                          row: order[i],
                          step: identical(order[i], top.first) ? 1 : (identical(order[i], order.first) ? 2 : 3))),
              ],
            ),
          ),
        ),
      ),
    );

    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(22 * s, 16 * s, 22 * s, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: args.size.width * 0.32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyRankingArtHeader(args, titleSize: 24, alignStart: true),
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(bottom: 14 * s),
                    child: FantasyRankingArtFooter(args, alignment: MainAxisAlignment.start),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16 * s),
            Expanded(child: podium),
          ],
        ),
      );
    }

    final restCount = args.story ? 7 : (args.square ? 3 : 5);
    final rest = rows.skip(3).take(restCount).toList();
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, args.topPadding, 16 * s, 8 * s),
            child: Column(
              children: [
                FantasyRankingArtHeader(args, titleSize: args.square ? 24 : 30),
                SizedBox(height: 8 * s),
                Expanded(flex: rest.isEmpty ? 1 : (args.story ? 5 : 6), child: podium),
                if (rest.isNotEmpty) ...[
                  SizedBox(height: 8 * s),
                  Expanded(
                    flex: args.story ? 5 : 4,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: FantasyRankingArtList(args, rows: rest, maxRowHeight: args.story ? 44 : 34),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        FantasyRankingArtFooterBand(args),
      ],
    );
  }
}

/// Um degrau: foto, nome, posição · time (atletas), pontos e o degrau na
/// cor da medalha. [step] = altura do degrau (1 o mais alto).
class _Step extends StatelessWidget {
  final FantasyRankingArtArgs args;
  final FantasyRankingArtRow row;
  final int step;

  const _Step({required this.args, required this.row, required this.step});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final l10n = AppLocalizations.of(context);
    final medal = args.medalOf(row.position) ?? AppColors.white;
    final first = step == 1;
    final tall = args.story;
    final photo = (first ? (tall ? 100 : (args.wide ? 64 : 80)) : (tall ? 76 : (args.wide ? 50 : 62))) * s;
    final stepHeight = switch (step) {
          1 => tall ? 120 : (args.wide ? 56 : (args.square ? 40 : 70)),
          2 => tall ? 88 : (args.wide ? 40 : (args.square ? 28 : 50)),
          _ => tall ? 64 : (args.wide ? 28 : (args.square ? 20 : 36)),
        } *
        s;
    final subtitle = fantasyRankingArtSubtitle(l10n, row);
    final tag = row.champion
        ? l10n.fantasyRankingArtChampion
        : row.mine
            ? l10n.fantasyRankingArtYou
            : '';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4 * s),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first) Icon(Icons.workspace_premium_rounded, color: args.colors.accent, size: 26 * s),
          FantasyRankingArtAvatar(
            name: row.name,
            photoUrl: row.photoUrl,
            size: photo,
            ring: medal,
            ringWidth: 3 * s,
            colors: args.colors,
          ),
          SizedBox(height: 6 * s),
          Text(
            row.name.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.displayStyle((first ? 15 : 12.5) * s, AppColors.white, height: 1.05),
          ),
          if (tag.isNotEmpty)
            Container(
              margin: EdgeInsets.only(top: 2 * s),
              padding: EdgeInsets.symmetric(horizontal: 6 * s, vertical: 1 * s),
              decoration: BoxDecoration(color: args.colors.accent, borderRadius: BorderRadius.circular(10 * s)),
              child: Text(tag, style: ArtFonts.textStyle(8 * s, AppColors.black, weight: FontWeight.w800)),
            )
          else if (subtitle.isNotEmpty)
            Text(
              subtitle.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ArtFonts.textStyle(9 * s, AppColors.white.withValues(alpha: 0.75)),
            ),
          SizedBox(height: 2 * s),
          Text(fantasyRankingArtPoints(l10n, row.points), style: ArtFonts.displayStyle((first ? 22 : 17) * s, medal)),
          SizedBox(height: 6 * s),
          Container(
            height: stepHeight,
            width: double.infinity,
            alignment: Alignment.topCenter,
            padding: EdgeInsets.only(top: 4 * s),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [medal, Color.lerp(medal, AppColors.black, 0.45)!],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(6 * s)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${row.position}',
                style: ArtFonts.displayStyle((first ? 32 : 24) * s, AppColors.black.withValues(alpha: 0.75)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
