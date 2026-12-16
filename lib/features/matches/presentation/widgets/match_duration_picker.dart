import 'dart:async';

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/domain/match_duration.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Duração da partida: −/+ de 5 em 5 (segurar repete; 10 a 180 min) e as
/// pílulas de atalho, que só preenchem o valor. [label] aparece à esquerda.
class MatchDurationPicker extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final String? label;

  const MatchDurationPicker({super.key, required this.value, required this.onChanged, this.label});

  @override
  State<MatchDurationPicker> createState() => _MatchDurationPickerState();
}

class _MatchDurationPickerState extends State<MatchDurationPicker> {
  Timer? _repeat;
  late int _current = widget.value;

  @override
  void didUpdateWidget(MatchDurationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _current = widget.value;
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  void _step(int delta) {
    final next = MatchDuration.step(_current, delta);
    if (next == _current) {
      _repeat?.cancel();
      return;
    }
    _current = next;
    widget.onChanged(next);
  }

  void _startRepeat(int delta) {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 120), (_) => _step(delta));
  }

  void _stopRepeat() => _repeat?.cancel();

  Widget _button(int delta, bool enabled, String tooltip, IconData icon, Key key) => GestureDetector(
        onLongPressStart: enabled ? (_) => _startRepeat(delta) : null,
        onLongPressEnd: (_) => _stopRepeat(),
        onLongPressCancel: _stopRepeat,
        // Sem tooltip: o dele pega o "segurar" (o rótulo fica na semântica).
        child: Semantics(
          label: tooltip,
          child: IconButton.filledTonal(
            key: key,
            onPressed: enabled ? () => _step(delta) : null,
            icon: Icon(icon),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.timer_outlined, color: AppColors.textSecondary, size: AppSizes.s20),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: widget.label == null
                  ? const SizedBox()
                  : Text(widget.label!, style: AppTypography.label(color: AppColors.textPrimary)),
            ),
            _button(-1, value > MatchDuration.min, l10n.matchDurationMinus, Icons.remove_rounded,
                const Key('match-duration-minus')),
            SizedBox(
              width: AppSizes.s80,
              child: Text(
                l10n.matchFormDurationMinutes(value),
                key: const Key('match-duration-value'),
                textAlign: TextAlign.center,
                style: AppTypography.title().copyWith(
                  fontSize: AppSizes.s18,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            _button(1, value < MatchDuration.max, l10n.matchDurationPlus, Icons.add_rounded,
                const Key('match-duration-plus')),
          ],
        ),
        const SizedBox(height: AppSizes.s8),
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            for (final minutes in MatchDuration.presets)
              ArenaChoiceChip(
                key: Key('match-duration-$minutes'),
                label: l10n.matchFormDurationMinutes(minutes),
                selected: value == minutes,
                onTap: () => widget.onChanged(minutes),
              ),
          ],
        ),
      ],
    );
  }
}
