import 'dart:async';
import 'dart:math';

import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/get_championship_leaders_cache_first_usecase.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/player_season_summary.dart';

class AthleteShowcaseState extends Equatable {
  /// Conta do atleta ('' = atleta sem conta: sem vitrine).
  final String userId;
  final ShowcaseDTO? showcase;

  /// A 1ª resposta da vitrine chegou (ou não há conta).
  final bool loaded;
  final List<AthleteTitle> titles;
  final bool titlesLoaded;

  const AthleteShowcaseState({
    this.userId = '',
    this.showcase,
    this.loaded = false,
    this.titles = const [],
    this.titlesLoaded = false,
  });

  AthleteTitleSummary get summary => AthleteTitles.summaryOf(titles);

  AthleteShowcaseState copyWith({
    String? userId,
    ShowcaseDTO? showcase,
    bool clearShowcase = false,
    bool? loaded,
    List<AthleteTitle>? titles,
    bool? titlesLoaded,
  }) =>
      AthleteShowcaseState(
        userId: userId ?? this.userId,
        showcase: clearShowcase ? null : (showcase ?? this.showcase),
        loaded: loaded ?? this.loaded,
        titles: titles ?? this.titles,
        titlesLoaded: titlesLoaded ?? this.titlesLoaded,
      );

  @override
  List<Object?> get props => [userId, showcase, loaded, titles, titlesLoaded];
}

/// Vitrine (ao vivo, pela conta do atleta) e títulos automáticos do perfil.
/// Os títulos usam o que a tela do atleta já carregou (cadastro, histórico,
/// troféus de craque) + as competições de cada temporada e os líderes das
/// encerradas em que ele marcou, pelos caches.
class AthleteShowcaseCubit extends Cubit<AthleteShowcaseState> {
  final WatchShowcaseUseCase _watch;
  final GetSeasonChampionshipsCacheFirstUseCase _getChampionships;
  final GetChampionshipLeadersCacheFirstUseCase _getLeaders;

  AthleteShowcaseCubit(this._watch, this._getChampionships, this._getLeaders) : super(const AthleteShowcaseState());

  StreamSubscription<Either<Failure, ShowcaseDTO?>>? _subscription;
  String? _following;
  String? _titlesKey;
  int _generation = 0;

  /// Acompanha a vitrine da conta [userId] (vazio = sem conta, sem vitrine).
  void follow(String userId) {
    if (_following == userId) return;
    _following = userId;
    _subscription?.cancel();
    _subscription = null;
    if (userId.isEmpty) {
      emit(state.copyWith(userId: '', clearShowcase: true, loaded: true));
      return;
    }
    emit(state.copyWith(userId: userId, clearShowcase: true, loaded: false));
    _subscription = _watch(userId).listen((response) {
      if (isClosed) return;
      response.fold(
        // Falha: a aba mostra como vazia (o resto do perfil segue).
        (_) => emit(state.copyWith(loaded: true)),
        (showcase) => emit(state.copyWith(showcase: showcase, clearShowcase: showcase == null, loaded: true)),
      );
    });
  }

  /// Títulos automáticos. [season]: a temporada da tela; [awards]: troféus de
  /// craque nela; [history]: as temporadas da conta (vazio = só a da tela).
  Future<void> loadTitles({
    required PlayerDTO player,
    required String season,
    required List<PlayerSeasonSummary> history,
    required int awards,
  }) async {
    final key = [
      player.id,
      season,
      awards,
      for (final e in player.enrollments) '${e.championshipId}:${e.teamId}:${e.goals}:${e.assists}',
      player.teamId,
      for (final row in history) '${row.season}:${row.player.id}:${row.awards}',
    ].join('|');
    if (_titlesKey == key) return;
    _titlesKey = key;
    final generation = ++_generation;

    final rows = <({String season, PlayerDTO player, int awards})>[];
    var hasCurrent = false;
    for (final row in history) {
      if (row.season == season) {
        hasCurrent = true;
        rows.add((season: season, player: player, awards: max(awards, row.awards)));
      } else {
        rows.add((season: row.season, player: row.player, awards: row.awards));
      }
    }
    if (!hasCurrent) rows.add((season: season, player: player, awards: awards));

    final inputs = <SeasonTitleInput>[];
    for (final row in rows) {
      final championships = await _championshipsOf(row.season);
      final leaders = <int, ChampionshipLeaders>{};
      for (final c in AthleteTitles.leaderCandidates(row.player, championships)) {
        final response = await _getLeaders(season: row.season, championshipId: c.championshipId).last;
        if (response.isRight) leaders[c.championshipId] = response.right;
      }
      inputs.add(SeasonTitleInput(
        season: row.season,
        player: row.player,
        championships: championships,
        leaders: leaders,
        bestPlayerAwards: row.awards,
      ));
      if (isClosed || generation != _generation) return;
    }
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(titles: AthleteTitles.of(inputs), titlesLoaded: true));
  }

  Future<List<ChampionshipDTO>> _championshipsOf(String season) async {
    final response = await _getChampionships(season).last;
    return response.isRight ? response.right : const [];
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
