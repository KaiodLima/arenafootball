import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/matches/matches_art.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_by_ids_cache_first_usecase.dart';

/// Escolhas da arte da lista de jogos: recorte, modelo, paleta, formato e QR.
/// [data] (o que cabe no modelo/formato) e [fullData] (o recorte inteiro, para
/// o texto) são derivados.
class MatchesArtState extends Equatable {
  final MatchesArtArgs args;
  final MatchesArtScope scope;
  final MatchesArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  /// "Agora" da arte (fixo ao abrir: a mesma situação dos jogos na prévia e
  /// na exportação).
  final DateTime now;

  const MatchesArtState({
    required this.args,
    required this.now,
    this.scope = MatchesArtScope.upcoming,
    this.template = MatchesArtTemplate.list,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  MatchesArtData get data {
    final capacity = matchesArtCapacity(template, format);
    return MatchesArtData.of(args,
        scope: scope, now: now, capacity: capacity.matches, headerCost: capacity.headerCost);
  }

  MatchesArtData get fullData => MatchesArtData.of(args, scope: scope, now: now);

  /// Quantos jogos há no [scope] (fichas vazias ficam desligadas).
  int countOf(MatchesArtScope scope) => MatchesArtData.countIn(args.matches, scope, now);

  MatchesArtState copyWith({
    MatchesArtArgs? args,
    MatchesArtScope? scope,
    MatchesArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      MatchesArtState(
        args: args ?? this.args,
        now: now,
        scope: scope ?? this.scope,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [args, now, scope, template, palette, format, showQr, busy];
}

/// Os jogos vêm prontos da tela "Todos os jogos"; o [load] só completa o
/// campeonato (título e logos) e as cores secundárias dos times pelos caches,
/// sem leitura nova com o cache válido. Falha = a arte segue sem eles.
class MatchesArtCubit extends Cubit<MatchesArtState> {
  final GetSeasonChampionshipsCacheFirstUseCase _getChampionships;
  final GetTeamsByIdsCacheFirstUseCase _getTeams;

  MatchesArtCubit(this._getChampionships, this._getTeams, MatchesArtArgs args, {DateTime? now})
      : super(_initial(args, now ?? DateTime.now()));

  static MatchesArtState _initial(MatchesArtArgs args, DateTime now) =>
      MatchesArtState(args: args, now: now, scope: MatchesArtData.defaultScope(args.matches, now));

  Future<void> load() async {
    final args = state.args;
    final season = args.season;
    final championshipId = args.championshipId ?? 0;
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
        emit(state.copyWith(args: state.args.withChampionship(match.title, match.artLogoUrls)));
      }
    }

    final ids = <String>[];
    final names = <String>[];
    for (final m in args.matches) {
      for (final (id, name) in [(m.homeTeamId, m.homeTeam), (m.awayTeamId, m.awayTeam)]) {
        if (names.contains(name.trim())) continue;
        ids.add(id);
        names.add(name.trim());
      }
    }
    if (names.isEmpty) return;
    final teams = await _getTeams(ids: ids, names: names, season: season);
    if (isClosed) return;
    teams.fold((_) {}, (list) {
      final colors = <String, (String, String)>{
        for (final t in list) ...{
          if (t.name.isNotEmpty) t.name: (t.primaryColor, t.secondaryColor),
          if (t.id.isNotEmpty) t.id: (t.primaryColor, t.secondaryColor),
        },
      };
      if (colors.isEmpty) return;
      emit(state.copyWith(args: state.args.withTeamColors(colors)));
    });
  }

  void selectScope(MatchesArtScope scope) => emit(state.copyWith(scope: scope));
  void selectTemplate(MatchesArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
