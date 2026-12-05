import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/vote_call_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/vote_call_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_controls.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Texto que acompanha a arte: o confronto com o placar e o link da votação.
String voteCallShareText(AppLocalizations l10n, VoteCallArtData data) => l10n.voteArtShareText(
      data.match.home.name.trim(),
      data.match.homeGoals,
      data.match.awayGoals,
      data.match.away.name.trim(),
      data.link,
    );

/// "Divulgar votação" (tela de votação do craque): modelo, cores, formato e
/// QR (link da votação), prévia fiel e salvar/compartilhar (mesma estrutura
/// das outras artes).
class VoteCallArtPage extends StatefulWidget {
  const VoteCallArtPage({super.key});

  @override
  State<VoteCallArtPage> createState() => _VoteCallArtPageState();
}

class _VoteCallArtPageState extends State<VoteCallArtPage> {
  final _artKey = GlobalKey();
  bool _imagesReady = false;
  bool _precacheStarted = false;

  /// Pré-carrega escudos, logos e fotos (com tempo limite): o que falhar vira
  /// o substituto e a arte segue.
  Future<void> _precache(VoteCallArtData data) async {
    if (_precacheStarted) return;
    _precacheStarted = true;
    final m = data.match;
    final providers = <ImageProvider>[
      for (final url in [m.home.crestUrl, m.away.crestUrl])
        if (url.isNotEmpty) ArtTeamCrest.providerFor(url),
      for (final url in m.championshipLogos) ArtChampionshipLogo.providerFor(url),
      for (final a in data.athletes)
        if (a.photoUrl.isNotEmpty) ArtPlayerPhoto.providerFor(a.photoUrl),
    ];
    await Future.wait([
      for (final provider in providers)
        precacheImage(provider, context, onError: (_, __) {}).timeout(const Duration(seconds: 6), onTimeout: () {}),
    ]);
    if (mounted) setState(() => _imagesReady = true);
  }

  Future<void> _export(Future<void> Function(Uint8List png, String name) action) async {
    final cubit = BlocProvider.of<VoteCallArtCubit>(context);
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    if (state.busy || !_imagesReady || state.data == null) return;
    cubit.setBusy(true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final png = await ArtExporter.capture(_artKey, state.format);
      if (png == null) throw StateError('arte sem tamanho');
      await action(
          png, 'arena_votacao_${state.template.name}_${state.format.name}_${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      AppLogger.e('vote art export', name: 'VoteCallArtPage', error: e);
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
        final data = BlocProvider.of<VoteCallArtCubit>(context).state.data;
        if (data == null) return;
        await ShareService.shareImage(
          png,
          text: voteCallShareText(AppLocalizations.of(context), data),
          fileName: '$name.png',
        );
      });

  String _formatLabel(AppLocalizations l10n, ArtFormat format) => switch (format) {
        ArtFormat.feed => l10n.shareArtFormatFeed,
        ArtFormat.story => l10n.shareArtFormatStory,
        ArtFormat.square => l10n.shareArtFormatSquare,
        ArtFormat.landscape => l10n.shareArtFormatLandscape,
      };

  String _templateLabel(AppLocalizations l10n, VoteCallArtTemplate template) => switch (template) {
        VoteCallArtTemplate.callout => l10n.voteArtTemplateCallout,
        VoteCallArtTemplate.spotlight => l10n.voteArtTemplateSpotlight,
        VoteCallArtTemplate.ballot => l10n.voteArtTemplateBallot,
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
    return BlocBuilder<VoteCallArtCubit, VoteCallArtState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<VoteCallArtCubit>(context);
        final data = state.data;
        if (data != null) unawaited(_precache(data));
        final ready = data != null && _imagesReady && !state.busy;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            title: Text(l10n.voteArtTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18)),
          ),
          body: data == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : Column(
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
                                child: VoteCallArt(
                                  data: data,
                                  template: state.template,
                                  format: state.format,
                                  palette: state.palette,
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
                            for (final t in VoteCallArtTemplate.values)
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
                            for (final p in voteCallArtPalettes)
                              ArtPaletteDot(
                                palette: p,
                                theme: ArtTheme.of(data.match.home, data.match.away),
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
