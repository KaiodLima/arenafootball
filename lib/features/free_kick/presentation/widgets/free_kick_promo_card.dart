import 'package:flutter/material.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_physics.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_venue.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_painter.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Card do Desafio de Falta no feed (publicado pelo admin): a cena do jogo
/// parada no topo com o selo "MINI GAME", título, frase, o recorde de quem
/// está vendo e o "Jogar agora". O toque abre o jogo.
class FreeKickPromoCard extends StatelessWidget {
  final String title;
  final String text;

  /// Recorde do aparelho (nulo = ainda lendo; sem partidas = "ainda não jogou").
  final FreeKickStats? stats;
  final VoidCallback? onTap;
  final Widget? trailing;

  const FreeKickPromoCard({
    super.key,
    required this.title,
    required this.text,
    this.stats,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    final stats = this.stats;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s16),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          key: const ValueKey('free-kick-promo-card'),
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primaryDark, AppColors.black],
              ),
              borderRadius: radius,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.55), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.2),
                  blurRadius: AppSizes.s12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 8,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const _Scene(),
                        // Funde a cena com o fundo do card.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.transparent, AppColors.primaryDark],
                              stops: [0.55, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: AppSizes.s12,
                          top: AppSizes.s12,
                          child: _Badge(label: l10n.freeKickPromoBadge),
                        ),
                        if (trailing != null) Positioned(right: AppSizes.s4, top: AppSizes.s4, child: trailing!),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, 0),
                    child: Text(
                      title.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ArtFonts.displayStyle(AppSizes.s28, AppColors.white, spacing: 0.4, height: 1.1),
                    ),
                  ),
                  if (text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s6, AppSizes.s16, 0),
                      child: Text(
                        text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(color: AppColors.whiteSoft),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s14, AppSizes.s16, AppSizes.s16),
                    // Estreito (≤ 320 px de tela): o recorde em cima e o botão embaixo.
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final record = _Record(stats: stats);
                        final play = _PlayButton(label: l10n.freeKickPromoPlay);
                        if (constraints.maxWidth < 300) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (stats != null) ...[record, const SizedBox(height: AppSizes.s10)],
                              Align(alignment: Alignment.centerRight, child: play),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: record),
                            const SizedBox(width: AppSizes.s8),
                            play,
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Recorde do aparelho: "Seu recorde: N pts" + "Chegou à fase M", ou o
/// "Você ainda não jogou"; nulo (lendo) = vazio.
class _Record extends StatelessWidget {
  final FreeKickStats? stats;

  const _Record({required this.stats});

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    if (stats == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Row(
      key: const ValueKey('free-kick-promo-record'),
      children: [
        Icon(
          stats.best > 0 ? Icons.emoji_events_rounded : Icons.sports_soccer_rounded,
          size: AppSizes.s18,
          color: AppColors.gold,
        ),
        const SizedBox(width: AppSizes.s6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                stats.best > 0 ? l10n.freeKickPromoRecord(stats.best) : l10n.freeKickPromoNoRecord,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
              ),
              if (stats.best > 0 && stats.bestLevel > 0)
                Text(
                  l10n.freeKickPromoBestLevel(stats.bestLevel),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A cena do jogo parada (fase 1, fim de tarde) com a prévia de uma curva.
class _Scene extends StatelessWidget {
  const _Scene();

  @override
  Widget build(BuildContext context) {
    final setup = FreeKickSetup.forLevel(1, 3);
    const shot = FreeKickShot(power: 0.55, yaw: 0.12, curve: -0.8);
    final scene = FreeKickScene(setup: setup, theme: FreeKickTheme.brand, venue: FreeKickVenue.finale)
      ..preview = FreeKickSim.previewPath(setup, shot, fraction: 0.6)
      ..clock = 0.4;
    return RepaintBoundary(child: CustomPaint(painter: FreeKickPainter(scene)));
  }
}

class _Badge extends StatelessWidget {
  final String label;

  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sports_esports_rounded, size: AppSizes.s14, color: AppColors.black),
          const SizedBox(width: AppSizes.s4),
          Text(label, style: ArtFonts.displayStyle(AppSizes.s14, AppColors.black, spacing: 1)),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final String label;

  const _PlayButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.medalGoldLight, AppColors.gold, AppColors.medalGoldDark]),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_arrow_rounded, size: AppSizes.s16, color: AppColors.black),
          const SizedBox(width: AppSizes.s4),
          Text(
            label,
            style: AppTypography.label(color: AppColors.black).copyWith(
              fontSize: AppSizes.s12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
