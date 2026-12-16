import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/championships/domain/usecases/set_team_enrollment_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';

/// Times participantes do campeonato, na ordem cadastrada, com os dados da
/// coleção de times (escudo e link para o elenco). Time não encontrado (ex.:
/// renomeado) aparece só com o nome. Para quem gerencia: candidatos, inscrever
/// e tirar time e reler a competição depois de editada.
class ChampionshipDetailsCubit extends Cubit<List<TeamDTO>> {
  final GetTeamsCacheFirstUseCase getTeamsCacheFirstUseCase;
  final SetTeamEnrollmentUseCase? setTeamEnrollmentUseCase;
  final GetSeasonChampionshipsCacheFirstUseCase? getSeasonChampionshipsUseCase;

  /// Sem os dois opcionais (só leitura), a página não oferece as ações.
  ChampionshipDetailsCubit(
    this.getTeamsCacheFirstUseCase, {
    this.setTeamEnrollmentUseCase,
    this.getSeasonChampionshipsUseCase,
  }) : super(const []);

  Future<void> load(ChampionshipDTO championship) async {
    if (championship.teams.isEmpty) {
      emit(const []);
      return;
    }
    final fallback = [for (final name in championship.teams) TeamDTO(id: '', name: name)];
    emit(fallback);
    final season = championship.season.isEmpty ? null : championship.season;
    await for (final response in getTeamsCacheFirstUseCase(region: championship.region, season: season)) {
      if (isClosed) return;
      response.fold((_) => null, (teams) {
        // Pelo id quando o campeonato já tem ids; senão, pelo nome.
        final directory = TeamDirectory(teams);
        emit([
          for (var i = 0; i < fallback.length; i++)
            directory.resolve(
                  id: i < championship.teamIds.length ? championship.teamIds[i] : '',
                  name: fallback[i].name,
                ) ??
                fallback[i],
        ]);
      });
    }
  }

  /// Times que podem entrar no [championship]: os da sede (municipal) ou de
  /// todas as regiões (intermunicipal), da temporada dele, menos os inscritos.
  Future<Either<Failure, List<TeamDTO>>> candidates(ChampionshipDTO championship) async {
    final municipal = championship.scope != ChampionshipScope.intermunicipal;
    final response = await getTeamsCacheFirstUseCase(
      region: municipal ? championship.region : null,
      season: championship.season.isEmpty ? null : championship.season,
    ).last;
    return response.map((teams) => [
          for (final team in teams)
            if (!championship.hasTeam(id: team.id, name: team.name)) team,
        ]);
  }

  /// Inscreve ou tira o [team]; com sucesso, recarrega a grade pela
  /// competição nova (devolvida para a página).
  Future<Either<Failure, ChampionshipDTO>> setEnrollment(
    ChampionshipDTO championship,
    TeamDTO team, {
    required bool enrolled,
  }) async {
    final response = await setTeamEnrollmentUseCase!(championship: championship, team: team, enrolled: enrolled);
    if (response.isRight && !isClosed) await load(response.right);
    return response;
  }

  /// A competição relida da temporada [season] (depois do "Editar
  /// competição"); nula se não achou ou deu erro (a tela fica como está).
  Future<ChampionshipDTO?> reloadChampionship(ChampionshipDTO championship, String season) async {
    final useCase = getSeasonChampionshipsUseCase;
    if (useCase == null) return null;
    final response = await useCase(season, force: true).last;
    final updated = response.fold(
      (_) => null,
      (list) => list.where((c) => c.id == championship.id).firstOrNull,
    );
    if (updated != null && !isClosed) await load(updated);
    return updated;
  }
}
