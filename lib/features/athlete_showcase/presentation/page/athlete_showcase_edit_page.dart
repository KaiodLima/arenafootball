import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/core/utils/social_link.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/showcase_draft.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/showcase_edit_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_labels.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_tab.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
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
        final heightError =
            (_height.text.trim().isNotEmpty && draft.height == 0) || !ShowcaseValidation.heightOk(draft.height);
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
              surfaceTintColor: AppColors.transparent,
              titleSpacing: 0,
              title: Text(
                l10n.showcaseEditTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
              ),
            ),
            bottomNavigationBar: ArenaSubmitBar(
              title: l10n.showcaseSave,
              loading: saving,
              onPressed: () => _save(l10n),
            ),
            body: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
              children: [
                if (widget.asAdmin)
                  _Notice(icon: Icons.admin_panel_settings_outlined, text: l10n.showcaseEditAsAdmin)
                else
                  Text(l10n.showcaseEditIntro, style: AppTypography.subtitle()),
                const SizedBox(height: AppSizes.s16),
                FormSection(
                  title: l10n.showcaseCover,
                  child: _CoverPicker(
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
                      TextField(
                        key: const ValueKey('showcase-bio'),
                        controller: _bio,
                        maxLength: ShowcaseLimits.bio,
                        minLines: 3,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: _cubit.setBio,
                        decoration: arenaInputDecoration(
                          label: l10n.showcaseBio,
                          hintText: l10n.showcaseBioHint,
                          icon: Icons.notes_rounded,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s4),
                      // Cidade e altura lado a lado; em tela estreita, uma embaixo da outra.
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final city = TextField(
                            key: const ValueKey('showcase-city'),
                            controller: _city,
                            maxLength: ShowcaseLimits.city,
                            textCapitalization: TextCapitalization.words,
                            onChanged: _cubit.setCity,
                            decoration: arenaInputDecoration(label: l10n.showcaseCity, icon: Icons.place_outlined),
                          );
                          final height = TextField(
                            key: const ValueKey('showcase-height'),
                            controller: _height,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            onChanged: (value) => _cubit.setHeight(int.tryParse(value.trim()) ?? 0),
                            decoration: arenaInputDecoration(
                              label: l10n.showcaseHeight,
                              icon: Icons.height_rounded,
                              errorText: heightError ? l10n.showcaseHeightInvalid : null,
                              suffix: Padding(
                                padding: const EdgeInsets.only(right: AppSizes.s12),
                                child: Text(l10n.showcaseHeightUnit, style: AppTypography.subtitle()),
                              ),
                            ).copyWith(suffixIconConstraints: const BoxConstraints()),
                          );
                          if (constraints.maxWidth < 300) {
                            return Column(children: [city, const SizedBox(height: AppSizes.s4), height]);
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: city),
                              const SizedBox(width: AppSizes.s10),
                              Expanded(flex: 2, child: height),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSizes.s8),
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
                        TextField(
                          key: ValueKey('showcase-link-field-${network.key}'),
                          controller: _links[network],
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          onChanged: (value) => _cubit.setLink(network, value),
                          decoration: arenaInputDecoration(
                            label: showcaseNetworkName(network),
                            hintText: l10n.showcaseLinkHint,
                            errorText:
                                ShowcaseValidation.linkOk(draft.links[network] ?? '') ? null : l10n.showcaseLinkInvalid,
                          ).copyWith(
                            prefixIcon: Icon(
                              showcaseNetworkIcon(network),
                              color: showcaseNetworkColor(network),
                              size: AppSizes.s20,
                            ),
                          ),
                        ),
                        if (network != ShowcaseNetwork.values.last) const SizedBox(height: AppSizes.s12),
                      ],
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcasePhotos,
                  trailing: '${draft.photos.length}/${ShowcaseLimits.photos}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: AppSizes.s8,
                        crossAxisSpacing: AppSizes.s8,
                        children: [
                          for (final photo in draft.photos)
                            _PhotoThumb(
                              photo: photo,
                              file: state.newPhotos[photo.id],
                              onTap: () => _editCaption(l10n, photo),
                              onRemove: () => _cubit.removePhoto(photo.id),
                            ),
                          if (_canUpload && draft.photos.length < ShowcaseLimits.photos)
                            _AddPhotoTile(onTap: () => _pickPhotos(l10n)),
                        ],
                      ),
                      if (draft.photos.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.s10),
                        Text(l10n.showcasePhotosHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      ],
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcaseVideosSection,
                  trailing: '${draft.videos.length}/${ShowcaseLimits.videos}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (draft.videos.isEmpty)
                        _EmptyLine(l10n.showcaseVideosEmpty)
                      else
                        for (final video in draft.videos) _videoRow(l10n, video),
                      const SizedBox(height: AppSizes.s4),
                      _AddButton(
                        key: const ValueKey('showcase-add-video'),
                        label: l10n.showcaseAddVideo,
                        onPressed: () => _addVideo(l10n),
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: l10n.showcaseTitlesSection,
                  trailing: '${draft.titles.length}/${ShowcaseLimits.titles}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.showcaseTitlesHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      const SizedBox(height: AppSizes.s10),
                      if (draft.titles.isEmpty)
                        _EmptyLine(l10n.showcaseTitlesEmpty)
                      else
                        for (final title in draft.titles) _titleRow(l10n, title),
                      const SizedBox(height: AppSizes.s4),
                      _AddButton(
                        key: const ValueKey('showcase-add-title'),
                        label: l10n.showcaseAddTitle,
                        onPressed: () => _editTitle(l10n),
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

  Widget _videoRow(AppLocalizations l10n, ShowcaseVideo video) {
    final network = SocialLink.of(video.url) ?? SocialNetwork.other;
    final name = socialNetworkName(network);
    final heading = video.title.isNotEmpty ? video.title : (name.isNotEmpty ? name : video.url);
    final detail = video.title.isEmpty && name.isEmpty ? '' : [if (name.isNotEmpty) name, video.url].join(' · ');
    return _ItemRow(
      key: ValueKey('showcase-video-${video.id}'),
      removeKey: ValueKey('showcase-remove-${video.id}'),
      icon: Icons.play_arrow_rounded,
      color: socialNetworkColor(network),
      title: heading,
      subtitle: video.title.isNotEmpty ? detail : video.url,
      onRemove: () => _cubit.removeVideo(video.id),
    );
  }

  Widget _titleRow(AppLocalizations l10n, DeclaredTitle title) {
    final style = TrophyStyle.ofPlacement(title.placement);
    return _ItemRow(
      key: ValueKey('showcase-title-${title.id}'),
      removeKey: ValueKey('showcase-remove-${title.id}'),
      icon: style.icon,
      color: style.dark,
      title: title.title,
      subtitle: [
        placementLabel(l10n, title.placement),
        if (title.competition.isNotEmpty) title.competition,
        if (title.year > 0) '${title.year}',
      ].join(' · '),
      onTap: () => _editTitle(l10n, title),
      onRemove: () => _cubit.removeTitle(title.id),
    );
  }
}

/// Aviso amarelo (editando como admin).
class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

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
          Icon(icon, size: AppSizes.s20, color: AppColors.warning),
          const SizedBox(width: AppSizes.s8),
          Expanded(child: Text(text, style: AppTypography.body().copyWith(fontSize: AppSizes.s14))),
        ],
      ),
    );
  }
}

/// Capa (paisagem): sem capa, o botão de adicionar; com capa, a prévia com
/// "Trocar"/"Remover" (o admin só remove).
class _CoverPicker extends StatelessWidget {
  final String url;
  final File? file;
  final bool canUpload;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _CoverPicker({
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
    if (!hasCover) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canUpload)
            OutlinedButton.icon(
              key: const ValueKey('showcase-cover-pick'),
              onPressed: onPick,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.greyLight),
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s14)),
              ),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(l10n.showcaseCoverAdd),
            ),
          if (canUpload) const SizedBox(height: AppSizes.s8),
          Text(l10n.showcaseCoverHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.s14),
          child: AspectRatio(
            aspectRatio: 16 / 7,
            child: file != null
                ? Image.file(file!, fit: BoxFit.cover)
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const ColoredBox(color: AppColors.inputFill),
                    placeholder: (_, __) => const ColoredBox(color: AppColors.inputFill),
                  ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (canUpload)
              TextButton(
                key: const ValueKey('showcase-cover-pick'),
                onPressed: onPick,
                child: Text(l10n.showcaseCoverChange),
              ),
            TextButton(
              key: const ValueKey('showcase-cover-remove'),
              onPressed: onRemove,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text(l10n.showcaseCoverRemove),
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
      borderRadius: BorderRadius.circular(AppSizes.s12),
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
                    errorWidget: (_, __, ___) => const ColoredBox(color: AppColors.inputFill),
                    placeholder: (_, __) => const ColoredBox(color: AppColors.inputFill),
                  ),
          ),
          if (photo.caption.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s12, AppSizes.s6, AppSizes.s4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.transparent, AppColors.black.withValues(alpha: 0.6)],
                    ),
                  ),
                  child: Text(
                    photo.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10),
                  ),
                ),
              ),
            ),
          Positioned(
            top: AppSizes.s4,
            right: AppSizes.s4,
            child: _RemoveDot(key: ValueKey('showcase-remove-photo-${photo.id}'), onTap: onRemove),
          ),
        ],
      ),
    );
  }
}

/// Quadrado tracejado de adicionar fotos (último da grade).
class _AddPhotoTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddPhotoTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSizes.s12);
    return Material(
      color: AppColors.primarySoft,
      borderRadius: radius,
      child: InkWell(
        key: const ValueKey('showcase-add-photos'),
        borderRadius: radius,
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedBorderPainter(color: AppColors.primary, radius: AppSizes.s12),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primaryStrong, size: AppSizes.s28),
                const SizedBox(height: AppSizes.s4),
                Text(
                  l10n.showcaseAddPhotos,
                  style: AppTypography.label(color: AppColors.primaryStrong).copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
        Radius.circular(radius),
      ));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color;
}

/// "x" redondo e escuro sobre a foto.
class _RemoveDot extends StatelessWidget {
  final VoidCallback onTap;

  const _RemoveDot({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(AppSizes.s4),
          child: Icon(Icons.close_rounded, size: AppSizes.s16, color: AppColors.white),
        ),
      ),
    );
  }
}

/// Vídeo ou título na lista: cartão claro com o ícone num círculo colorido,
/// título, detalhe e o "x" para tirar.
class _ItemRow extends StatelessWidget {
  final Key removeKey;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final VoidCallback onRemove;

  const _ItemRow({
    super.key,
    required this.removeKey,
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
    final radius = BorderRadius.circular(AppSizes.fieldRadius);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s8),
      child: Material(
        color: AppColors.inputFill,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s10, AppSizes.s8, AppSizes.s4, AppSizes.s8),
            child: Row(
              children: [
                Container(
                  width: AppSizes.s36,
                  height: AppSizes.s36,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(icon, color: AppColors.white, size: AppSizes.s20),
                ),
                const SizedBox(width: AppSizes.s10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(color: AppColors.textPrimary),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: removeKey,
                  tooltip: l10n.showcaseRemove,
                  onPressed: onRemove,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão verde contornado de adicionar (o mesmo do "Adicionar opção" do evento).
class _AddButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _AddButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s14)),
      ),
      icon: const Icon(Icons.add_rounded),
      label: Text(label),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  final String text;

  const _EmptyLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s8),
      child: Text(text, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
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
