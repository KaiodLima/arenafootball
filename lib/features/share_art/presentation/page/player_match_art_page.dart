import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/player_match_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/player_match_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_controls.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_photo_picker.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Arte do atleta" do card de partida (admin e atleta da partida): o atleta
/// e o jogo que vai acontecer. Modelo, cores, formato e QR, prévia fiel e
/// salvar/compartilhar.
class PlayerMatchArtPage extends StatefulWidget {
  const PlayerMatchArtPage({super.key});

  @override
  State<PlayerMatchArtPage> createState() => _PlayerMatchArtPageState();
}

class _PlayerMatchArtPageState extends State<PlayerMatchArtPage> {
  final _artKey = GlobalKey();
  final _tourTemplates = GlobalKey();
  final _tourFormat = GlobalKey();
  final _tourShare = GlobalKey();
  final _tourFraming = GlobalKey();
  bool _tourRequested = false;

  /// Tour da arte na 1ª visita (com a arte pronta na tela).
  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    TourService.request(
      context,
      TourIds.shareArt,
      () => [
        TourStep(
          target: _artKey,
          icon: Icons.image_rounded,
          title: l10n.tourArtPreviewTitle,
          body: l10n.tourArtPreviewBody,
        ),
        TourStep(
          target: _tourFraming,
          icon: Icons.open_with_rounded,
          title: l10n.tourArtFramingTitle,
          body: l10n.tourArtFramingBody,
        ),
        TourStep(
          target: _tourTemplates,
          icon: Icons.style_rounded,
          title: l10n.tourArtTemplatesTitle,
          body: l10n.tourArtTemplatesBody,
        ),
        TourStep(
          target: _tourFormat,
          icon: Icons.aspect_ratio_rounded,
          title: l10n.tourArtFormatTitle,
          body: l10n.tourArtFormatBody,
        ),
        TourStep(
          target: _tourShare,
          icon: Icons.ios_share_rounded,
          title: l10n.tourArtShareTitle,
          body: l10n.tourArtShareBody,
        ),
      ],
    );
  }

  bool _imagesReady = false;
  bool _precacheStarted = false;

  /// Pré-carrega foto, escudo e logo (com tempo limite): o que falhar vira o
  /// substituto e a arte segue.
  Future<void> _precache(PlayerMatchArtData data) async {
    if (_precacheStarted) return;
    _precacheStarted = true;
    final m = data.match;
    final urls =
        [data.player.photoUrl, m.home.crestUrl, m.away.crestUrl, ...m.championshipLogos].where((u) => u.isNotEmpty);
    await Future.wait([
      for (final url in urls)
        precacheImage(CachedNetworkImageProvider(url), context, onError: (_, __) {})
            .timeout(const Duration(seconds: 6), onTimeout: () {}),
    ]);
    if (mounted) setState(() => _imagesReady = true);
  }

  String? _precachedCutout;
  bool _cutoutReady = true;

  /// Pré-carrega o recorte novo antes de liberar o salvar (a arte exportada
  /// sai com o atleta sem fundo, não com o espaço vazio).
  Future<void> _precacheCutout(String? cutout) async {
    if (cutout == _precachedCutout) return;
    _precachedCutout = cutout;
    if (cutout == null) {
      // Chamado no build: só marca (o build lê logo depois).
      _cutoutReady = true;
      return;
    }
    _cutoutReady = false;
    await precacheImage(ArtPlayerCutout.providerFor(cutout), context, onError: (_, __) {})
        .timeout(const Duration(seconds: 6), onTimeout: () {});
    if (mounted && _precachedCutout == cutout) setState(() => _cutoutReady = true);
  }

  /// Foto do aparelho só para esta arte (em alta; nada é enviado). Carrega
  /// antes de liberar o salvar/compartilhar.
  Future<void> _pickLocalPhoto() async {
    final cubit = BlocProvider.of<PlayerMatchArtCubit>(context);
    final picked = await pickArtPhoto(context);
    if (picked == null || !mounted) return;
    setState(() => _imagesReady = false);
    await precacheImage(ArtPlayerPhoto.localProviderFor(picked), context, onError: (_, __) {})
        .timeout(const Duration(seconds: 6), onTimeout: () {});
    if (!mounted) return;
    cubit.useLocalPhoto(picked);
    setState(() => _imagesReady = true);
  }

  Future<void> _export(Future<void> Function(Uint8List png, String name) action) async {
    final cubit = BlocProvider.of<PlayerMatchArtCubit>(context);
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    if (state.busy || !_imagesReady) return;
    cubit.setBusy(true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final png = await ArtExporter.capture(_artKey, state.format);
      if (png == null) throw StateError('arte sem tamanho');
      await action(png,
          'arena_atleta_jogo_${state.template.name}_${state.format.name}_${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      AppLogger.e('player match art export', name: 'PlayerMatchArtPage', error: e);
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
        final data = BlocProvider.of<PlayerMatchArtCubit>(context).state.data!;
        final l10n = AppLocalizations.of(context);
        final m = data.match;
        final when = [m.date, m.time].where((v) => v.trim().isNotEmpty).join(' ');
        await ShareService.shareImage(
          png,
          text: l10n.playerMatchArtShareText(data.player.name, m.home.name, m.away.name, when, data.player.link),
          fileName: '$name.png',
        );
      });

  String _formatLabel(AppLocalizations l10n, ArtFormat format) => switch (format) {
        ArtFormat.feed => l10n.shareArtFormatFeed,
        ArtFormat.story => l10n.shareArtFormatStory,
        ArtFormat.square => l10n.shareArtFormatSquare,
        ArtFormat.landscape => l10n.shareArtFormatLandscape,
      };

  String _templateLabel(AppLocalizations l10n, PlayerMatchArtTemplate template) => switch (template) {
        PlayerMatchArtTemplate.cover => l10n.playerMatchArtTemplateCover,
        PlayerMatchArtTemplate.countdown => l10n.playerMatchArtTemplateCountdown,
        PlayerMatchArtTemplate.agenda => l10n.playerMatchArtTemplateAgenda,
        PlayerMatchArtTemplate.duel => l10n.playerMatchArtTemplateDuel,
        PlayerMatchArtTemplate.lineup => l10n.playerMatchArtTemplateLineup,
        PlayerMatchArtTemplate.spotlight => l10n.playerMatchArtTemplateSpotlight,
        PlayerMatchArtTemplate.crest => l10n.playerMatchArtTemplateCrest,
        PlayerMatchArtTemplate.crowd => l10n.playerMatchArtTemplateCrowd,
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
    return BlocBuilder<PlayerMatchArtCubit, PlayerMatchArtState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<PlayerMatchArtCubit>(context);
        final data = state.data;
        if (data != null) unawaited(_precache(data));
        if (data != null && _imagesReady) _requestTour();
        final usesCutout = state.template.supportsCutout;
        if (data != null) unawaited(_precacheCutout(state.activeCutout));
        final ready =
            data != null && _imagesReady && !state.busy && (!usesCutout || (_cutoutReady && !state.cutoutBusy));
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            title: Text(l10n.playerMatchArtTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18)),
          ),
          body: data == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSizes.s16),
                              child: Center(
                                child: ArtFramingGesture(
                                  enabled: data.player.photoUrl.isNotEmpty || state.localPhoto != null,
                                  onMove: cubit.moveFraming,
                                  onZoom: cubit.zoomFraming,
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                              color: AppColors.black.withValues(alpha: 0.2), blurRadius: AppSizes.s20)
                                        ],
                                      ),
                                      child: RepaintBoundary(
                                        key: _artKey,
                                        child: ArtPhotoFramingScope(
                                          framing: state.framing,
                                          localPhoto: state.localPhoto,
                                          cutout: state.activeCutout,
                                          child: PlayerMatchArt(
                                            data: data,
                                            template: state.template,
                                            palette: state.palette,
                                            format: state.format,
                                            showQr: state.showQr,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Selo discreto enquanto o atleta é recortado.
                          if (usesCutout && state.cutoutBusy)
                            Positioned(
                              top: AppSizes.s24,
                              left: 0,
                              right: 0,
                              child: Center(child: ArtCutoutBusyBadge(label: l10n.shareArtCutoutBusy)),
                            ),
                        ],
                      ),
                    ),
                    ArtFramingHint(
                      key: _tourFraming,
                      hint: data.player.photoUrl.isNotEmpty || state.localPhoto != null
                          ? l10n.shareArtFramingHint
                          : l10n.shareArtNoPhotoHint,
                      resetLabel: l10n.shareArtFramingReset,
                      onReset: state.framing.isCentered ? null : cubit.resetFraming,
                      usingLocalPhoto: state.localPhoto != null,
                      photoLabel:
                          state.localPhoto != null ? l10n.shareArtUseAthletePhoto : l10n.shareArtUseGalleryPhoto,
                      onPhoto: state.localPhoto != null ? cubit.clearLocalPhoto : _pickLocalPhoto,
                    ),
                    ArtControlsPanel(
                      children: [
                        ArtChipRow(
                          key: _tourTemplates,
                          label: l10n.shareArtTemplate,
                          children: [
                            for (final t in PlayerMatchArtTemplate.values)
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
                            for (final p in ArtPalette.values)
                              ArtPaletteDot(
                                palette: p,
                                theme: ArtTheme.of(data.team, data.opponent),
                                label: _paletteLabel(l10n, p),
                                selected: state.palette == p,
                                onTap: () => cubit.selectPalette(p),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.s8),
                        ArtChipRow(
                          key: _tourFormat,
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
                        if (usesCutout && (data.player.photoUrl.isNotEmpty || state.localPhoto != null))
                          ArtCutoutSwitch(
                            label: l10n.shareArtCutout,
                            subtitle: state.cutoutBusy
                                ? l10n.shareArtCutoutBusy
                                : state.cutoutUnavailable
                                    ? l10n.shareArtCutoutUnavailableDevice
                                    : (state.cutout != null ? l10n.shareArtCutoutHint : l10n.shareArtCutoutUnavailable),
                            value: state.useCutout,
                            available: state.cutout != null && !state.cutoutUnavailable,
                            busy: state.cutoutBusy,
                            onChanged: cubit.toggleCutout,
                          ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          value: state.showQr,
                          onChanged: cubit.toggleQr,
                          title: Text(l10n.shareArtQr, style: AppTypography.label(color: AppColors.textPrimary)),
                        ),
                        Row(
                          key: _tourShare,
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
