import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_ranking_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_ranking/fantasy_ranking_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_controls.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Texto que acompanha a arte: o top 3 com os pontos (ou a posição da conta,
/// no modelo "Minha posição") e o convite com o link do Fantasy.
String fantasyRankingShareText(AppLocalizations l10n, FantasyRankingArtData data, FantasyRankingArtTemplate template) {
  final mine = data.mine;
  if (template == FantasyRankingArtTemplate.mine && mine != null) {
    final where = data.kind == FantasyRankingArtKind.overall
        ? l10n.fantasyRankingArtMineOverall
        : l10n.fantasyRankingArtMineRound(data.round);
    return l10n.fantasyRankingArtShareMine(
        mine.position, where, data.championship, FantasyRankingArtData.pointsText(mine.points), data.link);
  }
  final podium = [
    for (final r in data.rows.take(3))
      '${r.position}º ${r.name} (${l10n.fantasyArtPoints(FantasyRankingArtData.pointsText(r.points))})',
  ].join(', ');
  return switch (data.kind) {
    FantasyRankingArtKind.round => l10n.fantasyRankingArtShareRound(data.round, data.championship, podium, data.link),
    FantasyRankingArtKind.overall => l10n.fantasyRankingArtShareOverall(data.championship, podium, data.link),
    FantasyRankingArtKind.athletes => l10n.fantasyArtShareText(data.round, data.championship, podium, data.link),
  };
}

/// "Compartilhar" do ranking do Fantasy (a aba aberta): modelo, cores, formato
/// e QR (link do Fantasy do campeonato), prévia fiel e salvar/compartilhar
/// (mesma estrutura das outras artes).
class FantasyRankingArtPage extends StatefulWidget {
  const FantasyRankingArtPage({super.key});

  @override
  State<FantasyRankingArtPage> createState() => _FantasyRankingArtPageState();
}

class _FantasyRankingArtPageState extends State<FantasyRankingArtPage> {
  final _artKey = GlobalKey();
  bool _imagesReady = false;
  bool _precacheStarted = false;

  /// Pré-carrega as fotos (com tempo limite): a que falhar vira
  /// as iniciais e a arte segue.
  Future<void> _precache(FantasyRankingArtData data) async {
    if (_precacheStarted) return;
    _precacheStarted = true;
    final urls = {
      for (final r in data.rows) r.photoUrl,
      if (data.mine != null) data.mine!.photoUrl,
    }.where((u) => u.isNotEmpty);
    await Future.wait([
      for (final url in urls)
        precacheImage(EventArtPhoto.providerFor(url), context, onError: (_, __) {})
            .timeout(const Duration(seconds: 6), onTimeout: () {}),
    ]);
    if (mounted) setState(() => _imagesReady = true);
  }

  Future<void> _export(Future<void> Function(Uint8List png, String name) action) async {
    final cubit = BlocProvider.of<FantasyRankingArtCubit>(context);
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    if (state.busy || !_imagesReady) return;
    cubit.setBusy(true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final png = await ArtExporter.capture(_artKey, state.format);
      if (png == null) throw StateError('arte sem tamanho');
      await action(png,
          'arena_fantasy_${state.data.kind.name}_${state.template.name}_${state.format.name}_${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      AppLogger.e('fantasy ranking art export', name: 'FantasyRankingArtPage', error: e);
      if (mounted) showSnackBar(context: context, message: l10n.shareArtError, isSuccess: false);
    } finally {
      if (!cubit.isClosed) cubit.setBusy(false);
    }
  }

  void _save() => _export((png, name) async {
        final l10n = AppLocalizations.of(context);
        final ok = await ShareService.saveImage(png, name: name);
        if (mounted) {
          showSnackBar(context: context, message: ok ? l10n.shareArtSaved : l10n.shareArtSaveError, isSuccess: ok);
        }
      });

  void _share() => _export((png, name) async {
        final state = BlocProvider.of<FantasyRankingArtCubit>(context).state;
        await ShareService.shareImage(
          png,
          text: fantasyRankingShareText(AppLocalizations.of(context), state.data, state.template),
          fileName: '$name.png',
        );
      });

  String _formatLabel(AppLocalizations l10n, ArtFormat format) => switch (format) {
        ArtFormat.feed => l10n.shareArtFormatFeed,
        ArtFormat.story => l10n.shareArtFormatStory,
        ArtFormat.square => l10n.shareArtFormatSquare,
        ArtFormat.landscape => l10n.shareArtFormatLandscape,
      };

  String _templateLabel(AppLocalizations l10n, FantasyRankingArtTemplate template) => switch (template) {
        FantasyRankingArtTemplate.table => l10n.fantasyRankingArtTemplateTable,
        FantasyRankingArtTemplate.podium => l10n.fantasyRankingArtTemplatePodium,
        FantasyRankingArtTemplate.leader => l10n.fantasyRankingArtTemplateLeader,
        FantasyRankingArtTemplate.mine => l10n.fantasyRankingArtTemplateMine,
      };

  String _paletteLabel(AppLocalizations l10n, ArtPalette palette) => switch (palette) {
        ArtPalette.teams => l10n.shareArtPaletteTeams,
        ArtPalette.arena => l10n.shareArtPaletteArena,
        ArtPalette.night => l10n.shareArtPaletteNight,
        ArtPalette.crimson => l10n.shareArtPaletteCrimson,
        ArtPalette.ocean => l10n.shareArtPaletteOcean,
        ArtPalette.graphite => l10n.shareArtPaletteGraphite,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // As paletas fixas não dependem de time: o tema só completa a assinatura.
    const theme = ArtTheme(
      brandDark: AppColors.primaryDark,
      brand: AppColors.primary,
      accent: AppColors.gold,
      home: AppColors.primary,
      away: AppColors.primaryDark,
    );
    return BlocBuilder<FantasyRankingArtCubit, FantasyRankingArtState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<FantasyRankingArtCubit>(context);
        unawaited(_precache(state.data));
        final ready = _imagesReady && !state.busy;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            title: Text(l10n.fantasyRankingArtTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18)),
          ),
          body: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(color: AppColors.black.withValues(alpha: 0.2), blurRadius: AppSizes.s20)
                          ],
                        ),
                        child: RepaintBoundary(
                          key: _artKey,
                          child: FantasyRankingArt(
                            data: state.data,
                            template: state.template,
                            format: state.format,
                            colors: state.palette.resolve(theme),
                            showQr: state.showQr,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ArtControlsPanel(
                children: [
                  ArtChipRow(
                    label: l10n.shareArtTemplate,
                    children: [
                      for (final t in state.data.availableTemplates)
                        ArenaChoiceChip(
                          label: _templateLabel(l10n, t),
                          selected: state.template == t,
                          onTap: () => cubit.selectTemplate(t),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s8),
                  ArtChipRow(
                    label: l10n.shareArtColors,
                    children: [
                      for (final p in fantasyRankingArtPalettes)
                        ArtPaletteDot(
                          palette: p,
                          theme: theme,
                          label: _paletteLabel(l10n, p),
                          selected: state.palette == p,
                          onTap: () => cubit.selectPalette(p),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s8),
                  ArtChipRow(
                    label: l10n.shareArtFormat,
                    children: [
                      for (final f in ArtFormat.values)
                        ArenaChoiceChip(
                          label: _formatLabel(l10n, f),
                          selected: state.format == f,
                          onTap: () => cubit.selectFormat(f),
                        ),
                    ],
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: state.showQr,
                    onChanged: cubit.toggleQr,
                    title: Text(l10n.shareArtQr, style: AppTypography.label(color: AppColors.textPrimary)),
                  ),
                  Row(
                    children: [
                      ArtShareAction(
                        icon: Icons.download_rounded,
                        label: l10n.shareArtSave,
                        color: AppColors.primaryDark,
                        onTap: ready ? _save : null,
                      ),
                      ArtShareAction(
                        icon: Icons.camera_alt_rounded,
                        label: l10n.shareArtInstagram,
                        color: AppColors.instagramStart,
                        onTap: ready ? _share : null,
                      ),
                      ArtShareAction(
                        icon: Icons.chat_rounded,
                        label: l10n.shareWhatsApp,
                        color: AppColors.whatsapp,
                        onTap: ready ? _share : null,
                      ),
                      ArtShareAction(
                        icon: Icons.share_rounded,
                        label: l10n.shareMoreOptions,
                        color: AppColors.textSecondary,
                        onTap: ready ? _share : null,
                      ),
                    ],
                  ),
                  if (!ready)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSizes.s6),
                      child: LinearProgressIndicator(minHeight: 2, color: AppColors.primary),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
