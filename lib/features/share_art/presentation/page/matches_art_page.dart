import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/matches_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_controls.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Uma linha do texto: "19/12 16:00 · A x B" antes do jogo, "A 2 x 1 B"
/// depois (com "AO VIVO · " na frente durante o jogo).
String matchesShareLine(AppLocalizations l10n, MatchesArtRow row) {
  final home = row.home.name;
  final away = row.away.name;
  if (row.showsScore) {
    final line = '$home ${row.homeGoals} x ${row.awayGoals} $away';
    return row.isLive ? '${matchesArtStatusTag(l10n, row)} · $line' : line;
  }
  final when = [
    if (row.date.isEmpty) l10n.matchesArtUndated else row.date,
    if (row.time.isNotEmpty) row.time,
  ].join(' ');
  return '$when · $home x $away';
}

/// Texto que acompanha a arte: o recorte e o campeonato (ou a região), até
/// [maxLines] jogos, "+N jogos" e o link do app. [data] = o recorte inteiro.
String matchesShareText(AppLocalizations l10n, MatchesArtData data, {int maxLines = 10}) {
  final title = switch (data.scope) {
    MatchesArtScope.upcoming => l10n.matchesArtSealUpcoming,
    MatchesArtScope.results => l10n.matchesArtSealResults,
    MatchesArtScope.all => l10n.matchesArtSealAll,
  };
  final where = [
    data.championship.isNotEmpty ? data.championship : data.region,
    if (data.teamFilter.isNotEmpty) data.teamFilter,
  ].where((t) => t.isNotEmpty).join(' · ');
  final rows = data.rows;
  final lines = [
    for (final row in rows.take(maxLines)) matchesShareLine(l10n, row),
    if (data.totalCount > maxLines) l10n.matchesArtMore(data.totalCount - maxLines),
  ].join('\n');
  return l10n.matchesArtShareText(title, where, lines, data.link);
}

/// "Compartilhar jogos" da tela "Todos os jogos": recorte (próximos,
/// resultados ou todos), modelo, cores, formato e QR, prévia fiel e
/// salvar/compartilhar (mesma estrutura das outras artes).
class MatchesArtPage extends StatefulWidget {
  const MatchesArtPage({super.key});

  @override
  State<MatchesArtPage> createState() => _MatchesArtPageState();
}

class _MatchesArtPageState extends State<MatchesArtPage> {
  final _artKey = GlobalKey();
  bool _imagesReady = false;
  final Set<String> _precached = {};

  @override
  void initState() {
    super.initState();
    unawaited(BlocProvider.of<MatchesArtCubit>(context).load());
  }

  /// Pré-carrega escudos e logos (com tempo limite): o que falhar vira o
  /// substituto e a arte segue. As logos chegam depois (cache do campeonato).
  Future<void> _precache(MatchesArtData data) async {
    final urls = {
      for (final r in data.rows)
        for (final team in [r.home, r.away])
          if (team.crestUrl.isNotEmpty) team.crestUrl,
      ...data.logoUrls.where((u) => u.isNotEmpty),
    }.difference(_precached);
    if (urls.isEmpty) {
      if (!_imagesReady && mounted) setState(() => _imagesReady = true);
      return;
    }
    _precached.addAll(urls);
    await Future.wait([
      for (final url in urls)
        precacheImage(ArtTeamCrest.providerFor(url), context, onError: (_, __) {})
            .timeout(const Duration(seconds: 6), onTimeout: () {}),
    ]);
    if (mounted) setState(() => _imagesReady = true);
  }

  Future<void> _export(Future<void> Function(Uint8List png, String name) action) async {
    final cubit = BlocProvider.of<MatchesArtCubit>(context);
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    if (state.busy || !_imagesReady) return;
    cubit.setBusy(true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final png = await ArtExporter.capture(_artKey, state.format);
      if (png == null) throw StateError('arte sem tamanho');
      await action(png,
          'arena_jogos_${state.template.name}_${state.format.name}_${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      AppLogger.e('matches art export', name: 'MatchesArtPage', error: e);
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
        final data = BlocProvider.of<MatchesArtCubit>(context).state.fullData;
        await ShareService.shareImage(
          png,
          text: matchesShareText(AppLocalizations.of(context), data),
          fileName: '$name.png',
        );
      });

  String _formatLabel(AppLocalizations l10n, ArtFormat format) => switch (format) {
        ArtFormat.feed => l10n.shareArtFormatFeed,
        ArtFormat.story => l10n.shareArtFormatStory,
        ArtFormat.square => l10n.shareArtFormatSquare,
        ArtFormat.landscape => l10n.shareArtFormatLandscape,
      };

  String _templateLabel(AppLocalizations l10n, MatchesArtTemplate template) => switch (template) {
        MatchesArtTemplate.list => l10n.matchesArtTemplateList,
        MatchesArtTemplate.cards => l10n.matchesArtTemplateCards,
        MatchesArtTemplate.board => l10n.matchesArtTemplateBoard,
      };

  String _scopeLabel(AppLocalizations l10n, MatchesArtScope scope) => switch (scope) {
        MatchesArtScope.upcoming => l10n.matchesArtScopeUpcoming,
        MatchesArtScope.results => l10n.matchesArtScopeResults,
        MatchesArtScope.all => l10n.matchesArtScopeAll,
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
    return BlocBuilder<MatchesArtCubit, MatchesArtState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<MatchesArtCubit>(context);
        final data = state.data;
        unawaited(_precache(data));
        const theme = matchesArtTheme;
        final ready = _imagesReady && !state.busy;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            title: Text(l10n.matchesArtTitle,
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
                          child: MatchesArt(
                            data: data,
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
                    label: l10n.matchesArtScope,
                    children: [
                      for (final scope in MatchesArtScope.values)
                        Opacity(
                          opacity: state.countOf(scope) > 0 ? 1 : 0.4,
                          child: IgnorePointer(
                            ignoring: state.countOf(scope) == 0,
                            child: ArenaChoiceChip(
                              key: ValueKey('matches-art-scope-${scope.name}'),
                              label: _scopeLabel(l10n, scope),
                              selected: state.scope == scope,
                              onTap: () => cubit.selectScope(scope),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s8),
                  ArtChipRow(
                    label: l10n.shareArtTemplate,
                    children: [
                      for (final t in MatchesArtTemplate.values)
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
                      for (final p in matchesArtPalettes)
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
