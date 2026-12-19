import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_select_tile.dart';
import 'package:arena_soccer/features/registrations/domain/registration_draft.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_editor_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/image_source_sheet.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Formulário do evento com inscrição (admin): região, título, descrição,
/// capa, faixa etária (informativa), vagas, encerramento, requisitos
/// (vídeos e perfil completo), perguntas extras e o regulamento.
class RegistrationEditorPage extends StatefulWidget {
  final NewsDTO? editing;

  const RegistrationEditorPage({super.key, this.editing});

  @override
  State<RegistrationEditorPage> createState() => _RegistrationEditorPageState();
}

class _RegistrationEditorPageState extends State<RegistrationEditorPage> {
  late final RegistrationEditorCubit _cubit;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _ageGroup;
  late final TextEditingController _rules;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<RegistrationEditorCubit>(context);
    _cubit.start(editing: widget.editing, region: BlocProvider.of<RegionCubit>(context).state.selectedRegion);
    final draft = _cubit.state.draft;
    _title = TextEditingController(text: draft.title);
    _description = TextEditingController(text: draft.description);
    _ageGroup = TextEditingController(text: draft.ageGroup);
    _rules = TextEditingController(text: draft.rules);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _ageGroup.dispose();
    _rules.dispose();
    super.dispose();
  }

  String? _errorText(AppLocalizations l10n, RegistrationEditorState state, RegistrationDraftError field,
      [int index = -1]) {
    if (!state.submitted) return null;
    final problem = state.draft.validate(_cubit.now(), editing: state.editing != null);
    if (problem == null || problem.error != field || (index >= 0 && problem.index != index)) return null;
    return switch (field) {
      RegistrationDraftError.title => l10n.eventPollErrorTitle,
      RegistrationDraftError.region => l10n.eventPollErrorRegion,
      RegistrationDraftError.closesAt => l10n.registrationErrorClosesAt,
      RegistrationDraftError.question => l10n.registrationErrorQuestion(index + 1),
    };
  }

  bool _adsEnabled(BuildContext context) {
    try {
      return context.watch<AdsCubit>().state.config.enabled;
    } on ProviderNotFoundException {
      return true;
    }
  }

  Future<void> _pickCover() async {
    final source = await showImageSourceSheet(context);
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 90, maxWidth: 1600);
    if (picked != null) _cubit.setCover(File(picked.path));
  }

  Future<void> _pickDate(RegistrationDraft draft) async {
    final now = _cubit.now();
    final current = draft.closesAt ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(now) ? now : current,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final latest = _cubit.state.draft;
    final base = latest.closesAt ?? now;
    _cubit.update(latest.copyWith(closesAt: DateTime(picked.year, picked.month, picked.day, base.hour, base.minute)));
  }

  Future<void> _pickTime(RegistrationDraft draft) async {
    final current = draft.closesAt ?? _cubit.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    final latest = _cubit.state.draft;
    final base = latest.closesAt ?? current;
    _cubit.update(latest.copyWith(closesAt: DateTime(base.year, base.month, base.day, picked.hour, picked.minute)));
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final uid = BlocProvider.of<SessionCubit>(context).state.user?.id ?? '';
    _cubit.save(authorId: uid);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regions = context.watch<RegionCubit>().state;
    final editing = widget.editing != null;
    final adsEnabled = _adsEnabled(context);

    return BlocConsumer<RegistrationEditorCubit, RegistrationEditorState>(
      listenWhen: (previous, current) => previous.errorSeq != current.errorSeq || (!previous.saved && current.saved),
      listener: (context, state) {
        if (state.saved) {
          showSnackBar(context: context, message: editing ? l10n.eventPollSaved : l10n.registrationPublished);
          Navigator.pop(context);
          return;
        }
        showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
      },
      builder: (context, state) {
        final draft = state.draft;
        final locale = Localizations.localeOf(context).toLanguageTag();
        final closesAt = draft.closesAt;
        final closesError = _errorText(l10n, state, RegistrationDraftError.closesAt);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(
              editing ? l10n.registrationEditorTitleEdit : l10n.registrationEditorTitleNew,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
          ),
          bottomNavigationBar: ArenaSubmitBar(
            title: editing ? l10n.eventPollSaveChanges : l10n.eventPollPublish,
            loading: state.saving,
            onPressed: _save,
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
            children: [
              if (!editing) ...[
                Text(l10n.registrationEditorIntro, style: AppTypography.subtitle()),
                const SizedBox(height: AppSizes.s16),
              ],
              FormSection(
                title: l10n.eventPollSectionEvent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RegionSelectTile(
                      label: l10n.registerRegionLabel,
                      region: draft.region,
                      regions: regions.regions,
                      recent: regions.recentRegions,
                      onChanged: (region) => _cubit.update(_cubit.state.draft.copyWith(region: region)),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    TextField(
                      key: const ValueKey('registration-editor-title'),
                      controller: _title,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (value) => _cubit.update(_cubit.state.draft.copyWith(title: value)),
                      style: AppTypography.body().copyWith(fontWeight: FontWeight.w600),
                      decoration: arenaInputDecoration(
                        label: l10n.eventPollFieldTitle,
                        hintText: l10n.registrationEditorTitleHint,
                        icon: Icons.emoji_events_outlined,
                        errorText: _errorText(l10n, state, RegistrationDraftError.title),
                      ),
                    ),
                    TextField(
                      controller: _description,
                      maxLength: 600,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (value) => _cubit.update(_cubit.state.draft.copyWith(description: value)),
                      decoration:
                          arenaInputDecoration(label: l10n.eventPollFieldDescription, icon: Icons.notes_rounded),
                    ),
                    TextField(
                      key: const ValueKey('registration-editor-age'),
                      controller: _ageGroup,
                      maxLength: 40,
                      onChanged: (value) => _cubit.update(_cubit.state.draft.copyWith(ageGroup: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationEditorAgeGroup,
                        hintText: l10n.registrationEditorAgeGroupHint,
                        icon: Icons.cake_outlined,
                      ),
                    ),
                    _CoverPicker(
                      file: state.cover,
                      url: state.coverUrl,
                      onPick: _pickCover,
                      onRemove: () => _cubit.setCover(null),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationEditorSectionSlots,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StepperRow(
                      key: const ValueKey('registration-editor-slots'),
                      label: l10n.registrationEditorSlots,
                      hint: l10n.registrationEditorSlotsHint,
                      value: draft.slots == 0 ? l10n.registrationEditorNoLimit : '${draft.slots}',
                      onMinus: draft.slots > 0 ? () => _cubit.stepSlots(-1) : null,
                      onPlus: draft.slots < RegistrationEvent.maxSlots ? () => _cubit.stepSlots(1) : null,
                    ),
                    const SizedBox(height: AppSizes.s12),
                    Row(
                      children: [
                        Expanded(
                          child: _PickerTile(
                            icon: Icons.event_rounded,
                            label: l10n.eventPollClosesDate,
                            value: closesAt == null ? '—' : DateFormat('dd/MM/yyyy', locale).format(closesAt),
                            onTap: () => _pickDate(draft),
                          ),
                        ),
                        const SizedBox(width: AppSizes.s10),
                        Expanded(
                          child: _PickerTile(
                            icon: Icons.schedule_rounded,
                            label: l10n.eventPollClosesTime,
                            value: closesAt == null ? '—' : DateFormat('HH:mm', locale).format(closesAt),
                            onTap: () => _pickTime(draft),
                          ),
                        ),
                      ],
                    ),
                    if (closesError != null) _ErrorLine(closesError),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationRequirementsTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StepperRow(
                      key: const ValueKey('registration-editor-videos'),
                      label: l10n.registrationEditorVideos,
                      hint: l10n.registrationEditorVideosHint,
                      value: '${draft.videos}',
                      onMinus: draft.videos > 0 ? () => _cubit.stepVideos(-1) : null,
                      onPlus: draft.videos < RegistrationRequirements.maxVideos ? () => _cubit.stepVideos(1) : null,
                    ),
                    if (draft.videos > 0 && !adsEnabled) ...[
                      const SizedBox(height: AppSizes.s8),
                      _Notice(text: l10n.registrationEditorAdsOff),
                    ],
                    const SizedBox(height: AppSizes.s8),
                    SwitchListTile.adaptive(
                      key: const ValueKey('registration-editor-profile'),
                      contentPadding: EdgeInsets.zero,
                      value: draft.completeProfile,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) => _cubit.update(_cubit.state.draft.copyWith(completeProfile: value)),
                      title: Text(l10n.registrationReqProfile, style: AppTypography.label(color: AppColors.textPrimary)),
                      subtitle: Text(l10n.registrationReqProfileHint,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationEditorQuestions,
                trailing: '${draft.questions.length}/${RegistrationEvent.maxQuestions}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.registrationEditorQuestionsHint,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    const SizedBox(height: AppSizes.s8),
                    for (var i = 0; i < draft.questions.length; i++)
                      _QuestionEditor(
                        key: ValueKey('registration-question-${draft.questions[i].id}'),
                        question: draft.questions[i],
                        index: i,
                        errorText: _errorText(l10n, state, RegistrationDraftError.question, i),
                        onChanged: _cubit.updateQuestion,
                        onRemove: () => _cubit.removeQuestion(draft.questions[i].id),
                      ),
                    if (draft.questions.length < RegistrationEvent.maxQuestions)
                      OutlinedButton.icon(
                        key: const ValueKey('registration-add-question'),
                        onPressed: _cubit.addQuestion,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: AppSizes.s14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s14)),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.registrationEditorAddQuestion),
                      ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationRulesTitle,
                child: TextField(
                  controller: _rules,
                  maxLength: 2000,
                  minLines: 3,
                  maxLines: 10,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) => _cubit.update(_cubit.state.draft.copyWith(rules: value)),
                  decoration: arenaInputDecoration(
                    label: l10n.registrationRulesTitle,
                    hintText: l10n.registrationEditorRulesHint,
                    icon: Icons.gavel_rounded,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Uma pergunta extra: título e a chave "Obrigatória" (controlador preso ao id).
class _QuestionEditor extends StatefulWidget {
  final RegistrationQuestion question;
  final int index;
  final String? errorText;
  final ValueChanged<RegistrationQuestion> onChanged;
  final VoidCallback onRemove;

  const _QuestionEditor({
    super.key,
    required this.question,
    required this.index,
    required this.errorText,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_QuestionEditor> createState() => _QuestionEditorState();
}

class _QuestionEditorState extends State<_QuestionEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.question.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final question = widget.question;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.s12),
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s10, AppSizes.s4, AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _title,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) => widget.onChanged(widget.question.copyWith(title: value)),
                  decoration: arenaInputDecoration(
                    label: l10n.registrationEditorQuestion(widget.index + 1),
                    hintText: l10n.registrationEditorQuestionHint,
                    errorText: widget.errorText,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                icon: const Icon(Icons.delete_outline_rounded, size: AppSizes.s20, color: AppColors.danger),
              ),
            ],
          ),
          SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.only(right: AppSizes.s8),
            dense: true,
            value: question.required,
            activeTrackColor: AppColors.primary,
            onChanged: (value) => widget.onChanged(widget.question.copyWith(required: value)),
            title: Text(l10n.registrationEditorRequired, style: AppTypography.label(color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String label;
  final String hint;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _StepperRow({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.label(color: AppColors.textPrimary)),
              const SizedBox(height: AppSizes.s2),
              Text(hint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
          ),
        ),
        IconButton.filledTonal(
          key: const ValueKey('minus'),
          onPressed: onMinus,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: AppSizes.s64,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
          ),
        ),
        IconButton.filledTonal(
          key: const ValueKey('plus'),
          onPressed: onPlus,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

/// Capa do evento (paisagem): a prévia com trocar/remover, ou o botão de adicionar.
class _CoverPicker extends StatelessWidget {
  final File? file;
  final String url;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _CoverPicker({required this.file, required this.url, required this.onPick, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ImageProvider? image;
    if (file != null) {
      image = FileImage(file!);
    } else if (url.isNotEmpty) {
      image = NetworkImage(url);
    }
    if (image == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.greyLight),
          padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s14)),
        ),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(l10n.eventPollCoverAdd),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.s14),
          child: AspectRatio(aspectRatio: 16 / 7, child: Image(image: image, fit: BoxFit.cover)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: onPick, child: Text(l10n.eventPollCoverChange)),
            TextButton(
              onPressed: onRemove,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text(l10n.eventPollCoverRemove),
            ),
          ],
        ),
      ],
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PickerTile({required this.icon, required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
          child: Row(
            children: [
              Icon(icon, size: AppSizes.s20, color: AppColors.textSecondary),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    Text(value,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;

  const _Notice({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.s12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: AppSizes.s18, color: AppColors.warning),
          const SizedBox(width: AppSizes.s8),
          Expanded(child: Text(text, style: AppTypography.body().copyWith(fontSize: AppSizes.s14))),
        ],
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  final String text;

  const _ErrorLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s6, AppSizes.s12, AppSizes.s6),
      child: Text(text, style: AppTypography.body(color: AppColors.danger).copyWith(fontSize: AppSizes.s12)),
    );
  }
}
