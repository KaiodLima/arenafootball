import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/domain/match_time_picker.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Folha do horário da partida: duas rodinhas (hora | minuto de 5 em 5) e o
/// "Confirmar". Devolve "HH:mm"; nula = fechou sem confirmar.
Future<String?> showMatchTimeSheet(BuildContext context, {String initial = ''}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SafeArea(top: false, child: MatchTimeSheet(initial: initial)),
  );
}

class MatchTimeSheet extends StatefulWidget {
  final String initial;

  static const double itemExtent = AppSizes.s48;

  const MatchTimeSheet({super.key, this.initial = ''});

  @override
  State<MatchTimeSheet> createState() => _MatchTimeSheetState();
}

class _MatchTimeSheetState extends State<MatchTimeSheet> {
  static const _hours = 24;
  static const _minutes = MatchTimePicker.minuteSteps;

  late final (int, int) _start = _initial();
  late int _hour = _start.$1;
  late int _minute = _start.$2;
  late final _hourController = FixedExtentScrollController(initialItem: _hour);
  late final _minuteController = FixedExtentScrollController(initialItem: _minutes.indexOf(_minute));

  (int, int) _initial() {
    final parsed = MatchTimePicker.parse(widget.initial) ?? MatchTimePicker.fallback;
    return (parsed.$1, MatchTimePicker.nearestStep(parsed.$2));
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = MatchTimePicker.format(_hour, _minute);
    const extent = MatchTimeSheet.itemExtent;
    return Column(
      key: const Key('match-time-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.matchTimeSheetTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
              ),
              IconButton(
                key: const Key('match-time-close'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        SizedBox(
          height: extent * 5,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Faixa da seleção atrás da linha do meio.
              Container(
                height: extent,
                margin: const EdgeInsets.symmetric(horizontal: AppSizes.s48),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSizes.s12),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Wheel(
                    key: const Key('match-time-hours'),
                    controller: _hourController,
                    count: _hours,
                    selected: _hour,
                    labelOf: (i) => i.toString().padLeft(2, '0'),
                    onChanged: (i) => setState(() => _hour = i),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
                    child: Text(
                      ':',
                      style: AppTypography.display(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s28),
                    ),
                  ),
                  _Wheel(
                    key: const Key('match-time-minutes'),
                    controller: _minuteController,
                    count: _minutes.length,
                    selected: _minutes.indexOf(_minute),
                    labelOf: (i) => _minutes[i].toString().padLeft(2, '0'),
                    onChanged: (i) => setState(() => _minute = _minutes[i]),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, AppSizes.s16),
          child: ArenaButton.primary(
            key: const Key('match-time-confirm'),
            title: l10n.matchTimeConfirm(text),
            function: () => Navigator.of(context).pop(text),
          ),
        ),
      ],
    );
  }
}

/// Rodinha que gira sem fim; o item do meio em verde escuro e negrito.
class _Wheel extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int count;
  final int selected;
  final String Function(int index) labelOf;
  final ValueChanged<int> onChanged;

  const _Wheel({
    super.key,
    required this.controller,
    required this.count,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.s80,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: MatchTimeSheet.itemExtent,
        physics: const FixedExtentScrollPhysics(),
        diameterRatio: 1.6,
        perspective: 0.004,
        overAndUnderCenterOpacity: 0.55,
        onSelectedItemChanged: (index) => onChanged(index % count),
        childDelegate: ListWheelChildLoopingListDelegate(
          children: [
            for (var i = 0; i < count; i++)
              Center(
                child: Text(
                  labelOf(i),
                  style: (i == selected
                          ? AppTypography.display(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s30)
                          : AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s20))
                      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
