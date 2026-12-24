import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/achievements/data/dtos/achievement_dto.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievement_form_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/achievement_icons.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/achievement_labels.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/medal_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Admin: cadastro/edição de conquista no padrão dos formulários: prévia da
/// medalha no topo e os blocos Texto · Medalha · Como ganhar · Publicação.
class AchievementFormPage extends StatefulWidget {
  const AchievementFormPage({super.key});

  @override
  State<AchievementFormPage> createState() => _AchievementFormPageState();
}

class _AchievementFormPageState extends State<AchievementFormPage> {
  late final AchievementFormCubit _cubit = BlocProvider.of<AchievementFormCubit>(context);

  Future<void> _pickMetric(AchievementMetric current) async {
    final picked = await _showMetricSheet(context, current);
    if (picked != null && picked != current) _cubit.edit((d) => d.copyWith(metric: picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<AchievementFormCubit, AchievementFormState>(
      listener: (context, state) {
        if (state.saved) {
          showSnackBar(context: context, message: l10n.achievementSaved);
          Navigator.pop(context);
        } else if (state.errorMessage != null) {
          showSnackBar(context: context, message: state.errorMessage!, isSuccess: false);
        }
      },
      builder: (context, state) {
        final draft = state.draft;
        final metric = draft.metric ?? AchievementMetric.votes;
        final (_, tierDark) = medalColors(draft.tier);
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(
              state.isNew ? l10n.achievementsNew : l10n.achievementsEdit,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
          ),
          bottomNavigationBar: ArenaSubmitBar(
            key: const ValueKey('achievement-save'),
            title: l10n.achievementSave,
            loading: state.saving,
            onPressed: _cubit.save,
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s16)),
            children: [
              _PreviewCard(draft: draft),
              const SizedBox(height: AppSizes.s20),
              FormSection(
                title: l10n.achievementSectionText,
                child: Column(
                  children: [
                    TextFormField(
                      key: const ValueKey('achievement-title'),
                      initialValue: draft.title,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: arenaInputDecoration(
                        label: l10n.achievementFieldTitle,
                        icon: Icons.emoji_events_outlined,
                        errorText: state.missingTitle ? l10n.achievementTitleRequired : null,
                      ),
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(title: value)),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    TextFormField(
                      key: const ValueKey('achievement-description'),
                      initialValue: draft.description,
                      minLines: 2,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: arenaInputDecoration(label: l10n.achievementFieldDescription),
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(description: value)),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.achievementSectionMedal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FieldLabel(l10n.achievementFieldCategory),
                    Wrap(
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s8,
                      children: [
                        for (final category in AchievementCategory.values)
                          ArenaChoiceChip(
                            label: achievementCategoryLabel(l10n, category),
                            selected: draft.category == category,
                            onTap: () => _cubit.edit((d) => d.copyWith(category: category)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.s16),
                    _FieldLabel(l10n.achievementFieldTier),
                    Row(
                      children: [
                        for (final tier in AchievementTier.values) ...[
                          if (tier != AchievementTier.values.first) const SizedBox(width: AppSizes.s8),
                          Expanded(
                            child: _TierOption(
                              tier: tier,
                              icon: draft.icon,
                              selected: draft.tier == tier,
                              onTap: () => _cubit.edit((d) => d.copyWith(tier: tier)),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSizes.s16),
                    _FieldLabel(l10n.achievementFieldIcon),
                    Wrap(
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s8,
                      children: [
                        for (final entry in achievementIcons.entries)
                          _IconOption(
                            key: ValueKey('achievement-icon-${entry.key}'),
                            icon: entry.value,
                            color: tierDark,
                            selected: draft.icon == entry.key,
                            onTap: () => _cubit.edit((d) => d.copyWith(icon: entry.key)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.achievementSectionRule,
                child: Column(
                  children: [
                    _MetricTile(
                      label: l10n.achievementFieldMetric,
                      metric: metric,
                      onTap: () => _pickMetric(metric),
                    ),
                    if (!metric.isBoolean) ...[
                      const _Divider(),
                      _NumberStepper(
                        key: const ValueKey('achievement-goal'),
                        icon: Icons.flag_rounded,
                        label: l10n.achievementFieldGoal,
                        value: draft.goal,
                        min: 1,
                        max: 100000,
                        onChanged: (value) => _cubit.edit((d) => d.copyWith(goal: value)),
                      ),
                    ],
                    const _Divider(),
                    _NumberStepper(
                      key: const ValueKey('achievement-points'),
                      icon: Icons.star_rounded,
                      label: l10n.achievementFieldPoints,
                      value: draft.points,
                      step: 5,
                      min: 0,
                      max: 10000,
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(points: value)),
                    ),
                    const _Divider(),
                    // Prêmio: pacotinhos de figurinhas ao desbloquear (saldo extra do álbum).
                    _NumberStepper(
                      key: const ValueKey('achievement-packs'),
                      icon: Icons.card_giftcard_rounded,
                      label: l10n.achievementFieldPacks,
                      value: draft.packs,
                      min: 0,
                      max: AchievementDTO.maxPacks,
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(packs: value)),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.achievementSectionPublish,
                child: Column(
                  children: [
                    _SwitchRow(
                      key: const ValueKey('achievement-active'),
                      icon: draft.active ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      label: l10n.achievementFieldActive,
                      hint: draft.active ? l10n.achievementActiveOn : l10n.achievementActiveOff,
                      value: draft.active,
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(active: value)),
                    ),
                    const _Divider(),
                    _SwitchRow(
                      key: const ValueKey('achievement-secret'),
                      icon: Icons.help_outline_rounded,
                      label: l10n.achievementSecretTitle,
                      hint: l10n.achievementSecretHint,
                      value: draft.secret,
                      onChanged: (value) => _cubit.edit((d) => d.copyWith(secret: value)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Prévia ao vivo: a medalha num cartão com o degradê do nível.
class _PreviewCard extends StatelessWidget {
  final AchievementDTO draft;

  const _PreviewCard({required this.draft});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (light, dark) = medalColors(draft.tier);
    final title = draft.title.trim();
    final description = draft.description.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, AppSizes.s16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light.withValues(alpha: 0.35), AppColors.surface],
        ),
        border: Border.all(color: dark.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Opacity(
            opacity: draft.active ? 1 : 0.5,
            child: MedalBadge(tier: draft.tier, icon: draft.icon, unlocked: true, size: AppSizes.s100),
          ),
          const SizedBox(height: AppSizes.s12),
          Text(
            title.isEmpty ? l10n.achievementPreview : title,
            key: const ValueKey('achievement-preview-title'),
            textAlign: TextAlign.center,
            style: AppTypography.title(color: title.isEmpty ? AppColors.textSecondary : AppColors.textPrimary)
                .copyWith(fontSize: AppSizes.s18),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s4),
            Text(
              description,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
            ),
          ],
          const SizedBox(height: AppSizes.s10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSizes.s6,
            runSpacing: AppSizes.s6,
            children: [
              _Pill(
                key: const ValueKey('achievement-preview-tier'),
                text: '${achievementTierLabel(l10n, draft.tier)} · ${l10n.achievementsPoints(draft.points)}',
                color: dark,
              ),
              if (draft.packs > 0) _Pill(text: l10n.achievementPacksPill(draft.packs), color: AppColors.medalGoldDark),
              if (draft.secret) _Pill(text: l10n.achievementSecretPill, color: AppColors.textSecondary),
              if (!draft.active) _Pill(text: l10n.achievementInactive, color: AppColors.danger),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;

  const _Pill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Text(text, style: AppTypography.label(color: color).copyWith(fontSize: AppSizes.s12)),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.s8),
        child: Text(text, style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14)),
      );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSizes.s10),
        child: Divider(height: 1, color: AppColors.greyLight),
      );
}

/// Um nível: mini medalha e o nome; o escolhido com o anel na cor do nível.
class _TierOption extends StatelessWidget {
  final AchievementTier tier;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _TierOption({required this.tier, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (light, dark) = medalColors(tier);
    final radius = BorderRadius.circular(AppSizes.s12);
    return Material(
      key: ValueKey('achievement-tier-${tier.name}'),
      color: selected ? light.withValues(alpha: 0.25) : AppColors.inputFill,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: selected ? dark : AppColors.transparent, width: 2),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.s10, horizontal: AppSizes.s4),
          child: Column(
            children: [
              MedalBadge(tier: tier, icon: icon, unlocked: true, size: AppSizes.s40),
              const SizedBox(height: AppSizes.s6),
              Text(
                achievementTierLabel(l10n, tier),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: selected ? dark : AppColors.textSecondary)
                    .copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Um ícone da medalha; o escolhido preenchido na cor do nível.
class _IconOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _IconOption({super.key, required this.icon, required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : AppColors.inputFill,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.s44,
          height: AppSizes.s44,
          child: Icon(icon, size: AppSizes.s22, color: selected ? AppColors.white : AppColors.textSecondary),
        ),
      ),
    );
  }
}

/// "O que conta": linha que abre a folha das métricas.
class _MetricTile extends StatelessWidget {
  final String label;
  final AchievementMetric metric;
  final VoidCallback onTap;

  const _MetricTile({required this.label, required this.metric, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSizes.fieldRadius);
    return Material(
      key: const ValueKey('achievement-metric'),
      color: AppColors.inputFill,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s10, AppSizes.s12, AppSizes.s10),
          child: Row(
            children: [
              const _CircleIcon(icon: Icons.insights_rounded),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    Text(
                      achievementMetricLabel(l10n, metric),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                    if (metric.isBoolean)
                      Text(l10n.achievementMetricBoolean,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ],
                ),
              ),
              const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folha das métricas, com ✓ na atual. Nulo = fechou sem escolher.
Future<AchievementMetric?> _showMetricSheet(BuildContext context, AchievementMetric current) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<AchievementMetric>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s16))),
    builder: (context) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: AppSizes.s8),
                width: AppSizes.s40,
                height: AppSizes.s4,
                decoration: BoxDecoration(color: AppColors.greyLight, borderRadius: BorderRadius.circular(AppSizes.s2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s16, AppSizes.s20, AppSizes.s8),
              child:
                  Text(l10n.achievementMetricSheetTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                children: [
                  for (final metric in AchievementMetric.values)
                    ListTile(
                      key: ValueKey('achievement-metric-${metric.name}'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.s20),
                      selected: metric == current,
                      selectedTileColor: AppColors.primarySoft,
                      title: Text(
                        achievementMetricLabel(l10n, metric),
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                      ),
                      subtitle: metric.isBoolean
                          ? Text(l10n.achievementMetricBoolean,
                              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12))
                          : null,
                      trailing:
                          metric == current ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
                      onTap: () => Navigator.pop(context, metric),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;

  const _CircleIcon({required this.icon});

  @override
  Widget build(BuildContext context) => Container(
        width: AppSizes.s36,
        height: AppSizes.s36,
        decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
        child: Icon(icon, size: AppSizes.s18, color: AppColors.primaryDark),
      );
}

/// Número com ícone, rótulo e −/+ redondos (desligados nos limites).
class _NumberStepper extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final int step;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _NumberStepper({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleIcon(icon: icon),
        const SizedBox(width: AppSizes.s12),
        Expanded(
          child: Text(label, style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14)),
        ),
        _RoundStep(
          key: const ValueKey('minus'),
          icon: Icons.remove_rounded,
          onTap: value > min ? () => onChanged((value - step).clamp(min, max)) : null,
        ),
        SizedBox(
          width: AppSizes.s48,
          child: Text(
            '$value',
            key: const ValueKey('value'),
            textAlign: TextAlign.center,
            maxLines: 1,
            style: AppTypography.title().copyWith(fontSize: AppSizes.s20),
          ),
        ),
        _RoundStep(
          key: const ValueKey('plus'),
          icon: Icons.add_rounded,
          filled: true,
          onTap: value < max ? () => onChanged((value + step).clamp(min, max)) : null,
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
          width: AppSizes.s36,
          height: AppSizes.s36,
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

/// Chave com ícone, título e dica; o toque na linha inteira alterna.
class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.s12),
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Icon(icon, color: value ? AppColors.primaryDark : AppColors.textSecondary),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14)),
                const SizedBox(height: AppSizes.s2),
                Text(hint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeTrackColor: AppColors.primary),
        ],
      ),
    );
  }
}
