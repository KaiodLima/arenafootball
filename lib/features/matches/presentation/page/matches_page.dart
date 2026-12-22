import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/page_title_bar.dart';
import 'package:arena_soccer/features/matches/domain/matches_filter.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_schedule_export.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/matches_list.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_selection_bar.dart';
import 'package:arena_soccer/features/matches/domain/match_manage_access.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

/// "TODOS OS JOGOS": todas as partidas do campeonato na temporada, agrupadas
/// por data, com resumo, filtro por time e as mesmas ações da aba. Sem
/// [region]/[season], usa o [RegionCubit].
class MatchesPage extends StatefulWidget {
  /// Nulo = partidas de todas as competições.
  final int? championshipId;
  final String? region;
  final String? season;

  const MatchesPage({super.key, this.championshipId, this.region, this.season});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  late final String _region;
  late final String _season;

  /// Modo seleção da lista ("Editar várias"): o ícone da barra entra nele.
  final _selection = MatchSelectionController();

  @override
  void initState() {
    super.initState();
    final selected = BlocProvider.of<RegionCubit>(context).state;
    _region = widget.region ?? selected.selectedRegion;
    _season = widget.season ?? selected.selectedSeason;
    BlocProvider.of<MatchesCubit>(context).watch(
      championshipId: widget.championshipId,
      filter: MatchesFilter.all,
      region: _region,
      season: _season,
    );
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = context.watch<SessionCubit>().state.isAdmin;
    final organizerIds = context.watch<OrganizerModeCubit>().state.championships.map((c) => c.championshipId).toSet();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageTitleBar(
        title: l10n.matchesAllGamesTitle,
        subtitle: l10n.groupsSubtitle(_region, _season),
        actions: [
          // "Selecionar": entra no modo seleção sem segurar (só quem gerencia alguma partida).
          ListenableBuilder(
            listenable: _selection,
            builder: (context, _) => BlocBuilder<MatchesCubit, MatchesState>(
              builder: (context, state) => _selection.active ||
                      !state.visibleMatches
                          .any((m) => canManageMatch(m, isAdmin: isAdmin, organizerChampionshipIds: organizerIds))
                  ? const SizedBox.shrink()
                  : IconButton(
                      key: const ValueKey('matches-select'),
                      tooltip: l10n.matchesSelectAction,
                      icon: const Icon(Icons.checklist_rounded),
                      onPressed: _selection.start,
                    ),
            ),
          ),
          // "Compartilhar jogos": arte com os jogos que estão na tela (sem leitura nova).
          BlocBuilder<MatchesCubit, MatchesState>(
            builder: (context, state) => state is! SuccessMatchesState || state.visibleMatches.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const ValueKey('matches-share-art'),
                    tooltip: l10n.matchesArtAction,
                    icon: const Icon(Icons.ios_share_rounded),
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.matchesArtPage,
                      arguments: MatchesArtArgs(
                        matches: state.visibleMatches,
                        crests: state.crests,
                        colors: state.colors,
                        region: _region,
                        season: _season,
                        championshipId: widget.championshipId,
                        teamFilter: state.teamFilter,
                      ),
                    ),
                  ),
          ),
          // "Exportar tabela de jogos": PDF com os jogos que estão na tela (sem leitura nova).
          BlocBuilder<MatchesCubit, MatchesState>(
            builder: (context, state) => state is! SuccessMatchesState || state.visibleMatches.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const ValueKey('matches-export-pdf'),
                    tooltip: l10n.matchScheduleExportAction,
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    onPressed: () => showMatchScheduleExport(
                      context,
                      matches: state.visibleMatches,
                      season: _season,
                      region: _region,
                      championshipId: widget.championshipId,
                      teamFilter: state.teamFilter,
                      crests: matchScheduleCrests(state),
                    ),
                  ),
          ),
        ],
      ),
      // Lista longa: cards compactos em linha.
      body: MatchesList(season: _season, groupByDate: true, compact: true, selection: _selection),
    );
  }
}
