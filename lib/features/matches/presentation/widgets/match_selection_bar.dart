import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Modo seleção das listas de partidas ("Editar várias"): ativo mesmo sem
/// nenhuma marcada (entrou pelo ícone "Selecionar"); [exit] sai e limpa.
class MatchSelectionController extends ChangeNotifier {
  final Set<String> _selected = {};
  bool _active = false;

  bool get active => _active;
  Set<String> get selected => Set.unmodifiable(_selected);
  int get count => _selected.length;
  bool contains(String id) => _selected.contains(id);

  /// Entra no modo; com [id], já marca a partida (segurar o card).
  void start([String? id]) {
    _active = true;
    if (id != null) _selected.add(id);
    notifyListeners();
  }

  void toggle(String id) {
    if (!_selected.remove(id)) _selected.add(id);
    notifyListeners();
  }

  /// "Selecionar o dia" ([select]) ou "Desmarcar".
  void setAll(Iterable<String> ids, bool select) {
    select ? _selected.addAll(ids) : _selected.removeAll(ids);
    notifyListeners();
  }

  void exit() {
    if (!_active && _selected.isEmpty) return;
    _active = false;
    _selected.clear();
    notifyListeners();
  }
}

/// Barra fixa embaixo da lista na seleção: "N selecionadas · Cancelar · Editar".
class MatchSelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onCancel;

  /// Nulo = desligado (nenhuma marcada).
  final VoidCallback? onEdit;

  const MatchSelectionBar({super.key, required this.count, required this.onCancel, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Material(
        key: const ValueKey('match-selection-bar'),
        color: AppColors.primaryDark,
        elevation: 6,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s6, AppSizes.s6, AppSizes.s6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  count == 0 ? l10n.matchesSelectHint : l10n.matchesSelectedCount(count),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.white),
                ),
              ),
              TextButton(
                key: const ValueKey('match-selection-cancel'),
                onPressed: onCancel,
                style: TextButton.styleFrom(foregroundColor: AppColors.white),
                child: Text(l10n.commonCancel),
              ),
              const SizedBox(width: AppSizes.s4),
              FilledButton.icon(
                key: const ValueKey('match-selection-edit'),
                onPressed: onEdit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.whiteMuted,
                  foregroundColor: AppColors.white,
                  disabledForegroundColor: AppColors.whiteSoft,
                ),
                icon: const Icon(Icons.edit_calendar_rounded, size: AppSizes.s18),
                label: Text(l10n.matchesBulkEditAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
