import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/domain/match_calendar.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

/// Cédula de um dia com jogo no calendário: o confronto em destaque (escudos
/// e cores dos dois times), o rótulo do rodapé (horário a jogar, placar ao
/// vivo/jogado), a situação e quantos jogos a mais o dia tem.
class MatchCalendarCell {
  final String homeCrest;
  final String awayCrest;
  final Color? homeColor;
  final Color? awayColor;
  final String label;
  final CalendarDayKind kind;

  /// Jogos do dia além do da cédula (0 = só ele).
  final int extra;

  const MatchCalendarCell({
    this.homeCrest = '',
    this.awayCrest = '',
    this.homeColor,
    this.awayColor,
    required this.label,
    required this.kind,
    this.extra = 0,
  });
}

/// Grade do mês do modo calendário da aba Tabelas: ◀ mês ▶, os dias da
/// semana e os dias; o dia com jogo vira uma cédula com o confronto
/// ([MatchCalendarCell]: escudos nas cores dos times, horário ou placar, "+N"
/// com mais jogos; ao vivo com a borda vermelha, jogado apagado). Hoje com
/// anel, o escolhido com a borda grossa na cor da paleta. Nomes de mês e
/// semana pelo idioma do app.
class MatchCalendarView extends StatelessWidget {
  /// Qualquer dia do mês mostrado.
  final DateTime month;
  final DateTime selected;
  final DateTime today;

  /// Cédula de cada dia (nulo = sem jogo).
  final MatchCalendarCell? Function(DateTime day) cellOf;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;

  /// Depois do ▶ (ex.: o botão de voltar para a lista).
  final Widget? trailing;

  const MatchCalendarView({
    this.trailing,
    super.key,
    required this.month,
    required this.selected,
    required this.today,
    required this.cellOf,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  /// Altura das linhas de dias (a cédula cabe nela).
  static const double _rowHeight = AppSizes.s64;

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final palette = ArenaPalette.of(context);
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstWeekday = material.firstDayOfWeekIndex; // 0 = domingo
    final leading = (first.weekday % 7 - firstWeekday) % 7;
    final rows = ((leading + daysInMonth) / 7).ceil();
    final weekdays = [for (var i = 0; i < 7; i++) material.narrowWeekdays[(firstWeekday + i) % 7]];

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s4, AppSizes.s6, AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('match-calendar-prev'),
                tooltip: l10n.matchesCalendarPrevMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onMonthChanged(DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Text(
                  _capitalize(material.formatMonthYear(first)),
                  key: const Key('match-calendar-title'),
                  textAlign: TextAlign.center,
                  style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
                ),
              ),
              IconButton(
                key: const Key('match-calendar-next'),
                tooltip: l10n.matchesCalendarNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => onMonthChanged(DateTime(month.year, month.month + 1)),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          Row(
            children: [
              for (final name in weekdays)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.s6),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _cell(context, palette, row * 7 + col - leading + 1, daysInMonth),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, ArenaPalette palette, int dayNumber, int daysInMonth) {
    if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox(height: _rowHeight);
    final day = DateTime(month.year, month.month, dayNumber);
    final isSelected = _sameDay(day, selected);
    final isToday = _sameDay(day, today);
    final cell = cellOf(day);

    return InkWell(
      key: Key('match-calendar-day-$dayNumber'),
      borderRadius: BorderRadius.circular(AppSizes.s12),
      onTap: () => onDaySelected(day),
      child: SizedBox(
        height: _rowHeight,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s2),
          child: cell == null
              ? _PlainDay(day: dayNumber, selected: isSelected, today: isToday, palette: palette)
              : _MatchDayTile(
                  key: Key('match-calendar-cell-$dayNumber'),
                  day: dayNumber,
                  cell: cell,
                  selected: isSelected,
                  today: isToday,
                  palette: palette,
                ),
        ),
      ),
    );
  }

  static String _capitalize(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// Dia sem jogo: só o número (hoje com anel, o escolhido preenchido).
class _PlainDay extends StatelessWidget {
  final int day;
  final bool selected;
  final bool today;
  final ArenaPalette palette;

  const _PlainDay({required this.day, required this.selected, required this.today, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.s30,
        height: AppSizes.s30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? palette.primary : AppColors.transparent,
          border: today && !selected ? Border.all(color: palette.primary, width: 1.5) : null,
        ),
        child: Text(
          '$day',
          style: AppTypography.body().copyWith(
            fontSize: AppSizes.s14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// A cédula do dia com jogo: fundo na diagonal com as cores dos dois times,
/// o número do dia na placa branca, os dois escudos sobrepostos, o rótulo
/// (horário/placar) e o "+N".
class _MatchDayTile extends StatelessWidget {
  final int day;
  final MatchCalendarCell cell;
  final bool selected;
  final bool today;
  final ArenaPalette palette;

  const _MatchDayTile({
    super.key,
    required this.day,
    required this.cell,
    required this.selected,
    required this.today,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final live = cell.kind == CalendarDayKind.live;
    final finished = cell.kind == CalendarDayKind.finished;
    final home = cell.homeColor ?? palette.primary;
    final away = cell.awayColor ?? palette.primaryDark;
    final border = live
        ? Border.all(color: AppColors.danger, width: 2)
        : selected
            ? Border.all(color: palette.primary, width: 2.5)
            : today
                ? Border.all(color: palette.primary, width: 1.5)
                : Border.all(color: AppColors.white.withValues(alpha: 0.6));
    final crestSize = AppSizes.s18;
    Widget crest(String url) => Container(
          padding: const EdgeInsets.all(1),
          decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
          child: ClipOval(child: TeamCrest(imageUrl: url.isEmpty ? null : url, size: crestSize)),
        );

    final tile = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.s10),
        border: border,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.5, 0.5],
          colors: [home.withValues(alpha: 0.85), away.withValues(alpha: 0.85)],
        ),
        boxShadow:
            selected ? [BoxShadow(color: palette.primary.withValues(alpha: 0.35), blurRadius: AppSizes.s6)] : const [],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Número do dia na placa branca, no canto.
          Positioned(
            left: AppSizes.s2,
            top: AppSizes.s2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(AppSizes.s6)),
              child: Text(
                '$day',
                style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s10, height: 1.3),
              ),
            ),
          ),
          if (cell.extra > 0)
            Positioned(
              right: AppSizes.s2,
              top: AppSizes.s2,
              child: Container(
                key: Key('match-calendar-extra-$day'),
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppSizes.s6)),
                child: Text(
                  '+${cell.extra}',
                  style:
                      AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s10, height: 1.3),
                ),
              ),
            ),
          Align(
            alignment: const Alignment(0, 0.15),
            child: SizedBox(
              width: crestSize * 2 + 2,
              height: crestSize + 2,
              child: Stack(
                children: [
                  Positioned(left: 0, child: crest(cell.homeCrest)),
                  Positioned(right: 0, child: crest(cell.awayCrest)),
                ],
              ),
            ),
          ),
          // Rodapé: horário (a jogar) ou placar (ao vivo com o pontinho vermelho / jogado).
          Positioned(
            left: 0,
            right: 0,
            bottom: AppSizes.s2,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s4),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppSizes.s6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (live) ...[
                      Container(
                        width: AppSizes.s4,
                        height: AppSizes.s4,
                        decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: AppSizes.s2),
                    ],
                    Text(
                      cell.label,
                      maxLines: 1,
                      style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // Dia já jogado: a cédula um pouco apagada.
    return Opacity(opacity: finished && !selected ? 0.6 : 1, child: tile);
  }
}
