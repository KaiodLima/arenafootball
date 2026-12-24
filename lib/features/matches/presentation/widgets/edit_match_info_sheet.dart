import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_select_tile.dart';
import 'package:arena_soccer/features/matches/domain/match_stream.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_duration_picker.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/date_time_chips.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_text_field.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/championship_groups_usecases.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_round_picker.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matchday_widgets.dart';

/// "Editar partida" (engrenagem do card/detalhe): data, horário, duração,
/// local, região do jogo (amistoso), fase, início automático e o link da transmissão do YouTube, com os times no topo (só leitura). Devolve os dados ao salvar
/// (nulo = fechou sem salvar).
Future<MatchInfoEdit?> showEditMatchInfoSheet(
  BuildContext context, {
  required MatchDTO match,
  String? homeCrest,
  String? awayCrest,
}) =>
    showModalBottomSheet<MatchInfoEdit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _safeSheet(_EditMatchInfoSheet(match: match, homeCrest: homeCrest, awayCrest: awayCrest)),
    );

class _EditMatchInfoSheet extends StatefulWidget {
  final MatchDTO match;
  final String? homeCrest;
  final String? awayCrest;

  const _EditMatchInfoSheet({required this.match, this.homeCrest, this.awayCrest});

  @override
  State<_EditMatchInfoSheet> createState() => _EditMatchInfoSheetState();
}

class _EditMatchInfoSheetState extends State<_EditMatchInfoSheet> {
  static const _frequentTimes = ['15:00', '16:00', '19:00', '20:00', '21:00'];

  late String _date = widget.match.date;
  late String _time = widget.match.time;
  late int _duration = widget.match.durationMinutes;
  late final _venue = TextEditingController(text: widget.match.venue);
  late MatchRound? _round = widget.match.round;
  late int? _matchday = widget.match.matchday;
  late bool _manualStart = widget.match.manualStart;
  late final _stream = TextEditingController(text: widget.match.streamUrl);
  late String _region = widget.match.region;

  /// Mostra o erro do link só depois de tentar salvar ou de mexer no campo.
  bool _streamTouched = false;

  /// Link da transmissão normalizado; nulo = inválido (trava o salvar).
  String? get _streamUrl => YoutubeLink.normalize(_stream.text);

  /// Fase só em partida de competição (amistoso não tem).
  bool get _showsRound => widget.match.championshipId > 0;

  /// Região do jogo só no amistoso (no campeonato, a sede da competição).
  bool get _showsRegion => widget.match.championshipId <= 0;

  /// Regiões do app (sem o `RegionCubit` na árvore, só a da partida).
  RegionState? _regionState(BuildContext context) {
    try {
      return context.read<RegionCubit>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Grupos da competição, lidos uma vez (ao abrir a escolha da fase).
  List<GroupDTO>? _groups;

  Future<void> _pickRound() async {
    final groups = _groups ??= await _loadGroups();
    if (!mounted) return;
    final picked = await showMatchRoundPicker(context, groups: groups, selected: _round);
    if (picked != null && mounted) setState(() => _round = picked.round);
  }

  Future<List<GroupDTO>> _loadGroups() async {
    if (!sl.isRegistered<WatchChampionshipGroupsUseCase>()) return const [];
    final response = await sl<WatchChampionshipGroupsUseCase>()(championshipId: widget.match.championshipId).first;
    final groups = [...response.fold((_) => const <GroupDTO>[], (list) => list)];
    return groups..sort((a, b) => a.description.compareTo(b.description));
  }

  /// A data mantém o formato da partida: com ano se ela tinha ano.
  String _format(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    final withYear = widget.match.date.split('/').length > 2;
    return withYear ? '${two(date.day)}/${two(date.month)}/${date.year}' : '${two(date.day)}/${two(date.month)}';
  }

  @override
  void dispose() {
    _venue.dispose();
    _stream.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = widget.match;
    Widget team(String name, String? crest) => Expanded(
          child: Column(
            children: [
              TeamCrest(imageUrl: crest, size: AppSizes.s36),
              const SizedBox(height: AppSizes.s4),
              Text(
                name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.matchEditInfoTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
            const SizedBox(height: AppSizes.s2),
            Text(l10n.matchEditInfoSubtitle, style: AppTypography.subtitle()),
            const SizedBox(height: AppSizes.s16),
            Row(
              children: [
                team(match.homeTeam, widget.homeCrest),
                Text('×', style: AppTypography.title(color: AppColors.textSecondary)),
                team(match.awayTeam, widget.awayCrest),
              ],
            ),
            const SizedBox(height: AppSizes.s16),
            Text(l10n.reportWhen, style: AppTypography.label(color: AppColors.textPrimary)),
            const SizedBox(height: AppSizes.s8),
            MatchDateField(
              selected: _date,
              allowUndefined: true,
              onSelected: (date) => setState(() => _date = date == null ? '' : _format(date)),
            ),
            const SizedBox(height: AppSizes.s12),
            MatchTimeChips(
              frequent: _frequentTimes,
              selected: _time,
              onSelected: (time) => setState(() => _time = time),
              undefinedLabel: _date.isEmpty ? l10n.matchDateUndefined : null,
            ),
            const SizedBox(height: AppSizes.s12),
            MatchDurationPicker(
              label: l10n.matchReportDuration,
              value: _duration,
              onChanged: (minutes) => setState(() => _duration = minutes),
            ),
            const SizedBox(height: AppSizes.s16),
            Text(l10n.reportWhere, style: AppTypography.label(color: AppColors.textPrimary)),
            const SizedBox(height: AppSizes.s8),
            ArenaTextField(controller: _venue, labelText: l10n.matchReportVenue),
            if (_showsRegion) ...[
              const SizedBox(height: AppSizes.s12),
              RegionSelectTile(
                key: const ValueKey('edit-match-region'),
                label: l10n.matchVenueRegion,
                region: _region,
                regions: _regionState(context)?.regions ?? const [],
                recent: _regionState(context)?.recentRegions ?? const [],
                onChanged: (region) => setState(() => _region = region),
              ),
              const SizedBox(height: AppSizes.s6),
              Text(l10n.matchVenueRegionHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
            const SizedBox(height: AppSizes.s16),
            Text(l10n.matchStreamField, style: AppTypography.label(color: AppColors.textPrimary)),
            const SizedBox(height: AppSizes.s8),
            ArenaTextField(
              key: const ValueKey('edit-match-stream'),
              controller: _stream,
              labelText: l10n.matchStreamFieldLabel,
              hintText: l10n.matchStreamHint,
              keyboardType: TextInputType.url,
              icon: const Icon(Icons.smart_display_rounded, color: AppColors.danger),
              onChaged: (_) => setState(() => _streamTouched = true),
              errorText: () => _streamTouched && _streamUrl == null ? l10n.matchStreamInvalid : null,
            ),
            if (_showsRound) ...[
              const SizedBox(height: AppSizes.s16),
              Text(l10n.matchRoundTitle, style: AppTypography.label(color: AppColors.textPrimary)),
              const SizedBox(height: AppSizes.s8),
              MatchRoundTile(round: _round, onTap: _pickRound),
              const SizedBox(height: AppSizes.s8),
              MatchdayStepper(value: _matchday, onChanged: (value) => setState(() => _matchday = value)),
            ],
            const SizedBox(height: AppSizes.s12),
            SwitchListTile(
              key: const ValueKey('edit-match-auto-start'),
              contentPadding: EdgeInsets.zero,
              value: !_manualStart,
              onChanged: (value) => setState(() => _manualStart = !value),
              activeThumbColor: AppColors.primary,
              title: Text(l10n.matchAutoStart, style: AppTypography.label(color: AppColors.textPrimary)),
              subtitle: Text(
                _manualStart ? l10n.matchAutoStartOffHint : l10n.matchAutoStartOnHint,
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ),
            const SizedBox(height: AppSizes.s20),
            ArenaButton.primary(
              title: l10n.playersPhotoSave,
              function: () {
                final stream = _streamUrl;
                if (stream == null) {
                  setState(() => _streamTouched = true);
                  return;
                }
                Navigator.pop(
                  context,
                  (
                    date: _date,
                    time: _time,
                    durationMinutes: _duration,
                    venue: _venue.text,
                    round: _round,
                    matchday: _matchday,
                    keepRound: !_showsRound,
                    manualStart: _manualStart,
                    streamUrl: stream,
                    region: _showsRegion && _region != match.region ? _region : null,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Folha acima da barra de navegação do sistema (Android de ponta a ponta).
Widget _safeSheet(Widget child) => SafeArea(top: false, child: child);
