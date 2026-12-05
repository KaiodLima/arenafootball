import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_art.dart';
import 'package:arena_soccer/utils/components/pitch_painter.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "Campinho": a frase no topo e o time no campo (ataque em cima, gol
/// embaixo), cada atleta na sua linha com foto, escudo, "C" e pontos.
class FantasyLineupPitchArt extends StatelessWidget {
  final FantasyLineupArtArgs args;

  const FantasyLineupPitchArt(this.args, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    if (args.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20 * s, 14 * s, 16 * s, 12 * s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FantasyLineupArtHeader(args, phraseSize: 30, alignStart: true),
                  SizedBox(height: 8 * s),
                  FantasyLineupArtTotal(args),
                  const Spacer(),
                  FantasyLineupArtFooter(args, alignment: MainAxisAlignment.start),
                ],
              ),
            ),
            SizedBox(width: 14 * s),
            SizedBox(width: args.size.width * 0.42, child: _Field(args)),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, args.topPadding, 16 * s, 8 * s),
            child: Column(
              children: [
                FantasyLineupArtHeader(args, phraseSize: args.story ? 40 : (args.square ? 28 : 34)),
                SizedBox(height: 10 * s),
                Expanded(child: _Field(args)),
                if (args.data.hasPoints) ...[
                  SizedBox(height: 8 * s),
                  FantasyLineupArtTotal(args),
                ],
              ],
            ),
          ),
        ),
        FantasyLineupArtFooterBand(args),
      ],
    );
  }
}

/// O campo com as linhas de atletas espalhadas por igual.
class _Field extends StatelessWidget {
  final FantasyLineupArtArgs args;

  const _Field(this.args);

  @override
  Widget build(BuildContext context) {
    final s = args.s;
    final rows = args.data.pitchRows;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14 * s),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.25), width: 1.2 * s),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.35), blurRadius: 14 * s)],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) {
          final widest = rows.fold(1, (acc, row) => math.max(acc, row.length));
          final lines = math.max(1, rows.length);
          // Foto pela linha mais cheia e pelo número de linhas (o selo tem
          // ~1,7 foto de largura e ~1,6 de altura).
          final photo = math.min(
            math.min(box.maxWidth / (widest * 1.8), box.maxHeight / (lines * 1.7)),
            86 * s,
          );
          return Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: PitchPainter())),
              for (var r = 0; r < rows.length; r++)
                for (var i = 0; i < rows[r].length; i++)
                  Align(
                    alignment: Alignment(
                      _x(i, rows[r].length),
                      rows.length == 1 ? 0 : -0.78 + 1.56 * r / (rows.length - 1),
                    ),
                    child: FantasyLineupArtPlayerBadge(args, player: rows[r][i], photo: photo),
                  ),
            ],
          );
        },
      ),
    );
  }

  /// Posição na linha: um no meio; vários espalhados (como o campinho do app).
  static double _x(int index, int count) {
    if (count == 1) return 0;
    final span = count == 2 ? 0.5 : (count == 3 ? 0.72 : 0.82);
    return -span + 2 * span * index / (count - 1);
  }
}
