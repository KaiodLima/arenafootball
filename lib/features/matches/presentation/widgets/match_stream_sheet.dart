import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/ads_gate.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/feed_native_ad.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_stream.dart';
import 'package:arena_soccer/features/matches/domain/stream_unlock.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Acompanhar ao vivo" no card/detalhe: com o link de transmissão e no
/// momento certo (dia do jogo, ao vivo ou aguardando), ver [MatchStream].
bool matchStreamVisible(MatchDTO match, MatchCardStatus status) => MatchStream.visible(
      streamUrl: match.streamUrl,
      live: status.live,
      waiting: status.waiting,
      upcomingToday: status.upcoming && !status.undated && status.dayOffset == 0,
    );

/// Texto de compartilhar a transmissão: o placar (já começou) ou o horário
/// (antes do jogo) e o link `/aovivo/…`, que abre o app já na folha.
String matchStreamShareText(AppLocalizations l10n, MatchDTO match, {String? season, DateTime? now}) {
  final status = MatchCardStatus.of(match, now ?? DateTime.now());
  final head = status.live || status.finished
      ? l10n.matchStreamShareLive(match.homeTeam, match.homeGoals, match.awayGoals, match.awayTeam)
      : l10n.matchStreamShareUpcoming(match.homeTeam, match.awayTeam, match.time.trim());
  final link = liveLink(season ?? SeasonCollection.currentSeason, match.id);
  return '$head\n\n${l10n.matchStreamShareCta(link)}';
}

/// Folha da transmissão do YouTube: o placar da partida no alto (ao vivo
/// pelo [updates], a partida que a tela já ouve) e o vídeo embutido, com o
/// "Abrir no YouTube" (canal que bloqueia a incorporação).
Future<void> showMatchStreamSheet(
  BuildContext context, {
  required MatchDTO match,
  String? season,
  String? homeCrest,
  String? awayCrest,
  Stream<MatchDTO>? updates,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (_) => SafeArea(
        top: false,
        child: MatchStreamSheet(
          match: match,
          season: season,
          homeCrest: homeCrest,
          awayCrest: awayCrest,
          updates: updates,
        ),
      ),
    );

class MatchStreamSheet extends StatefulWidget {
  /// Falso nos testes de widget: o player é uma WebView (sem plataforma).
  static bool embedPlayer = true;

  /// Abre o link fora do app (troca nos testes).
  static Future<bool> Function(Uri uri) open = (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

  /// Compartilhar do sistema (troca nos testes).
  static Future<void> Function(String text) shareText = ShareService.shareText;

  /// Vídeo premiado antes do "Abrir no YouTube" (troca nos testes). Sem
  /// usuário no SSV: o vídeo não dá prêmio no servidor.
  static Future<RewardedOutcome> Function(String matchId) watchVideo = (matchId) => sl.isRegistered<AdsService>()
      ? sl<AdsService>().showRewarded(userId: '', customData: '$streamRewardPrefix$matchId')
      : Future.value(RewardedOutcome.failed);

  /// Nos testes: a conta vê anúncio (sem os cubits, o `AdsGate` diz que não).
  @visibleForTesting
  static bool? adsOnForTest;

  /// Liberações do dia (troca nos testes, sem o `SharedPreferences`).
  static Future<Set<String>> Function() unlocks =
      () => sl.isRegistered<PreferencesService>() ? sl<PreferencesService>().getStreamUnlocks() : Future.value({});
  static Future<void> Function(String key, String day) saveUnlock = (key, day) async {
    if (sl.isRegistered<PreferencesService>()) await sl<PreferencesService>().addStreamUnlock(key, day: day);
  };

  final MatchDTO match;

  /// Temporada da partida (link de compartilhar); nula = a atual.
  final String? season;
  final String? homeCrest;
  final String? awayCrest;
  final Stream<MatchDTO>? updates;

  /// Só nos testes: mostra o estado do vídeo bloqueado (a WebView não roda).
  @visibleForTesting
  final bool blockedForTest;

  const MatchStreamSheet({
    super.key,
    required this.match,
    this.season,
    this.homeCrest,
    this.awayCrest,
    this.updates,
    this.blockedForTest = false,
  });

  @override
  State<MatchStreamSheet> createState() => _MatchStreamSheetState();
}

class _MatchStreamSheetState extends State<MatchStreamSheet> {
  late MatchDTO _match = widget.match;
  StreamSubscription<MatchDTO>? _sub;
  YoutubePlayerController? _player;

  /// Partida já liberada hoje (vídeo assistido).
  bool _unlocked = false;

  /// Vídeo em andamento: o botão fica carregando.
  bool _busy = false;

  String get _unlockKey => StreamUnlock.key(widget.match.id, DateTime.now());

  @override
  void initState() {
    super.initState();
    _sub = widget.updates?.listen((match) {
      if (mounted && match.id == _match.id) setState(() => _match = match);
    });
    final id = YoutubeLink.videoIdOf(widget.match.streamUrl);
    if (id != null && MatchStreamSheet.embedPlayer && !widget.blockedForTest) {
      _player = YoutubePlayerController.fromVideoId(
        videoId: id,
        autoPlay: true,
        params: const YoutubePlayerParams(showFullscreenButton: true, strictRelatedVideos: true),
      );
    }
    _loadUnlock();
  }

  Future<void> _loadUnlock() async {
    final keys = await MatchStreamSheet.unlocks();
    if (mounted && keys.contains(_unlockKey)) setState(() => _unlocked = true);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _player?.close();
    super.dispose();
  }

  /// "Abrir no YouTube": com anúncio para a conta e a partida ainda não
  /// liberada hoje, antes o vídeo premiado (assistido até o fim libera; falha
  /// abre direto; fechado antes, não abre).
  Future<void> _requestOpen(bool adsOn) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final needsVideo = StreamUnlock.needsVideo(adsOn: adsOn, unlocked: _unlocked);
    var earned = false;
    if (needsVideo) setState(() => _busy = true);
    final result = await StreamOpenFlow.run(
      needsVideo: needsVideo,
      watch: () async {
        final outcome = await MatchStreamSheet.watchVideo(widget.match.id);
        earned = outcome == RewardedOutcome.earned;
        return outcome;
      },
    );
    if (!mounted) return;
    if (needsVideo) setState(() => _busy = false);
    if (earned) {
      final key = _unlockKey;
      setState(() => _unlocked = true);
      await MatchStreamSheet.saveUnlock(key, StreamUnlock.dayOf(key));
      if (!mounted) return;
    }
    if (result == StreamOpenResult.incomplete) {
      showSnackBar(context: context, message: l10n.matchStreamVideoIncomplete, isSuccess: false);
      return;
    }
    await _openYoutube();
  }

  /// Botão do "Abrir no YouTube" ([primary] com o vídeo bloqueado): com
  /// vídeo pendente, "Assistir vídeo e abrir no YouTube" com o ⓘ.
  Widget _openButton({required bool primary}) => AdsGate(
        builder: (context, config) {
          final l10n = AppLocalizations.of(context);
          final adsOn = MatchStreamSheet.adsOnForTest ?? config != null;
          final needsVideo = StreamUnlock.needsVideo(adsOn: adsOn, unlocked: _unlocked);
          final title = _busy
              ? l10n.matchStreamVideoLoading
              : needsVideo
                  ? l10n.matchStreamWatchToOpen
                  : l10n.matchStreamOpenYoutube;
          void onTap() => _requestOpen(adsOn);
          final button = primary
              ? ArenaButton.primary(
                  key: const ValueKey('match-stream-open-youtube'),
                  title: title,
                  isLoading: _busy,
                  function: onTap,
                )
              : ArenaButton.outlined(
                  key: const ValueKey('match-stream-open-youtube'),
                  title: title,
                  isLoading: _busy,
                  function: onTap,
                );
          return needsVideo ? RewardedAdButtonRow(button: button) : button;
        },
      );

  String get _shareText => matchStreamShareText(AppLocalizations.of(context), _match, season: widget.season);

  /// "WhatsApp": a conversa com o texto pronto; sem o WhatsApp, o compartilhar do sistema.
  Future<void> _shareWhatsapp() async {
    final text = _shareText;
    var opened = false;
    try {
      opened = await MatchStreamSheet.open(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'));
    } catch (_) {
      opened = false;
    }
    if (!opened) await MatchStreamSheet.shareText(text);
  }

  Future<void> _share() => MatchStreamSheet.shareText(_shareText);

  Future<void> _openYoutube() async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.tryParse(_match.streamUrl.isNotEmpty ? _match.streamUrl : widget.match.streamUrl);
    var opened = false;
    if (uri != null) {
      try {
        opened = await MatchStreamSheet.open(uri);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened && mounted) showSnackBar(context: context, message: l10n.matchStreamOpenError);
  }

  /// O vídeo e, embaixo, o "Abrir no YouTube" contornado.
  Widget _video(Widget player) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(AppSizes.s12), child: player),
        const SizedBox(height: AppSizes.s12),
        _openButton(primary: false),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final player = _player;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.matchStreamWatch, style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
          const SizedBox(height: AppSizes.s12),
          _ScoreHeader(match: _match, homeCrest: widget.homeCrest, awayCrest: widget.awayCrest),
          const SizedBox(height: AppSizes.s12),
          _ShareRow(onWhatsapp: _shareWhatsapp, onShare: _share),
          const SizedBox(height: AppSizes.s12),
          if (widget.blockedForTest)
            _BlockedStream(openButton: _openButton(primary: true))
          else if (player != null)
            // Vídeo bloqueado pelo canal (ou indisponível): o aviso e o
            // anúncio no lugar do player; tocando, nada de anúncio.
            YoutubeValueBuilder(
              controller: player,
              buildWhen: (a, b) => a.hasError != b.hasError,
              builder: (context, value) => value.hasError
                  ? _BlockedStream(openButton: _openButton(primary: true))
                  : _video(YoutubePlayer(key: const ValueKey('match-stream-player'), controller: player)),
            )
          else
            _video(AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: AppColors.black,
                alignment: Alignment.center,
                child: const Icon(Icons.smart_display_rounded, color: AppColors.white, size: AppSizes.s48),
              ),
            )),
        ],
      ),
    );
  }
}

/// Vídeo que não toca no app (o canal bloqueou a incorporação ou ele está
/// indisponível): aviso com o "Abrir no YouTube" em destaque e, embaixo, o
/// anúncio nativo do feed para quem vê anúncios (`AdsGate`; sem anúncio, nada).
class _BlockedStream extends StatelessWidget {
  final Widget openButton;

  const _BlockedStream({required this.openButton});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('match-stream-blocked'),
          padding: const EdgeInsets.all(AppSizes.s16),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(AppSizes.s12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.videocam_off_rounded, color: AppColors.danger, size: AppSizes.s36),
              const SizedBox(height: AppSizes.s8),
              Text(
                l10n.matchStreamBlockedTitle,
                textAlign: TextAlign.center,
                style: AppTypography.label(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSizes.s4),
              Text(
                l10n.matchStreamEmbedError,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
              const SizedBox(height: AppSizes.s12),
              openButton,
            ],
          ),
        ),
        AdsGate(
          builder: (context, config) => config != null
              ? const Padding(padding: EdgeInsets.only(top: AppSizes.s12), child: FeedNativeAd())
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Escudos, placar e a pílula AO VIVO/INTERVALO (antes do jogo, o horário).
class _ScoreHeader extends StatelessWidget {
  final MatchDTO match;
  final String? homeCrest;
  final String? awayCrest;

  const _ScoreHeader({required this.match, this.homeCrest, this.awayCrest});

  @override
  Widget build(BuildContext context) {
    final status = MatchCardStatus.of(match, DateTime.now());
    final started = status.live || status.finished;
    Widget team(String name, String? crest) => Expanded(
          child: Column(
            children: [
              TeamCrest(imageUrl: crest, size: AppSizes.s36),
              const SizedBox(height: AppSizes.s4),
              Text(
                name,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        );
    return Row(
      children: [
        team(match.homeTeam, homeCrest),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              started ? '${match.homeGoals} × ${match.awayGoals}' : match.time.trim(),
              key: const ValueKey('match-stream-score'),
              style: AppTypography.title().copyWith(fontSize: AppSizes.s24),
            ),
            if (status.live) ...[
              const SizedBox(height: AppSizes.s4),
              MatchClockBadge(match: match),
            ],
          ],
        ),
        team(match.awayTeam, awayCrest),
      ],
    );
  }
}

/// Cartão do detalhe da partida: "Acompanhar ao vivo" (ou "Transmissão"
/// antes do jogo), abre a folha da transmissão.
class MatchStreamCard extends StatelessWidget {
  final bool live;
  final VoidCallback onTap;

  const MatchStreamCard({super.key, required this.live, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ArenaCard(
      key: const ValueKey('match-stream-card'),
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppSizes.s12),
      padding: const EdgeInsets.all(AppSizes.s12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.s8),
            decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(AppSizes.s10)),
            child: const Icon(Icons.smart_display_rounded, color: AppColors.white, size: AppSizes.s24),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.matchStreamWatch, style: AppTypography.label(color: AppColors.textPrimary)),
                const SizedBox(height: AppSizes.s2),
                Text(
                  live ? l10n.matchStreamCardLive : l10n.matchStreamCardUpcoming,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

/// "Compartilhar a transmissão": WhatsApp (verde) e o compartilhar do sistema.
class _ShareRow extends StatelessWidget {
  final VoidCallback onWhatsapp;
  final VoidCallback onShare;

  const _ShareRow({required this.onWhatsapp, required this.onShare});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Material(
            color: AppColors.whatsapp,
            borderRadius: BorderRadius.circular(AppSizes.s12),
            child: InkWell(
              key: const ValueKey('match-stream-share-whatsapp'),
              borderRadius: BorderRadius.circular(AppSizes.s12),
              onTap: onWhatsapp,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.chat_rounded, color: AppColors.white, size: AppSizes.s18),
                    const SizedBox(width: AppSizes.s8),
                    Text(l10n.matchStreamShareWhatsapp, style: AppTypography.label(color: AppColors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.s8),
        Tooltip(
          message: l10n.matchStreamShare,
          child: Material(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSizes.s12),
            child: InkWell(
              key: const ValueKey('match-stream-share'),
              borderRadius: BorderRadius.circular(AppSizes.s12),
              onTap: onShare,
              child: const Padding(
                padding: EdgeInsets.all(AppSizes.s10),
                child: Icon(Icons.share_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
