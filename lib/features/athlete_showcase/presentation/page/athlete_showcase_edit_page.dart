import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/core/utils/social_link.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/showcase_draft.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/showcase_edit_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_labels.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_tab.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/titles_tab.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/arena_text_field.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Argumentos da rota `athleteShowcaseEditPage`.
class ShowcaseEditArgs {
  final ShowcaseDTO showcase;

  /// O admin editando a vitrine de outra conta: sem enviar fotos (o Storage
  /// só aceita o dono), só corrigir textos e tirar o que for impróprio.
  final bool asAdmin;

  const ShowcaseEditArgs({required this.showcase, this.asAdmin = false});
}

/// "Editar vitrine": capa, sobre (bio, cidade, altura, pé), redes, fotos,
/// vídeos e títulos declarados. O rascunho fica no aparelho até "Salvar".
class AthleteShowcaseEditPage extends StatefulWidget {
  final bool asAdmin;

  const AthleteShowcaseEditPage({super.key, this.asAdmin = false});

  @override
  State<AthleteShowcaseEditPage> createState() => _AthleteShowcaseEditPageState();
}

class _AthleteShowcaseEditPageState extends State<AthleteShowcaseEditPage> {
  late final ShowcaseEditCubit _cubit = context.read<ShowcaseEditCubit>();
  late final ShowcaseDTO _initial = _cubit.state.draft;
  late final _bio = TextEditingController(text: _initial.bio);
  late final _city = TextEditingController(text: _initial.city);
  late final _height = TextEditingController(text: _initial.height > 0 ? '${_initial.height}' : '');
  late final _links = {
    for (final network in ShowcaseNetwork.values) network: TextEditingController(text: _initial.links[network] ?? ''),
  };

  bool get _canUpload => !widget.asAdmin;

  @override
  void dispose() {
    _bio.dispose();
    _city.dispose();
    _height.dispose();
    for (final c in _links.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90, maxWidth: 1920);
    if (picked == null || !mounted) return;
    _cubit.setCover(File(picked.path));
  }

  Future<void> _pickPhotos(AppLocalizations l10n) async {
    if (ShowcaseValidation.photoSlotsLeft(_cubit.state.draft) == 0) {
      showSnackBar(context: context, message: l10n.showcasePhotosFull(ShowcaseLimits.photos), isSuccess: false);
      return;
    }
    final picked = await ImagePicker().pickMultiImage(imageQuality: 90, maxWidth: 1920);
    if (picked.isEmpty || !mounted) return;
    final added = _cubit.addPhotos([for (final p in picked) File(p.path)]);
    if (added < picked.length) {
      showSnackBar(context: context, message: l10n.showcasePhotosAdded(added, picked.length), isSuccess: false);
    }
  }

  Future<void> _editCaption(AppLocalizations l10n, ShowcasePhoto photo) async {
    var caption = photo.caption;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.showcaseCaption,
      icon: Icons.photo_outlined,
      confirmLabel: l10n.commonSave,
      content: ArenaDialogTextField(
        initialText: photo.caption,
        labelText: l10n.showcaseCaption,
        onChanged: (value) => caption = value,
      ),
    );
    if (!confirmed || !mounted) return;
    if (caption.trim().length > ShowcaseLimits.caption) {
      showSnackBar(context: context, message: l10n.showcaseTextTooLong, isSuccess: false);
      return;
    }
    _cubit.setCaption(photo.id, caption);
  }

  Future<void> _addVideo(AppLocalizations l10n) async {
    if (_cubit.state.draft.videos.length >= ShowcaseLimits.videos) {
      showSnackBar(context: context, message: l10n.showcaseVideosFull(ShowcaseLimits.videos), isSuccess: false);
      return;
    }
    var url = '';
    var title = '';
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.showcaseAddVideo,
      icon: Icons.smart_display_outlined,
      confirmLabel: l10n.showcaseAddVideo,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ArenaDialogTextField(
            key: const ValueKey('showcase-video-url'),
            labelText: l10n.showcaseVideoLink,
            hintText: l10n.showcaseVideoLinkHint,
            keyboardType: TextInputType.url,
            onChanged: (value) => url = value,
          ),
          const SizedBox(height: AppSizes.s12),
          ArenaDialogTextField(
            key: const ValueKey('showcase-video-title'),
            labelText: l10n.showcaseVideoTitle,
            onChanged: (value) => title = value,
          ),
        ],
      ),
    );
    if (!confirmed || !mounted) return;
    final issue = _cubit.addVideo(url: url, title: title);
    if (issue == null) return;
    showSnackBar(
      context: context,
      isSuccess: false,
      message: switch (issue) {
        ShowcaseVideoIssue.linkInvalid => l10n.showcaseVideoInvalid,
        ShowcaseVideoIssue.titleTooLong => l10n.showcaseTextTooLong,
        ShowcaseVideoIssue.full => l10n.showcaseVideosFull(ShowcaseLimits.videos),
      },
    );
  }

  Future<void> _editTitle(AppLocalizations l10n, [DeclaredTitle? current]) async {
    if (current == null && _cubit.state.draft.titles.length >= ShowcaseLimits.titles) {
      showSnackBar(context: context, message: l10n.showcaseTitlesFull(ShowcaseLimits.titles), isSuccess: false);
      return;
    }
    var draft = current ?? DeclaredTitle(id: _cubit.newTitleId(), title: '', year: DateTime.now().year);
    final confirmed = await showArenaConfirm(
      context,
      title: current == null ? l10n.showcaseAddTitle : l10n.commonEdit,
      icon: Icons.emoji_events_outlined,
      confirmLabel: l10n.commonSave,
      content: _DeclaredTitleForm(initial: draft, onChanged: (value) => draft = value),
    );
    if (!confirmed || !mounted) return;
    final issue = _cubit.saveTitle(draft);
    if (issue == null) return;
    showSnackBar(
      context: context,
      isSuccess: false,
      message: switch (issue) {
        DeclaredTitleIssue.titleMissing => l10n.showcaseTitleMissing,
        DeclaredTitleIssue.titleTooLong || DeclaredTitleIssue.competitionTooLong => l10n.showcaseTextTooLong,
        DeclaredTitleIssue.yearInvalid => l10n.showcaseTitleYearInvalid,
      },
    );
  }

  Future<void> _confirmLeave(AppLocalizations l10n) async {
    final leave = await showArenaConfirm(
      context,
      title: l10n.showcaseDiscardTitle,
      message: l10n.showcaseDiscardBody,
      confirmLabel: l10n.showcaseDiscard,
      icon: Icons.warning_amber_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  void _save(AppLocalizations l10n) {
    if (_cubit.state.issues.isNotEmpty) {
      showSnackBar(context: context, message: l10n.showcaseFixErrors, isSuccess: false);
      return;
    }
    _cubit.save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ShowcaseEditCubit, ShowcaseEditState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ShowcaseEditStatus.saved) {
          showSnackBar(context: context, message: l10n.showcaseSaved);
          Navigator.of(context).pop(true);
        } else if (state.status == ShowcaseEditStatus.failed) {
          showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
        }
      },
      builder: (context, state) {
        final draft = state.draft;
        final saving = state.status == ShowcaseEditStatus.saving;
        return PopScope(
          canPop: !state.dirty || state.status == ShowcaseEditStatus.saved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !saving) _confirmLeave(l10n);
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              title: Text(l10n.showcaseEditTitle),
            ),
            bottomNavigationBar: ArenaSubmitBar(
              title: l10n.showcaseSave,
              loading: saving,
              onPressed: () => _save(l10n),
            ),
            body: ListView(
              padding: const EdgeInsets.all(AppSizes.s16),
              children: [
                if (widget.asAdmin)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSizes.s16),
                    padding: const EdgeInsets.all(AppSizes.s12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSizes.s12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.admin_panel_settings_outlined, color: AppColors.warning),
                        const SizedBox(width: AppSizes.s8),
                        Expanded(
                          child: Text(
                            l10n.showcaseEditAsAdmin,
                            style: AppTypography.body().copyWith(fontSize: AppSizes.s12),
                          ),
                        ),
                      ],
                    ),
                  ),
                FormSection(
                  title: l10n.showcaseCover,
                  child: _CoverEditor(
                    url: draft.coverUrl,
                    file: state.cover,
                    canUpload: _canUpload,
                    onPick: _pickCover,
                    onRemove: _cubit.removeCover,
                  ),
                ),
                FormSection(
                  title: l10n.showcaseAbout,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ArenaTextField(
                        key: const ValueKey('showcase-bio'),
                        controller: _bio,
                        labelText: l10n.showcaseBio,
                        hintText: l10n.showcaseBioHint,
                        maxLines: 4,
                        onChaged: _cubit.setBio,
                        errorText: () => draft.bio.trim().length > ShowcaseLimits.bio ? l10n.showcaseTextTooLong : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${draft.bio.trim().length}/${ShowcaseLimits.bio}',
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                        ),
                      ),
                      const SizedBox(height: AppSizes.s8),
                      ArenaTextField(
                        key: const ValueKey('showcase-city'),
                        controller: _city,
                        labelText: l10n.showcaseCity,
                        onChaged: _cubit.setCity,
                        errorText: () =>
                            draft.city.trim().length > ShowcaseLimits.city ? l10n.showcaseTextTooLong : null,
                      ),
                      const SizedBox(height: AppSizes.s16),
                      ArenaTextField(
                        key: const ValueKey('showcase-height'),
                        controller: _height,
                        labelText: l10n.showcaseHeight,
                        keyboardType: TextInputType.number,
                        onChaged: (value) => _cubit.setHeight(int.tryParse(value.trim()) ?? 0),
                        errorText: () => (_height.text.trim().isNotEmpty && draft.height == 0) ||
                                !ShowcaseValidation.heightOk(draft.height)
                            ? l10n.showcaseHeightInvalid
                            : null,
                      ),
                      const SizedBox(height: AppSizes.s16),
                      Text(l10n.showcaseFoot, style: AppTypography.label(color: AppColors.textPrimary)),
                      const SizedBox(height: AppSizes.s8),
                      Wrap(
                        spacing: AppSizes.s8,
                        runSpacing: AppSizes.s8,
                        children: [
                          ArenaChoiceChip(
                            label: l10n.showcaseFootNone,
                            selected: draft.foot == null,
                            onTap: () => _cubit.setFoot(null),
                          ),
                          for (final foot in DominantFoot.values)
                            ArenaChoiceChip(
                              label: footLabel(l10n, foot),
                              selected: draft.foot == foot,
                              onTap: () => _cubit.setFoot(foot),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcaseLinks,
                  child: Column(
                    children: [
                      for (final network in ShowcaseNetwork.values) ...[
                        ArenaTextField(
                          key: ValueKey('showcase-link-field-${network.key}'),
                          controller: _links[network],
                          labelText: showcaseNetworkName(network),
                          hintText: l10n.showcaseLinkHint,
                          keyboardType: TextInputType.url,
                          icon: Icon(showcaseNetworkIcon(network), color: showcaseNetworkColor(network)),
                          onChaged: (value) => _cubit.setLink(network, value),
                          errorText: () =>
                              ShowcaseValidation.linkOk(draft.links[network] ?? '') ? null : l10n.showcaseLinkInvalid,
                        ),
                        if (network != ShowcaseNetwork.values.last) const SizedBox(height: AppSizes.s12),
                      ],
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcasePhotosCount(draft.photos.length, ShowcaseLimits.photos),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (draft.photos.isNotEmpty)
                        GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSizes.s6,
                          crossAxisSpacing: AppSizes.s6,
                          children: [
                            for (final photo in draft.photos)
                              _PhotoThumb(
                                photo: photo,
                                file: state.newPhotos[photo.id],
                                onTap: () => _editCaption(l10n, photo),
                                onRemove: () => _cubit.removePhoto(photo.id),
                              ),
                          ],
                        ),
                      if (_canUpload) ...[
                        if (draft.photos.isNotEmpty) const SizedBox(height: AppSizes.s12),
                        ArenaButton.outlined(
                          key: const ValueKey('showcase-add-photos'),
                          title: l10n.showcaseAddPhotos,
                          function: () => _pickPhotos(l10n),
                        ),
                      ],
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcaseVideosCount(draft.videos.length, ShowcaseLimits.videos),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final video in draft.videos)
                        _RemovableRow(
                          key: ValueKey('showcase-video-${video.id}'),
                          icon: Icons.play_circle_fill_rounded,
                          color: socialNetworkColor(SocialLink.of(video.url) ?? SocialNetwork.other),
                          title: video.title.isNotEmpty ? video.title : video.url,
                          subtitle: video.title.isNotEmpty ? video.url : '',
                          onRemove: () => _cubit.removeVideo(video.id),
                        ),
                      ArenaButton.outlined(
                        key: const ValueKey('showcase-add-video'),
                        title: l10n.showcaseAddVideo,
                        function: () => _addVideo(l10n),
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcaseTitlesCount(draft.titles.length, ShowcaseLimits.titles),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.showcaseTitlesHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      const SizedBox(height: AppSizes.s8),
                      for (final title in draft.titles)
                        _RemovableRow(
                          key: ValueKey('showcase-title-${title.id}'),
                          icon: TrophyStyle.ofPlacement(title.placement).icon,
                          color: TrophyStyle.ofPlacement(title.placement).dark,
                          title: title.title,
                          subtitle: [
                            placementLabel(l10n, title.placement),
                            if (title.competition.isNotEmpty) title.competition,
                            if (title.year > 0) '${title.year}',
                          ].join(' · '),
                          onTap: () => _editTitle(l10n, title),
                          onRemove: () => _cubit.removeTitle(title.id),
                        ),
                      ArenaButton.outlined(
                        key: const ValueKey('showcase-add-title'),
                        title: l10n.showcaseAddTitle,
                        function: () => _editTitle(l10n),
                      ),
                    ],
                  ),
                ),
                if (draft.titles.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.s4),
                  // Prévia de como os declarados aparecem no perfil.
                  IgnorePointer(child: TitlesTabContent(titles: const [], loaded: true, declared: draft.titles)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CoverEditor extends StatelessWidget {
  final String url;
  final File? file;
  final bool canUpload;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _CoverEditor({
    required this.url,
    required this.file,
    required this.canUpload,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasCover = file != null || url.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.s12),
          child: AspectRatio(
            aspectRatio: 2.6,
            child: file != null
                ? Image.file(file!, fit: BoxFit.cover)
                : url.isNotEmpty
                    ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover)
                    : Container(
                        color: AppColors.primarySoft,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(AppSizes.s12),
                        child: Text(
                          l10n.showcaseCoverHint,
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                        ),
                      ),
          ),
        ),
        const SizedBox(height: AppSizes.s8),
        Row(
          children: [
            if (canUpload)
              TextButton.icon(
                key: const ValueKey('showcase-cover-pick'),
                onPressed: onPick,
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.showcaseCoverChange),
              ),
            const Spacer(),
            if (hasCover)
              TextButton.icon(
                key: const ValueKey('showcase-cover-remove'),
                onPressed: onRemove,
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.showcaseCoverRemove),
              ),
          ],
        ),
      ],
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  final ShowcasePhoto photo;
  final File? file;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _PhotoThumb({required this.photo, required this.file, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.s10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: onTap,
            child: file != null
                ? Image.file(file!, fit: BoxFit.cover)
                : CachedNetworkImage(
                    imageUrl: photo.url,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const ColoredBox(color: AppColors.primarySoft),
                  ),
          ),
          if (photo.caption.isNotEmpty)
            Positioned(
              left: AppSizes.s4,
              bottom: AppSizes.s4,
              right: AppSizes.s28,
              child: Text(
                photo.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.white).copyWith(
                  fontSize: AppSizes.s10,
                  shadows: const [Shadow(blurRadius: 4)],
                ),
              ),
            ),
          Positioned(
            top: AppSizes.s4,
            right: AppSizes.s4,
            child: Material(
              color: AppColors.black.withValues(alpha: 0.55),
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('showcase-remove-photo-${photo.id}'),
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(AppSizes.s4),
                  child: Icon(Icons.close_rounded, size: AppSizes.s16, color: AppColors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemovableRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final VoidCallback onRemove;

  const _RemovableRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle.isEmpty ? null : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: l10n.showcaseRemove,
        onPressed: onRemove,
        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
    );
  }
}

/// Campos do título declarado dentro da folha (cada mudança vai para [onChanged]).
class _DeclaredTitleForm extends StatefulWidget {
  final DeclaredTitle initial;
  final ValueChanged<DeclaredTitle> onChanged;

  const _DeclaredTitleForm({required this.initial, required this.onChanged});

  @override
  State<_DeclaredTitleForm> createState() => _DeclaredTitleFormState();
}

class _DeclaredTitleFormState extends State<_DeclaredTitleForm> {
  late DeclaredTitle _value = widget.initial;

  void _set(DeclaredTitle value) {
    setState(() => _value = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArenaDialogTextField(
          key: const ValueKey('showcase-title-name'),
          initialText: _value.title,
          labelText: l10n.showcaseTitleName,
          onChanged: (text) => _set(_value.copyWith(title: text)),
        ),
        const SizedBox(height: AppSizes.s12),
        ArenaDialogTextField(
          key: const ValueKey('showcase-title-competition'),
          initialText: _value.competition,
          labelText: l10n.showcaseTitleCompetition,
          onChanged: (text) => _set(_value.copyWith(competition: text)),
        ),
        const SizedBox(height: AppSizes.s12),
        ArenaDialogTextField(
          key: const ValueKey('showcase-title-year'),
          initialText: _value.year > 0 ? '${_value.year}' : '',
          labelText: l10n.showcaseTitleYear,
          keyboardType: TextInputType.number,
          onChanged: (text) => _set(_value.copyWith(year: int.tryParse(text.trim()) ?? 0)),
        ),
        const SizedBox(height: AppSizes.s12),
        Text(l10n.showcaseTitlePlacement, style: AppTypography.label(color: AppColors.textPrimary)),
        const SizedBox(height: AppSizes.s8),
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            for (final placement in DeclaredPlacement.values)
              ArenaChoiceChip(
                label: placementLabel(l10n, placement),
                selected: _value.placement == placement,
                onTap: () => _set(_value.copyWith(placement: placement)),
              ),
          ],
        ),
      ],
    );
  }
}
