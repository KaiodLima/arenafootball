import 'dart:async';

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/live_score_strip.dart';
import 'package:arena_soccer/features/news/presentation/widgets/live_match_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Faixa fixa no topo do feed com o placar dos jogos ao vivo ([matches]),
/// mostrada quando o usuário rola para além dos cards ao vivo. Um jogo =
/// pílula larga parada; vários = carrossel que gira sozinho, um por vez. O
/// minuto anda a cada 30 s.
class LiveScoresBar extends StatefulWidget {
  final List<NewsDTO> matches;
  final void Function(NewsDTO news) onTap;

  /// Hora fixa (teste): o minuto não anda.
  final DateTime? now;

  const LiveScoresBar({super.key, required this.matches, required this.onTap, this.now});

  /// Altura da faixa (a lista não precisa reservar: ela só aparece com a
  /// rolagem já passada dos cards ao vivo).
  static const double height = AppSizes.s64;

  @override
  State<LiveScoresBar> createState() => _LiveScoresBarState();
}

class _LiveScoresBarState extends State<LiveScoresBar> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (widget.now == null) {
      _tick = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = widget.now ?? DateTime.now();
    final single = widget.matches.length == 1;
    final pills = [
      for (final news in widget.matches)
        _ScorePill(
          key: ValueKey('live-bar-${news.id}'),
          news: news,
          minute: _minuteOf(news, now, l10n),
          onTap: () => widget.onTap(news),
        ),
    ];

    return Semantics(
      container: true,
      label: l10n.liveScoresBarLabel,
      child: Container(
        height: LiveScoresBar.height,
        decoration: BoxDecoration(
          // Dourado: destaca sobre os cards verdes e os brancos do feed.
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.medalGoldLight, AppColors.gold, AppColors.medalGoldDark],
          ),
          border: Border.all(color: AppColors.medalGoldDark),
          borderRadius: BorderRadius.circular(AppSizes.s16),
          boxShadow: const [
            BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s16, offset: Offset(0, AppSizes.s6)),
            BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s4, offset: Offset(0, AppSizes.s2)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
        child: Row(
          children: [
            const LivePill(),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: single ? Center(child: pills.single) : _RotatingScores(pills: pills, animate: widget.now == null),
            ),
          ],
        ),
      ),
    );
  }

  String? _minuteOf(NewsDTO news, DateTime now, AppLocalizations l10n) => liveMinuteLabel(
        clock: news.liveClock,
        halfTime: news.matchStatus == NewsDTO.matchStatusHalfTime,
        lastMinute: news.lastEvent?.minute,
        now: now,
        halfTimeLabel: l10n.reportHalfTime,
      );
}

/// Dois ou mais jogos: um por vez, girando sozinho a cada [interval] (em
/// loop, sempre para a frente), com as bolinhas embaixo. Arrastar troca na
/// mão; com o dedo na faixa o giro pausa e volta [interval] depois de soltar.
class _RotatingScores extends StatefulWidget {
  final List<Widget> pills;

  /// Falso no teste com hora fixa: sem o giro automático.
  final bool animate;

  const _RotatingScores({required this.pills, required this.animate});

  static const Duration interval = Duration(seconds: 4);
  static const Duration transition = Duration(milliseconds: 700);

  @override
  State<_RotatingScores> createState() => _RotatingScoresState();
}

class _RotatingScoresState extends State<_RotatingScores> {
  // Começa longe do zero (num múltiplo da quantidade, no 1º jogo): o loop
  // segue para a frente sem voltar rebobinando.
  late final PageController _controller;
  Timer? _timer;
  late int _page;

  int get _count => widget.pills.length;

  @override
  void initState() {
    super.initState();
    _page = 1000 * _count;
    _controller = PageController(initialPage: _page);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(_RotatingScores.interval, (_) => _next());
  }

  void _next() {
    if (!mounted || !_controller.hasClients) return;
    final target = (_controller.page?.round() ?? _page) + 1;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(target, duration: _RotatingScores.transition, curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _page % _count;
    return Listener(
      onPointerDown: (_) => _timer?.cancel(),
      onPointerUp: (_) => _schedule(),
      onPointerCancel: (_) => _schedule(),
      child: Column(
        children: [
          const SizedBox(height: AppSizes.s4),
          Expanded(
            child: PageView.builder(
              key: const ValueKey('live-bar-carousel'),
              controller: _controller,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => Center(child: widget.pills[index % _count]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _count; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: AppSizes.s2),
                    width: i == current ? AppSizes.s12 : AppSizes.s4,
                    height: AppSizes.s4,
                    decoration: BoxDecoration(
                      color: i == current ? AppColors.textPrimary : AppColors.textPrimary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(AppSizes.s2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Um jogo: escudo, nome, placar (com o minuto embaixo), nome e escudo.
class _ScorePill extends StatelessWidget {
  final NewsDTO news;
  final String? minute;
  final VoidCallback onTap;

  const _ScorePill({super.key, required this.news, required this.minute, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nameStyle = AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12);
    Widget name(String text, TextAlign align) {
      final label = Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: align, style: nameStyle);
      return Expanded(child: label);
    }

    final score = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${news.homeGoals.isEmpty ? '0' : news.homeGoals} – ${news.awayGoals.isEmpty ? '0' : news.awayGoals}',
          style: AppTypography.label(color: AppColors.textPrimary).copyWith(
            fontSize: AppSizes.s16,
            fontWeight: FontWeight.w800,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (minute != null)
          Text(
            minute!,
            key: ValueKey('live-bar-minute-${news.id}'),
            style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s10, height: 1.1),
          ),
      ],
    );

    return Material(
      color: AppColors.white.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(AppSizes.s12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s12),
        onTap: news.matchId.isEmpty ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s4),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              TeamCrest(imageUrl: news.homeCrest, size: AppSizes.s22),
              const SizedBox(width: AppSizes.s6),
              name(news.homeTeam, TextAlign.left),
              const SizedBox(width: AppSizes.s8),
              score,
              const SizedBox(width: AppSizes.s8),
              name(news.awayTeam, TextAlign.right),
              const SizedBox(width: AppSizes.s6),
              TeamCrest(imageUrl: news.awayCrest, size: AppSizes.s22),
            ],
          ),
        ),
      ),
    );
  }
}
