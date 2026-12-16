import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/bulk_match_edit.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/date_time_chips.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_duration_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_text_field.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Editar várias partidas": cada campo com a chave "Alterar" (desligada =
/// mantém o de cada partida). Devolve o [BulkMatchEdit] ao salvar (nulo =
/// fechou sem salvar). [now] só para teste.
Future<BulkMatchEdit?> showBulkEditMatchesSheet(
  BuildContext context, {
  required List<MatchDTO> matches,
  DateTime? now,
}) =>
    showModalBottomSheet<BulkMatchEdit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SafeArea(top: false, child: BulkEditMatchesSheet(matches: matches, now: now)),
    );

/// Resumo do que muda, para a confirmação: "Horário → 16:00 · Local → Campo
/// do Vale em 6 partidas".
String bulkEditSummaryText(AppLocalizations l10n, BulkMatchEdit edit, int count) {
  String undefinedOr(String value) => value.isEmpty ? l10n.matchDateUndefined : value;
  final parts = [
    if (edit.date != null) '${l10n.bulkEditDate} → ${undefinedOr(edit.date!)}',
    if (edit.time != null) '${l10n.bulkEditTime} → ${undefinedOr(edit.time!)}',
    if (edit.durationMinutes != null) '${l10n.bulkEditDuration} → ${l10n.bulkEditMinutes(edit.durationMinutes!)}',
    if (edit.venue != null)
      '${l10n.matchReportVenue} → ${edit.venue!.trim().isEmpty ? l10n.bulkEditNoVenue : edit.venue!.trim()}',
    if (edit.matchday != null)
      '${l10n.matchdayTitle} → ${edit.matchday! > 0 ? l10n.matchdayValue(edit.matchday!) : l10n.matchdayNone}',
    if (edit.manualStart != null) '${l10n.matchAutoStart} → ${edit.manualStart! ? l10n.bulkEditOff : l10n.bulkEditOn}',
  ];
  return l10n.bulkEditSummary(parts.join(' · '), count);
}

class BulkEditMatchesSheet extends StatefulWidget {
  final List<MatchDTO> matches;
  final DateTime? now;

  const BulkEditMatchesSheet({super.key, required this.matches, this.now});

  @override
  State<BulkEditMatchesSheet> createState() => _BulkEditMatchesSheetState();
}

class _BulkEditMatchesSheetState extends State<BulkEditMatchesSheet> {
  static const _frequentTimes = ['15:00', '16:00', '19:00', '20:00', '21:00'];

  MatchDTO get _first => widget.matches.first;
  DateTime get _now => widget.now ?? DateTime.now();

  bool _changeDate = false;
  bool _changeTime = false;
  bool _changeDuration = false;
  bool _changeVenue = false;
  bool _changeMatchday = false;
  bool _changeStart = false;

  /// "dd/MM/aaaa" (vazia = a definir), a partir da 1ª partida.
  late String _date = _initialDate();
  late String _time = _first.time;
  late int _duration = _first.durationMinutes;
  late final _venue = TextEditingController(text: _first.venue);
  late int? _matchday = _first.matchday;
  late bool _manualStart = _first.manualStart;

  /// Rodada só com todas as partidas de competição.
  bool get _showsMatchday => BulkMatchEdit.matchdayApplies(widget.matches);

  bool get _anyOn => _changeDate || _changeTime || _changeDuration || _changeVenue || _changeMatchday || _changeStart;

  String _initialDate() {
    final day = MatchDatePicker.dayOf(_first.date, MatchTime.today(_now));
    return day == null ? '' : BulkMatchEdit.formatDay(day);
  }

  @override
  void dispose() {
    _venue.dispose();
    super.dispose();
  }

  BulkMatchEdit get _edit => BulkMatchEdit(
        date: _changeDate ? _date : null,
        time: _changeTime ? _time : null,
        durationMinutes: _changeDuration ? _duration : null,
        venue: _changeVenue ? _venue.text.trim() : null,
        matchday: _changeMatchday && _showsMatchday ? (_matchday ?? 0) : null,
        manualStart: _changeStart ? _manualStart : null,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matches = widget.matches;
    final started = BulkMatchEdit.startedCount(matches, _now);
    final shown = matches.take(3).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bulkEditTitle(matches.length),
              style: AppTypography.title().copyWith(fontSize: AppSizes.s20),
            ),
            const SizedBox(height: AppSizes.s2),
            Text(l10n.bulkEditSubtitle, style: AppTypography.subtitle()),
            const SizedBox(height: AppSizes.s12),
            Wrap(
              spacing: AppSizes.s6,
              runSpacing: AppSizes.s6,
              children: [
                for (final match in shown) _Chip(label: '${match.homeTeam} × ${match.awayTeam}'),
                if (matches.length > shown.length) _Chip(label: l10n.bulkEditMore(matches.length - shown.length)),
              ],
            ),
            if (started > 0) ...[
              const SizedBox(height: AppSizes.s12),
              Container(
                key: const ValueKey('bulk-edit-started-warning'),
                padding: const EdgeInsets.all(AppSizes.s12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.s12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: AppSizes.s20),
                    const SizedBox(width: AppSizes.s8),
                    Expanded(
                      child: Text(
                        l10n.bulkEditStartedWarning(started),
                        style: AppTypography.subtitle(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSizes.s8),
            _FieldRow(
              id: 'date',
              title: l10n.bulkEditDate,
              enabled: _changeDate,
              onChanged: (value) => setState(() => _changeDate = value),
              child: MatchDateField(
                selected: _date,
                allowUndefined: true,
                now: widget.now,
                onSelected: (date) => setState(() => _date = date == null ? '' : BulkMatchEdit.formatDay(date)),
              ),
            ),
            _FieldRow(
              id: 'time',
              title: l10n.bulkEditTime,
              enabled: _changeTime,
              onChanged: (value) => setState(() => _changeTime = value),
              child: MatchTimeChips(
                frequent: _frequentTimes,
                selected: _time,
                onSelected: (time) => setState(() => _time = time),
                undefinedLabel: l10n.matchDateUndefined,
              ),
            ),
            _FieldRow(
              id: 'duration',
              title: l10n.matchReportDuration,
              enabled: _changeDuration,
              onChanged: (value) => setState(() => _changeDuration = value),
              child: MatchDurationPicker(
                label: l10n.matchReportDuration,
                value: _duration,
                onChanged: (minutes) => setState(() => _duration = minutes),
              ),
            ),
            _FieldRow(
              id: 'venue',
              title: l10n.matchReportVenue,
              enabled: _changeVenue,
              onChanged: (value) => setState(() => _changeVenue = value),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ArenaTextField(
                    controller: _venue,
                    labelText: l10n.matchReportVenue,
                    onChaged: (_) => setState(() {}),
                  ),
                  if (_venue.text.trim().isEmpty) ...[
                    const SizedBox(height: AppSizes.s4),
                    Text(
                      l10n.bulkEditVenueEmptyHint,
                      style: AppTypography.subtitle(color: AppColors.danger).copyWith(fontSize: AppSizes.s12),
                    ),
                  ],
                ],
              ),
            ),
            if (_showsMatchday)
              _FieldRow(
                id: 'matchday',
                title: l10n.matchdayTitle,
                enabled: _changeMatchday,
                onChanged: (value) => setState(() => _changeMatchday = value),
                child: MatchdayStepper(value: _matchday, onChanged: (value) => setState(() => _matchday = value)),
              ),
            _FieldRow(
              id: 'start',
              title: l10n.matchAutoStart,
              enabled: _changeStart,
              onChanged: (value) => setState(() => _changeStart = value),
              child: SwitchListTile(
                key: const ValueKey('bulk-edit-auto-start'),
                contentPadding: EdgeInsets.zero,
                value: !_manualStart,
                onChanged: (value) => setState(() => _manualStart = !value),
                activeThumbColor: AppColors.primary,
                title: Text(l10n.matchAutoStart, style: AppTypography.label(color: AppColors.textPrimary)),
                subtitle: Text(
                  _manualStart ? l10n.matchAutoStartOffHint : l10n.matchAutoStartOnHint,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s20),
            Opacity(
              opacity: _anyOn ? 1 : 0.4,
              child: ArenaButton.primary(
                key: const ValueKey('bulk-edit-save'),
                title: l10n.playersPhotoSave,
                function: _anyOn ? () => Navigator.pop(context, _edit) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma linha da folha: título + chave "Alterar"; ligada, o controle aparece.
class _FieldRow extends StatelessWidget {
  final String id;
  final String title;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final Widget child;

  const _FieldRow({
    required this.id,
    required this.title,
    required this.enabled,
    required this.onChanged,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: AppSizes.s16, color: AppColors.greyLight),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
                  if (!enabled)
                    Text(l10n.bulkEditKeep, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ),
            ),
            Text(l10n.bulkEditChange, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            Switch(
              key: ValueKey('bulk-edit-switch-$id'),
              value: enabled,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: enabled
              ? Padding(padding: const EdgeInsets.only(top: AppSizes.s8, bottom: AppSizes.s4), child: child)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;

  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppSizes.s20)),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
      ),
    );
  }
}
