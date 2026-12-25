import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_promo.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_promo_form_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/widgets/free_kick_promo_card.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Admin → "Publicar" → "Desafio de Falta": o card que divulga o mini game no
/// feed de todas as regiões (com push). Prévia ao vivo, título e frase.
class FreeKickPromoFormPage extends StatefulWidget {
  const FreeKickPromoFormPage({super.key});

  @override
  State<FreeKickPromoFormPage> createState() => _FreeKickPromoFormPageState();
}

class _FreeKickPromoFormPageState extends State<FreeKickPromoFormPage> {
  FreeKickPromoFormCubit get _cubit => context.read<FreeKickPromoFormCubit>();

  late final TextEditingController _title = TextEditingController(text: _cubit.state.draft.title);
  late final TextEditingController _text = TextEditingController(text: _cubit.state.draft.text);

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  /// Região escolhida no app (a do doc) + todas as regiões carregadas.
  void _submit() {
    final region = context.read<RegionCubit>().state.selectedRegion;
    final ids = [
      for (final r in RegionRegistry.regions)
        if (r.id.isNotEmpty) r.id,
    ];
    _cubit.submit(region: region, regionIds: ids);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<FreeKickPromoFormCubit, FreeKickPromoFormState>(
      listenWhen: (previous, current) =>
          (current.done && !previous.done) || (current.failure != null && current.failure != previous.failure),
      listener: (context, state) {
        if (state.done) {
          showSnackBar(
            context: context,
            message: state.editing == null ? l10n.freeKickPromoPublished : l10n.freeKickPromoSaved,
            isSuccess: true,
          );
          Navigator.pop(context, true);
          return;
        }
        showSnackBar(context: context, message: state.failure!);
      },
      builder: (context, state) {
        final editing = state.editing != null;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(
              l10n.freeKickPromoFormTitle,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
          ),
          bottomNavigationBar: ArenaSubmitBar(
            key: const ValueKey('free-kick-promo-submit'),
            title: editing ? l10n.freeKickPromoSave : l10n.freeKickPromoPublish,
            loading: state.saving,
            onPressed: _submit,
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s24)),
            children: [
              FormSection(
                title: l10n.freeKickPromoPreview,
                child: IgnorePointer(
                  child: FreeKickPromoCard(
                    title: state.draft.title.trim().isEmpty ? l10n.freeKickPromoDefaultTitle : state.draft.title,
                    text: state.draft.text.trim(),
                    // Como um usuário que ainda não jogou vê.
                    stats: FreeKickStats.empty,
                  ),
                ),
              ),
              _Notice(text: editing ? l10n.freeKickPromoNoticeEdit : l10n.freeKickPromoNotice),
              const SizedBox(height: AppSizes.s20),
              FormSection(
                title: l10n.freeKickPromoTextSection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('free-kick-promo-title'),
                      controller: _title,
                      maxLength: FreeKickPromoDraft.titleMax,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: arenaInputDecoration(
                        label: l10n.freeKickPromoTitleLabel,
                        errorText: state.error == FreeKickPromoError.title ? l10n.freeKickPromoTitleError : null,
                      ),
                      onChanged: (value) => _cubit.edit(_cubit.state.draft.copyWith(title: value)),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    TextField(
                      key: const ValueKey('free-kick-promo-text'),
                      controller: _text,
                      maxLength: FreeKickPromoDraft.textMax,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: arenaInputDecoration(
                        label: l10n.freeKickPromoTextLabel,
                        errorText: state.error == FreeKickPromoError.text ? l10n.freeKickPromoTextError : null,
                      ),
                      onChanged: (value) => _cubit.edit(_cubit.state.draft.copyWith(text: value)),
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

/// Faixa ⓘ com o que acontece ao publicar.
class _Notice extends StatelessWidget {
  final String text;

  const _Notice({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: AppSizes.s18, color: AppColors.primaryDark),
          const SizedBox(width: AppSizes.s8),
          Expanded(child: Text(text, style: AppTypography.subtitle(color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}
