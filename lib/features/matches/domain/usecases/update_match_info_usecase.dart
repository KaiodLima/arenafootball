import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';

/// Dados da partida editados pela engrenagem ("Editar partida").
///
/// [round]: fase (grupo ou mata-mata); nula = sem fase. [keepRound] = a folha
/// não mostrou o campo (amistoso): a fase e a rodada [matchday] gravadas
/// ficam como estão. [manualStart]: início automático desligado
/// (`inicioManual`); nulo = fica como está. [streamUrl]: link do YouTube já
/// normalizado (`YoutubeLink.normalize`); nulo = fica como está, vazio = sem
/// transmissão.
typedef MatchInfoEdit = ({
  String date,
  String time,
  int durationMinutes,
  String venue,
  MatchRound? round,
  int? matchday,
  bool keepRound,
  bool? manualStart,
  String? streamUrl,
});

/// "Editar partida": grava só data, horário, duração, local, fase, rodada, o
/// início automático, o link da transmissão (o que o admin
/// e o organizador da competição podem mudar depois do cadastro). Devolve a
/// partida com os dados novos; sem mudança, não grava.
class UpdateMatchInfoUseCase {
  final IMatchesRepository _repository;

  UpdateMatchInfoUseCase(this._repository);

  Future<Either<Failure, MatchDTO>> call({required MatchDTO match, required MatchInfoEdit info, String? season}) async {
    final updated = match.copyWith(
      date: info.date.trim(),
      time: info.time.trim(),
      durationMinutes: info.durationMinutes,
      venue: info.venue.trim(),
      round: info.keepRound ? null : () => info.round,
      matchday: info.keepRound ? null : () => info.matchday,
      manualStart: info.manualStart,
      streamUrl: info.streamUrl?.trim(),
    );
    final same = updated.date == match.date &&
        updated.time == match.time &&
        updated.durationMinutes == match.durationMinutes &&
        updated.venue == match.venue &&
        updated.round == match.round &&
        updated.matchday == match.matchday &&
        updated.manualStart == match.manualStart &&
        updated.streamUrl == match.streamUrl;
    if (same) return Right(match);
    final response = await _repository.updateMatchInfo(
      matchId: match.id,
      date: updated.date,
      time: updated.time,
      durationMinutes: updated.durationMinutes,
      venue: updated.venue,
      round: updated.round,
      writeRound: updated.round != match.round,
      matchday: updated.matchday,
      writeMatchday: updated.matchday != match.matchday,
      manualStart: updated.manualStart != match.manualStart ? updated.manualStart : null,
      streamUrl: updated.streamUrl != match.streamUrl ? updated.streamUrl : null,
      season: season,
    );
    return response.map((_) => updated);
  }
}
