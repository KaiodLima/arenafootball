import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/standings/standings_art.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';

/// Escolhas da arte da classificação: modelo, paleta, formato e QR.
class StandingsArtState extends Equatable {
  final StandingsArtData data;
  final StandingsArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const StandingsArtState({
    required this.data,
    this.template = StandingsArtTemplate.table,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  StandingsArtState copyWith({
    StandingsArtData? data,
    StandingsArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      StandingsArtState(
        data: data ?? this.data,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [data, template, palette, format, showQr, busy];
}

/// A tabela vem pronta da tela de classificação; o [load] só completa o
/// campeonato (título e logos) e as cores dos times pelos caches, sem
/// leitura nova com o cache válido. Falha = a arte segue sem eles.
class StandingsArtCubit extends Cubit<StandingsArtState> {
  final GetSeasonChampionshipsCacheFirstUseCase _getChampionships;
  final GetTeamsByIdsCacheFirstUseCase _getTeams;

  StandingsArtCubit(this._getChampionships, this._getTeams, StandingsArtData data)
      : super(StandingsArtState(data: data));

  Future<void> load({int championshipId = 0}) async {
    final season = state.data.season;
    if (championshipId > 0) {
      final response = await _getChampionships.latest(season);
      if (isClosed) return;
      final match = response.fold((_) => null, (list) {
        for (final c in list) {
          if (c.championshipId == championshipId) return c;
        }
        return null;
      });
      if (match != null) {
        emit(state.copyWith(data: state.data.withChampionship(match.title, match.artLogoUrls)));
      }
    }

    final rows = state.data.rows;
    final teams = await _getTeams(
      ids: [for (final r in rows) r.teamId],
      names: [for (final r in rows) r.team.name],
      season: season,
    );
    if (isClosed) return;
    teams.fold((_) {}, (list) {
      final colors = <String, (String, String)>{
        for (final t in list) ...{
          if (t.name.isNotEmpty) t.name: (t.primaryColor, t.secondaryColor),
          if (t.id.isNotEmpty) t.id: (t.primaryColor, t.secondaryColor),
        },
      };
      if (colors.isEmpty) return;
      final colored = state.data.withTeamColors(colors);
      // Com a cor do líder, a paleta "Times" passa a ser a padrão (se a
      // pessoa ainda não escolheu outra).
      final hasLeaderColor = colored.leader?.team.primaryColor.isNotEmpty ?? false;
      final useTeams = hasLeaderColor && state.palette == ArtPalette.arena;
      emit(state.copyWith(data: colored, palette: useTeams ? ArtPalette.teams : null));
    });
  }

  void selectTemplate(StandingsArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
