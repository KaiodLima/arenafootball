import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/bloc/team_players_state.dart';
import 'package:arena_soccer/features/voting/data/dtos/vote_dto.dart';

/// Elencos dos dois times, o jogador escolhido, o voto atual do usuário e o
/// recorte da tela (time exibido e busca). Sobrevive a todas as transições.
class VoteBestPlayerState extends Equatable {
  final List<PlayerDTO> homePlayers;
  final List<PlayerDTO> awayPlayers;

  /// Jogador escolhido (nome + time); nulo enquanto ninguém foi tocado.
  final PlayerDTO? selected;

  /// Voto já gravado do usuário nesta partida; nulo se não votou (ou convidado).
  final VoteDTO? myVote;

  /// Elenco exibido: visitante (true) ou mandante (false).
  final bool showAway;
  final String query;
  final String homeCrest;
  final String awayCrest;

  /// Votação pausada por quem gerencia a partida (`votacaoPausada`): não
  /// envia voto até retomar.
  final bool votingPaused;

  const VoteBestPlayerState({
    this.homePlayers = const [],
    this.awayPlayers = const [],
    this.selected,
    this.myVote,
    this.showAway = false,
    this.query = '',
    this.homeCrest = '',
    this.awayCrest = '',
    this.votingPaused = false,
  });

  bool isSelected(PlayerDTO player) => selected?.id == player.id && selected?.team == player.team;

  /// O voto é gravado por nome + time (não há id do jogador no voto).
  bool isMyVote(PlayerDTO player) => myVote != null && myVote!.playerName == player.name && myVote!.team == player.team;

  /// O jogador escolhido já é o voto gravado (votar de novo não muda nada).
  bool get selectedIsMyVote => selected != null && isMyVote(selected!);

  /// Elenco do time exibido, filtrado pela busca (sem diferenciar acento/caixa).
  List<PlayerDTO> get visiblePlayers {
    final players = showAway ? awayPlayers : homePlayers;
    final term = foldForSearch(query.trim());
    if (term.isEmpty) return players;
    return players.where((p) => foldForSearch(p.name).contains(term)).toList();
  }

  /// Elenco do time exibido sem a busca (vazio = elenco não cadastrado).
  List<PlayerDTO> get currentSquad => showAway ? awayPlayers : homePlayers;

  @override
  List<Object?> get props =>
      [homePlayers, awayPlayers, selected, myVote, showAway, query, homeCrest, awayCrest, votingPaused];
}

class LoadingVoteBestPlayerState extends VoteBestPlayerState {
  const LoadingVoteBestPlayerState({
    super.homePlayers,
    super.awayPlayers,
    super.selected,
    super.myVote,
    super.showAway,
    super.query,
    super.homeCrest,
    super.awayCrest,
    super.votingPaused,
  });
}

class ReadyVoteBestPlayerState extends VoteBestPlayerState {
  const ReadyVoteBestPlayerState({
    super.homePlayers,
    super.awayPlayers,
    super.selected,
    super.myVote,
    super.showAway,
    super.query,
    super.homeCrest,
    super.awayCrest,
    super.votingPaused,
  });
}

class SubmittingVoteBestPlayerState extends VoteBestPlayerState {
  const SubmittingVoteBestPlayerState({
    super.homePlayers,
    super.awayPlayers,
    super.selected,
    super.myVote,
    super.showAway,
    super.query,
    super.homeCrest,
    super.awayCrest,
    super.votingPaused,
  });
}

/// Voto gravado (em [selected], que agora também é o [myVote]).
class SuccessVoteBestPlayerState extends VoteBestPlayerState {
  const SuccessVoteBestPlayerState({
    super.homePlayers,
    super.awayPlayers,
    required super.selected,
    super.myVote,
    super.showAway,
    super.query,
    super.homeCrest,
    super.awayCrest,
    super.votingPaused,
  });
}

class ErrorVoteBestPlayerState extends VoteBestPlayerState {
  final String errorMessage;

  /// `code` da falha (ex.: [CastVoteUseCase.loginRequiredCode]) para a tela
  /// escolher o texto traduzido.
  final String? errorCode;

  const ErrorVoteBestPlayerState({
    required this.errorMessage,
    this.errorCode,
    super.homePlayers,
    super.awayPlayers,
    super.selected,
    super.myVote,
    super.showAway,
    super.query,
    super.homeCrest,
    super.awayCrest,
    super.votingPaused,
  });

  @override
  List<Object?> get props => [...super.props, errorMessage, errorCode];
}

/// Lista da votação agrupada por posição (goleiros → atacantes, sem posição
/// no fim); dentro do setor, por nome. Seção vazia não aparece.
List<({PlayerPosition? position, List<PlayerDTO> players})> votingSections(List<PlayerDTO> players) {
  final byOrder = <int, List<PlayerDTO>>{};
  for (final p in players) {
    byOrder.putIfAbsent(positionOrder(p), () => []).add(p);
  }
  final orders = byOrder.keys.toList()..sort();
  return [
    for (final o in orders)
      (
        position: o < PlayerPosition.values.length ? PlayerPosition.values[o] : null,
        players: byOrder[o]!..sort((a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name))),
      ),
  ];
}
