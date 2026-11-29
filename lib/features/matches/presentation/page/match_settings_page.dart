import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_settings_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Painel do admin → "Partidas": chave "Início automático das partidas"
/// (`config/partidas`), o padrão do cadastro de partida.
class MatchSettingsPage extends StatefulWidget {
  const MatchSettingsPage({super.key});

  @override
  State<MatchSettingsPage> createState() => _MatchSettingsPageState();
}

class _MatchSettingsPageState extends State<MatchSettingsPage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<MatchSettingsCubit>(context).load();
  }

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
          l10n.matchSettingsTitle,
          style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
        ),
      ),
      body: BlocConsumer<MatchSettingsCubit, MatchSettingsState>(
        listenWhen: (previous, current) => current.result != MatchSettingsSaveResult.none,
        listener: (context, state) {
          final failed = state.result == MatchSettingsSaveResult.failed;
          showSnackBar(
            context: context,
            message: failed ? (state.failure ?? l10n.matchSettingsSaveError) : l10n.matchSettingsSaved,
            isSuccess: !failed,
          );
        },
        builder: (context, state) {
          if (!state.loaded) return const Center(child: CircularProgressIndicator());
          final autoStart = state.settings.autoStart;
          return ListView(
            padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s16)),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  border: Border.all(color: AppColors.greyLight),
                ),
                child: SwitchListTile(
                  key: const ValueKey('match-settings-auto-start'),
                  value: autoStart,
                  onChanged: state.saving ? null : BlocProvider.of<MatchSettingsCubit>(context).setAutoStart,
                  activeThumbColor: AppColors.primary,
                  title: Text(
                    l10n.matchSettingsAutoStart,
                    style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s4),
                    child: Text(
                      autoStart ? l10n.matchSettingsAutoStartOn : l10n.matchSettingsAutoStartOff,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
                  const SizedBox(width: AppSizes.s8),
                  Expanded(
                    child: Text(
                      l10n.matchSettingsAutoStartInfo,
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
