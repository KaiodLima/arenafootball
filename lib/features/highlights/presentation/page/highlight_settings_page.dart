import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_settings_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Painel do admin → "Destaques dos parceiros" (`config/destaques`): liga o
/// prazo de exibição e os −/+ dos dias e vídeos. Grava a cada mudança.
class HighlightSettingsPage extends StatefulWidget {
  const HighlightSettingsPage({super.key});

  @override
  State<HighlightSettingsPage> createState() => _HighlightSettingsPageState();
}

class _HighlightSettingsPageState extends State<HighlightSettingsPage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<HighlightSettingsCubit>(context).load();
  }

  static BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      );

  ({String title, String hint}) _textsOf(HighlightSettingsField field, AppLocalizations l10n) => switch (field) {
        HighlightSettingsField.initialDays =>
          (title: l10n.highlightSettingsInitialDays, hint: l10n.highlightSettingsInitialDaysHint),
        HighlightSettingsField.reactivateVideos =>
          (title: l10n.highlightSettingsReactivateVideos, hint: l10n.highlightSettingsReactivateVideosHint),
        HighlightSettingsField.reactivateDays =>
          (title: l10n.highlightSettingsReactivateDays, hint: l10n.highlightSettingsReactivateDaysHint),
        HighlightSettingsField.daysPerVideo =>
          (title: l10n.highlightSettingsDaysPerVideo, hint: l10n.highlightSettingsDaysPerVideoHint),
        HighlightSettingsField.videosPerDay =>
          (title: l10n.highlightSettingsVideosPerDay, hint: l10n.highlightSettingsVideosPerDayHint),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        surfaceTintColor: AppColors.transparent,
        titleSpacing: 0,
        title: Text(
          l10n.highlightSettingsTitle,
          style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
        ),
      ),
      body: BlocConsumer<HighlightSettingsCubit, HighlightSettingsState>(
        listenWhen: (previous, current) => current.result != HighlightSettingsSaveResult.none,
        listener: (context, state) {
          final failed = state.result == HighlightSettingsSaveResult.failed;
          showSnackBar(
            context: context,
            message: failed ? (state.failure ?? l10n.highlightSettingsSaveError) : l10n.highlightSettingsSaved,
            isSuccess: !failed,
          );
        },
        builder: (context, state) {
          if (!state.loaded) return const Center(child: CircularProgressIndicator());
          final cubit = BlocProvider.of<HighlightSettingsCubit>(context);
          final config = state.config;
          return ListView(
            padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s16)),
            children: [
              Container(
                decoration: _cardDecoration,
                child: SwitchListTile(
                  key: const ValueKey('highlight-settings-enabled'),
                  value: config.enabled,
                  onChanged: state.saving ? null : cubit.setEnabled,
                  activeThumbColor: AppColors.primary,
                  title: Text(l10n.highlightSettingsEnabled,
                      style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s4),
                    child: Text(
                      config.enabled ? l10n.highlightSettingsEnabledOn : l10n.highlightSettingsEnabledOff,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ),
              ),
              if (config.enabled)
                for (final field in HighlightSettingsField.values) ...[
                  const SizedBox(height: AppSizes.s12),
                  _Stepper(
                    field: field,
                    title: _textsOf(field, l10n).title,
                    hint: _textsOf(field, l10n).hint,
                    value: field.valueOf(config),
                    decoration: _cardDecoration,
                    onChange: state.saving ? null : (delta) => cubit.change(field, delta),
                  ),
                ],
              const SizedBox(height: AppSizes.s16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
                  const SizedBox(width: AppSizes.s8),
                  Expanded(
                    child: Text(
                      l10n.highlightSettingsInfo,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Um número com −/+ (desligado nos limites ou gravando).
class _Stepper extends StatelessWidget {
  final HighlightSettingsField field;
  final String title;
  final String hint;
  final int value;
  final BoxDecoration decoration;
  final ValueChanged<int>? onChange;

  const _Stepper({
    required this.field,
    required this.title,
    required this.hint,
    required this.value,
    required this.decoration,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final change = onChange;
    return Container(
      decoration: decoration,
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s8, AppSizes.s12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                const SizedBox(height: AppSizes.s4),
                Text(hint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('highlight-settings-${field.name}-minus'),
            onPressed: change == null || value <= field.min ? null : () => change(-1),
            icon: const Icon(Icons.remove_circle_outline_rounded),
            color: AppColors.primary,
          ),
          Text('$value',
              key: ValueKey('highlight-settings-${field.name}-value'),
              style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
          IconButton(
            key: ValueKey('highlight-settings-${field.name}-plus'),
            onPressed: change == null || value >= field.max ? null : () => change(1),
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
