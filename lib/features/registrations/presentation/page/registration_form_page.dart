import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_form_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/circle_photo_picker.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Formulário de inscrição preenchido pelo próprio atleta: dados, contato do
/// responsável, posição, time atual, foto, perguntas do admin e o aceite.
class RegistrationFormPage extends StatefulWidget {
  final NewsDTO news;
  final RegistrationEntry? editing;

  const RegistrationFormPage({super.key, required this.news, this.editing});

  @override
  State<RegistrationFormPage> createState() => _RegistrationFormPageState();
}

class _RegistrationFormPageState extends State<RegistrationFormPage> {
  late final RegistrationFormCubit _cubit;
  late final TextEditingController _name;
  late final TextEditingController _whatsapp;
  late final TextEditingController _guardianName;
  late final TextEditingController _guardianWhatsapp;
  late final TextEditingController _team;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<RegistrationFormCubit>(context);
    final user = BlocProvider.of<SessionCubit>(context).state.user;
    _cubit.start(news: widget.news, editing: widget.editing, defaultName: user?.name ?? '');
    final data = _cubit.state.data;
    _name = TextEditingController(text: data.name);
    _whatsapp = TextEditingController(text: data.whatsapp);
    _guardianName = TextEditingController(text: data.guardianName);
    _guardianWhatsapp = TextEditingController(text: data.guardianWhatsapp);
    _team = TextEditingController(text: data.currentTeam);
  }

  @override
  void dispose() {
    _name.dispose();
    _whatsapp.dispose();
    _guardianName.dispose();
    _guardianWhatsapp.dispose();
    _team.dispose();
    super.dispose();
  }

  String? _errorText(AppLocalizations l10n, RegistrationFormState state, RegistrationFormError field,
      [String question = '']) {
    if (!state.submitted) return null;
    final problem = state.data.validate(state.event, _cubit.now());
    if (problem == null || problem.error != field || (question.isNotEmpty && problem.question != question)) {
      return null;
    }
    return switch (field) {
      RegistrationFormError.name => l10n.registrationErrorName,
      RegistrationFormError.birthDate => l10n.registrationErrorBirthDate,
      RegistrationFormError.whatsapp => l10n.registrationErrorWhatsapp,
      RegistrationFormError.guardianName => l10n.registrationErrorGuardianName,
      RegistrationFormError.guardianWhatsapp => l10n.registrationErrorWhatsapp,
      RegistrationFormError.position => l10n.registrationErrorPosition,
      RegistrationFormError.photo => l10n.registrationErrorPhoto,
      RegistrationFormError.answer => l10n.registrationErrorAnswer,
      RegistrationFormError.authorization => l10n.registrationErrorAuthorization,
    };
  }

  Future<void> _pickBirthDate(RegistrationFormData data) async {
    final now = _cubit.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: data.birthDate ?? DateTime(now.year - 14, 1, 1),
      firstDate: DateTime(now.year - RegistrationFormData.maxAge, 1, 1),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked == null) return;
    _cubit.update(_cubit.state.data.copyWith(birthDate: picked));
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final uid = BlocProvider.of<SessionCubit>(context).state.user?.id ?? '';
    _cubit.submit(userId: uid);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.editing != null;

    return BlocConsumer<RegistrationFormCubit, RegistrationFormState>(
      listenWhen: (previous, current) => previous.errorSeq != current.errorSeq || (!previous.saved && current.saved),
      listener: (context, state) {
        if (state.saved) {
          showSnackBar(context: context, message: editing ? l10n.registrationUpdated : l10n.registrationSent);
          Navigator.pop(context);
          return;
        }
        showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
      },
      builder: (context, state) {
        final data = state.data;
        final event = state.event;
        final locale = Localizations.localeOf(context).toLanguageTag();
        final birth = data.birthDate;
        final age = birth == null ? null : registrationAge(birth, _cubit.now());
        final birthError = _errorText(l10n, state, RegistrationFormError.birthDate);
        final positionError = _errorText(l10n, state, RegistrationFormError.position);
        final photoError = _errorText(l10n, state, RegistrationFormError.photo);
        final authError = _errorText(l10n, state, RegistrationFormError.authorization);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(
              editing ? l10n.registrationFormTitleEdit : l10n.registrationFormTitle,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
          ),
          bottomNavigationBar: ArenaSubmitBar(
            key: const ValueKey('registration-submit'),
            title: editing ? l10n.registrationSaveChanges : l10n.registrationSend,
            loading: state.saving,
            onPressed: _submit,
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
            children: [
              Text(widget.news.title, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
              if (event.ageGroup.isNotEmpty) ...[
                const SizedBox(height: AppSizes.s4),
                Text(l10n.registrationFormAgeGroup(event.ageGroup), style: AppTypography.subtitle()),
              ],
              const SizedBox(height: AppSizes.s16),
              FormSection(
                title: l10n.registrationSectionAthlete,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CirclePhotoPicker(
                        file: data.photo,
                        currentUrl: data.imageUrl,
                        addLabel: l10n.registrationPhoto,
                        onPicked: _cubit.setPhoto,
                        onRemove: () {},
                      ),
                    ),
                    if (photoError != null) Center(child: _ErrorLine(photoError)),
                    const SizedBox(height: AppSizes.s12),
                    TextField(
                      key: const ValueKey('registration-name'),
                      controller: _name,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(name: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationFieldName,
                        icon: Icons.person_outline_rounded,
                        errorText: _errorText(l10n, state, RegistrationFormError.name),
                      ),
                    ),
                    _PickerTile(
                      key: const ValueKey('registration-birth'),
                      icon: Icons.cake_outlined,
                      label: l10n.registrationFieldBirthDate,
                      value: birth == null
                          ? '—'
                          : '${DateFormat('dd/MM/yyyy', locale).format(birth)} · ${l10n.registrationAge(age ?? 0)}',
                      onTap: () => _pickBirthDate(data),
                    ),
                    if (birthError != null) _ErrorLine(birthError),
                    const SizedBox(height: AppSizes.s12),
                    TextField(
                      key: const ValueKey('registration-whatsapp'),
                      controller: _whatsapp,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(whatsapp: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationFieldWhatsapp,
                        hintText: l10n.registrationFieldWhatsappHint,
                        icon: Icons.phone_outlined,
                        errorText: _errorText(l10n, state, RegistrationFormError.whatsapp),
                      ),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationSectionGuardian,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('registration-guardian-name'),
                      controller: _guardianName,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(guardianName: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationFieldGuardianName,
                        icon: Icons.family_restroom_rounded,
                        errorText: _errorText(l10n, state, RegistrationFormError.guardianName),
                      ),
                    ),
                    TextField(
                      key: const ValueKey('registration-guardian-whatsapp'),
                      controller: _guardianWhatsapp,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(guardianWhatsapp: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationFieldGuardianWhatsapp,
                        hintText: l10n.registrationFieldWhatsappHint,
                        icon: Icons.phone_outlined,
                        errorText: _errorText(l10n, state, RegistrationFormError.guardianWhatsapp),
                      ),
                    ),
                  ],
                ),
              ),
              FormSection(
                title: l10n.registrationSectionGame,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.registrationFieldPosition, style: AppTypography.label(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSizes.s8),
                    Wrap(
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s8,
                      children: [
                        for (final position in PlayerPosition.values)
                          ArenaChoiceChip(
                            key: ValueKey('registration-position-${position.key}'),
                            label: playerPositionLabel(l10n, position),
                            selected: data.position == position.key,
                            onTap: () => _cubit.update(_cubit.state.data.copyWith(position: position.key)),
                          ),
                      ],
                    ),
                    if (positionError != null) _ErrorLine(positionError),
                    const SizedBox(height: AppSizes.s12),
                    TextField(
                      key: const ValueKey('registration-team'),
                      controller: _team,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(currentTeam: value)),
                      decoration: arenaInputDecoration(
                        label: l10n.registrationFieldTeam,
                        hintText: l10n.registrationFieldTeamHint,
                        icon: Icons.shield_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              if (event.questions.isNotEmpty)
                FormSection(
                  title: l10n.registrationSectionQuestions,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final question in event.questions)
                        _AnswerField(
                          key: ValueKey('registration-answer-${question.id}'),
                          question: question,
                          initial: data.answers[question.id] ?? '',
                          errorText: _errorText(l10n, state, RegistrationFormError.answer, question.id),
                          onChanged: (value) => _cubit.setAnswer(question.id, value),
                        ),
                    ],
                  ),
                ),
              CheckboxListTile(
                key: const ValueKey('registration-authorized'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                value: data.authorized,
                onChanged: (value) => _cubit.update(_cubit.state.data.copyWith(authorized: value ?? false)),
                title: Text(l10n.registrationAuthorization, style: AppTypography.body().copyWith(fontSize: AppSizes.s14)),
                subtitle: authError == null
                    ? null
                    : Text(authError, style: AppTypography.body(color: AppColors.danger).copyWith(fontSize: AppSizes.s12)),
              ),
              const SizedBox(height: AppSizes.s8),
              Text(l10n.registrationPrivacyHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
          ),
        );
      },
    );
  }
}

/// Resposta de uma pergunta do admin (controlador próprio, preso ao id).
class _AnswerField extends StatefulWidget {
  final RegistrationQuestion question;
  final String initial;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const _AnswerField({
    super.key,
    required this.question,
    required this.initial,
    required this.errorText,
    required this.onChanged,
  });

  @override
  State<_AnswerField> createState() => _AnswerFieldState();
}

class _AnswerFieldState extends State<_AnswerField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _controller,
      maxLength: 300,
      minLines: 1,
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      onChanged: widget.onChanged,
      decoration: arenaInputDecoration(
        label: widget.question.required ? '${widget.question.title} *' : widget.question.title,
        hintText: widget.question.required ? null : l10n.registrationOptional,
        errorText: widget.errorText,
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PickerTile({super.key, required this.icon, required this.label, required this.value, required this.onTap});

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
                    Text(label, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    Text(value,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16)),
                  ],
                ),
              ),
              const Icon(Icons.edit_calendar_outlined, size: AppSizes.s18, color: AppColors.textSecondary),
            ],
          ),
        ),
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
