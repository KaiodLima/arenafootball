import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_match_usecase.dart';
import 'package:arena_soccer/features/voting/domain/match_vote_ref.dart';
import 'package:arena_soccer/features/voting/domain/usecases/get_elected_player_usecase.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_state.dart';

/// Apura a votação de uma partida e carrega o eleito.
class ElectedPlayerCubit extends Cubit<ElectedPlayerState> {
  final GetElectedPlayerUseCase getElectedPlayerUseCase;

  /// Lê a partida completa pelo id (nulo = usa a recebida; prévia e testes).
  final WatchMatchUseCase? watchMatchUseCase;

  ElectedPlayerCubit(this.getElectedPlayerUseCase, [this.watchMatchUseCase]) : super(const LoadingElectedPlayerState());

  /// A partida inteira (craque manual, escalação e súmula): quem abre pelo
  /// card do feed só tem os dados do card. Falha ou não achada = a [match].
  Future<MatchDTO> _fullMatch(MatchDTO match, String season) async {
    final watch = watchMatchUseCase;
    if (watch == null || match.id.isEmpty) return match;
    final response = await watch(matchId: match.id, season: season).first;
    return response.fold((_) => match, (found) => found ?? match);
  }

  /// [force]: votos de agora, sem o cache (prévia de quem gerencia).
  Future<void> load({required MatchDTO match, required String season, bool force = false}) async {
    emit(const LoadingElectedPlayerState());
    final full = await _fullMatch(match, season);
    if (isClosed) return;
    final response = await getElectedPlayerUseCase(MatchVoteRef.of(full, season), force: force);
    if (isClosed) return;
    response.fold(
      (failure) => emit(ErrorElectedPlayerState(errorMessage: failure.toString())),
      (result) => emit(SuccessElectedPlayerState(result: result, match: full)),
    );
  }
}
