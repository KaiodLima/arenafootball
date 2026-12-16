import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Resposta da folha: [day] nulo = "A definir".
typedef MatchDateChoice = ({DateTime? day});

/// Folha da data da partida: atalhos, calendário do mês (com os dias que já
/// têm jogo e os em que um dos times já joga) e, com [allowUndefined], o
/// "A definir". Nula = fechou sem confirmar.
Future<MatchDateChoice?> showMatchDateSheet(
  BuildContext context, {
  required DateTime today,
  DateTime? initial,
  bool initialUndefined = false,
  bool allowUndefined = false,
  Map<DateTime, MatchDayMark> marks = const {},
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<MatchDateChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      top: false,
      child: MatchDateSheet(
        today: MatchDatePicker.dateOnly(today),
        initial: initial == null ? null : MatchDatePicker.dateOnly(initial),
        initialUndefined: initialUndefined,
        allowUndefined: allowUndefined,
        marks: marks,
      ),
    ),
  );
}

class MatchDateSheet extends StatefulWidget {
  final DateTime today;
  final DateTime? initial;
  final bool initialUndefined;
  final bool allowUndefined;
  final Map<DateTime, MatchDayMark> marks;

  /// Meses para trás e para a frente de hoje.
  static const int monthsAround = 12;

  const MatchDateSheet({
    super.key,
    required this.today,
    this.initial,
    this.initialUndefined = false,
    this.allowUndefined = false,
    this.marks = const {},
  });

  @override
  State<MatchDateSheet> createState() => _MatchDateSheetState();
}

class _MatchDateSheetState extends State<MatchDateSheet> {
  late DateTime? _selected = widget.initialUndefined ? null : (widget.initial ?? widget.today);
  late bool _undefined = widget.allowUndefined && widget.initialUndefined;
  late final PageController _pages = PageController(initialPage: _pageOf(_selected ?? widget.today));
  late int _page = _pages.initialPage;

  DateTime get _first => DateTime(widget.today.year, widget.today.month - MatchDateSheet.monthsAround);
  DateTime get _lastDay => DateTime(widget.today.year, widget.today.month + MatchDateSheet.monthsAround + 1, 0);
  int get _pageCount => MatchDateSheet.monthsAround * 2 + 1;

  int _pageOf(DateTime day) {
    final page = (day.year - _first.year) * 12 + day.month - _first.month;
    return page.clamp(0, MatchDateSheet.monthsAround * 2);
  }

  DateTime _monthOf(int page) => DateTime(_first.year, _first.month + page);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page < 0 || page >= _pageCount) return;
    _pages.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _pick(DateTime day) {
    setState(() {
      _selected = day;
      _undefined = false;
    });
    final page = _pageOf(day);
    if (page != _page) _goTo(page);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String plain(String text) => text.replaceAll('.', '');
    final shortcuts = MatchDatePicker.shortcuts(widget.today);

    String shortcutLabel(DateTime day, int index) {
      final offset = MatchDatePicker.offsetOf(day, widget.today);
      if (offset == 0) return l10n.matchFormToday;
      if (offset == 1) return l10n.matchFormTomorrow;
      final number = '${day.day}';
      if (offset > 7) return l10n.matchDateNextSaturday(number);
      return '${plain(DateFormat.E(locale).format(day))} $number';
    }

    final confirmText = _undefined
        ? l10n.matchDateUndefined
        : _selected == null
            ? ''
            : plain(DateFormat('EEE, dd/MM', locale).format(_selected!));

    return Column(
      key: const Key('match-date-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s8, AppSizes.s8),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.matchDateSheetTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
              ),
              IconButton(
                key: const Key('match-date-close'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSizes.s8,
                  runSpacing: AppSizes.s8,
                  children: [
                    for (var i = 0; i < shortcuts.length; i++)
                      ArenaChoiceChip(
                        key: Key('match-date-shortcut-${shortcuts[i].day}-${shortcuts[i].month}'),
                        label: shortcutLabel(shortcuts[i], i),
                        selected: !_undefined && _selected == shortcuts[i],
                        onTap: () => _pick(shortcuts[i]),
                      ),
                    if (widget.allowUndefined)
                      ArenaChoiceChip(
                        key: const Key('match-date-undefined'),
                        label: l10n.matchDateUndefined,
                        icon: Icons.help_outline_rounded,
                        selected: _undefined,
                        onTap: () => setState(() => _undefined = true),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.s16),
                _MonthHeader(
                  title: _capitalize(DateFormat.yMMMM(locale).format(_monthOf(_page))),
                  canPrev: _page > 0,
                  canNext: _page < _pageCount - 1,
                  showToday: _page != _pageOf(widget.today),
                  onPrev: () => _goTo(_page - 1),
                  onNext: () => _goTo(_page + 1),
                  onToday: () => _goTo(_pageOf(widget.today)),
                ),
                const SizedBox(height: AppSizes.s4),
                _WeekdayRow(locale: locale),
                const SizedBox(height: AppSizes.s4),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _undefined ? 0.45 : 1,
                  child: SizedBox(
                    height: _DayCell.height * 6,
                    child: PageView.builder(
                      key: const Key('match-date-months'),
                      controller: _pages,
                      itemCount: _pageCount,
                      onPageChanged: (page) => setState(() => _page = page),
                      itemBuilder: (context, page) {
                        final month = _monthOf(page);
                        return _MonthGrid(
                          month: month,
                          today: widget.today,
                          selected: _undefined ? null : _selected,
                          first: DateTime(widget.today.year - 1, widget.today.month, widget.today.day),
                          last: _lastDay,
                          marks: widget.marks,
                          onPick: _pick,
                        );
                      },
                    ),
                  ),
                ),
                _Legend(month: _monthOf(_page), marks: widget.marks),
                const SizedBox(height: AppSizes.s8),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, AppSizes.s16),
          child: ArenaButton.primary(
            key: const Key('match-date-confirm'),
            title: l10n.matchDateConfirm(confirmText),
            function: (_undefined || _selected != null)
                ? () => Navigator.of(context).pop<MatchDateChoice>((day: _undefined ? null : _selected))
                : null,
          ),
        ),
      ],
    );
  }
}

String _capitalize(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "‹ Dezembro de 2026 ›" + "Hoje" quando está em outro mês.
class _MonthHeader extends StatelessWidget {
  final String title;
  final bool canPrev;
  final bool canNext;
  final bool showToday;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  const _MonthHeader({
    required this.title,
    required this.canPrev,
    required this.canNext,
    required this.showToday,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          key: const Key('match-date-prev'),
          tooltip: l10n.matchDatePrevMonth,
          onPressed: canPrev ? onPrev : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            title,
            key: const Key('match-date-month'),
            textAlign: TextAlign.center,
            style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
          ),
        ),
        if (showToday)
          TextButton(
            key: const Key('match-date-today'),
            onPressed: onToday,
            child: Text(l10n.matchDateBackToday),
          ),
        IconButton(
          key: const Key('match-date-next'),
          tooltip: l10n.matchDateNextMonth,
          onPressed: canNext ? onNext : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

/// D S T Q Q S S (domingo primeiro), pelo locale.
class _WeekdayRow extends StatelessWidget {
  final String locale;

  const _WeekdayRow({required this.locale});

  @override
  Widget build(BuildContext context) {
    // 7/12/2025 é um domingo.
    final names = [
      for (var i = 0; i < 7; i++) DateFormat.E(locale).format(DateTime(2025, 12, 7 + i)).replaceAll('.', ''),
    ];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              names[i].isEmpty ? '' : names[i][0].toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTypography.label(color: i == 0 || i == 6 ? AppColors.primaryStrong : AppColors.textSecondary)
                  .copyWith(fontSize: AppSizes.s12),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime today;
  final DateTime? selected;
  final DateTime first;
  final DateTime last;
  final Map<DateTime, MatchDayMark> marks;
  final ValueChanged<DateTime> onPick;

  const _MonthGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.first,
    required this.last,
    required this.marks,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final weeks = MatchDatePicker.monthGrid(month.year, month.month);
    return Column(
      children: [
        for (final week in weeks)
          Row(
            children: [
              for (final day in week)
                Expanded(
                  child: day == null
                      ? const SizedBox(height: _DayCell.height)
                      : _DayCell(
                          day: day,
                          today: today,
                          selected: day == selected,
                          enabled: !day.isBefore(first) && !day.isAfter(last),
                          mark: marks[day],
                          onTap: () => onPick(day),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  static const double height = AppSizes.s48;

  final DateTime day;
  final DateTime today;
  final bool selected;
  final bool enabled;
  final MatchDayMark? mark;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.enabled,
    required this.mark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = day == today;
    final past = day.isBefore(today);
    final weekend = day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
    final base = weekend ? AppColors.primaryStrong : AppColors.textPrimary;
    final foreground = selected
        ? AppColors.white
        : !enabled
            ? AppColors.greyLight
            : past
                ? base.withValues(alpha: 0.4)
                : base;
    final games = mark?.games ?? 0;
    final clash = mark?.clash ?? false;
    final key = '${day.year}-${day.month}-${day.day}';
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key('match-date-day-$key'),
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: AppSizes.s36,
                height: AppSizes.s36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primaryDark : (weekend && !past ? AppColors.primarySoft : null),
                  border: isToday && !selected ? Border.all(color: AppColors.primary, width: 2) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${day.day}',
                  style: AppTypography.label(color: foreground).copyWith(
                    fontSize: AppSizes.s14,
                    fontWeight: selected || isToday ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (games > 0)
                Positioned(
                  bottom: AppSizes.s1,
                  child: Container(
                    key: clash ? Key('match-date-clash-$key') : Key('match-date-busy-$key'),
                    width: AppSizes.s6,
                    height: AppSizes.s6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: clash ? AppColors.danger : (selected ? AppColors.primary : AppColors.primaryStrong),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Legenda das bolinhas, só quando o mês tem alguma.
class _Legend extends StatelessWidget {
  final DateTime month;
  final Map<DateTime, MatchDayMark> marks;

  const _Legend({required this.month, required this.marks});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inMonth = marks.entries.where((e) => e.key.year == month.year && e.key.month == month.month);
    final busy = inMonth.any((e) => e.value.games > 0 && !e.value.clash);
    final clash = inMonth.any((e) => e.value.clash);
    if (!busy && !clash) return const SizedBox(height: AppSizes.s8);
    Widget item(Color color, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.s8,
              height: AppSizes.s8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: AppSizes.s6),
            Text(text, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          ],
        );
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s8),
      child: Wrap(
        spacing: AppSizes.s16,
        runSpacing: AppSizes.s4,
        alignment: WrapAlignment.center,
        children: [
          if (busy) item(AppColors.primaryStrong, l10n.matchDateLegendBusy),
          if (clash) item(AppColors.danger, l10n.matchDateLegendClash),
        ],
      ),
    );
  }
}
