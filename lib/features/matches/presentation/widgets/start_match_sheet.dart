import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Atalhos do "Começou há…" (minutos).
const List<int> startOffsetQuickMinutes = [5, 10, 15, 20, 30];

/// Folha do "Iniciar"/"Iniciar 2º tempo": "Começou agora" ou "Começou há…"
/// (fichas 5 · 10 · 15 · 20 · 30 e "Outro" com −/+ até 120). No início, a
/// sugestão é quanto o horário marcado já passou ("Pelo horário, ~20 min").
/// Devolve os minutos já jogados (0 = agora) ou nulo se fechou sem escolher.
Future<int?> showStartMatchSheet(
  BuildContext context,
  MatchDTO match, {
  bool secondHalf = false,
  DateTime? now,
}) {
  final suggestion = secondHalf ? 0 : MatchClock.suggestedStartOffset(match, now ?? DateTime.now());
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SafeArea(top: false, child: StartMatchSheet(secondHalf: secondHalf, suggestion: suggestion)),
  );
}

/// Muda a fase pedindo antes, no início e no 2º tempo, quantos minutos já
/// foram jogados ([showStartMatchSheet]); fechar a folha não faz nada. As
/// outras fases vão direto, com 0.
Future<void> runMatchPhase(
  BuildContext context, {
  required MatchDTO match,
  required MatchPhase phase,
  required void Function(MatchPhase phase, int offsetMinutes) apply,
}) async {
  if (phase != MatchPhase.start && phase != MatchPhase.secondHalf) {
    apply(phase, 0);
    return;
  }
  final offset = await showStartMatchSheet(context, match, secondHalf: phase == MatchPhase.secondHalf);
  if (offset == null) return;
  HapticFeedback.mediumImpact();
  apply(phase, offset);
}

class StartMatchSheet extends StatefulWidget {
  final bool secondHalf;

  /// Minutos sugeridos pelo horário (0 = sem sugestão).
  final int suggestion;

  const StartMatchSheet({super.key, required this.secondHalf, required this.suggestion});

  @override
  State<StartMatchSheet> createState() => _StartMatchSheetState();
}

class _StartMatchSheetState extends State<StartMatchSheet> {
  late int _minutes = widget.suggestion;
  bool _other = false;

  void _pick(int minutes) => setState(() {
        _minutes = minutes;
        _other = false;
      });

  void _bump(int delta) => setState(() {
        _minutes = (_minutes + delta).clamp(0, MatchDTO.maxOffsetMinutes);
      });

  String _confirmLabel(AppLocalizations l10n) {
    if (widget.secondHalf) {
      return _minutes == 0 ? l10n.startSheetSecondHalfNow : l10n.startSheetSecondHalfAgo(_minutes);
    }
    return _minutes == 0 ? l10n.matchDelayStartedNow : l10n.startSheetStartedAgo(_minutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final suggestion = widget.suggestion;
    final showSuggestion = suggestion > 0 && !startOffsetQuickMinutes.contains(suggestion);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.s10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_circle_outline_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Text(
                  widget.secondHalf ? l10n.startSheetSecondHalfTitle : l10n.startSheetTitle,
                  style: AppTypography.title(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s8),
          Text(l10n.startSheetHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          const SizedBox(height: AppSizes.s16),
          Wrap(
            spacing: AppSizes.s8,
            runSpacing: AppSizes.s8,
            children: [
              ArenaChoiceChip(
                key: const ValueKey('start-offset-0'),
                label: l10n.startSheetNow,
                selected: !_other && _minutes == 0,
                onTap: () => _pick(0),
              ),
              if (showSuggestion)
                ArenaChoiceChip(
                  key: const ValueKey('start-offset-suggestion'),
                  label: l10n.startSheetBySchedule(suggestion),
                  icon: Icons.schedule_rounded,
                  selected: !_other && _minutes == suggestion,
                  onTap: () => _pick(suggestion),
                ),
              for (final minutes in startOffsetQuickMinutes)
                ArenaChoiceChip(
                  key: ValueKey('start-offset-$minutes'),
                  label: minutes == suggestion ? l10n.startSheetBySchedule(minutes) : l10n.startSheetMinutes(minutes),
                  selected: !_other && _minutes == minutes,
                  onTap: () => _pick(minutes),
                ),
              ArenaChoiceChip(
                key: const ValueKey('start-offset-other'),
                label: l10n.startSheetOther,
                icon: Icons.tune_rounded,
                selected: _other,
                onTap: () => setState(() => _other = true),
              ),
            ],
          ),
          if (_other) ...[
            const SizedBox(height: AppSizes.s12),
            _OffsetStepper(minutes: _minutes, onBump: _bump),
          ],
          const SizedBox(height: AppSizes.s20),
          FilledButton.icon(
            key: const ValueKey('start-offset-confirm'),
            onPressed: () => Navigator.of(context).pop(_minutes),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(AppSizes.s48),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.play_circle_outline_rounded),
            label: Text(_confirmLabel(l10n)),
          ),
        ],
      ),
    );
  }
}

/// "Outro": −/+ de 1 minuto, de 0 a 120.
class _OffsetStepper extends StatelessWidget {
  final int minutes;
  final ValueChanged<int> onBump;

  const _OffsetStepper({required this.minutes, required this.onBump});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s4, AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.primaryDark),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.startSheetPlayed, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                Text(
                  l10n.startSheetMinutes(minutes),
                  key: const ValueKey('start-offset-value'),
                  style: AppTypography.label(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('start-offset-less'),
            tooltip: l10n.startSheetLess,
            icon: const Icon(Icons.remove_rounded),
            onPressed: minutes <= 0 ? null : () => onBump(-1),
          ),
          IconButton(
            key: const ValueKey('start-offset-more'),
            tooltip: l10n.startSheetMore,
            icon: const Icon(Icons.add_rounded),
            onPressed: minutes >= MatchDTO.maxOffsetMinutes ? null : () => onBump(1),
          ),
        ],
      ),
    );
  }
}
