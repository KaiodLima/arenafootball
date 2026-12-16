import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_date_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_time_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Campo da data da partida: a data por extenso e o relativo ("Em 3 dias");
/// o toque abre a folha [showMatchDateSheet] (atalhos, calendário do mês com
/// os dias que já têm jogo e, com [allowUndefined], o "A definir", que
/// devolve nulo). Fechar a folha sem confirmar não muda nada.
class MatchDateField extends StatelessWidget {
  /// Data atual ("dd/MM" ou "dd/MM/aaaa"; vazia = a definir).
  final String selected;
  final ValueChanged<DateTime?> onSelected;
  final bool allowUndefined;

  /// Marcas do calendário (`MatchDatePicker.marks`).
  final Map<DateTime, MatchDayMark> marks;

  /// Só para teste.
  final DateTime? now;

  const MatchDateField({
    super.key,
    required this.selected,
    required this.onSelected,
    this.allowUndefined = false,
    this.marks = const {},
    this.now,
  });

  Future<void> _open(BuildContext context, DateTime today, DateTime? day) async {
    final choice = await showMatchDateSheet(
      context,
      today: today,
      initial: day,
      initialUndefined: selected.trim().isEmpty,
      allowUndefined: allowUndefined,
      marks: marks,
    );
    // Ao fechar a folha o Flutter devolve o foco ao último campo: tira de novo.
    _dropFocus();
    if (choice != null) onSelected(choice.day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = MatchTime.today(now ?? DateTime.now());
    final undefined = selected.trim().isEmpty;
    final day = MatchDatePicker.dayOf(selected, today);

    final String title;
    final String? subtitle;
    if (undefined) {
      title = l10n.matchDateUndefinedLong;
      subtitle = null;
    } else if (day == null) {
      title = selected;
      subtitle = null;
    } else {
      final text = DateFormat.MMMMEEEEd(locale).format(day);
      title = text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
      final offset = MatchDatePicker.offsetOf(day, today);
      subtitle = switch (offset) {
        0 => l10n.matchFormToday,
        1 => l10n.matchFormTomorrow,
        > 1 => l10n.matchDateInDays(offset),
        _ => l10n.matchDateDaysAgo(-offset),
      };
    }

    return Material(
      key: const Key('match-date-field'),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.s12),
        side: const BorderSide(color: AppColors.greyLight),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s12),
        onTap: () => _open(context, today, day),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s14, vertical: AppSizes.s12),
          child: Row(
            children: [
              Container(
                width: AppSizes.s40,
                height: AppSizes.s40,
                decoration: BoxDecoration(
                  color: undefined ? AppColors.background : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSizes.s10),
                ),
                child: Icon(
                  undefined ? Icons.event_busy_rounded : Icons.calendar_month_rounded,
                  color: undefined ? AppColors.textSecondary : AppColors.primaryDark,
                  size: AppSizes.s22,
                ),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      key: const Key('match-date-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: undefined ? AppColors.textSecondary : AppColors.textPrimary)
                          .copyWith(fontSize: AppSizes.s16),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        key: const Key('match-date-relative'),
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horário: os mais usados na região e "Outro horário" (folha
/// [showMatchTimeSheet] com as rodinhas de hora e minuto). Com
/// [undefinedLabel], a ficha "A definir" (devolve '').
class MatchTimeChips extends StatelessWidget {
  final List<String> frequent;
  final String selected;
  final ValueChanged<String> onSelected;
  final String? undefinedLabel;

  const MatchTimeChips({
    super.key,
    required this.frequent,
    required this.selected,
    required this.onSelected,
    this.undefinedLabel,
  });

  Future<void> _pickOther(BuildContext context) async {
    final picked = await showMatchTimeSheet(context, initial: selected);
    // Ao fechar a folha o Flutter devolve o foco ao último campo: tira de novo.
    _dropFocus();
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final custom = selected.isNotEmpty && !frequent.contains(selected);

    return Wrap(
      spacing: AppSizes.s8,
      runSpacing: AppSizes.s8,
      children: [
        for (final time in frequent)
          ArenaChoiceChip(label: time, selected: time == selected, onTap: () => onSelected(time)),
        ArenaChoiceChip(
          key: const Key('match-time-other'),
          label: custom ? selected : l10n.matchFormOtherTime,
          icon: Icons.schedule_rounded,
          selected: custom,
          onTap: () => _pickOther(context),
        ),
        if (undefinedLabel != null)
          ArenaChoiceChip(
            key: const Key('match-time-undefined'),
            label: undefinedLabel!,
            icon: Icons.help_outline_rounded,
            selected: selected.trim().isEmpty,
            onTap: () => onSelected(''),
          ),
      ],
    );
  }
}

void _dropFocus() => FocusManager.instance.primaryFocus?.unfocus();
