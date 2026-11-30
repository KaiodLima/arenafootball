import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_best_player_usecase.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/voting/domain/best_player_candidates.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';
import 'package:arena_soccer/features/voting/domain/match_vote_ref.dart';
import 'package:arena_soccer/features/voting/domain/usecases/calculate_best_player_usecase.dart';

/// Folha "Definir craque": os candidatos dos dois times (participantes da
/// partida) com os votos de agora e a gravação da escolha.
class SetBestPlayerState extends Equatable {
  final bool loading;
  final List<PlayerDTO> homePlayers;
  final List<PlayerDTO> awayPlayers;

  /// Votos válidos por atleta (sem os votos em si mesmo e em quem não jogou).
  final List<VoteTally> ranking;
  final bool saving;
  final String? errorMessage;

  /// A partida depois de gravar (a folha fecha devolvendo ela).
  final MatchDTO? saved;

  const SetBestPlayerState({
    this.loading = true,
    this.homePlayers = const [],
    this.awayPlayers = const [],
    this.ranking = const [],
    this.saving = false,
    this.errorMessage,
    this.saved,
  });

  int get totalVotes => ranking.fold(0, (sum, t) => sum + t.votes);

  List<PlayerDTO> playersOf(MatchSide side) => side == MatchSide.home ? homePlayers : awayPlayers;

  SetBestPlayerState copyWith({
    bool? loading,
    List<PlayerDTO>? homePlayers,
    List<PlayerDTO>? awayPlayers,
    List<VoteTally>? ranking,
    bool? saving,
    String? Function()? errorMessage,
    MatchDTO? saved,
  }) =>
      SetBestPlayerState(
        loading: loading ?? this.loading,
        homePlayers: homePlayers ?? this.homePlayers,
        awayPlayers: awayPlayers ?? this.awayPlayers,
        ranking: ranking ?? this.ranking,
        saving: saving ?? this.saving,
        errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => [loading, homePlayers, awayPlayers, ranking, saving, errorMessage, saved];
}

class SetBestPlayerCubit extends Cubit<SetBestPlayerState> {
  final WatchTeamPlayersUseCase _watchTeamPlayers;
  final CalculateBestPlayerUseCase _calculateBestPlayer;
  final SetMatchBestPlayerUseCase _setBestPlayer;

  MatchDTO? _match;
  String? _season;

  SetBestPlayerCubit(this._watchTeamPlayers, this._calculateBestPlayer, this._setBestPlayer)
      : super(const SetBestPlayerState());

  Future<void> load({required MatchDTO match, String? season}) async {
    _match = match;
    _season = season;
    final home = _watchTeamPlayers(teamId: match.homeTeamId, teamName: match.homeTeam, season: season).first;
    final away = _watchTeamPlayers(teamId: match.awayTeamId, teamName: match.awayTeam, season: season).first;
    final homeSquad = (await home).fold((_) => const <PlayerDTO>[], (list) => list);
    final awaySquad = (await away).fold((_) => const <PlayerDTO>[], (list) => list);
    // Votos de agora (sem cache): a escolha grava os votos reais do atleta.
    final ranking = (await _calculateBestPlayer(
      MatchVoteRef.of(match, season ?? ''),
      players: [...homeSquad, ...awaySquad],
      force: true,
    ))
        .fold((_) => const <VoteTally>[], (list) => list);
    if (isClosed) return;
    emit(state.copyWith(
      loading: false,
      homePlayers: bestPlayerCandidates(homeSquad, match, MatchSide.home),
      awayPlayers: bestPlayerCandidates(awaySquad, match, MatchSide.away),
      ranking: ranking,
    ));
  }

  /// Votos de [player] pelo lado [side].
  int votesOf(PlayerDTO player, MatchSide side) {
    final match = _match;
    if (match == null) return 0;
    return votesOfPlayer(state.ranking, player,
        teamId: side == MatchSide.home ? match.homeTeamId : match.awayTeamId);
  }

  /// Grava [player] (do lado [side]) como craque; [setBy] = uid da sessão.
  Future<void> pick(PlayerDTO player, MatchSide side, {required String setBy}) async {
    final match = _match;
    if (match == null || state.saving) return;
    emit(state.copyWith(saving: true, errorMessage: () => null));
    final response = await _setBestPlayer(
      match: match,
      pick: (
        playerId: player.id,
        playerName: player.name,
        teamId: side == MatchSide.home ? match.homeTeamId : match.awayTeamId,
        votes: votesOf(player, side),
        totalVotes: state.totalVotes,
      ),
      setBy: setBy,
      season: _season,
    );
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(saving: false, errorMessage: () => failure.toString())),
      (updated) => emit(state.copyWith(saving: false, saved: updated)),
    );
  }

  /// "Voltar para a votação": apaga o craque manual.
  Future<void> clear() async {
    final match = _match;
    if (match == null || state.saving) return;
    emit(state.copyWith(saving: true, errorMessage: () => null));
    final response = await _setBestPlayer.clear(match: match, season: _season);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(saving: false, errorMessage: () => failure.toString())),
      (updated) => emit(state.copyWith(saving: false, saved: updated)),
    );
  }
}
