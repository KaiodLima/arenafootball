import 'dart:io';

import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_select_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_preview_notice.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_cubit.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_state.dart';
import 'package:arena_soccer/features/news/domain/news_contact.dart';
import 'package:arena_soccer/features/news/presentation/widgets/ad_contact_field.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_album_grid.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_card.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_cover_picker.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/visible_switch.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';

/// Cadastro/edição de notícia: capa no topo, seções de conteúdo, álbum e
/// publicação (região, vínculo com um destaque, link e visibilidade) e o
/// botão fixo embaixo. Com [news], edita a notícia existente. Sair com
/// alterações pede confirmação.
class NewsFormPage extends StatefulWidget {
  final NewsDTO? news;

  /// Destaque pré-selecionado (nova notícia aberta a partir do destaque).
  final String? tag;

  const NewsFormPage({super.key, this.news, this.tag});

  @override
  State<NewsFormPage> createState() => _NewsFormPageState();
}

class _NewsFormPageState extends State<NewsFormPage> {
  static const int _titleMaxLength = 120;

  late final NewsFormCubit _cubit;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _linkController;
  late final TextEditingController _whatsappController;
  final _scrollController = ScrollController();
  final _titleKey = GlobalKey();

  /// Erros só aparecem depois da primeira tentativa de salvar.
  bool _showErrors = false;

  /// Liberado após salvar, para o pop não pedir confirmação.
  bool _saved = false;

  bool get _isEditing => widget.news != null;

  @override
  void initState() {
    super.initState();
    final news = widget.news;
    _titleController = TextEditingController(text: news?.title);
    _descriptionController = TextEditingController(text: news?.description);
    _linkController = TextEditingController(text: news?.link);
    _whatsappController = TextEditingController(text: news?.whatsapp);
    _cubit = BlocProvider.of<NewsFormCubit>(context);
    final isAdmin = BlocProvider.of<SessionCubit>(context).state.isAdmin;
    final partnerState = isAdmin ? null : BlocProvider.of<PartnerCubit>(context).state;
    _cubit.load(
      news: news,
      initialRegion: BlocProvider.of<RegionCubit>(context).state.selectedRegion,
      authorId: BlocProvider.of<SessionCubit>(context).state.user?.id ?? '',
      // Não admin: publica como parceiro (região dele, só os destaques dele).
      partner: partnerState?.partner,
      preview: partnerState?.preview ?? false,
      tag: widget.tag ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _linkController.dispose();
    _whatsappController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Parceiro sem destaques: cria um e, na volta, a lista é relida.
  Future<void> _createHighlight() async {
    await Navigator.pushNamed(context, AppRoutes.registerHighlightPage);
    if (mounted) await _cubit.reloadHighlights();
  }

  Future<void> _addPhotos() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 85, maxWidth: 1920);
    if (picked.isNotEmpty) _cubit.addAlbumPhotos(picked.map((file) => File(file.path)).toList());
  }

  void _submit(NewsFormData form) {
    // Modo parceiro do admin: só visualização, nada é publicado.
    if (blockPartnerPreview(context)) return;
    if (form.highlightNotYours) {
      showSnackBar(context: context, message: AppLocalizations.of(context).newsHighlightNotYours, isSuccess: false);
      return;
    }
    if (form.titleError == NewsTitleError.required) {
      setState(() => _showErrors = true);
      final titleContext = _titleKey.currentContext;
      if (titleContext != null) {
        Scrollable.ensureVisible(titleContext, duration: const Duration(milliseconds: 300), alignment: 0.2);
      }
      return;
    }
    if (form.whatsappInvalid) {
      setState(() => _showErrors = true);
      showSnackBar(
        context: context,
        message: AppLocalizations.of(context).newsAdWhatsappInvalid,
        isSuccess: false,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _cubit.submit();
  }

  /// Liga/desliga o botão "Entrar em contato"; o número pode vir preenchido
  /// pelo cubit (contato do pedido de parceria).
  void _toggleContact(bool value) {
    _cubit.changeContactEnabled(value);
    final number = _cubit.state.form.whatsapp;
    if (_whatsappController.text != number) _whatsappController.text = number;
  }

  /// Parceiro sem vaga de notícia hoje: manda para o admin aprovar?
  Future<void> _askApproval(int limit, AppLocalizations l10n) async {
    if (blockPartnerPreview(context)) {
      _cubit.keepEditing();
      return;
    }
    final send = await showArenaConfirm(
      context,
      title: l10n.partnerNewsLimitTitle,
      message: l10n.partnerNewsLimitMessage(limit),
      confirmLabel: l10n.partnerNewsSendForApproval,
      cancelLabel: l10n.commonCancel,
      icon: Icons.pending_actions_rounded,
      tone: ArenaAlertTone.primary,
    );
    if (!mounted) return;
    send ? await _cubit.submitForApproval() : _cubit.keepEditing();
  }

  String? _titleError(NewsFormData form, AppLocalizations l10n) {
    final error = form.titleError;
    if (error == NewsTitleError.required) return _showErrors ? l10n.newsTitleRequired : null;
    if (error == NewsTitleError.tooShort) return l10n.newsTitleTooShort;
    return null;
  }

  void _showPreview(NewsFormData form, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.newsPreviewTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
              const SizedBox(height: AppSizes.s14),
              NewsCard(
                news: form.toNews().copyWith(date: form.original?.date ?? DateTime.now()),
                imageFile: form.cover,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(AppLocalizations l10n) async {
    final discard = await showArenaConfirm(
      context,
      title: l10n.newsDiscardTitle,
      message: l10n.newsDiscardMessage,
      confirmLabel: l10n.newsDiscardConfirm,
      cancelLabel: l10n.newsDiscardKeep,
      icon: Icons.delete_sweep_outlined,
      tone: ArenaAlertTone.danger,
    );
    if (discard && mounted) _closeAfterRebuild();
  }

  /// Libera o pop e fecha no frame seguinte: o `PopScope` só aceita depois
  /// de reconstruir com `canPop` verdadeiro.
  void _closeAfterRebuild() {
    setState(() => _saved = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<NewsFormCubit, NewsFormState>(
      listener: (context, state) {
        if (state is SuccessNewsFormState) {
          showSnackBar(
            context: context,
            message: state.pendingApproval
                ? l10n.partnerNewsSentForApproval
                : _isEditing
                    ? l10n.newsUpdated
                    : l10n.newsCreated,
          );
          _closeAfterRebuild();
        }
        if (state is NewsLimitNewsFormState) _askApproval(state.limit, l10n);
        if (state is ErrorNewsFormState) {
          showSnackBar(
            context: context,
            message: state.limitReached ? l10n.partnerAdLimit : state.errorMessage,
            isSuccess: false,
          );
        }
      },
      builder: (context, state) {
        final form = state.form;
        final submitting = state is SubmittingNewsFormState;

        return PopScope(
          canPop: _saved || !form.isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !submitting) _confirmDiscard(l10n);
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              surfaceTintColor: AppColors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.maybePop(context),
              ),
              titleSpacing: 0,
              title: Text(
                _isEditing ? l10n.newsEditTitle : l10n.newsCreateTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => _showPreview(form, l10n),
                  style: TextButton.styleFrom(foregroundColor: AppColors.white),
                  icon: const Icon(Icons.visibility_outlined, size: AppSizes.s20),
                  label: Text(l10n.newsPreview),
                ),
                const SizedBox(width: AppSizes.s4),
              ],
            ),
            bottomNavigationBar: ArenaSubmitBar(
              title: _isEditing ? l10n.newsSave : l10n.newsPublish,
              loading: submitting,
              onPressed: () => _submit(form),
            ),
            body: ListView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
              children: [
                if (isPartnerPreview(context)) ...[
                  const PartnerPreviewNotice(),
                  const SizedBox(height: AppSizes.s16),
                ],
                NewsCoverPicker(
                  file: form.cover,
                  currentUrl: form.currentCoverUrl,
                  onPicked: _cubit.setCover,
                  onRemove: _cubit.clearCover,
                ),
                const SizedBox(height: AppSizes.s20),
                FormSection(
                  title: l10n.newsSectionContent,
                  child: Column(
                    children: [
                      TextField(
                        key: _titleKey,
                        controller: _titleController,
                        onChanged: _cubit.changeTitle,
                        maxLength: _titleMaxLength,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        style: AppTypography.body().copyWith(fontWeight: FontWeight.w600),
                        decoration: arenaInputDecoration(
                          label: l10n.newsTitleLabel,
                          errorText: _titleError(form, l10n),
                        ),
                      ),
                      const SizedBox(height: AppSizes.s6),
                      TextField(
                        controller: _descriptionController,
                        onChanged: _cubit.changeDescription,
                        minLines: 4,
                        maxLines: 10,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppTypography.body(),
                        // Multilinha: o rótulo fica no topo, não no meio da caixa.
                        decoration:
                            arenaInputDecoration(label: l10n.newsDescriptionLabel).copyWith(alignLabelWithHint: true),
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.newsSectionAlbum,
                  trailing: l10n.newsAlbumCount(form.albumCount),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.newsAlbumHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      const SizedBox(height: AppSizes.s12),
                      NewsAlbumGrid(
                        savedUrls: form.keptImages,
                        newFiles: form.album,
                        onRemoveSaved: _cubit.removeKeptImage,
                        onRemoveNew: _cubit.removeAlbumPhoto,
                        onAdd: _addPhotos,
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.newsSectionPublish,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RegionSelectTile(
                        label: l10n.newsRegion,
                        region: form.selectedRegion ?? '',
                        regions: form.regions,
                        recent: BlocProvider.of<RegionCubit>(context).state.recentRegions,
                        onChanged: _cubit.selectRegion,
                      ),
                      if (!form.isAd) ...[
                        const SizedBox(height: AppSizes.s20),
                        _FieldLabel(l10n.newsHighlight, hint: l10n.newsHighlightHint),
                        _HighlightChips(
                          highlights: form.highlights,
                          selected: form.tag,
                          selectedOption: form.selectedHighlight,
                          noneLabel: l10n.newsHighlightNone,
                          unavailableLabel: form.ownHighlightsOnly ? l10n.newsHighlightUnavailable : null,
                          onSelected: _cubit.selectHighlight,
                        ),
                        if (form.highlightNotYours) ...[
                          const SizedBox(height: AppSizes.s8),
                          Text(
                            l10n.newsHighlightNotYours,
                            key: const Key('news-highlight-not-yours'),
                            style: AppTypography.subtitle(color: AppColors.danger).copyWith(fontSize: AppSizes.s12),
                          ),
                        ],
                        if (form.ownHighlightsOnly && form.highlightsLoaded && form.highlights.isEmpty)
                          _NoOwnHighlights(
                            message: l10n.newsHighlightNoneOwn,
                            actionLabel: l10n.newsHighlightCreate,
                            // Sem permissão de destaques, só o aviso.
                            onCreate:
                                BlocProvider.of<PartnerCubit>(context).state.partner?.permissions.canHighlights ?? false
                                    ? _createHighlight
                                    : null,
                          ),
                      ],
                      const SizedBox(height: AppSizes.s20),
                      TextField(
                        controller: _linkController,
                        onChanged: _cubit.changeLink,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        style: AppTypography.body(),
                        decoration: arenaInputDecoration(
                          label: l10n.newsLinkLabel,
                          hintText: l10n.newsLinkHint,
                          icon: Icons.link_rounded,
                        ),
                      ),
                      // Card especial (gol, resultado...) não tem o botão.
                      if (!NewsDTO(tag: form.tag).isSpecialCard) ...[
                        const SizedBox(height: AppSizes.s12),
                        AdContactField(
                          enabled: form.contactEnabled,
                          onEnabledChanged: _toggleContact,
                          controller: _whatsappController,
                          onChanged: _cubit.changeWhatsapp,
                          message: contactMessage(l10n, isAd: false, title: form.title),
                          hint: l10n.newsContactSwitchHint,
                          errorText: _showErrors && form.whatsappInvalid ? l10n.newsAdWhatsappInvalid : null,
                        ),
                      ],
                      const SizedBox(height: AppSizes.s12),
                      VisibleSwitch(
                        label: l10n.newsVisibleLabel,
                        hint: form.isVisible ? l10n.newsVisibleOnHint : l10n.newsVisibleHint,
                        value: form.isVisible,
                        onChanged: _cubit.changeVisible,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final String? hint;

  const _FieldLabel(this.label, {this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14)),
          if (hint != null) ...[
            const SizedBox(height: AppSizes.s2),
            Text(hint!, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          ],
        ],
      ),
    );
  }
}

/// "Nenhum" + um chip por destaque. A tag atual entra mesmo que o destaque
/// não esteja na lista, para não se perder ao editar; para o parceiro, ela é
/// de um destaque que não é dele e aparece com [unavailableLabel].
class _HighlightChips extends StatelessWidget {
  final List<NewsHighlightOption> highlights;
  final String selected;
  final NewsHighlightOption? selectedOption;
  final String noneLabel;
  final String? unavailableLabel;
  final ValueChanged<NewsHighlightOption?> onSelected;

  const _HighlightChips({
    required this.highlights,
    required this.selected,
    required this.selectedOption,
    required this.noneLabel,
    required this.unavailableLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final orphan = selected.isNotEmpty && selectedOption == null;
    final unavailable = unavailableLabel;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          ArenaChoiceChip(label: noneLabel, selected: selected.isEmpty, onTap: () => onSelected(null)),
          if (orphan) ...[
            const SizedBox(width: AppSizes.s8),
            // Já marcada: tocar não muda nada.
            ArenaChoiceChip(
              key: const Key('news-highlight-current'),
              label: unavailable == null ? selected.trim() : '${selected.trim()} · $unavailable',
              icon: unavailable == null ? Icons.auto_awesome_outlined : Icons.block_rounded,
              selected: true,
              onTap: () {},
            ),
          ],
          for (final option in highlights) ...[
            const SizedBox(width: AppSizes.s8),
            ArenaChoiceChip(
              label: option.label,
              icon: Icons.auto_awesome_outlined,
              selected: option == selectedOption,
              onTap: () => onSelected(option),
            ),
          ],
        ],
      ),
    );
  }
}

/// Parceiro sem destaques: o aviso e o atalho para criar um.
class _NoOwnHighlights extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback? onCreate;

  const _NoOwnHighlights({required this.message, required this.actionLabel, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          if (onCreate != null)
            TextButton.icon(
              key: const Key('news-highlight-create'),
              onPressed: onCreate,
              style: TextButton.styleFrom(foregroundColor: AppColors.primary, padding: EdgeInsets.zero),
              icon: const Icon(Icons.add_rounded, size: AppSizes.s18),
              label: Text(actionLabel),
            ),
        ],
      ),
    );
  }
}
