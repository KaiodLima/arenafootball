import 'dart:io';

import 'package:flutter/material.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';
import 'package:arena_soccer/features/album/presentation/bloc/manage_album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/sticker_card.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/utils/components/team_picker_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';
import 'package:arena_soccer/utils/components/circle_photo_picker.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';

/// Painel do admin "Álbum de figurinhas": a lista de eventos (ligar/desligar,
/// apagar, criar) e o editor do evento aberto (times e figurinhas).
class ManageAlbumPage extends StatefulWidget {
  /// Evento aberto direto no editor (vindo da capa do álbum); o voltar do
  /// editor sai da tela em vez de ir à lista.
  final AlbumEventDTO? initialEvent;

  const ManageAlbumPage({super.key, this.initialEvent});

  @override
  State<ManageAlbumPage> createState() => _ManageAlbumPageState();
}

class _ManageAlbumPageState extends State<ManageAlbumPage> {
  late final ManageAlbumCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<ManageAlbumCubit>(context)..watch();
    final initial = widget.initialEvent;
    if (initial != null) _cubit.edit(initial);
  }

  /// "Novo evento": folha de alerta do app com o nome e o tipo (por times ou
  /// por campeonato; no campeonato, a escolha dele vem em seguida).
  Future<void> _newEvent(AppLocalizations l10n) async {
    var typed = '';
    var kind = AlbumKind.teams;
    final confirmed = await showArenaConfirm(
      context,
      header: l10n.albumAdminNewEvent,
      title: l10n.albumAdminNewEvent,
      message: l10n.albumAdminNewEventMessage,
      icon: Icons.collections_bookmark_outlined,
      confirmLabel: l10n.albumAdminCreate,
      content: _NewEventFields(
        onTitle: (value) => typed = value,
        onKind: (value) => kind = value,
      ),
    );
    if (!confirmed || !mounted) return;
    var title = typed.trim();
    if (kind == AlbumKind.teams) {
      if (title.length < 3) {
        showSnackBar(context: context, message: l10n.albumAdminEventTitleShort, isSuccess: false);
        return;
      }
      await _cubit.saveEvent(AlbumEventDTO(title: title));
      return;
    }
    final championship = await _pickChampionship(context, l10n, _cubit.state.championships);
    if (championship == null || !mounted) return;
    if (title.length < 3) title = championship.title;
    await _cubit.saveEvent(AlbumEventDTO(
      title: title,
      kind: AlbumKind.championship,
      championshipDocId: championship.id,
      championshipTitle: championship.title,
      championshipLogo: championship.artLogoUrls.firstOrNull ?? '',
      pages: ChampionshipAlbumLayout.pageDefs(3, const [], defaultTitle: l10n.albumAdminPageDefault),
    ));
  }

  Future<void> _confirmDelete(AlbumEventDTO event, AppLocalizations l10n) async {
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.albumAdminDeleteTitle(event.title),
      message: l10n.albumAdminDeleteMessage,
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.deleteEvent(event);
  }

  String _notice(NoticeManageAlbumState state, AppLocalizations l10n) => switch (state.notice) {
        ManageAlbumNotice.saved => l10n.albumAdminSaved,
        ManageAlbumNotice.activated => l10n.albumAdminActivated,
        ManageAlbumNotice.testing => l10n.albumAdminTesting,
        ManageAlbumNotice.deactivated => l10n.albumAdminDeactivated,
        ManageAlbumNotice.deleted => l10n.albumAdminDeleted,
        ManageAlbumNotice.generated => l10n.albumAdminGenerated(state.count),
        ManageAlbumNotice.stickerSaved => l10n.albumAdminStickerSaved,
        ManageAlbumNotice.stickerDeleted => l10n.albumAdminStickerDeleted,
        ManageAlbumNotice.stickersDeleted => l10n.albumAdminStickersDeleted(state.count),
        ManageAlbumNotice.photosSynced => l10n.albumAdminPhotosSynced(state.count),
        ManageAlbumNotice.photosAdded => l10n.albumAdminPhotosAdded(state.count),
        ManageAlbumNotice.pagesSaved => l10n.albumAdminSaved,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<ManageAlbumCubit, ManageAlbumState>(
      listener: (context, state) {
        if (state is ErrorManageAlbumState) {
          showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
        }
        if (state is NoticeManageAlbumState) showSnackBar(context: context, message: _notice(state, l10n));
      },
      builder: (context, state) {
        final editing = state.editing;
        return PopScope(
          canPop: editing == null || widget.initialEvent != null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _cubit.edit(null);
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              surfaceTintColor: AppColors.transparent,
              titleSpacing: 0,
              title: Text(
                editing?.title ?? l10n.albumAdminTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
              ),
              bottom: state.busy
                  ? const PreferredSize(
                      preferredSize: Size.fromHeight(AppSizes.s2),
                      child: LinearProgressIndicator(minHeight: AppSizes.s2, color: AppColors.googleYellow),
                    )
                  : null,
            ),
            floatingActionButton: editing == null
                ? FloatingActionButton.extended(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                    onPressed: state.busy ? null : () => _newEvent(l10n),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.albumAdminNewEvent),
                  )
                : null,
            body: state.loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : editing != null
                    ? _EventEditor(state: state, cubit: _cubit)
                    : state.events.isEmpty
                        ? ArenaEmptyState(message: l10n.albumAdminEmpty, icon: Icons.collections_bookmark_outlined)
                        : ListView(
                            padding: EdgeInsets.fromLTRB(
                                AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s100)),
                            children: [
                              Text(l10n.albumAdminIntro, style: AppTypography.subtitle()),
                              const SizedBox(height: AppSizes.s12),
                              for (final event in state.events)
                                ArenaCard(
                                  margin: const EdgeInsets.only(bottom: AppSizes.s10),
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ListTile(
                                        onTap: () => _cubit.edit(event),
                                        title: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                event.title,
                                                style: AppTypography.label(color: AppColors.textPrimary),
                                              ),
                                            ),
                                            if (event.mode == AlbumEventMode.test) ...[
                                              const SizedBox(width: AppSizes.s8),
                                              const _TestTag(),
                                            ],
                                          ],
                                        ),
                                        subtitle: Text(
                                          event.isChampionship
                                              ? l10n.albumAdminChampionshipInfo(
                                                  event.championshipTitle, event.pages.length, event.total)
                                              : l10n.albumAdminEventInfo(event.teamIds.length),
                                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                                        ),
                                        trailing: IconButton(
                                          tooltip: l10n.commonDelete,
                                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                                          onPressed: state.busy ? null : () => _confirmDelete(event, l10n),
                                        ),
                                      ),
                                      // Desligado · Teste (só admin) · Para todos.
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s12),
                                        child: Wrap(
                                          spacing: AppSizes.s8,
                                          runSpacing: AppSizes.s8,
                                          children: [
                                            for (final mode in AlbumEventMode.values)
                                              ArenaChoiceChip(
                                                label: switch (mode) {
                                                  AlbumEventMode.off => l10n.albumAdminModeOff,
                                                  AlbumEventMode.test => l10n.albumAdminModeTest,
                                                  AlbumEventMode.all => l10n.albumAdminModeAll,
                                                },
                                                icon: switch (mode) {
                                                  AlbumEventMode.off => Icons.visibility_off_outlined,
                                                  AlbumEventMode.test => Icons.science_outlined,
                                                  AlbumEventMode.all => Icons.public_rounded,
                                                },
                                                selected: event.mode == mode,
                                                onTap: () {
                                                  if (!state.busy && event.mode != mode) _cubit.setMode(event, mode);
                                                },
                                              ),
                                          ],
                                        ),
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

/// Editor do evento: título, descrição, times (páginas) e as figurinhas de
/// cada time.
class _EventEditor extends StatefulWidget {
  final ManageAlbumState state;
  final ManageAlbumCubit cubit;

  const _EventEditor({required this.state, required this.cubit});

  @override
  State<_EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<_EventEditor> {
  late final _title = TextEditingController(text: widget.state.editing!.title);
  late final _description = TextEditingController(text: widget.state.editing!.description);

  /// Modo de seleção (segurar uma figurinha): ids marcadas para excluir.
  final Set<String> _selected = {};
  bool get _selecting => _selected.isNotEmpty;

  void _toggle(StickerDTO sticker) => setState(() {
        if (!_selected.remove(sticker.id)) _selected.add(sticker.id);
      });

  void _selectTeamStickers(AlbumTeamPage page, bool select) => setState(() {
        final ids = page.stickers.map((s) => s.id).where((id) => id.isNotEmpty);
        select ? _selected.addAll(ids) : _selected.removeAll(ids);
      });

  void _clearSelection() => setState(_selected.clear);

  /// Páginas do editor (no álbum por campeonato, as vazias também).
  List<AlbumTeamPage> get _pages => AlbumLayout.pages(_event, widget.state.stickers, includeEmpty: true);

  /// Exclui as marcadas (confirmando no modal padrão).
  Future<void> _deleteSelected(AppLocalizations l10n) async {
    final stickers = [
      for (final page in _pages)
        for (final s in page.stickers)
          if (_selected.contains(s.id)) s,
    ];
    if (stickers.isEmpty) return;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.albumAdminDeleteStickersTitle(stickers.length),
      message: l10n.albumAdminDeleteStickersMessage,
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (!confirmed || !mounted) return;
    _clearSelection();
    await widget.cubit.deleteStickers(stickers);
  }

  /// "Atualizar fotos dos atletas" (confirmando no modal padrão).
  Future<void> _syncPhotos(AppLocalizations l10n) async {
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.albumAdminSyncPhotos,
      message: l10n.albumAdminSyncPhotosMessage,
      confirmLabel: l10n.albumAdminSyncPhotos,
      icon: Icons.sync_rounded,
    );
    if (!confirmed || !mounted) return;
    await widget.cubit.syncAthletePhotos();
  }

  @override
  void didUpdateWidget(covariant _EventEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trocou de evento: a seleção não vale mais.
    if (oldWidget.state.editing?.id != widget.state.editing?.id) _selected.clear();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  AlbumEventDTO get _event => widget.state.editing!;

  void _saveTexts() {
    final title = _title.text.trim();
    if (title.length < 3) return;
    widget.cubit.saveEvent(_event.copyWith(title: title, description: _description.text.trim()));
  }

  /// Times do evento: um bloco por região (a atual primeiro), com
  /// "marcados/total" no cabeçalho; uma região só = sem cabeçalho.
  Widget _teamChoices(BuildContext context, ManageAlbumState state) {
    final l10n = AppLocalizations.of(context);
    final groups = groupTeamsByRegion(
      state.teams,
      firstRegion: BlocProvider.of<RegionCubit>(context).state.selectedRegion,
    );
    Widget chips(List<TeamDTO> teams) => Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            for (final team in teams)
              FilterChip(
                label: Text(team.name),
                selected: _event.teamIds.contains(team.id),
                onSelected: state.busy ? null : (_) => _toggleTeam(team.id, team.name),
              ),
          ],
        );
    if (groups.length < 2) return chips(groups.firstOrNull?.teams ?? const []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.s8, bottom: AppSizes.s6),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: AppColors.primaryDark, size: AppSizes.s16),
                const SizedBox(width: AppSizes.s6),
                Expanded(
                  child: Text(
                    group.region.isEmpty ? l10n.teamPickerOtherRegion : group.region,
                    style: AppTypography.label(color: AppColors.textPrimary),
                  ),
                ),
                Text(
                  '${group.teams.where((t) => _event.teamIds.contains(t.id)).length}/${group.teams.length}',
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
          chips(group.teams),
        ],
      ],
    );
  }

  /// Repetidas por pacotinho: abaixo do mínimo = desligada (0); ligar começa no mínimo.
  void _setTradeSize(int size) {
    final next = size < AlbumEventDTO.minTradeSize
        ? (size < _event.tradeSize ? 0 : AlbumEventDTO.minTradeSize)
        : size.clamp(AlbumEventDTO.minTradeSize, AlbumEventDTO.maxTradeSize);
    if (next != _event.tradeSize) widget.cubit.saveEvent(_event.copyWith(tradeSize: next));
  }

  /// Passo do −/+ dos preços: de 1 em 1 até 10, depois de 5 em 5.
  static int _costStep(int value, {required bool up}) => up ? (value < 10 ? 1 : 5) : (value <= 10 ? 1 : 5);

  /// Pontos de troca: preço da comum (a rara acompanha para nunca ficar abaixo).
  void _setStickerCost(int cost) {
    final next = cost.clamp(1, AlbumEventDTO.maxStickerCost);
    if (next == _event.stickerCost) return;
    widget.cubit.saveEvent(_event.copyWith(
      stickerCost: next,
      rareCost: _event.rareCost < next ? next : null,
    ));
  }

  void _setRareCost(int cost) {
    final next = cost.clamp(_event.stickerCost, AlbumEventDTO.maxRareCost);
    if (next != _event.rareCost) widget.cubit.saveEvent(_event.copyWith(rareCost: next));
  }

  void _toggleTeam(String teamId, String teamName) {
    final ids = [..._event.teamIds];
    final names = [..._event.teams];
    final index = ids.indexOf(teamId);
    if (index >= 0) {
      ids.removeAt(index);
      if (index < names.length) names.removeAt(index);
    } else {
      ids.add(teamId);
      names.add(teamName);
    }
    widget.cubit.saveEvent(_event.copyWith(teamIds: ids, teams: names));
  }

  /// Álbum por campeonato: −/+ das páginas e das vagas; reduzir sobre
  /// figurinhas só avisa qual página impede.
  Future<void> _setPages(AppLocalizations l10n, {required int count, required int perPage}) async {
    final blocking =
        await widget.cubit.setPages(count: count, perPage: perPage, defaultTitle: l10n.albumAdminPageDefault);
    if (blocking != null && mounted) {
      showSnackBar(context: context, message: l10n.albumAdminPagesBlocked(blocking.title), isSuccess: false);
    }
  }

  Future<void> _renamePage(AppLocalizations l10n, AlbumTeamPage page) async {
    var typed = page.team;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.albumAdminPageRename,
      icon: Icons.edit_outlined,
      confirmLabel: l10n.commonSave,
      content: ArenaDialogTextField(
        initialText: page.team,
        onChanged: (value) => typed = value,
        autofocus: true,
        labelText: l10n.albumAdminPageTitle,
      ),
    );
    final trimmed = typed.trim();
    final title = trimmed.length > 40 ? trimmed.substring(0, 40) : trimmed;
    if (!confirmed || !mounted || title.isEmpty || title == page.team) return;
    await widget.cubit.renamePage(page.teamId, title);
  }

  /// Pontos de troca: digitar o valor (além do −/+). Inválido = avisa e não
  /// grava; fora da faixa = ajusta ao limite.
  Future<void> _editNumber(
    AppLocalizations l10n, {
    required String title,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onSave,
  }) async {
    var typed = '$value';
    final confirmed = await showArenaConfirm(
      context,
      title: title,
      icon: Icons.edit_outlined,
      confirmLabel: l10n.commonSave,
      content: ArenaDialogTextField(
        initialText: '$value',
        onChanged: (text) => typed = text,
        autofocus: true,
        keyboardType: TextInputType.number,
        labelText: title,
        hintText: l10n.albumPointsEditHint(min, max),
      ),
    );
    if (!confirmed || !mounted) return;
    final number = int.tryParse(typed.trim());
    if (number == null) {
      showSnackBar(context: context, message: l10n.albumPointsEditInvalid(min, max), isSuccess: false);
      return;
    }
    final next = number.clamp(min, max);
    if (next != value) onSave(next);
  }

  Future<void> _addPhotos(AppLocalizations l10n, AlbumTeamPage page) async {
    final free = ChampionshipAlbumLayout.freeSlots(page.teamId, widget.state.stickers, _event.perPage);
    if (free == 0) return;
    final picked = await ImagePicker().pickMultiImage(imageQuality: 90, maxWidth: 1920);
    if (picked.isEmpty || !mounted) return;
    if (picked.length > free) {
      showSnackBar(context: context, message: l10n.albumAdminPhotosOverflow(free), isSuccess: false);
    }
    await widget.cubit.addPhotos(
      page.teamId,
      [for (final file in picked.take(free)) File(file.path)],
      defaultName: l10n.albumAdminSlotName,
    );
  }

  Future<void> _changeChampionship(AppLocalizations l10n) async {
    final championship = await _pickChampionship(
      context,
      l10n,
      widget.state.championships,
      selected: _event.championshipDocId,
    );
    if (championship == null || championship.id == _event.championshipDocId) return;
    await widget.cubit.saveEvent(_event.copyWith(
      championshipDocId: championship.id,
      championshipTitle: championship.title,
      championshipLogo: championship.artLogoUrls.firstOrNull ?? '',
    ));
  }

  Future<void> _editSticker(StickerDTO sticker) async {
    final result = await showModalBottomSheet<_StickerEdit>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _safeSheet(_StickerSheet(sticker: sticker)),
    );
    if (result == null) return;
    if (result.delete) {
      await widget.cubit.deleteSticker(sticker);
    } else {
      await widget.cubit.saveSticker(result.sticker, image: result.image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final pages = _pages;

    final list = ListView(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, _selecting ? AppSizes.s100 : AppSizes.s32),
      children: [
        FormSection(
          title: l10n.albumAdminEventData,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _title,
                maxLength: 40,
                decoration: arenaInputDecoration(label: l10n.albumAdminEventTitle, icon: Icons.title_rounded),
              ),
              TextField(
                controller: _description,
                maxLength: 200,
                minLines: 1,
                maxLines: 3,
                decoration: arenaInputDecoration(label: l10n.albumAdminEventDescription, icon: Icons.notes_rounded),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: state.busy ? null : _saveTexts,
                  icon: const Icon(Icons.save_outlined, size: AppSizes.s18),
                  label: Text(l10n.commonSave),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        // Troca de repetidas: quantas por pacotinho (0 = desligada) e trocas por dia.
        FormSection(
          title: l10n.albumTradeSettings,
          child: Column(
            children: [
              _TradeStepper(
                keyName: 'album-trade-size',
                title: l10n.albumTradeSize,
                hint: l10n.albumTradeSizeHint,
                value: _event.tradeOn ? '${_event.tradeSize}' : l10n.albumTradeOffValue,
                onLess: state.busy ? null : () => _setTradeSize(_event.tradeSize - 1),
                onMore: state.busy ? null : () => _setTradeSize(_event.tradeSize + 1),
              ),
              if (_event.tradeOn)
                _TradeStepper(
                  keyName: 'album-trades-day',
                  title: l10n.albumTradesPerDay,
                  hint: l10n.albumTradesPerDayHint,
                  value: '${_event.tradesPerDay}',
                  onLess: state.busy || _event.tradesPerDay <= 1
                      ? null
                      : () => widget.cubit.saveEvent(_event.copyWith(tradesPerDay: _event.tradesPerDay - 1)),
                  onMore: state.busy || _event.tradesPerDay >= AlbumEventDTO.maxTradesPerDay
                      ? null
                      : () => widget.cubit.saveEvent(_event.copyWith(tradesPerDay: _event.tradesPerDay + 1)),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        // Pontos de troca: quantos por pacotinho (0 = desligado) e o preço da comum e da rara.
        FormSection(
          title: l10n.albumPointsSettings,
          child: Column(
            children: [
              _TradeStepper(
                keyName: 'album-points-pack',
                title: l10n.albumPointsPerPack,
                hint: l10n.albumPointsPerPackHint,
                value: _event.pointsOn ? '${_event.pointsPerPack}' : l10n.albumTradeOffValue,
                onLess: state.busy || _event.pointsPerPack <= 0
                    ? null
                    : () => widget.cubit.saveEvent(_event.copyWith(pointsPerPack: _event.pointsPerPack - 1)),
                onMore: state.busy || _event.pointsPerPack >= AlbumEventDTO.maxPointsPerPack
                    ? null
                    : () => widget.cubit.saveEvent(_event.copyWith(pointsPerPack: _event.pointsPerPack + 1)),
                onEdit: state.busy
                    ? null
                    : () => _editNumber(
                          l10n,
                          title: l10n.albumPointsPerPack,
                          value: _event.pointsPerPack,
                          min: 0,
                          max: AlbumEventDTO.maxPointsPerPack,
                          onSave: (n) => widget.cubit.saveEvent(_event.copyWith(pointsPerPack: n)),
                        ),
              ),
              if (_event.pointsOn) ...[
                _TradeStepper(
                  keyName: 'album-points-cost',
                  title: l10n.albumPointsCost,
                  hint: l10n.albumPointsCostHint,
                  value: '${_event.stickerCost}',
                  onLess: state.busy || _event.stickerCost <= 1
                      ? null
                      : () => _setStickerCost(_event.stickerCost - _costStep(_event.stickerCost, up: false)),
                  onMore: state.busy || _event.stickerCost >= AlbumEventDTO.maxStickerCost
                      ? null
                      : () => _setStickerCost(_event.stickerCost + _costStep(_event.stickerCost, up: true)),
                  onEdit: state.busy
                      ? null
                      : () => _editNumber(
                            l10n,
                            title: l10n.albumPointsCost,
                            value: _event.stickerCost,
                            min: 1,
                            max: AlbumEventDTO.maxStickerCost,
                            onSave: _setStickerCost,
                          ),
                ),
                _TradeStepper(
                  keyName: 'album-points-rare',
                  title: l10n.albumPointsRareCost,
                  hint: l10n.albumPointsRareCostHint,
                  value: '${_event.rareCost}',
                  onLess: state.busy || _event.rareCost <= _event.stickerCost
                      ? null
                      : () => _setRareCost(_event.rareCost - _costStep(_event.rareCost, up: false)),
                  onMore: state.busy || _event.rareCost >= AlbumEventDTO.maxRareCost
                      ? null
                      : () => _setRareCost(_event.rareCost + _costStep(_event.rareCost, up: true)),
                  onEdit: state.busy
                      ? null
                      : () => _editNumber(
                            l10n,
                            title: l10n.albumPointsRareCost,
                            value: _event.rareCost,
                            min: _event.stickerCost,
                            max: AlbumEventDTO.maxRareCost,
                            onSave: _setRareCost,
                          ),
                ),
                // Vídeo premiado que dá pontos (0 = desligado neste álbum; liga/desliga geral em "Anúncios").
                _TradeStepper(
                  keyName: 'album-points-video',
                  title: l10n.albumPointsPerVideo,
                  hint: l10n.albumPointsPerVideoHint,
                  value: _event.pointsPerVideo > 0 ? '${_event.pointsPerVideo}' : l10n.albumTradeOffValue,
                  onLess: state.busy || _event.pointsPerVideo <= 0
                      ? null
                      : () => widget.cubit.saveEvent(_event.copyWith(pointsPerVideo: _event.pointsPerVideo - 1)),
                  onMore: state.busy || _event.pointsPerVideo >= AlbumEventDTO.maxPointsPerVideo
                      ? null
                      : () => widget.cubit.saveEvent(_event.copyWith(pointsPerVideo: _event.pointsPerVideo + 1)),
                  onEdit: state.busy
                      ? null
                      : () => _editNumber(
                            l10n,
                            title: l10n.albumPointsPerVideo,
                            value: _event.pointsPerVideo,
                            min: 0,
                            max: AlbumEventDTO.maxPointsPerVideo,
                            onSave: (n) => widget.cubit.saveEvent(_event.copyWith(pointsPerVideo: n)),
                          ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        if (_event.isChampionship) ...[
          FormSection(
            title: l10n.albumAdminChampionshipSetup,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChampionshipSelectTile(
                  label: l10n.albumAdminChampionship,
                  championship: state.championships.where((c) => c.id == _event.championshipDocId).firstOrNull,
                  noneLabel: _event.championshipTitle,
                  noneIcon: Icons.emoji_events_outlined,
                  onTap: state.busy ? () {} : () => _changeChampionship(l10n),
                ),
                const SizedBox(height: AppSizes.s8),
                _TradeStepper(
                  keyName: 'album-pages',
                  title: l10n.albumAdminPagesCount,
                  hint: l10n.albumAdminPagesCountHint,
                  value: '${_event.pages.length}',
                  onLess: state.busy || _event.pages.length <= 1
                      ? null
                      : () => _setPages(l10n, count: _event.pages.length - 1, perPage: _event.perPage),
                  onMore: state.busy || _event.pages.length >= AlbumEventDTO.maxPages
                      ? null
                      : () => _setPages(l10n, count: _event.pages.length + 1, perPage: _event.perPage),
                ),
                _TradeStepper(
                  keyName: 'album-per-page',
                  title: l10n.albumAdminPerPage,
                  hint: l10n.albumAdminPerPageHint,
                  value: '${_event.perPage}',
                  onLess: state.busy || _event.perPage <= 1
                      ? null
                      : () => _setPages(l10n, count: _event.pages.length, perPage: _event.perPage - 1),
                  onMore: state.busy || _event.perPage >= AlbumEventDTO.maxPerPage
                      ? null
                      : () => _setPages(l10n, count: _event.pages.length, perPage: _event.perPage + 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.s16),
          for (final page in pages)
            _ChampionshipPageStickers(
              page: page,
              event: _event,
              busy: state.busy,
              onRename: () => _renamePage(l10n, page),
              onAddPhotos: () => _addPhotos(l10n, page),
              onEdit: _editSticker,
              selected: _selected,
              selecting: _selecting,
              onToggle: _toggle,
              onTogglePage: (select) => _selectTeamStickers(page, select),
            ),
        ] else ...[
          FormSection(
            title: l10n.albumAdminTeams,
            child: _teamChoices(context, state),
          ),
          if (state.stickers.any((s) => s.kind == StickerKind.athlete))
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: state.busy ? null : () => _syncPhotos(l10n),
                icon: const Icon(Icons.sync_rounded, size: AppSizes.s18),
                label: Text(l10n.albumAdminSyncPhotos),
              ),
            ),
          const SizedBox(height: AppSizes.s16),
          for (final page in pages)
            _TeamStickers(
              page: page,
              state: state,
              cubit: widget.cubit,
              onEdit: _editSticker,
              selected: _selected,
              selecting: _selecting,
              onToggle: _toggle,
              onToggleTeam: (select) => _selectTeamStickers(page, select),
            ),
        ],
      ],
    );
    return Stack(
      children: [
        list,
        // Barra da seleção: quantas, cancelar e excluir.
        if (_selecting)
          Positioned(
            left: AppSizes.s12,
            right: AppSizes.s12,
            bottom: AppSizes.s12,
            child: SafeArea(
              child: Material(
                color: AppColors.primaryDark,
                elevation: 6,
                borderRadius: BorderRadius.circular(AppSizes.s16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s6, AppSizes.s6, AppSizes.s6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.albumAdminSelected(_selected.length),
                          style: AppTypography.label(color: AppColors.white),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearSelection,
                        style: TextButton.styleFrom(foregroundColor: AppColors.white),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: AppSizes.s4),
                      FilledButton.icon(
                        onPressed: state.busy ? null : () => _deleteSelected(l10n),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                        icon: const Icon(Icons.delete_outline_rounded, size: AppSizes.s18),
                        label: Text(l10n.commonDelete),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Figurinhas de um time no editor: gerar do elenco, acrescentar e editar.
class _TeamStickers extends StatelessWidget {
  final AlbumTeamPage page;
  final ManageAlbumState state;
  final ManageAlbumCubit cubit;
  final ValueChanged<StickerDTO> onEdit;

  /// Seleção para excluir várias: segurar entra no modo; nele, o toque marca.
  final Set<String> selected;
  final bool selecting;
  final ValueChanged<StickerDTO> onToggle;
  final ValueChanged<bool> onToggleTeam;

  const _TeamStickers({
    required this.page,
    required this.state,
    required this.cubit,
    required this.onEdit,
    required this.selected,
    required this.selecting,
    required this.onToggle,
    required this.onToggleTeam,
  });

  /// Cores e escudo do time (os times que o painel já carregou).
  StickerStyle get _style {
    final team = state.teams.where((t) => t.id == page.teamId).firstOrNull;
    return StickerStyle(
      accent: colorFromHex(team?.primaryColor ?? '') ?? AppColors.primary,
      secondary: colorFromHex(team?.secondaryColor ?? ''),
      crestUrl: team?.imageUrl ?? '',
    );
  }

  /// "Gerar do elenco": time com competições escolhe o elenco (geral ou de
  /// uma competição); sem competição, gera do geral direto.
  Future<void> _generate(BuildContext context) async {
    final championships = state.championshipsOf(page.teamId);
    if (championships.isEmpty) return cubit.generateFromSquad(page.teamId);
    final eventTitle = foldForSearch(state.editing?.title ?? '');
    final initial = championships.where((c) => foldForSearch(c.title) == eventTitle).firstOrNull;
    final choice = await showModalBottomSheet<_SquadChoice>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
      ),
      builder: (_) => _SquadSheet(team: page.team, championships: championships, initial: initial?.championshipId),
    );
    if (choice != null) await cubit.generateFromSquad(page.teamId, championshipId: choice.championshipId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormSection(
      title: l10n.albumAdminTeamStickers(page.team, page.stickers.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSizes.s8,
            children: [
              OutlinedButton.icon(
                onPressed: state.busy ? null : () => _generate(context),
                icon: const Icon(Icons.groups_rounded, size: AppSizes.s18),
                label: Text(l10n.albumAdminGenerate),
              ),
              TextButton.icon(
                onPressed: state.busy
                    ? null
                    : () => onEdit(StickerDTO(teamId: page.teamId, team: page.team, order: page.stickers.length + 1)),
                icon: const Icon(Icons.add_rounded, size: AppSizes.s18),
                label: Text(l10n.albumAdminAddSticker),
              ),
              // No modo de seleção: marcar/desmarcar todas do time.
              if (selecting && page.stickers.isNotEmpty)
                TextButton.icon(
                  onPressed: () =>
                      onToggleTeam(!(page.stickers.isNotEmpty && page.stickers.every((s) => selected.contains(s.id)))),
                  icon: Icon(
                    page.stickers.isNotEmpty && page.stickers.every((s) => selected.contains(s.id))
                        ? Icons.deselect_rounded
                        : Icons.select_all_rounded,
                    size: AppSizes.s18,
                  ),
                  label: Text(page.stickers.isNotEmpty && page.stickers.every((s) => selected.contains(s.id))
                      ? l10n.albumAdminUnselectAll
                      : l10n.albumAdminSelectAll),
                ),
            ],
          ),
          if (page.stickers.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSizes.s8,
              crossAxisSpacing: AppSizes.s8,
              childAspectRatio: 3 / 4,
              children: [
                for (final sticker in page.stickers)
                  _SelectableSticker(
                    key: ValueKey('album-sticker-${sticker.id}'),
                    selected: selected.contains(sticker.id),
                    // Fora do modo: toque edita, segurar entra no modo; no modo, o toque marca.
                    onTap: () => selecting ? onToggle(sticker) : onEdit(sticker),
                    onLongPress: sticker.id.isEmpty ? null : () => onToggle(sticker),
                    child: StickerCard(sticker: sticker, style: _style),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Resultado da folha da figurinha: gravar (com a foto nova, se houver) ou apagar.
class _StickerEdit {
  final StickerDTO sticker;
  final File? image;
  final bool delete;

  const _StickerEdit(this.sticker, {this.image, this.delete = false});
}

class _StickerSheet extends StatefulWidget {
  final StickerDTO sticker;

  const _StickerSheet({required this.sticker});

  @override
  State<_StickerSheet> createState() => _StickerSheetState();
}

class _StickerSheetState extends State<_StickerSheet> {
  late final _name = TextEditingController(text: widget.sticker.name);
  late final _caption = TextEditingController(text: widget.sticker.caption);

  /// Álbum por campeonato: figurinha de página livre (legenda e foto obrigatória).
  bool get _free => widget.sticker.pageId.isNotEmpty;
  late final _order = TextEditingController(text: '${widget.sticker.order}');
  late bool _rare = widget.sticker.rare;
  File? _image;
  bool _removed = false;

  @override
  void dispose() {
    _name.dispose();
    _caption.dispose();
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNew = widget.sticker.id.isEmpty;
    final hasPhoto = _image != null || (!_removed && widget.sticker.imageUrl.isNotEmpty);
    final valid = _name.text.trim().isNotEmpty && (!_free || hasPhoto);

    return Padding(
      padding:
          EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isNew ? l10n.albumAdminAddSticker : l10n.albumAdminEditSticker(widget.sticker.number),
              style: AppTypography.title().copyWith(fontSize: AppSizes.s18),
            ),
            const SizedBox(height: AppSizes.s16),
            Center(
              child: CirclePhotoPicker(
                file: _image,
                currentUrl: _removed ? '' : widget.sticker.imageUrl,
                addLabel: l10n.albumAdminPhoto,
                emptyIcon: Icons.person_outline_rounded,
                size: AppSizes.s100,
                onPicked: (file) => setState(() => _image = file),
                onRemove: () => setState(() {
                  _image = null;
                  _removed = true;
                }),
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            TextField(
              controller: _name,
              maxLength: 30,
              onChanged: (_) => setState(() {}),
              decoration: arenaInputDecoration(label: l10n.albumAdminStickerName, icon: Icons.badge_outlined),
            ),
            if (_free)
              TextField(
                controller: _caption,
                maxLength: StickerDTO.maxCaption,
                decoration: arenaInputDecoration(label: l10n.albumAdminStickerCaption, icon: Icons.short_text_rounded),
              ),
            if (_free && !hasPhoto)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                child: Text(l10n.albumAdminPhotoRequired, style: AppTypography.subtitle()),
              ),
            TextField(
              controller: _order,
              keyboardType: TextInputType.number,
              decoration: arenaInputDecoration(label: l10n.albumAdminStickerOrder, icon: Icons.format_list_numbered),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _rare,
              onChanged: (value) => setState(() => _rare = value),
              secondary: const Icon(Icons.auto_awesome_rounded, color: AppColors.gold),
              title: Text(l10n.albumAdminStickerRare, style: AppTypography.label(color: AppColors.textPrimary)),
              subtitle: Text(l10n.albumAdminStickerRareHint, style: AppTypography.subtitle()),
            ),
            const SizedBox(height: AppSizes.s20),
            ArenaButton.primary(
              title: l10n.commonSave,
              function: valid
                  ? () => Navigator.pop(
                        context,
                        _StickerEdit(
                          widget.sticker.copyWith(
                            name: _name.text.trim(),
                            order: int.tryParse(_order.text.trim()) ?? widget.sticker.order,
                            rare: _rare,
                            caption: _free ? _caption.text.trim() : null,
                            imageUrl: _removed && _image == null ? '' : null,
                          ),
                          image: _image,
                        ),
                      )
                  : null,
            ),
            if (!isNew)
              TextButton(
                onPressed: () => Navigator.pop(context, _StickerEdit(widget.sticker, delete: true)),
                child: Text(l10n.commonDelete, style: AppTypography.label(color: AppColors.danger)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta "TESTE" do evento que só o admin vê.
class _TestTag extends StatelessWidget {
  const _TestTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
      decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(AppSizes.s6)),
      child: Text(
        AppLocalizations.of(context).albumAdminTestTag,
        style:
            AppTypography.label(color: AppColors.black).copyWith(fontSize: AppSizes.s10, fontWeight: FontWeight.w900),
      ),
    );
  }
}

/// Elenco escolhido para gerar (nulo = elenco geral).
class _SquadChoice {
  final int? championshipId;

  const _SquadChoice(this.championshipId);
}

/// Folha "Gerar figurinhas do {time}": elenco geral ou o de uma competição.
class _SquadSheet extends StatefulWidget {
  final String team;
  final List<ChampionshipDTO> championships;
  final int? initial;

  const _SquadSheet({required this.team, required this.championships, required this.initial});

  @override
  State<_SquadSheet> createState() => _SquadSheetState();
}

class _SquadSheetState extends State<_SquadSheet> {
  late int? _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s20, AppSizes.s20, AppSizes.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.albumAdminGenerateTitle(widget.team),
                style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
            const SizedBox(height: AppSizes.s4),
            Text(l10n.albumAdminGenerateWhich, style: AppTypography.subtitle()),
            const SizedBox(height: AppSizes.s16),
            ChampionshipSelectTile(
              label: l10n.matchesChampionshipFilter,
              championship: widget.championships.where((c) => c.championshipId == _selected).firstOrNull,
              noneLabel: l10n.albumAdminGenerateAll,
              noneIcon: Icons.groups_rounded,
              onTap: () async {
                final picked = await showChampionshipPickerSheet(
                  context,
                  championships: widget.championships,
                  selectedId: _selected,
                  noneLabel: l10n.albumAdminGenerateAll,
                  noneIcon: Icons.groups_rounded,
                );
                if (picked != null) setState(() => _selected = picked.id);
              },
            ),
            const SizedBox(height: AppSizes.s20),
            ArenaButton.primary(
              title: l10n.albumAdminGenerateConfirm,
              function: () => Navigator.pop(context, _SquadChoice(_selected)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figurinha do editor com a seleção: véu na cor da marca e selo ✓ quando
/// marcada (por cima do card, sem mexer nele).
class _SelectableSticker extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  const _SelectableSticker({
    super.key,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: child),
          if (selected) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(AppSizes.s8),
                border: Border.all(color: AppColors.primary, width: AppSizes.s2),
              ),
            ),
            const Positioned(
              top: AppSizes.s4,
              right: AppSizes.s4,
              child: CircleAvatar(
                radius: AppSizes.s12,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.check_rounded, size: AppSizes.s16, color: AppColors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Folha acima da barra de navegação do sistema (Android de ponta a ponta).
Widget _safeSheet(Widget child) => SafeArea(top: false, child: child);

/// Linha −/+ da troca de repetidas e dos pontos de troca. Com [onEdit], o
/// número vira um botão que abre o campo para digitar o valor.
class _TradeStepper extends StatelessWidget {
  final String keyName;
  final String title;
  final String hint;
  final String value;
  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final VoidCallback? onEdit;

  const _TradeStepper({
    required this.keyName,
    required this.title,
    required this.hint,
    required this.value,
    required this.onLess,
    required this.onMore,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final number = Text(
      value,
      key: onEdit == null ? ValueKey('$keyName-value') : null,
      textAlign: TextAlign.center,
      style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
                const SizedBox(height: AppSizes.s2),
                Text(hint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
          IconButton(key: ValueKey('$keyName-less'), icon: const Icon(Icons.remove_rounded), onPressed: onLess),
          SizedBox(
            width: AppSizes.s80,
            child: onEdit == null
                ? number
                : Material(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSizes.s8),
                    child: InkWell(
                      key: ValueKey('$keyName-value'),
                      borderRadius: BorderRadius.circular(AppSizes.s8),
                      onTap: onEdit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSizes.s6, horizontal: AppSizes.s4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(child: number),
                            const SizedBox(width: AppSizes.s4),
                            const Icon(Icons.edit_rounded, size: AppSizes.s12, color: AppColors.primaryDark),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
          IconButton(key: ValueKey('$keyName-more'), icon: const Icon(Icons.add_rounded), onPressed: onMore),
        ],
      ),
    );
  }
}

/// Campos do "Novo evento": nome e o tipo do álbum (por times · por campeonato).
class _NewEventFields extends StatefulWidget {
  final ValueChanged<String> onTitle;
  final ValueChanged<AlbumKind> onKind;

  const _NewEventFields({required this.onTitle, required this.onKind});

  @override
  State<_NewEventFields> createState() => _NewEventFieldsState();
}

class _NewEventFieldsState extends State<_NewEventFields> {
  AlbumKind _kind = AlbumKind.teams;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            for (final kind in AlbumKind.values)
              ArenaChoiceChip(
                key: ValueKey('album-kind-${kind.name}'),
                label: kind == AlbumKind.teams ? l10n.albumAdminKindTeams : l10n.albumAdminKindChampionship,
                icon: kind == AlbumKind.teams ? Icons.groups_rounded : Icons.emoji_events_outlined,
                selected: _kind == kind,
                onTap: () {
                  setState(() => _kind = kind);
                  widget.onKind(kind);
                },
              ),
          ],
        ),
        const SizedBox(height: AppSizes.s8),
        Text(
          _kind == AlbumKind.teams ? l10n.albumAdminKindTeamsHint : l10n.albumAdminKindChampionshipHint,
          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
        ),
        const SizedBox(height: AppSizes.s12),
        ArenaDialogTextField(
          onChanged: widget.onTitle,
          autofocus: true,
          labelText: l10n.albumAdminEventTitle,
          hintText:
              _kind == AlbumKind.teams ? l10n.albumAdminEventTitleHint : l10n.albumAdminEventTitleChampionshipHint,
        ),
      ],
    );
  }
}

/// Escolha do campeonato da temporada (álbum por campeonato).
Future<ChampionshipDTO?> _pickChampionship(
  BuildContext context,
  AppLocalizations l10n,
  List<ChampionshipDTO> championships, {
  String selected = '',
}) async {
  if (championships.isEmpty) {
    showSnackBar(context: context, message: l10n.albumAdminNoChampionships, isSuccess: false);
    return null;
  }
  final current = championships.where((c) => c.id == selected).firstOrNull;
  final picked = await showChampionshipPickerSheet(
    context,
    championships: championships,
    selectedId: current?.championshipId,
    showNone: false,
  );
  if (picked == null || picked.id == null) return null;
  return championships.where((c) => c.championshipId == picked.id).firstOrNull;
}

/// Uma página do álbum por campeonato no editor: título (toque renomeia), as
/// figurinhas e as vagas livres ("+"), e "Adicionar várias fotos".
class _ChampionshipPageStickers extends StatelessWidget {
  final AlbumTeamPage page;
  final AlbumEventDTO event;
  final bool busy;
  final VoidCallback onRename;
  final VoidCallback onAddPhotos;
  final ValueChanged<StickerDTO> onEdit;
  final Set<String> selected;
  final bool selecting;
  final ValueChanged<StickerDTO> onToggle;
  final ValueChanged<bool> onTogglePage;

  const _ChampionshipPageStickers({
    required this.page,
    required this.event,
    required this.busy,
    required this.onRename,
    required this.onAddPhotos,
    required this.onEdit,
    required this.selected,
    required this.selecting,
    required this.onToggle,
    required this.onTogglePage,
  });

  StickerStyle get _style => StickerStyle(
        accent: AppColors.primary,
        secondary: AppColors.primaryDark,
        crestUrl: event.championshipLogo,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final free = (event.perPage - page.stickers.length).clamp(0, event.perPage);
    final allSelected = page.stickers.isNotEmpty && page.stickers.every((s) => selected.contains(s.id));
    final nextOrder = page.stickers.fold(0, (max, s) => s.order > max ? s.order : max) + 1;
    return FormSection(
      title: l10n.albumAdminPageStickers(page.team, page.stickers.length, event.perPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSizes.s8,
            children: [
              TextButton.icon(
                key: ValueKey('album-page-rename-${page.teamId}'),
                onPressed: busy ? null : onRename,
                icon: const Icon(Icons.edit_outlined, size: AppSizes.s18),
                label: Text(l10n.albumAdminPageRename),
              ),
              OutlinedButton.icon(
                key: ValueKey('album-page-photos-${page.teamId}'),
                onPressed: busy || free == 0 ? null : onAddPhotos,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: AppSizes.s18),
                label: Text(l10n.albumAdminAddPhotos),
              ),
              if (selecting && page.stickers.isNotEmpty)
                TextButton.icon(
                  onPressed: () => onTogglePage(!allSelected),
                  icon: Icon(allSelected ? Icons.deselect_rounded : Icons.select_all_rounded, size: AppSizes.s18),
                  label: Text(allSelected ? l10n.albumAdminUnselectAll : l10n.albumAdminSelectAll),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSizes.s8,
            crossAxisSpacing: AppSizes.s8,
            childAspectRatio: 3 / 4,
            children: [
              for (final sticker in page.stickers)
                _SelectableSticker(
                  key: ValueKey('album-sticker-${sticker.id}'),
                  selected: selected.contains(sticker.id),
                  onTap: () => selecting ? onToggle(sticker) : onEdit(sticker),
                  onLongPress: sticker.id.isEmpty ? null : () => onToggle(sticker),
                  child: StickerCard(sticker: sticker, style: _style),
                ),
              for (var i = 0; i < free; i++)
                _EmptySlotButton(
                  key: ValueKey('album-slot-${page.teamId}-$i'),
                  number: page.stickers.length + i + 1,
                  onTap: busy || selecting
                      ? null
                      : () => onEdit(StickerDTO(
                            pageId: page.teamId,
                            name: l10n.albumAdminSlotName(page.stickers.length + 1),
                            order: nextOrder,
                          )),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vaga livre da página no editor: "+" com o número da vaga.
class _EmptySlotButton extends StatelessWidget {
  final int number;
  final VoidCallback? onTap;

  const _EmptySlotButton({super.key, required this.number, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greyLight.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppSizes.s8),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s8),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_outlined, color: AppColors.textSecondary),
            const SizedBox(height: AppSizes.s4),
            Text('$number', style: AppTypography.label(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
