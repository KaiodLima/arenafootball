import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/event/event_result_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_board_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_cards_art.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_list_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Artes da lista de jogos ("Todos os jogos"). Mesma superfície de tamanho
// fixo das outras artes: medidas proporcionais ([MatchesArtLayout.s]), fontes
// Anton + Barlow Condensed e o fundo da arte do evento.

/// Modelos da arte da lista de jogos.
enum MatchesArtTemplate { list, cards, board }

/// Paletas: só as fixas ("Times" não se aplica, são muitos times).
const List<ArtPalette> matchesArtPalettes = eventArtPalettes;

/// Tema das bolinhas de paleta (as fixas não usam as cores dos times).
const ArtTheme matchesArtTheme = ArtTheme(
  brandDark: AppColors.primaryDark,
  brand: AppColors.primary,
  accent: AppColors.gold,
  home: AppColors.primary,
  away: AppColors.primaryDark,
);

/// Quanto cabe num modelo/formato: [matches] em unidades (cada jogo vale 1,
/// cada cabeçalho de dia [headerCost]), em até [columns] colunas; com até
/// [singleColumn] unidades fica numa coluna só.
class MatchesArtCapacity {
  final double matches;
  final double headerCost;
  final int columns;
  final double singleColumn;

  const MatchesArtCapacity({
    required this.matches,
    this.headerCost = 0,
    this.columns = 1,
    double? singleColumn,
  }) : singleColumn = singleColumn ?? matches;
}

MatchesArtCapacity matchesArtCapacity(MatchesArtTemplate template, ArtFormat format) => switch (template) {
      MatchesArtTemplate.list => switch (format) {
          ArtFormat.story => const MatchesArtCapacity(matches: 13, headerCost: 0.6),
          ArtFormat.feed => const MatchesArtCapacity(matches: 9, headerCost: 0.6),
          ArtFormat.square => const MatchesArtCapacity(matches: 13, headerCost: 0.6, columns: 2, singleColumn: 7),
          ArtFormat.landscape => const MatchesArtCapacity(matches: 9, headerCost: 0.6, columns: 2, singleColumn: 5),
        },
      MatchesArtTemplate.board => switch (format) {
          ArtFormat.story => const MatchesArtCapacity(matches: 16, headerCost: 0.6),
          ArtFormat.feed => const MatchesArtCapacity(matches: 11, headerCost: 0.6),
          ArtFormat.square => const MatchesArtCapacity(matches: 16, headerCost: 0.6, columns: 2, singleColumn: 8),
          ArtFormat.landscape => const MatchesArtCapacity(matches: 12, headerCost: 0.6, columns: 2, singleColumn: 6),
        },
      MatchesArtTemplate.cards => switch (format) {
          ArtFormat.story => const MatchesArtCapacity(matches: 10, columns: 2),
          ArtFormat.feed => const MatchesArtCapacity(matches: 6, columns: 2),
          ArtFormat.square => const MatchesArtCapacity(matches: 4, columns: 2),
          ArtFormat.landscape => const MatchesArtCapacity(matches: 6, columns: 3),
        },
    };

/// A arte no [template] e no [format] pedidos.
class MatchesArt extends StatelessWidget {
  final MatchesArtData data;
  final MatchesArtTemplate template;
  final ArtFormat format;
  final ArtColors colors;
  final bool showQr;

  const MatchesArt({
    super.key,
    required this.data,
    required this.template,
    required this.format,
    required this.colors,
    this.showQr = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = format.logicalSize;
    final layout = MatchesArtLayout(
      data: data,
      format: format,
      colors: colors,
      capacity: matchesArtCapacity(template, format),
      qr: showQr && data.link.isNotEmpty ? data.link : null,
    );
    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventArtBackground(EventArtArgs(
              data: const EventResultArtData(eventId: '', title: ''),
              format: format,
              colors: colors,
            )),
            MatchesArtFrame(
              layout,
              child: switch (template) {
                MatchesArtTemplate.list => MatchesListArt(layout),
                MatchesArtTemplate.cards => MatchesCardsArt(layout),
                MatchesArtTemplate.board => MatchesBoardArt(layout),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// O que os modelos recebem.
class MatchesArtLayout {
  final MatchesArtData data;
  final ArtFormat format;
  final ArtColors colors;
  final MatchesArtCapacity capacity;
  final String? qr;

  const MatchesArtLayout({
    required this.data,
    required this.format,
    required this.colors,
    required this.capacity,
    this.qr,
  });

  Size get size => format.logicalSize;
  bool get wide => format == ArtFormat.landscape;
  bool get story => format == ArtFormat.story;
  bool get square => format == ArtFormat.square;

  /// Escala das medidas (360 de largura em pé; altura na paisagem).
  double get s => wide ? size.height / 230 : size.width / 360;

  /// Cor do time na arte (sem cor = um tom da paleta).
  Color teamColor(ArtTeam team) => ArtTheme.teamColor(team, Color.lerp(colors.base, AppColors.white, 0.18)!);

  /// Unidades ocupadas pelos dias (jogos + cabeçalhos).
  double unitsOf(List<MatchesArtDay> days) => days.fold(0.0, (sum, d) => sum + capacity.headerCost + d.rows.length);

  /// Os dias repartidos nas colunas do formato: uma coluna enquanto couber;
  /// senão, divididos ao meio (o dia partido repete o cabeçalho).
  List<List<MatchesArtDay>> get columns {
    final days = data.days;
    final units = unitsOf(days);
    if (capacity.columns < 2 || units <= capacity.singleColumn) return [days];
    final target = units / 2;
    final first = <MatchesArtDay>[];
    final second = <MatchesArtDay>[];
    var used = 0.0;
    for (final day in days) {
      if (second.isNotEmpty || used + capacity.headerCost + 1 > target + 0.5) {
        second.add(day);
        continue;
      }
      used += capacity.headerCost;
      final take = <MatchesArtRow>[];
      final rest = <MatchesArtRow>[];
      for (final row in day.rows) {
        if (rest.isEmpty && used + 1 <= target + 0.5) {
          take.add(row);
          used += 1;
        } else {
          rest.add(row);
        }
      }
      first.add(MatchesArtDay(date: day.date, day: day.day, offset: day.offset, rows: take));
      if (rest.isNotEmpty) second.add(MatchesArtDay(date: day.date, day: day.day, offset: day.offset, rows: rest));
    }
    return [first, if (second.isNotEmpty) second];
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

/// "SÁB · 19/12", "HOJE · 19/12", "AMANHÃ · 20/12", "ONTEM · 18/12" ou
/// "A DEFINIR".
String matchesArtDayLabel(AppLocalizations l10n, MatchesArtDay day) {
  final date = day.day;
  if (date == null) return l10n.matchCardUndated.toUpperCase();
  final dm = '${_two(date.day)}/${_two(date.month)}';
  final name = switch (day.offset) {
    0 => l10n.matchCardToday,
    1 => l10n.matchCardTomorrow,
    -1 => l10n.matchesYesterday,
    _ => l10n.shareArtWeekdayShort(date.weekday.toString()),
  };
  return '${name.toUpperCase()} · $dm';
}

/// "SÁB 19/12" curto para a pílula do cartão (sem "HOJE"/"AMANHÃ" longos).
String matchesArtShortDay(AppLocalizations l10n, DateTime? day, int? offset) {
  if (day == null) return l10n.matchCardUndated.toUpperCase();
  final dm = '${_two(day.day)}/${_two(day.month)}';
  if (offset == 0) return '${l10n.matchCardToday.toUpperCase()} · $dm';
  return '${l10n.shareArtWeekdayShort(day.weekday.toString()).toUpperCase()} $dm';
}

/// Rótulo da fase como no selo da partida ("GRUPO A", "SEMIFINAL"...).
String matchesArtStageLabel(AppLocalizations l10n, MatchRound round) {
  final stage = round.stage;
  if (stage == null) return groupLabel(l10n, round.groupName).toUpperCase();
  return switch (stage) {
    MatchStage.roundOf16 => l10n.matchStageBadgeRoundOf16,
    MatchStage.quarterFinal => l10n.matchStageBadgeQuarterFinal,
    MatchStage.semiFinal => l10n.matchStageBadgeSemiFinal,
    MatchStage.thirdPlace => l10n.matchStageBadgeThirdPlace,
    MatchStage.finalMatch => l10n.matchStageBadgeFinal,
    MatchStage.other => l10n.matchStageBadgeOther,
  };
}

/// Linha pequena do jogo: fase · rodada · local (o que houver).
String matchesArtCaption(AppLocalizations l10n, MatchesArtRow row, {bool venue = true}) => [
      if (row.round case final round?) matchesArtStageLabel(l10n, round),
      if (row.matchday case final n?) l10n.matchdayBadge(n),
      if (venue && row.venue.isNotEmpty) row.venue.toUpperCase(),
    ].join('  ·  ');

/// Centro do jogo: "16:00" (ou "--:--"), ou o placar "2 - 1".
String matchesArtCenter(MatchesArtRow row) {
  if (row.showsScore) return '${row.homeGoals} - ${row.awayGoals}';
  return row.time.isEmpty ? '--:--' : row.time;
}

/// Etiqueta da situação: AO VIVO, INT, AGUARDANDO, FIM ou nada.
String matchesArtStatusTag(AppLocalizations l10n, MatchesArtRow row) => switch (row.status) {
      MatchesArtStatus.live => l10n.matchCardLiveShort,
      MatchesArtStatus.halfTime => l10n.matchCardHalfTimeShort,
      MatchesArtStatus.waiting => l10n.matchCardWaiting,
      MatchesArtStatus.finished => l10n.matchCardFinishedShort,
      _ => '',
    };

/// Vermelho do "AO VIVO".
const Color matchesArtLiveColor = Color(0xFFE53935);

/// Cabeçalho: logos do campeonato, o selo do recorte ("PRÓXIMOS JOGOS"), o
/// título (campeonato ou "Jogos · região") e o time do filtro, a região e a
/// temporada embaixo. [inline] = em linha (paisagem).
class MatchesArtHeader extends StatelessWidget {
  final MatchesArtLayout layout;
  final double titleSize;
  final bool inline;

  const MatchesArtHeader(this.layout, {super.key, required this.titleSize, this.inline = false});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final l10n = AppLocalizations.of(context);
    final data = layout.data;
    final title = data.championship.isNotEmpty ? data.championship : l10n.matchesArtRegionTitle(data.region);
    final subtitle = [
      if (data.teamFilter.isNotEmpty) data.teamFilter,
      if (data.championship.isNotEmpty) data.region,
      if (data.season.isNotEmpty) data.season,
    ].where((t) => t.isNotEmpty).join('  ·  ');
    final seal = switch (data.scope) {
      MatchesArtScope.upcoming => l10n.matchesArtSealUpcoming,
      MatchesArtScope.results => l10n.matchesArtSealResults,
      MatchesArtScope.all => l10n.matchesArtSealAll,
    };
    final align = inline ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
            decoration: BoxDecoration(color: layout.colors.accent, borderRadius: BorderRadius.circular(20 * s)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  data.scope == MatchesArtScope.results ? Icons.scoreboard_rounded : Icons.event_rounded,
                  size: 11 * s,
                  color: AppColors.black,
                ),
                SizedBox(width: 4 * s),
                Text(
                  seal.toUpperCase(),
                  style: ArtFonts.textStyle(10 * s, AppColors.black, weight: FontWeight.w800, spacing: 1.4 * s),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5 * s),
        // Nome longo da competição: encolhe inteiro em vez de cortar.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: inline ? Alignment.centerLeft : Alignment.center,
          child: Text(
            title.toUpperCase(),
            maxLines: 1,
            style: ArtFonts.displayStyle(titleSize * s, AppColors.white, height: 1.02, spacing: 0.4).copyWith(
              shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: Offset(0, 2 * s))],
            ),
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          SizedBox(height: 2 * s),
          Text(
            subtitle.toUpperCase(),
            textAlign: inline ? TextAlign.start : TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ArtFonts.textStyle(11 * s, layout.colors.accent, weight: FontWeight.w800, spacing: 1.2 * s),
          ),
        ],
      ],
    );
    if (inline) {
      return Row(
        children: [
          if (data.logoUrls.isNotEmpty) ...[
            ArtChampionshipLogos(urls: data.logoUrls, height: 40 * s),
            SizedBox(width: 10 * s),
          ],
          Expanded(child: texts),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (data.logoUrls.isNotEmpty) ...[
          ArtChampionshipLogos(urls: data.logoUrls, height: (layout.square ? 26 : 34) * s),
          SizedBox(height: 6 * s),
        ],
        texts,
      ],
    );
  }
}

/// "+N jogos" quando nem todos cabem.
class MatchesArtMore extends StatelessWidget {
  final MatchesArtLayout layout;

  const MatchesArtMore(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final hidden = layout.data.hiddenCount;
    if (hidden <= 0) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 3 * s),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20 * s),
        border: Border.all(color: layout.colors.accent.withValues(alpha: 0.6), width: 1 * s),
      ),
      child: Text(
        AppLocalizations.of(context).matchesArtMore(hidden).toUpperCase(),
        style: ArtFonts.textStyle(10 * s, layout.colors.accent, weight: FontWeight.w800, spacing: 1 * s),
      ),
    );
  }
}

/// Moldura comum: cabeçalho, o conteúdo do modelo, o "+N jogos" e o rodapé
/// com a marca e o QR. Na paisagem, cabeçalho e marca dividem a faixa de cima.
class MatchesArtFrame extends StatelessWidget {
  final MatchesArtLayout layout;
  final Widget child;

  const MatchesArtFrame(this.layout, {super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final more = layout.data.hiddenCount > 0;
    if (layout.wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 18 * s, 10 * s),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: MatchesArtHeader(layout, titleSize: 22, inline: true)),
                SizedBox(width: 12 * s),
                ArtBranding(color: AppColors.white, scale: layout.s * 0.95, qrData: layout.qr),
              ],
            ),
            SizedBox(height: 8 * s),
            Expanded(child: child),
            if (more) ...[SizedBox(height: 5 * s), MatchesArtMore(layout)],
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, (layout.story ? 46 : 18) * s, 16 * s, 0),
            child: Column(
              children: [
                MatchesArtHeader(layout, titleSize: layout.square ? 24 : (layout.story ? 34 : 30)),
                SizedBox(height: (layout.story ? 16 : 10) * s),
                Expanded(child: child),
                SizedBox(height: 6 * s),
                if (more) ...[MatchesArtMore(layout), SizedBox(height: 6 * s)],
              ],
            ),
          ),
        ),
        Container(
          color: AppColors.black.withValues(alpha: 0.3),
          padding: EdgeInsets.fromLTRB(16 * s, 8 * s, 16 * s, (layout.story ? 30 : 10) * s),
          width: double.infinity,
          child: ArtBranding(color: AppColors.white, scale: s, qrData: layout.qr),
        ),
      ],
    );
  }
}

/// Cabeçalho de um dia nas listas: o rótulo na cor de destaque e um fio.
class MatchesArtDayHeader extends StatelessWidget {
  final MatchesArtLayout layout;
  final MatchesArtDay day;
  final double height;
  final Color? color;

  const MatchesArtDayHeader(this.layout, {super.key, required this.day, required this.height, this.color});

  @override
  Widget build(BuildContext context) {
    final s = layout.s;
    final accent = color ?? layout.colors.accent;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) => Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(width: 3 * s, height: height * 0.55, color: accent),
            SizedBox(width: 5 * s),
            // Coluna estreita: o rótulo encolhe; o fio ocupa o resto.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  matchesArtDayLabel(AppLocalizations.of(context), day),
                  maxLines: 1,
                  style: ArtFonts.textStyle((height * 0.55).clamp(7 * s, 12 * s), accent,
                      weight: FontWeight.w800, spacing: 1.2 * s),
                ),
              ),
            ),
            SizedBox(width: 6 * s),
            Expanded(child: Container(height: 1 * s, color: accent.withValues(alpha: 0.3))),
          ],
        ),
      ),
    );
  }
}

/// Texto de uma linha que encolhe até [minScale] para caber na largura e só
/// então corta com reticências (nomes de time nas listas).
class MatchesArtFitText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final double minScale;

  const MatchesArtFitText(this.text,
      {super.key, required this.style, this.textAlign = TextAlign.start, this.minScale = 0.7});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final size = style.fontSize ?? 12;
        var fitted = size;
        if (box.maxWidth.isFinite && box.maxWidth > 0) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();
          if (painter.width > box.maxWidth) fitted = size * math.max(minScale, box.maxWidth / painter.width * 0.98);
          painter.dispose();
        }
        return Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: style.copyWith(fontSize: fitted),
        );
      });
}
