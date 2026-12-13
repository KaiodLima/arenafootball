import 'package:flutter/material.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_state.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/championship_picker.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_list.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_day_switch.dart';
import 'package:arena_soccer/features/matches/domain/match_calendar.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_calendar_view.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/utils/components/section_header.dart';
import 'package:arena_soccer/utils/components/shortcut_tile.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

/// Aba de tabelas da home: as partidas de ontem, hoje ou amanhã da região, de
/// todas as competições (e amistosos) ou só da escolhida no seletor (lista com
/// busca, como no cadastro de partida), com atalhos para todos os jogos,
/// grupos, artilharia e assistências. A home recria a aba (key) quando
/// região/ano mudam. [ChampionshipsCubit] e [MatchesCubit] são os da home:
/// trocar de aba e voltar não reabre as consultas; região/ano/competição
/// novos, sim.
///
/// Com [organizerChampionships] (modo organizador), o seletor mostra só esses
/// campeonatos (sem "todas") e a região/temporada vêm do escolhido.
class MatchesTab extends StatefulWidget {
  final List<ChampionshipDTO>? organizerChampionships;

  const MatchesTab({super.key, this.organizerChampionships});

  @override
  State<MatchesTab> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesTab> {
  @override
  void initState() {
    super.initState();
    if (widget.organizerChampionships != null) return;
    final region = BlocProvider.of<RegionCubit>(context).state.selectedRegion;
    BlocProvider.of<ChampionshipsCubit>(context).watch(region: region);
  }

  @override
  Widget build(BuildContext context) {
    final organizer = widget.organizerChampionships;
    return organizer != null ? _OrganizerMatches(championships: organizer) : const _ChampionshipMatches();
  }
}

/// Campeonatos do organizador na ordem do seletor: os mais recentes primeiro.
List<ChampionshipDTO> organizerTableChampionships(List<ChampionshipDTO> all) => [...all]..sort((a, b) {
    final bySeason = b.season.compareTo(a.season);
    return bySeason != 0 ? bySeason : a.championshipId.compareTo(b.championshipId);
  });

/// Modo organizador: uma competição por vez (as da conta), com as partidas
/// da sede e da temporada dela.
class _OrganizerMatches extends StatefulWidget {
  final List<ChampionshipDTO> championships;

  const _OrganizerMatches({required this.championships});

  @override
  State<_OrganizerMatches> createState() => _OrganizerMatchesState();
}

class _OrganizerMatchesState extends State<_OrganizerMatches> {
  final _filterKey = GlobalKey();

  Future<void> _pick(List<ChampionshipDTO> options, int current) async {
    final picked = await showChampionshipPickerSheet(
      context,
      championships: options,
      selectedId: current,
      showNone: false,
    );
    // Escolha compartilhada com a aba Times do modo (vale enquanto o app está aberto).
    if (picked?.id != null && mounted) BlocProvider.of<OrganizerModeCubit>(context).selectChampionship(picked!.id!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = organizerTableChampionships(widget.championships);
    if (options.isEmpty) {
      return ArenaRefresh(
        onRefresh: BlocProvider.of<OrganizerModeCubit>(context).refresh,
        child: RefreshableFill(
          child: ArenaEmptyState(message: l10n.organizerNoChampionships, icon: Icons.emoji_events_outlined),
        ),
      );
    }
    final championship = context.watch<OrganizerModeCubit>().state.selectedIn(options)!;
    final season = championship.season.isNotEmpty ? championship.season : SeasonCollection.currentSeason;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, 0),
          child: ChampionshipSelectTile(
            key: _filterKey,
            label: l10n.matchesChampionshipFilter,
            championship: championship,
            onTap: () => _pick(options, championship.championshipId),
          ),
        ),
        Expanded(
          child: _DayMatches(
            key: ValueKey('org-${championship.id}'),
            championshipId: championship.championshipId,
            championships: [championship],
            championshipLabelOf: null,
            region: championship.region,
            season: season,
            filterKey: _filterKey,
            onRefreshSource: BlocProvider.of<OrganizerModeCubit>(context).refresh,
            onRegister: championship.isOpen
                ? () => Navigator.pushNamed(
                      context,
                      AppRoutes.registerMatchPage,
                      arguments: {'championship': championship},
                    )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Competições da temporada que aparecem na região: as que a consulta da
/// região trouxe (inclui intermunicipais com sede em outra região); sem
/// nenhuma com `ano`, os dados antigos da região.
List<ChampionshipDTO> tableChampionships(List<ChampionshipDTO> all, {required String season}) {
  final ofSeason = all.where((c) => c.season == season).toList()
    ..sort((a, b) => a.championshipId.compareTo(b.championshipId));
  return ofSeason.isNotEmpty ? ofSeason : [if (all.isNotEmpty) all.first];
}

class _ChampionshipMatches extends StatefulWidget {
  const _ChampionshipMatches();

  @override
  State<_ChampionshipMatches> createState() => _ChampionshipMatchesState();
}

class _ChampionshipMatchesState extends State<_ChampionshipMatches> {
  /// Competição escolhida por região/temporada (ausente = todas), lembrada
  /// enquanto o app está aberto (a home recria a aba ao trocar de região).
  static final Map<String, int?> _remembered = {};

  /// Âncora do tour da aba (filtro de competição).
  final _filterKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _restore();
  }

  /// O último filtro guardado no aparelho (o mesmo da artilharia/assistências).
  Future<void> _restore() async {
    if (!sl.isRegistered<PreferencesService>()) return;
    final region = BlocProvider.of<RegionCubit>(context).state;
    final key = '${region.selectedRegion}|${region.selectedSeason}';
    if (_remembered.containsKey(key)) return;
    final saved = await sl<PreferencesService>().getChampionshipFilter(region.selectedRegion, region.selectedSeason);
    if (mounted && !_remembered.containsKey(key)) setState(() => _remembered[key] = saved);
  }

  Future<void> _pick(List<ChampionshipDTO> options, int? current, String key) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showChampionshipPickerSheet(
      context,
      championships: options,
      selectedId: current,
      noneLabel: l10n.matchesAllChampionships,
      noneIcon: Icons.format_list_bulleted_rounded,
    );
    if (picked == null || !mounted) return;
    setState(() => _remembered[key] = picked.id);
    if (sl.isRegistered<PreferencesService>()) {
      final region = BlocProvider.of<RegionCubit>(context).state;
      await sl<PreferencesService>().setChampionshipFilter(region.selectedRegion, region.selectedSeason, picked.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final region = BlocProvider.of<RegionCubit>(context).state;
    final key = '${region.selectedRegion}|${region.selectedSeason}';

    return BlocBuilder<ChampionshipsCubit, ChampionshipsState>(
      builder: (context, state) {
        final championships = BlocProvider.of<ChampionshipsCubit>(context);
        if (state is LoadingChampionshipsState && state.championships.isEmpty) {
          return ArenaRefresh(
            onRefresh: championships.refresh,
            child: RefreshableFill(
              child: Center(child: CircularProgressIndicator(color: ArenaPalette.of(context).primary)),
            ),
          );
        }
        if (state is ErrorChampionshipsState && state.championships.isEmpty) {
          return ArenaRefresh(
            onRefresh: championships.refresh,
            child: RefreshableFill(child: ArenaEmptyState.error(message: l10n.championshipsLoadError)),
          );
        }

        final options = tableChampionships(state.championships, season: region.selectedSeason);
        final rememberedId = _remembered[key];
        final championship = options.where((c) => c.championshipId == rememberedId).firstOrNull;
        final championshipId = championship?.championshipId;
        final titles = {for (final c in options) c.championshipId: c.title};

        return Column(
          children: [
            if (options.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, 0),
                child: ChampionshipSelectTile(
                  key: _filterKey,
                  label: l10n.matchesChampionshipFilter,
                  championship: championship,
                  noneLabel: l10n.matchesAllChampionships,
                  noneIcon: Icons.format_list_bulleted_rounded,
                  onTap: () => _pick(options, championshipId, key),
                ),
              ),
            Expanded(
              child: _DayMatches(
                key: ValueKey(championshipId),
                championshipId: championshipId,
                championships: options,
                // Em "todas as competições", cada card diz de qual é.
                championshipLabelOf: championshipId != null
                    ? null
                    : (MatchDTO match) => titles[match.championshipId] ?? l10n.matchesFriendly,
                region: region.selectedRegion,
                season: region.selectedSeason,
                filterKey: _filterKey,
                onRefreshSource: championships.refresh,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Atalhos, seletor de dia (ontem/hoje/amanhã) e as partidas do dia escolhido.
class _DayMatches extends StatefulWidget {
  /// Nulo = todas as competições.
  final int? championshipId;
  final List<ChampionshipDTO> championships;
  final String? Function(MatchDTO match)? championshipLabelOf;
  final String region;
  final String season;

  const _DayMatches({
    super.key,
    required this.championshipId,
    required this.championships,
    required this.championshipLabelOf,
    required this.region,
    required this.season,
    this.filterKey,
    this.onRegister,
    this.onRefreshSource,
  });

  /// Âncora do filtro de competição (do pai), para o tour da aba.
  final GlobalKey? filterKey;

  /// Organizador: "Nova partida" na competição (nulo = sem o atalho).
  final VoidCallback? onRegister;

  /// O que mais recarrega no "puxar para atualizar" (as competições do
  /// seletor), junto com as partidas.
  final Future<void> Function()? onRefreshSource;

  @override
  State<_DayMatches> createState() => _DayMatchesState();
}

class _DayMatchesState extends State<_DayMatches> {
  late MatchesFilter _day;

  /// Modo calendário (grade do mês) no lugar de ontem/hoje/amanhã.
  bool _calendar = false;

  /// Dia escolhido e mês mostrado no calendário (nulo = o inicial).
  DateTime? _selectedDate;
  DateTime? _month;
  final _shortcutsKey = GlobalKey();
  final _dayKey = GlobalKey();

  /// Tour da aba na 1ª visita.
  void _showTour() {
    final l10n = AppLocalizations.of(context);
    sl<TourService>().show(
      context,
      TourIds.tables,
      () => [
        if (widget.filterKey != null)
          TourStep(
              target: widget.filterKey!,
              icon: Icons.emoji_events_rounded,
              title: l10n.tourTablesFilterTitle,
              body: l10n.tourTablesFilterBody),
        TourStep(
            target: _shortcutsKey,
            icon: Icons.apps_rounded,
            title: l10n.tourTablesShortcutsTitle,
            body: l10n.tourTablesShortcutsBody),
        TourStep(
            target: _dayKey,
            icon: Icons.sports_soccer_rounded,
            title: l10n.tourTablesDayTitle,
            body: l10n.tourTablesDayBody),
      ],
      delay: const Duration(milliseconds: 700),
    );
  }

  /// O cubit da home ignora o pedido se já ouve esta competição/região/ano
  /// (volta à aba); o dia na tela é o que ele já estava mostrando.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showTour());
    final cubit = BlocProvider.of<MatchesCubit>(context);
    final resumed = cubit.isWatching(
      championshipId: widget.championshipId,
      region: widget.region,
      season: widget.season,
    );
    final resumedFilter = resumed ? cubit.filter : null;
    _calendar = resumedFilter == MatchesFilter.all;
    _day = resumedFilter == null || _calendar ? MatchesFilter.today : resumedFilter;
    cubit.watch(
      championshipId: widget.championshipId,
      filter: _calendar ? MatchesFilter.all : _day,
      region: widget.region,
      season: widget.season,
    );
    if (!resumed) _restoreView();
  }

  /// O modo (lista/calendário) guardado no aparelho.
  Future<void> _restoreView() async {
    if (!sl.isRegistered<PreferencesService>()) return;
    final calendar = await sl<PreferencesService>().getMatchesCalendarView();
    if (calendar && mounted && !_calendar) _setCalendar(true, save: false);
  }

  /// Calendário = todas as partidas da temporada (a mesma consulta da
  /// região, o dia é filtrado no app); lista = o dia escolhido.
  void _setCalendar(bool calendar, {bool save = true}) {
    setState(() => _calendar = calendar);
    BlocProvider.of<MatchesCubit>(context).selectDay(calendar ? MatchesFilter.all : _day);
    if (save && sl.isRegistered<PreferencesService>()) sl<PreferencesService>().setMatchesCalendarView(calendar);
  }

  Future<void> _refresh() async {
    final source = widget.onRefreshSource;
    await Future.wait([BlocProvider.of<MatchesCubit>(context).refresh(), if (source != null) source()]);
  }

  void _selectDay(MatchesFilter day) {
    setState(() => _day = day);
    BlocProvider.of<MatchesCubit>(context).selectDay(day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final year = MatchCalendar.yearOf(widget.season, now);
    final shortcuts = _Shortcuts(
      key: _shortcutsKey,
      championshipId: widget.championshipId,
      championships: widget.championships,
      region: widget.region,
      season: widget.season,
      onRegister: widget.onRegister,
    );

    if (_calendar) {
      return ArenaRefresh(
        onRefresh: _refresh,
        child: BlocBuilder<MatchesCubit, MatchesState>(
          buildWhen: (a, b) => a.visibleMatches != b.visibleMatches || a.crests != b.crests || a.colors != b.colors,
          builder: (context, state) {
            final calendar = MatchCalendar.of(state.visibleMatches, year: year);
            bool isLive(MatchDTO match) => MatchCardStatus.of(match, now).live;
            bool isUpcoming(MatchDTO match) {
              final status = MatchCardStatus.of(match, now);
              return status.upcoming || status.waiting;
            }

            // Cédula do dia: o confronto em destaque com os escudos e as cores já carregados.
            MatchCalendarCell? cellOf(DateTime day) {
              final match = calendar.featuredOn(day, isLive: isLive, isUpcoming: isUpcoming);
              final kind = calendar.kindOf(day, isLive: isLive, isUpcoming: isUpcoming);
              if (match == null || kind == null) return null;
              final home = normalizeTeamName(match.homeTeam);
              final away = normalizeTeamName(match.awayTeam);
              final live = isLive(match);
              final upcoming = !live && isUpcoming(match);
              return MatchCalendarCell(
                homeCrest: state.crests[home] ?? '',
                awayCrest: state.crests[away] ?? '',
                homeColor: colorFromHex(state.colors[home] ?? ''),
                awayColor: colorFromHex(state.colors[away] ?? ''),
                label: upcoming
                    ? (match.time.trim().isEmpty ? '--:--' : match.time.trim())
                    : '${match.homeGoals}-${match.awayGoals}',
                kind: kind,
                extra: calendar.on(day).length - 1,
              );
            }

            final selected = _selectedDate ?? calendar.initialDay(year: year, now: now);
            final count = calendar.on(selected).length;
            return MatchesList(
              season: widget.season,
              emptyMessage: l10n.matchesCalendarNoGames,
              championshipLabelOf: widget.championshipLabelOf,
              matchFilter: (match) => matchDateOf(match.date, year: year) == selected,
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  shortcuts,
                  const SizedBox(height: AppSizes.s20),
                  MatchCalendarView(
                    key: _dayKey,
                    month: _month ?? selected,
                    selected: selected,
                    today: MatchTime.today(now),
                    cellOf: cellOf,
                    onMonthChanged: (month) => setState(() => _month = month),
                    onDaySelected: (day) => setState(() {
                      _selectedDate = day;
                      _month = day;
                    }),
                    trailing: _ViewToggle(calendar: true, onPressed: () => _setCalendar(false)),
                  ),
                  const SizedBox(height: AppSizes.s16),
                  SectionHeader(
                    title: l10n.matchesCalendarDayTitle(MaterialLocalizations.of(context).formatMediumDate(selected)),
                    trailing: count > 0
                        ? Text(
                            l10n.matchesDayCount(count),
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                          )
                        : null,
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    final (title, empty) = switch (_day) {
      MatchesFilter.yesterday => (l10n.matchesYesterdayTitle, l10n.matchesNoGamesYesterday),
      MatchesFilter.tomorrow => (l10n.matchesTomorrowTitle, l10n.matchesNoGamesTomorrow),
      _ => (l10n.homeTodayMatches, l10n.matchesNoGamesToday),
    };

    return ArenaRefresh(
      onRefresh: _refresh,
      child: MatchesList(
        season: widget.season,
        emptyMessage: empty,
        championshipLabelOf: widget.championshipLabelOf,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            shortcuts,
            const SizedBox(height: AppSizes.s20),
            Row(
              children: [
                Expanded(child: MatchDaySwitch(key: _dayKey, selected: _day, onChanged: _selectDay)),
                const SizedBox(width: AppSizes.s8),
                _ViewToggle(calendar: false, onPressed: () => _setCalendar(true)),
              ],
            ),
            const SizedBox(height: AppSizes.s16),
            BlocSelector<MatchesCubit, MatchesState, int>(
              selector: (state) => state is LoadingMatchesState ? -1 : state.visibleMatches.length,
              builder: (context, count) => SectionHeader(
                title: title,
                trailing: count > 0
                    ? Text(l10n.matchesDayCount(count),
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12))
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão Lista ⇄ Calendário da aba Tabelas: mostra o modo para onde vai.
class _ViewToggle extends StatelessWidget {
  /// Está no calendário (o botão volta para a lista).
  final bool calendar;
  final VoidCallback onPressed;

  const _ViewToggle({required this.calendar, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = ArenaPalette.of(context);
    return Material(
      color: palette.primarySoft,
      borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
      child: InkWell(
        key: const Key('matches-view-toggle'),
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
        onTap: onPressed,
        child: Tooltip(
          message: calendar ? l10n.matchesViewList : l10n.matchesViewCalendar,
          child: SizedBox(
            width: AppSizes.s48,
            height: AppSizes.s48,
            child: Icon(
              calendar ? Icons.view_agenda_outlined : Icons.calendar_month_rounded,
              color: palette.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}

/// Atalhos para outras telas da competição, em 3 blocos iguais (artilharia e
/// assistências são a mesma tela, com o seletor lá dentro). Em "todas as
/// competições", os jogos são de todas; grupos pedem a competição antes.
class _Shortcuts extends StatelessWidget {
  final int? championshipId;
  final List<ChampionshipDTO> championships;
  final String region;
  final String season;
  final VoidCallback? onRegister;

  const _Shortcuts({
    super.key,
    required this.championshipId,
    required this.championships,
    required this.region,
    required this.season,
    this.onRegister,
  });

  void _openStats(BuildContext context, StatsRankingType type) => Navigator.pushNamed(
        context,
        AppRoutes.statsRankingPage,
        arguments: {'type': type, 'region': region, 'season': season, 'championshipId': championshipId},
      );

  Future<void> _openGroups(BuildContext context) async {
    var id = championshipId;
    if (id == null && championships.length == 1) id = championships.first.championshipId;
    if (id == null && championships.isNotEmpty) {
      final picked = await showChampionshipPickerSheet(context, championships: championships, showNone: false);
      // Grupos são de uma competição: "nenhuma" não abre.
      id = picked?.id;
      if (id == null) return;
    }
    if (!context.mounted) return;
    await Navigator.pushNamed(
      context,
      AppRoutes.groupsPage,
      arguments: {'region': region, 'season': season, 'championshipId': id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onRegister != null)
          ShortcutTile(
            title: l10n.organizerNewMatch,
            icon: Icons.add_circle_outline_rounded,
            onTap: onRegister!,
          ),
        ShortcutTile(
          title: l10n.matchesAllGames,
          icon: Icons.calendar_month_rounded,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.matchesPage,
            arguments: {'championshipId': championshipId, 'region': region, 'season': season},
          ),
        ),
        ShortcutTile(
          title: l10n.matchesGroups,
          icon: Icons.groups_rounded,
          onTap: () => _openGroups(context),
        ),
        ShortcutTile(
          title: l10n.statsShortcut,
          icon: Icons.sports_soccer_rounded,
          onTap: () => _openStats(context, StatsRankingType.goals),
        ),
      ],
    );
  }
}
