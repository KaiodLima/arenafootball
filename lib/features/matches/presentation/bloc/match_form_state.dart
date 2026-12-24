import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_form_hints.dart';
import 'package:arena_soccer/features/matches/domain/usecases/create_match_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';

/// Primeiro dado que falta para cadastrar (erro mostrado na tela).
enum MatchFormMissing { teams, sameTeam, time }

/// Dados do formulário de partida. Sobrevive às transições
/// Editing → Submitting → Error/Success.
class MatchFormData extends Equatable {
  final List<String> regions;
  final String? selectedRegion;

  /// Times oferecidos: os participantes do campeonato escolhido (ou todos da
  /// região, se ele não tiver times marcados).
  final List<TeamDTO> teams;

  /// Todos os times da região (base para filtrar por campeonato).
  final List<TeamDTO> regionTeams;

  /// Todos os times da temporada (campeonato intermunicipal: times de fora
  /// da região).
  final List<TeamDTO> seasonTeams;

  /// Campeonatos da região na temporada atual.
  final List<ChampionshipDTO> championships;

  /// `id_campeonato` escolhido; nulo = sem campeonato (amistoso, ou região
  /// sem campeonato cadastrado).
  final int? championshipId;
  final String? homeTeam;
  final String? awayTeam;

  /// "dd/MM", como gravado nas partidas.
  final String date;

  /// "HH:mm".
  final String time;
  final String venue;

  /// Durações oferecidas no cadastro, em minutos.

  /// Duração em minutos (o fim = horário + duração).
  final int durationMinutes;

  /// O admin está digitando um local novo (fora das sugestões).
  final bool customVenue;

  /// Partidas já cadastradas na região (sugestões e conflitos).
  final List<MatchDTO> existing;

  /// Grupos do campeonato escolhido (campo "Fase").
  final List<GroupDTO> groups;

  /// Fase escolhida: grupo (conta na tabela dele) ou mata-mata; nula = sem fase.
  final MatchRound? round;

  /// O usuário escolheu a fase (a sugestão pelos times não muda mais).
  final bool roundManual;

  /// Rodada da competição (nula = sem rodada) e se o usuário escolheu na mão
  /// (senão, acompanha a sugestão pela data).
  final int? matchday;
  final bool matchdayManual;

  /// Partida de teste do admin: só o admin vê, pushes só para os admins.
  final bool isTest;

  /// Início automático desligado (`inicioManual`): a partida só fica AO VIVO
  /// quando o admin/organizador tocar em "Iniciar". Padrão pela configuração
  /// geral (`config/partidas`); [manualStartTouched] = o usuário mexeu.
  final bool manualStart;
  final bool manualStartTouched;

  const MatchFormData({
    this.regions = const [],
    this.selectedRegion,
    this.teams = const [],
    this.regionTeams = const [],
    this.seasonTeams = const [],
    this.championships = const [],
    this.championshipId,
    this.homeTeam,
    this.awayTeam,
    this.date = '',
    this.time = '',
    this.venue = '',
    this.durationMinutes = MatchDTO.defaultDurationMinutes,
    this.customVenue = false,
    this.existing = const [],
    this.groups = const [],
    this.round,
    this.roundManual = false,
    this.matchday,
    this.matchdayManual = false,
    this.isTest = false,
    this.manualStart = false,
    this.manualStartTouched = false,
  });

  /// O grupo [group] tem o time de nome [teamName]? Pelo id, com o nome de reserva.
  bool groupHasTeam(GroupDTO group, String? teamName) {
    if (teamName == null) return false;
    final id = teamIdOf(teamName);
    String fold(String v) => v.trim().toLowerCase();
    for (var i = 0; i < group.teams.length; i++) {
      final groupId = group.teamIdAt(i);
      // Pelo id quando os dois têm; senão pelo nome (grupo/time antigo).
      final same = groupId.isNotEmpty && id.isNotEmpty ? groupId == id : fold(group.teams[i]) == fold(teamName);
      if (same) return true;
    }
    return false;
  }

  /// Grupo que tem os dois times escolhidos (sugestão da fase).
  GroupDTO? get groupOfTeams => homeTeam == null || awayTeam == null
      ? null
      : groups.where((g) => groupHasTeam(g, homeTeam) && groupHasTeam(g, awayTeam)).firstOrNull;

  /// Grupo escolhido sem os dois times: a partida não conta na tabela.
  bool get roundMismatch {
    final current = round;
    if (current == null || !current.isGroup || homeTeam == null || awayTeam == null) return false;
    final group = groups.where((g) => g.id == current.groupId).firstOrNull;
    return group != null && !(groupHasTeam(group, homeTeam) && groupHasTeam(group, awayTeam));
  }

  /// O campo "Fase" aparece (há competição escolhida; amistoso não tem).
  bool get showsRound => championshipId != null && championshipId! > 0;

  /// Rodada sugerida pelas partidas do campeonato já cadastradas.
  int? get suggestedMatchday => MatchFormHints.suggestedMatchday(existing, championshipId: championshipId, date: date);

  bool get sameTeam => homeTeam != null && homeTeam == awayTeam;

  /// O admin escolheu "Sem campeonato" (a região tem campeonatos).
  bool get isFriendly => championshipId == null && championships.isNotEmpty;

  /// Times do campeonato [id] (todos da região se ele não marcou nenhum).
  /// Intermunicipal: os dele de qualquer região. Amistoso (a região tem
  /// campeonatos e nenhum foi escolhido): qualquer time da temporada.
  List<TeamDTO> teamsFor(int? id) {
    if (id == null && championships.isNotEmpty && seasonTeams.isNotEmpty) return seasonTeams;
    final championship = championships.where((c) => c.championshipId == id).firstOrNull;
    if (championship == null || championship.teams.isEmpty) return regionTeams;
    final base = championship.isIntermunicipal && seasonTeams.isNotEmpty ? seasonTeams : regionTeams;
    return base.where((t) => championship.hasTeam(id: t.id, name: t.name)).toList();
  }

  /// Região do time de nome [name] ('' se não achar).
  String regionOfTeam(String? name) {
    if (name == null) return '';
    for (final list in [teams, seasonTeams, regionTeams]) {
      for (final team in list) {
        if (team.name == name) return team.region;
      }
    }
    return '';
  }

  ChampionshipDTO? get selectedChampionship =>
      championships.where((c) => c.championshipId == championshipId).firstOrNull;

  /// Sede do campeonato escolhido ('' = amistoso ou campeonato sem região).
  String get hostRegion => championshipId == null ? '' : (selectedChampionship?.region ?? '').trim();

  /// Região gravada na partida: a sede do campeonato; no amistoso, a região
  /// escolhida no formulário (o local do jogo, mesmo que nenhum dos times
  /// seja dela); sem ela, a do mandante (ou do visitante). No campeonato, a
  /// região do filtro não conta (o intermunicipal de outra sede aparece em
  /// todas as regiões do filtro).
  String get matchRegion {
    if (championshipId != null) {
      if (hostRegion.isNotEmpty) return hostRegion;
    } else {
      final venue = (selectedRegion ?? '').trim();
      if (venue.isNotEmpty) return venue;
    }
    final current = selectedRegion ?? '';
    final regions = [regionOfTeam(homeTeam), regionOfTeam(awayTeam)].where((r) => r.isNotEmpty).toList();
    if (regions.isEmpty || regions.contains(current)) return current;
    return regions.first;
  }

  /// Regiões em que a partida aparece (nomes): a dela (sede/local do
  /// amistoso) e as dos dois times.
  List<String> get appearsIn =>
      {matchRegion, regionOfTeam(homeTeam), regionOfTeam(awayTeam)}.where((r) => r.isNotEmpty).toList();

  /// Ids das regiões da partida quando são mais de uma (vazio = região só):
  /// a partida aparece em todas.
  List<String> get regionIdsOfTeams {
    final ids = {for (final region in appearsIn) RegionRegistry.idOf(region)}..remove('');
    return ids.length > 1 ? ids.toList() : const [];
  }

  MatchFormMissing? get missing {
    if (!CreateMatchUseCase.isTeamValid(homeTeam) || !CreateMatchUseCase.isTeamValid(awayTeam)) {
      return MatchFormMissing.teams;
    }
    if (sameTeam) return MatchFormMissing.sameTeam;
    // Data vazia = "A definir": o horário também pode ficar a definir.
    if (date.isNotEmpty && time.isEmpty) return MatchFormMissing.time;
    return null;
  }

  bool get canSubmit => selectedRegion != null && missing == null;

  /// Id do time de nome [teamName] na lista carregada ('' se não achar).
  String teamIdOf(String? teamName) => TeamDirectory(teams).idOf(name: teamName ?? '');

  String? crestOf(String? teamName) {
    if (teamName == null) return null;
    for (final team in teams) {
      if (team.name == teamName) return team.imageUrl;
    }
    return null;
  }

  /// Cor principal ("#RRGGBB") do time de nome [teamName] ('' sem cor).
  String colorOf(String? teamName) {
    for (final team in teams) {
      if (team.name == teamName) return team.primaryColor;
    }
    return '';
  }

  List<String> get frequentTimes => MatchFormHints.frequentTimes(existing);

  List<String> get frequentVenues => MatchFormHints.frequentVenues(existing);

  /// Mesmo confronto já cadastrado no dia (pede confirmação antes de salvar).
  MatchDTO? get duplicate => MatchFormHints.duplicateOf(existing, home: homeTeam, away: awayTeam, date: date);

  List<MatchConflict> get conflicts => MatchFormHints.conflicts(
        existing,
        home: homeTeam,
        away: awayTeam,
        date: date,
        time: time,
        venue: venue,
      );

  /// Partida pronta para o UseCase (id, placar e campeonato são definidos lá).
  MatchDTO toMatch() => MatchDTO(
        homeTeam: homeTeam ?? '',
        awayTeam: awayTeam ?? '',
        homeTeamId: teamIdOf(homeTeam),
        awayTeamId: teamIdOf(awayTeam),
        date: date,
        time: time,
        venue: venue.trim(),
        durationMinutes: durationMinutes,
        region: matchRegion,
        championshipId: championshipId ?? 0,
        regionIds: regionIdsOfTeams,
        round: showsRound ? round : null,
        matchday: showsRound ? matchday : null,
        isTest: isTest,
        manualStart: manualStart,
      );

  MatchFormData copyWith({
    List<String>? regions,
    String? selectedRegion,
    List<TeamDTO>? teams,
    List<TeamDTO>? regionTeams,
    List<TeamDTO>? seasonTeams,
    List<ChampionshipDTO>? championships,
    int? Function()? championshipId,
    String? homeTeam,
    String? awayTeam,
    String? date,
    String? time,
    String? venue,
    int? durationMinutes,
    bool? customVenue,
    List<MatchDTO>? existing,
    List<GroupDTO>? groups,
    MatchRound? Function()? round,
    bool? roundManual,
    int? Function()? matchday,
    bool? matchdayManual,
    bool? isTest,
    bool? manualStart,
    bool? manualStartTouched,
    bool clearTeams = false,
  }) {
    return MatchFormData(
      regions: regions ?? this.regions,
      selectedRegion: selectedRegion ?? this.selectedRegion,
      teams: teams ?? this.teams,
      regionTeams: regionTeams ?? this.regionTeams,
      seasonTeams: seasonTeams ?? this.seasonTeams,
      championships: championships ?? this.championships,
      championshipId: championshipId != null ? championshipId() : this.championshipId,
      homeTeam: clearTeams ? null : (homeTeam ?? this.homeTeam),
      awayTeam: clearTeams ? null : (awayTeam ?? this.awayTeam),
      date: date ?? this.date,
      time: time ?? this.time,
      venue: venue ?? this.venue,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      customVenue: customVenue ?? this.customVenue,
      existing: existing ?? this.existing,
      groups: groups ?? this.groups,
      round: round != null ? round() : this.round,
      roundManual: roundManual ?? this.roundManual,
      matchday: matchday != null ? matchday() : this.matchday,
      matchdayManual: matchdayManual ?? this.matchdayManual,
      isTest: isTest ?? this.isTest,
      manualStart: manualStart ?? this.manualStart,
      manualStartTouched: manualStartTouched ?? this.manualStartTouched,
    );
  }

  @override
  List<Object?> get props => [
        regions,
        selectedRegion,
        teams,
        regionTeams,
        seasonTeams,
        championships,
        championshipId,
        homeTeam,
        awayTeam,
        date,
        time,
        venue,
        durationMinutes,
        customVenue,
        existing,
        groups,
        round,
        roundManual,
        matchday,
        matchdayManual,
        isTest,
        manualStart,
        manualStartTouched,
      ];
}

class MatchFormState extends Equatable {
  final MatchFormData form;

  const MatchFormState({this.form = const MatchFormData()});

  @override
  List<Object?> get props => [form];
}

class EditingMatchFormState extends MatchFormState {
  const EditingMatchFormState({super.form});
}

class SubmittingMatchFormState extends MatchFormState {
  const SubmittingMatchFormState({required super.form});
}

class SuccessMatchFormState extends MatchFormState {
  /// Sem conexão: ficou salva no aparelho e sobe quando a rede voltar.
  final bool offline;

  const SuccessMatchFormState({required super.form, this.offline = false});

  @override
  List<Object?> get props => [...super.props, offline];
}

class ErrorMatchFormState extends MatchFormState {
  final String errorMessage;

  /// Código do Firestore (`permission-denied`...), quando houver.
  final String? errorCode;

  const ErrorMatchFormState({required super.form, required this.errorMessage, this.errorCode});

  @override
  List<Object?> get props => [form, errorMessage, errorCode];
}
