import 'package:flutter/material.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_duration_picker.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_picker.dart';
import 'package:arena_soccer/features/matches/domain/match_form_hints.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/date_time_chips.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchup_picker.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_select_tile.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_choice_chip.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/team_picker_sheet.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';

/// Cadastro de partida (admin): região, confronto com escudos (⇄ inverte o
/// mando), data e hora por atalhos ou seletores nativos, local sugerido pelos
/// já usados, aviso de conflito e prévia do card. Placar começa 0 x 0 e a
/// votação fechada. Depois de cadastrar, data/hora/local ficam para a
/// próxima partida da rodada.
class MatchFormPage extends StatefulWidget {
  /// Organizador: cadastro só nesta competição (região e competição fixas).
  final ChampionshipDTO? organizerChampionship;

  const MatchFormPage({super.key, this.organizerChampionship});

  @override
  State<MatchFormPage> createState() => _MatchFormPageState();
}

class _MatchFormPageState extends State<MatchFormPage> {
  late final MatchFormCubit _cubit;
  final _venueController = TextEditingController();
  final _venueFocus = FocusNode();

  /// Erros só aparecem depois da primeira tentativa de cadastrar.
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<MatchFormCubit>(context);
    final championship = widget.organizerChampionship;
    if (championship != null) {
      _cubit.loadForChampionship(championship);
    } else {
      _cubit.load(initialRegion: BlocProvider.of<RegionCubit>(context).state.selectedRegion);
    }
  }

  @override
  void dispose() {
    _venueController.dispose();
    _venueFocus.dispose();
    super.dispose();
  }

  /// Fase da partida: grupos do campeonato ou mata-mata.
  Future<void> _pickRound(MatchFormData form) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showMatchRoundPicker(context, groups: form.groups, selected: form.round);
    if (picked != null) _cubit.selectRound(picked.round);
  }

  /// Lista de campeonatos com busca (como a de times) e o amistoso.
  Future<void> _pickChampionship(MatchFormData form) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showChampionshipPickerSheet(
      context,
      championships: form.championships,
      selectedId: form.championshipId,
    );
    if (picked != null) _cubit.selectChampionship(picked.id);
  }

  Future<void> _pickTeam(MatchFormData form, {required bool home}) async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final picked = await showTeamPickerSheet(
      context,
      title: home ? l10n.goalHome : l10n.goalAway,
      teams: form.teams,
      selected: home ? form.homeTeam : form.awayTeam,
      firstRegion: form.matchRegion,
    );
    if (picked == null) return;
    home ? _cubit.selectHomeTeam(picked.name) : _cubit.selectAwayTeam(picked.name);
  }

  Future<void> _submit(MatchFormData form) async {
    if (!form.canSubmit) {
      FocusScope.of(context).unfocus();
      setState(() => _showErrors = true);
      return;
    }
    FocusScope.of(context).unfocus();
    // Mesmo confronto já cadastrado no dia: confirma antes (evita duplicata).
    final duplicate = form.duplicate;
    if (duplicate != null) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showArenaConfirm(
        context,
        title: l10n.matchFormDuplicateTitle,
        message: l10n.matchFormDuplicateMessage(duplicate.homeTeam, duplicate.awayTeam, duplicate.date, duplicate.time),
        confirmLabel: l10n.matchFormDuplicateConfirm,
        icon: Icons.copy_all_rounded,
        tone: ArenaAlertTone.warning,
      );
      if (!confirmed || !mounted) return;
    }
    final championship = widget.organizerChampionship;
    if (championship != null) {
      // Organizador: os dois times precisam estar inscritos com o id (a
      // regra confere os `ids_times`) e o índice da competição tem de existir.
      final l10n = AppLocalizations.of(context);
      final notEnrolled = [form.homeTeam, form.awayTeam]
          .where((name) => !championship.teamIds.contains(form.teamIdOf(name)) || form.teamIdOf(name).isEmpty)
          .whereType<String>()
          .toList();
      if (notEnrolled.isNotEmpty) {
        showSnackBar(
            context: context, message: l10n.organizerMatchTeamNotEnrolled(notEnrolled.first), isSuccess: false);
        return;
      }
      final indexed = await BlocProvider.of<OrganizerModeCubit>(context).ensureIndexFor(championship.championshipId);
      AppLogger.d('organizer index c${championship.championshipId}: $indexed', name: 'MatchFormPage');
      if (!mounted) return;
    }
    await _cubit.submit();
  }

  String? _teamsError(MatchFormData form, AppLocalizations l10n) {
    if (form.sameTeam) return l10n.goalSameTeam;
    if (_showErrors && form.missing == MatchFormMissing.teams) return l10n.matchFormMissingTeams;
    return null;
  }

  String? _whenError(MatchFormData form, AppLocalizations l10n) {
    if (!_showErrors) return null;
    return switch (form.missing) {
      MatchFormMissing.time => l10n.matchFormMissingTime,
      _ => null,
    };
  }

  String _conflictText(MatchConflict conflict, AppLocalizations l10n) => switch (conflict.type) {
        MatchConflictType.teamSameDay => l10n.matchFormConflictTeam(conflict.subject, conflict.times.join(', ')),
        MatchConflictType.venueTaken => l10n.matchFormConflictVenue(conflict.subject, conflict.times.first),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<MatchFormCubit, MatchFormState>(
      listener: (context, state) {
        if (state is SuccessMatchFormState) {
          setState(() => _showErrors = false);
          showSnackBar(context: context, message: state.offline ? l10n.matchFormSavedOffline : l10n.matchFormSaved);
        }
        if (state is ErrorMatchFormState) {
          final denied = widget.organizerChampionship != null && state.errorCode == 'permission-denied';
          showSnackBar(
            context: context,
            message: denied ? l10n.organizerPermissionDenied : state.errorMessage,
            isSuccess: false,
          );
        }
      },
      builder: (context, state) {
        final form = state.form;
        final conflicts = form.conflicts;
        final whenError = _whenError(form, l10n);
        final organizer = widget.organizerChampionship != null;
        final palette = ArenaPalette.of(context);
        // Organizador sem 2 times inscritos (depois de carregar os times).
        final needsTeams =
            organizer && form.teams.length < 2 && (form.regionTeams.isNotEmpty || form.seasonTeams.isNotEmpty);

        final page = Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: organizer ? ArenaPalette.blue.primaryDark : palette.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.maybePop(context)),
            titleSpacing: 0,
            title: Text(
              organizer ? l10n.organizerNewMatch : l10n.matchesFormTitle,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
          ),
          bottomNavigationBar: ArenaSubmitBar(
            title: l10n.matchFormSubmit,
            loading: state is SubmittingMatchFormState,
            onPressed: () => _submit(form),
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
            children: [
              // Filtro: de onde vêm os campeonatos e os times oferecidos (não
              // é a região da partida, que aparece no cartão abaixo do confronto).
              // O organizador não troca: a competição dele já define tudo.
              if (!organizer) ...[
                RegionSelectTile(
                  // Amistoso: a região escolhida é a do local do jogo.
                  label: form.championshipId == null ? l10n.matchVenueRegion : l10n.matchFormRegionFilter,
                  region: form.selectedRegion ?? '',
                  regions: form.regions,
                  recent: BlocProvider.of<RegionCubit>(context).state.recentRegions,
                  onChanged: _cubit.selectRegion,
                ),
                const SizedBox(height: AppSizes.s6),
                Text(form.championshipId == null ? l10n.matchVenueRegionHint : l10n.matchFormRegionFilterHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                const SizedBox(height: AppSizes.s20),
              ],
              // Campeonato da partida (sempre à vista), ou amistoso.
              _Label(l10n.matchFormChampionship),
              IgnorePointer(
                ignoring: organizer,
                child: ChampionshipSelectTile(
                  label: l10n.matchFormPickChampionship,
                  championship: form.championships.where((c) => c.championshipId == form.championshipId).firstOrNull,
                  onTap: () => _pickChampionship(form),
                ),
              ),
              if (needsTeams) ...[
                const SizedBox(height: AppSizes.s6),
                Text(
                  l10n.organizerMatchNeedsTeams,
                  style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s12),
                ),
              ],
              if (form.championships.isEmpty) ...[
                const SizedBox(height: AppSizes.s6),
                Text(
                  l10n.matchFormNoChampionshipHint,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
              const SizedBox(height: AppSizes.s20),
              _Label(l10n.matchFormMatchup),
              MatchupPicker(
                homeTeam: form.homeTeam,
                awayTeam: form.awayTeam,
                homeCrest: form.crestOf(form.homeTeam),
                awayCrest: form.crestOf(form.awayTeam),
                onPickHome: () => _pickTeam(form, home: true),
                onPickAway: () => _pickTeam(form, home: false),
                onSwap: _cubit.swapTeams,
                errorText: _teamsError(form, l10n),
              ),
              const SizedBox(height: AppSizes.s12),
              _AppearsIn(form: form),
              // Fase: grupo (conta na tabela dele) ou mata-mata (selo da fase).
              if (form.showsRound) ...[
                const SizedBox(height: AppSizes.s20),
                _Label(l10n.matchRoundTitle),
                MatchRoundTile(round: form.round, onTap: () => _pickRound(form)),
                if (form.roundMismatch) ...[
                  const SizedBox(height: AppSizes.s6),
                  Text(
                    l10n.matchRoundMismatch(groupLabel(l10n, form.round!.groupName)),
                    style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s12),
                  ),
                ] else if (!form.roundManual && form.round != null) ...[
                  const SizedBox(height: AppSizes.s6),
                  Text(l10n.matchRoundSuggested, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
                // Rodada da competição (base das rodadas do Arena Fantasy).
                const SizedBox(height: AppSizes.s12),
                MatchdayStepper(value: form.matchday, onChanged: _cubit.selectMatchday),
                if (!form.matchdayManual && form.matchday != null) ...[
                  const SizedBox(height: AppSizes.s6),
                  Text(l10n.matchdaySuggested, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ],
              const SizedBox(height: AppSizes.s20),
              _Label(l10n.matchFormWhen),
              MatchDateField(
                selected: form.date,
                onSelected: _cubit.selectDate,
                allowUndefined: true,
                marks: MatchDatePicker.marks(
                  form.existing,
                  today: MatchTime.today(DateTime.now()),
                  home: form.homeTeam == null ? null : (id: form.teamIdOf(form.homeTeam), name: form.homeTeam!),
                  away: form.awayTeam == null ? null : (id: form.teamIdOf(form.awayTeam), name: form.awayTeam!),
                ),
              ),
              const SizedBox(height: AppSizes.s10),
              MatchTimeChips(
                frequent: form.frequentTimes,
                selected: form.time,
                onSelected: _cubit.selectTime,
                undefinedLabel: form.date.isEmpty ? l10n.matchDateUndefined : null,
              ),
              const SizedBox(height: AppSizes.s16),
              _Label(l10n.matchFormDuration),
              MatchDurationPicker(value: form.durationMinutes, onChanged: _cubit.selectDuration),
              if (whenError != null) ...[
                const SizedBox(height: AppSizes.s8),
                Text(whenError, style: AppTypography.label(color: AppColors.danger).copyWith(fontSize: AppSizes.s12)),
              ],
              const SizedBox(height: AppSizes.s20),
              _Label(l10n.matchFormWhere),
              _VenuePicker(
                venues: form.frequentVenues,
                selected: form.venue,
                custom: form.customVenue,
                controller: _venueController,
                focusNode: _venueFocus,
                onSelected: _cubit.selectVenue,
                onNew: () {
                  _venueController.clear();
                  _cubit.startCustomVenue();
                  // O campo só aparece no próximo frame.
                  WidgetsBinding.instance.addPostFrameCallback((_) => _venueFocus.requestFocus());
                },
                onChanged: _cubit.changeVenue,
              ),
              for (final conflict in conflicts) ...[
                const SizedBox(height: AppSizes.s10),
                _ConflictBanner(text: _conflictText(conflict, l10n)),
              ],
              // Início automático (admin e organizador): padrão pela configuração geral.
              const SizedBox(height: AppSizes.s20),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.s14),
                  border: Border.all(color: AppColors.greyLight),
                ),
                child: SwitchListTile(
                  key: const ValueKey('match-form-auto-start'),
                  value: !form.manualStart,
                  onChanged: _cubit.setAutoStart,
                  activeThumbColor: AppColors.primary,
                  secondary: Icon(
                    form.manualStart ? Icons.back_hand_outlined : Icons.timer_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(l10n.matchAutoStart, style: AppTypography.label(color: AppColors.textPrimary)),
                  subtitle: Text(
                    form.manualStart ? l10n.matchAutoStartOffHint : l10n.matchAutoStartOnHint,
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                  ),
                ),
              ),
              // Partida de teste: só no cadastro do admin (o organizador não tem).
              if (!organizer) ...[
                const SizedBox(height: AppSizes.s20),
                Container(
                  decoration: BoxDecoration(
                    color: form.isTest ? AppColors.warning.withValues(alpha: 0.12) : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.s14),
                    border: Border.all(color: form.isTest ? AppColors.warning : AppColors.greyLight),
                  ),
                  child: SwitchListTile(
                    key: const ValueKey('match-form-test'),
                    value: form.isTest,
                    onChanged: _cubit.setTest,
                    secondary: const Icon(Icons.science_outlined, color: AppColors.warning),
                    title: Text(l10n.matchFormTest, style: AppTypography.label(color: AppColors.textPrimary)),
                    subtitle:
                        Text(l10n.matchFormTestHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ),
                ),
              ],
              if (form.homeTeam != null && form.awayTeam != null && !form.sameTeam) ...[
                const SizedBox(height: AppSizes.s24),
                _Label(l10n.matchFormPreview, trailing: form.date.isEmpty ? l10n.matchDateUndefinedLong : form.date),
                MatchCard(
                  match: form.toMatch(),
                  isAdmin: false,
                  showVoting: false,
                  homeCrest: form.crestOf(form.homeTeam),
                  awayCrest: form.crestOf(form.awayTeam),
                  homeColor: colorFromHex(form.colorOf(form.homeTeam)),
                  awayColor: colorFromHex(form.colorOf(form.awayTeam)),
                  onVotingTap: () {},
                  onToggleVoting: () {},
                  onEditScore: () {},
                  onDelete: () {},
                ),
              ],
            ],
          ),
        );
        return organizer ? Theme(data: ArenaPalette.organizerTheme(Theme.of(context)), child: page) : page;
      },
    );
  }
}

/// "Aparece em Colônia e Floresta": onde a partida (e os cards dela no
/// feed) vai aparecer, com o motivo (sede do campeonato e/ou times).
class _AppearsIn extends StatelessWidget {
  final MatchFormData form;

  const _AppearsIn({required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regions = form.appearsIn;
    if (regions.isEmpty) return const SizedBox.shrink();
    final names = regions.length == 1
        ? regions.first
        : '${regions.sublist(0, regions.length - 1).join(', ')} ${l10n.matchFormAnd} ${regions.last}';
    final hasTeams = form.regionOfTeam(form.homeTeam).isNotEmpty || form.regionOfTeam(form.awayTeam).isNotEmpty;
    final championship = form.selectedChampionship?.title.trim() ?? '';
    final reason = form.hostRegion.isNotEmpty && championship.isNotEmpty
        ? (hasTeams ? l10n.matchFormAppearsHostTeams(championship) : l10n.matchFormAppearsHost(championship))
        : hasTeams
            ? l10n.matchFormAppearsTeams
            : l10n.matchFormAppearsFilter;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppSizes.s12)),
      child: Row(
        children: [
          const Icon(Icons.place_rounded, color: AppColors.primaryDark, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.matchFormAppearsIn(names),
                  style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s14),
                ),
                Text(reason, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final String? trailing;

  const _Label(this.text, {this.trailing});

  @override
  Widget build(BuildContext context) {
    final style =
        AppTypography.label(color: AppColors.textSecondary).copyWith(fontSize: AppSizes.s12, letterSpacing: 1.1);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, 0, AppSizes.s4, AppSizes.s8),
      child: Row(
        children: [
          Expanded(child: Text(text.toUpperCase(), style: style)),
          if (trailing != null && trailing!.isNotEmpty) Text(trailing!, style: style),
        ],
      ),
    );
  }
}

/// Locais já usados em chips + "Novo local" (campo de texto).
class _VenuePicker extends StatelessWidget {
  final List<String> venues;
  final String selected;
  final bool custom;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSelected;
  final VoidCallback onNew;
  final ValueChanged<String> onChanged;

  const _VenuePicker({
    required this.venues,
    required this.selected,
    required this.custom,
    required this.controller,
    required this.focusNode,
    required this.onSelected,
    required this.onNew,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            for (final venue in venues)
              ArenaChoiceChip(
                label: venue,
                icon: Icons.stadium_outlined,
                selected: !custom && venue == selected,
                onTap: () => onSelected(venue),
              ),
            ArenaChoiceChip(label: l10n.matchFormNewVenue, icon: Icons.add_rounded, selected: custom, onTap: onNew),
          ],
        ),
        if (custom || venues.isEmpty) ...[
          const SizedBox(height: AppSizes.s10),
          TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.body(),
            decoration: arenaInputDecoration(label: l10n.matchFormVenueHint, icon: Icons.stadium_outlined),
          ),
        ],
      ],
    );
  }
}

class _ConflictBanner extends StatelessWidget {
  final String text;

  const _ConflictBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.s12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(text, style: AppTypography.body().copyWith(fontSize: AppSizes.s14)),
          ),
        ],
      ),
    );
  }
}
