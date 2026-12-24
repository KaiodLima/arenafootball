import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';

/// Dados da partida editados pela engrenagem ("Editar partida").
///
/// [round]: fase (grupo ou mata-mata); nula = sem fase. [keepRound] = a folha
/// não mostrou o campo (amistoso): a fase e a rodada [matchday] gravadas
/// ficam como estão. [manualStart]: início automático desligado
/// (`inicioManual`); nulo = fica como está. [streamUrl]: link do YouTube já
/// normalizado (`YoutubeLink.normalize`); nulo = fica como está, vazio = sem
/// transmissão. [region]: região do jogo do amistoso (local); nula = fica
/// como está.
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
  String? region,
});

/// "Editar partida": grava só data, horário, duração, local, fase, rodada, o
/// início automático, o link da transmissão, a região do amistoso (o que o admin
/// e o organizador da competição podem mudar depois do cadastro). Devolve a
/// partida com os dados novos; sem mudança, não grava.
class UpdateMatchInfoUseCase {
  final IMatchesRepository _repository;

  UpdateMatchInfoUseCase(this._repository);

  /// Ids das regiões do amistoso que passa a ser no [venue]: o local, a
  /// região antiga (a de um dos times) e as que já estavam na lista. Com
  /// uma só, lista vazia (apaga o campo).
  static List<String> regionIdsFor(MatchDTO match, String venue) {
    final ids = <String>{
      RegionRegistry.idOf(venue),
      RegionRegistry.idOf(match.region),
      ...match.regionIds,
    }..remove('');
    return ids.length > 1 ? ids.toList() : const [];
  }

  Future<Either<Failure, MatchDTO>> call({required MatchDTO match, required MatchInfoEdit info, String? season}) async {
    final venue = info.region?.trim() ?? '';
    final regionChanged = venue.isNotEmpty && venue != match.region;
    final updated = match.copyWith(
      date: info.date.trim(),
      time: info.time.trim(),
      durationMinutes: info.durationMinutes,
      venue: info.venue.trim(),
      round: info.keepRound ? null : () => info.round,
      matchday: info.keepRound ? null : () => info.matchday,
      manualStart: info.manualStart,
      streamUrl: info.streamUrl?.trim(),
      region: regionChanged ? venue : null,
      regionIds: regionChanged ? regionIdsFor(match, venue) : null,
    );
    final same = updated.date == match.date &&
        updated.time == match.time &&
        updated.durationMinutes == match.durationMinutes &&
        updated.venue == match.venue &&
        updated.round == match.round &&
        updated.matchday == match.matchday &&
        updated.manualStart == match.manualStart &&
        updated.streamUrl == match.streamUrl &&
        !regionChanged;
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
      region: regionChanged ? updated.region : null,
      regionIds: regionChanged ? updated.regionIds : null,
      season: season,
    );
    return response.map((_) => updated);
  }
}
