import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/stats/stats_art.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';

/// Escolhas da arte da artilharia/assistências: modelo, paleta, formato e QR.
class StatsArtState extends Equatable {
  final StatsArtData data;
  final StatsArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const StatsArtState({
    required this.data,
    this.template = StatsArtTemplate.leader,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  StatsArtState copyWith({
    StatsArtData? data,
    StatsArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      StatsArtState(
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

/// O ranking vem pronto da tela; o [load] só completa as cores dos times
/// pelo cache (sem leitura nova com o cache válido). Falha = a arte segue.
class StatsArtCubit extends Cubit<StatsArtState> {
  final GetTeamsByIdsCacheFirstUseCase _getTeams;

  StatsArtCubit(this._getTeams, StatsArtData data) : super(StatsArtState(data: data));

  Future<void> load() async {
    final rows = state.data.rows;
    if (rows.isEmpty) return;
    final teams = await _getTeams(
      ids: [for (final r in rows) r.teamId],
      names: [for (final r in rows) r.team.name],
      season: state.data.season,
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
      final hasLeaderColor = colored.rows.first.team.primaryColor.isNotEmpty;
      final useTeams = hasLeaderColor && state.palette == ArtPalette.arena;
      emit(state.copyWith(data: colored, palette: useTeams ? ArtPalette.teams : null));
    });
  }

  void selectTemplate(StatsArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
