import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/app_version/domain/app_update.dart';
import 'package:arena_soccer/features/app_version/presentation/bloc/app_version_settings_cubit.dart';
import 'package:arena_soccer/features/app_version/presentation/widgets/app_update_dialog.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Painel do admin → "Versão do app" (`config/versao`): builds mínimo
/// (obriga a atualizar) e recomendado (sugere) do Android e do iOS, a
/// mensagem do aviso e o build instalado neste aparelho.
class AppVersionSettingsPage extends StatefulWidget {
  const AppVersionSettingsPage({super.key});

  @override
  State<AppVersionSettingsPage> createState() => _AppVersionSettingsPageState();
}

class _AppVersionSettingsPageState extends State<AppVersionSettingsPage> {
  /// Limite da mensagem (o mesmo das regras).
  static const _messageMax = 300;

  AppVersionSettingsCubit get _cubit => context.read<AppVersionSettingsCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  Future<void> _save(AppLocalizations l10n) async {
    final state = _cubit.state;
    if (state.raisesMinimum) {
      final saved = state.saved;
      final draft = state.draft;
      final ok = await showArenaConfirm(
        context,
        title: l10n.appVersionRaiseTitle,
        icon: Icons.lock_rounded,
        tone: ArenaAlertTone.danger,
        confirmLabel: l10n.appVersionRaiseConfirm,
        content: _RaiseSummary(
          rows: [
            if (draft.minAndroid > saved.minAndroid)
              (icon: Icons.android_rounded, platform: 'Android', from: saved.minAndroid, to: draft.minAndroid),
            if (draft.minIos > saved.minIos)
              (icon: Icons.apple_rounded, platform: 'iOS', from: saved.minIos, to: draft.minIos),
          ],
        ),
      );
      if (!ok || !mounted) return;
    }
    await _cubit.save();
  }

  /// Mostra o aviso sugerido como o usuário vê (sem abrir a loja).
  void _preview(String message) =>
      showAppUpdateDialog(context, level: AppUpdateLevel.recommended, message: message, onUpdate: () async {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AppVersionSettingsCubit, AppVersionSettingsState>(
      listenWhen: (_, current) => current.result != AppVersionSaveResult.none,
      listener: (context, state) => showSnackBar(
        context: context,
        message: state.result == AppVersionSaveResult.saved
            ? l10n.appVersionSaved
            : (state.failure ?? l10n.appVersionSaveError),
        isSuccess: state.result == AppVersionSaveResult.saved,
      ),
      builder: (context, state) {
        final draft = state.draft;
        final ios = appUpdateIsIos;
        final canSave = state.loaded && state.dirty && !state.saving;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(l10n.appVersionTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20)),
          ),
          bottomNavigationBar: state.loaded
              ? AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: canSave || state.saving ? 1 : 0.4,
                  child: IgnorePointer(
                    ignoring: !canSave,
                    child: ArenaSubmitBar(
                      key: const ValueKey('app-version-save'),
                      title: l10n.appVersionSave,
                      loading: state.saving,
                      onPressed: () => _save(l10n),
                    ),
                  ),
                )
              : null,
          body: !state.loaded
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : ListView(
                  padding:
                      EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s24)),
                  children: [
                    _DeviceCard(
                      ios: ios,
                      name: state.installedName,
                      buildNumber: state.installed,
                      onUse: state.installed > 0 ? () => _cubit.useInstalledAsRecommended(ios: ios) : null,
                    ),
                    const SizedBox(height: AppSizes.s12),
                    _InfoStrip(title: l10n.appVersionHowItWorks, text: l10n.appVersionIntro),
                    const SizedBox(height: AppSizes.s20),
                    FormSection(
                      title: 'Android',
                      trailing: ios ? null : l10n.appVersionThisDevice,
                      child: _PlatformSteppers(
                        keyPrefix: 'android',
                        recommended: draft.recommendedAndroid,
                        min: draft.minAndroid,
                        onRecommended: (v) => _cubit.edit((d) => d.copyWith(recommendedAndroid: v)),
                        onMin: (v) => _cubit.edit((d) => d.copyWith(minAndroid: v)),
                      ),
                    ),
                    FormSection(
                      title: 'iOS',
                      trailing: ios ? l10n.appVersionThisDevice : null,
                      child: _PlatformSteppers(
                        keyPrefix: 'ios',
                        recommended: draft.recommendedIos,
                        min: draft.minIos,
                        onRecommended: (v) => _cubit.edit((d) => d.copyWith(recommendedIos: v)),
                        onMin: (v) => _cubit.edit((d) => d.copyWith(minIos: v)),
                      ),
                    ),
                    FormSection(
                      title: l10n.appVersionMessage,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const ValueKey('app-version-message'),
                            initialValue: draft.message,
                            maxLines: 3,
                            minLines: 2,
                            maxLength: _messageMax,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: arenaInputDecoration(
                              label: l10n.appVersionMessage,
                              hintText: l10n.appVersionMessageHint,
                            ),
                            onChanged: (value) => _cubit.edit((d) => d.copyWith(message: value)),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              key: const ValueKey('app-version-preview'),
                              onPressed: () => _preview(draft.message),
                              style: TextButton.styleFrom(foregroundColor: AppColors.primaryDark),
                              icon: const Icon(Icons.visibility_outlined, size: AppSizes.s18),
                              label: Text(l10n.appVersionPreview,
                                  style: AppTypography.label(color: AppColors.primaryDark)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _InfoStrip(text: l10n.appVersionHelp),
                  ],
                ),
        );
      },
    );
  }
}

/// Cartão verde do aparelho do admin: a versão instalada e o atalho
/// "Usar como recomendado".
class _DeviceCard extends StatelessWidget {
  final bool ios;
  final String name;
  final int buildNumber;
  final VoidCallback? onUse;

  const _DeviceCard({required this.ios, required this.name, required this.buildNumber, required this.onUse});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryMedium],
        ),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s12, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.s48,
                height: AppSizes.s48,
                decoration: const BoxDecoration(color: AppColors.whiteMuted, shape: BoxShape.circle),
                child:
                    Icon(ios ? Icons.apple_rounded : Icons.android_rounded, color: AppColors.white, size: AppSizes.s28),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  key: const ValueKey('app-version-installed'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.appVersionThisDevice.toUpperCase()} · ${ios ? 'iOS' : 'Android'}',
                      style: AppTypography.label(color: AppColors.whiteSoft)
                          .copyWith(fontSize: AppSizes.s12, letterSpacing: 1.1),
                    ),
                    const SizedBox(height: AppSizes.s2),
                    Wrap(
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          name.isEmpty ? '—' : name,
                          style: AppTypography.display(color: AppColors.white).copyWith(fontSize: AppSizes.s24),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(AppSizes.s20),
                          ),
                          child: Text(
                            l10n.appVersionBuild(buildNumber),
                            style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('app-version-use-installed'),
              onPressed: onUse,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                disabledForegroundColor: AppColors.whiteSoft,
                side: const BorderSide(color: AppColors.whiteSoft),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s10),
              ),
              icon: const Icon(Icons.system_update_alt_rounded, size: AppSizes.s18),
              label: Text(l10n.appVersionUseInstalled, style: AppTypography.label(color: AppColors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa discreta com ⓘ (e um título opcional).
class _InfoStrip extends StatelessWidget {
  final String? title;
  final String text;

  const _InfoStrip({this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSizes.s12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title!, style: AppTypography.label(color: AppColors.primaryDark)),
                  const SizedBox(height: AppSizes.s2),
                ],
                Text(text, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Recomendado e mínimo de uma plataforma, um em cima do outro.
class _PlatformSteppers extends StatelessWidget {
  final String keyPrefix;
  final int recommended;
  final int min;
  final ValueChanged<int> onRecommended;
  final ValueChanged<int> onMin;

  const _PlatformSteppers({
    required this.keyPrefix,
    required this.recommended,
    required this.min,
    required this.onRecommended,
    required this.onMin,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _BuildStepper(
          keyPrefix: '$keyPrefix-recommended',
          icon: Icons.system_update_rounded,
          color: AppColors.primaryDark,
          soft: AppColors.primarySoft,
          title: l10n.appVersionRecommended,
          hint: l10n.appVersionRecommendedHint,
          value: recommended,
          onChanged: onRecommended,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
          child: Divider(height: 1, color: AppColors.greyLight),
        ),
        _BuildStepper(
          keyPrefix: '$keyPrefix-min',
          icon: Icons.lock_rounded,
          color: AppColors.danger,
          soft: AppColors.danger.withValues(alpha: 0.1),
          title: l10n.appVersionMinimum,
          hint: l10n.appVersionMinimumHint,
          value: min,
          onChanged: onMin,
        ),
      ],
    );
  }
}

/// Um build com −/+ redondos; 0 = "Sem exigência".
class _BuildStepper extends StatelessWidget {
  final String keyPrefix;
  final IconData icon;
  final Color color;
  final Color soft;
  final String title;
  final String hint;
  final int value;
  final ValueChanged<int> onChanged;

  const _BuildStepper({
    required this.keyPrefix,
    required this.icon,
    required this.color,
    required this.soft,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.s36,
              height: AppSizes.s36,
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
              child: Icon(icon, size: AppSizes.s18, color: color),
            ),
            const SizedBox(width: AppSizes.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14)),
                  Text(hint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.s10),
        Row(
          children: [
            const SizedBox(width: AppSizes.s48),
            _RoundStep(
              key: ValueKey('$keyPrefix-minus'),
              icon: Icons.remove_rounded,
              onTap: value > 0 ? () => onChanged(value - 1) : null,
            ),
            Expanded(
              child: Text(
                value == 0 ? l10n.appVersionNoRequirement : '$value',
                key: ValueKey('$keyPrefix-value'),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: value == 0
                    ? AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s14)
                    : AppTypography.title().copyWith(fontSize: AppSizes.s22),
              ),
            ),
            _RoundStep(
              key: ValueKey('$keyPrefix-plus'),
              icon: Icons.add_rounded,
              filled: true,
              onTap: () => onChanged(value + 1),
            ),
          ],
        ),
      ],
    );
  }
}

/// Botão redondo do −/+ (o mesmo estilo do contador de gols).
class _RoundStep extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _RoundStep({super.key, required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: !enabled ? AppColors.greyLight : (filled ? AppColors.primary : AppColors.primarySoft),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.s40,
          height: AppSizes.s40,
          child: Icon(
            icon,
            size: AppSizes.s20,
            color: !enabled ? AppColors.textSecondary : (filled ? AppColors.white : AppColors.primaryDark),
          ),
        ),
      ),
    );
  }
}

/// O que muda ao subir o mínimo: uma linha por plataforma (antes → depois).
class _RaiseSummary extends StatelessWidget {
  final List<({IconData icon, String platform, int from, int to})> rows;

  const _RaiseSummary({required this.rows});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          Container(
            margin: const EdgeInsets.only(bottom: AppSizes.s8),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.s12),
            ),
            child: Row(
              children: [
                Icon(row.icon, color: AppColors.textPrimary, size: AppSizes.s20),
                const SizedBox(width: AppSizes.s8),
                Expanded(child: Text(row.platform, style: AppTypography.label(color: AppColors.textPrimary))),
                Text(
                  l10n.appVersionRaiseRow(row.from == 0 ? '—' : '${row.from}', row.to),
                  key: ValueKey('app-version-raise-${row.platform.toLowerCase()}'),
                  style: AppTypography.title(color: AppColors.danger).copyWith(fontSize: AppSizes.s16),
                ),
              ],
            ),
          ),
        Text(l10n.appVersionRaiseWarning, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14)),
      ],
    );
  }
}
