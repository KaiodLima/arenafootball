import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/domain/match_date_picker.dart';
import 'package:arena_soccer/features/matches/data/datasources/matches_datasource.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/championship_groups_usecases.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_region_championship_cache_first_usecase.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_region_championships_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_form_hints.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/create_match_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_cubit.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';
import 'package:arena_soccer/features/matches/domain/usecases/match_settings_usecases.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_state.dart';
import 'package:arena_soccer/features/regions/domain/usecases/get_regions_cache_first_usecase.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_cached_region_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_region_matches_cache_usecase.dart';

const _existing = [
  MatchDTO(
      homeTeam: 'Lava Jato',
      awayTeam: 'Volta',
      date: '18/10',
      time: '16:45',
      venue: 'Arena Orlandão',
      region: 'Floresta'),
  MatchDTO(
      homeTeam: 'X-9',
      awayTeam: 'Risadinha',
      date: '18/10',
      time: '15:45',
      venue: 'Arena Orlandão',
      region: 'Floresta'),
  MatchDTO(
      homeTeam: 'Riacho',
      awayTeam: 'Nova Era',
      date: '19/10',
      time: '15:45',
      venue: 'Campo do Riacho',
      region: 'Floresta'),
  MatchDTO(homeTeam: 'A', awayTeam: 'B', date: '19/10', time: '17:45', venue: 'Arena Orlandão', region: 'Santo inacio'),
];

/// Partidas da região sem cache (o fake não guarda nada): sempre lê o repositório.
GetRegionMatchesCacheFirstUseCase _regionMatches(IMatchesRepository repository) => GetRegionMatchesCacheFirstUseCase(
      GetRegionMatchesUseCase(repository),
      GetCachedRegionMatchesUseCase(repository),
      SaveRegionMatchesCacheUseCase(repository),
    );

class _FakeRepository implements IMatchesRepository {
  @override
  Future<Either<Failure, CachedValue<List<MatchDTO>>?>> getCachedRegionMatches(
          {required String region, String? season}) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> saveRegionMatchesCache(List<MatchDTO> matches,
          {required String region, String? season}) async =>
      const Right(null);

  @override
  Future<void> deleteRegionMatchesCache() async {}

  final created = <MatchDTO>[];
  final seasons = <String?>[];

  /// Simula a gravação na fila (sem conexão).
  bool offline = false;

  @override
  Stream<Either<Failure, List<MatchDTO>>> watchMatches({String? season, String? region, int? championshipId}) =>
      Stream.value(const Right(_existing));

  @override
  Future<Either<Failure, void>> createMatch(MatchDTO match, {String? season}) async {
    created.add(match);
    seasons.add(season);
    if (offline) return Left(ErrorWithMessage('fila', code: MatchesDataSource.queuedCode));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> updateScore({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? season,
  }) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> deleteMatch({required String matchId, String? season}) async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Either<Failure, void>> setVotingOpen({required String matchId, required bool isOpen, String? season}) async =>
      const Right(null);
}

class _FakeChampionship implements GetRegionChampionshipCacheFirstUseCase {
  /// Campeonato cadastrado da região (nulo = ainda não cadastrado).
  ChampionshipDTO? registered;

  @override
  Stream<Either<Failure, ChampionshipDTO?>> call(
          {required String region, required String season, bool force = false}) =>
      Stream.value(Right(registered));
}

class _FakeRegions implements GetRegionsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<String>>> names({bool force = false}) async => const Right(['Floresta', 'Santo inacio']);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeChampionships implements GetRegionChampionshipsCacheFirstUseCase {
  List<ChampionshipDTO> list = const [];

  @override
  Stream<Either<Failure, List<ChampionshipDTO>>> call({
    required String region,
    required String season,
    bool force = false,
  }) =>
      Stream.value(Right(list));
}

class _FakeTeams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.fromFuture(_load(region: region, season: season));

  Future<Either<Failure, List<TeamDTO>>> _load({String? region, String? season}) async => Right([
        const TeamDTO(id: '1', name: 'Lava Jato'),
        const TeamDTO(id: '2', name: 'Volta'),
        const TeamDTO(id: '3', name: 'Riacho'),
        // Sem região = todos da temporada: inclui um de outra região.
        if (region == null) const TeamDTO(id: '9', name: 'Furacão', region: 'Colonia'),
      ]);
}

void main() {
  group('MatchFormHints', () {
    final floresta = _existing.where((m) => m.region == 'Floresta').toList();

    test('horários mais usados em ordem cronológica e locais por frequência', () {
      expect(MatchFormHints.frequentTimes(floresta), ['15:45', '16:45']);
      expect(MatchFormHints.frequentVenues(floresta), ['Arena Orlandão', 'Campo do Riacho']);
    });

    test('conflito: time já joga no dia', () {
      final conflicts = MatchFormHints.conflicts(
        floresta,
        home: 'Lava Jato',
        away: 'Riacho',
        date: '18/10',
        time: '19:00',
        venue: 'Campo X',
      );
      expect(conflicts, const [
        MatchConflict(type: MatchConflictType.teamSameDay, subject: 'Lava Jato', times: ['16:45'])
      ]);
    });

    test('conflito: local ocupado no mesmo horário (sem diferenciar caixa)', () {
      final conflicts = MatchFormHints.conflicts(
        floresta,
        home: 'C',
        away: 'D',
        date: '18/10',
        time: '15:45',
        venue: 'arena orlandão',
      );
      expect(conflicts.single.type, MatchConflictType.venueTaken);
    });

    test('dia da data "dd/MM": o ano mais perto de hoje', () {
      final today = DateTime(2026, 12, 16);
      expect(MatchDatePicker.dayOf('19/12', today), DateTime(2026, 12, 19));
      expect(MatchDatePicker.dayOf('05/01', today), DateTime(2027, 1, 5));
      expect(MatchDatePicker.dayOf('05/01/2026', today), DateTime(2026, 1, 5));
      expect(MatchDatePicker.dayOf('31/02', today), isNull);
      expect(MatchDatePicker.dayOf('', today), isNull);
    });
  });

  group('MatchFormData', () {
    test('duração: começa em 90, vai para a partida e para o doc (com o status manual)', () {
      expect(const MatchFormData().durationMinutes, 90);
      final match = const MatchFormData(homeTeam: 'Volta', awayTeam: 'Riacho').copyWith(durationMinutes: 60).toMatch();
      expect(match.durationMinutes, 60);
      expect(match.toMap()['duracao'], 60);
      expect(match.toMap().containsKey('status'), isFalse);
      expect(match.copyWith(manualStatus: MatchManualStatus.live).toMap()['status'], 'andamento');
      expect(MatchManualStatus.fromKey('encerrada'), MatchManualStatus.finished);
      expect(MatchManualStatus.fromKey(''), MatchManualStatus.none);
    });

    test('primeiro campo faltante', () {
      expect(const MatchFormData().missing, MatchFormMissing.teams);
      expect(const MatchFormData(homeTeam: 'Volta', awayTeam: 'Volta').missing, MatchFormMissing.sameTeam);
      // Data a definir: o horário também pode ficar a definir.
      expect(const MatchFormData(homeTeam: 'Volta', awayTeam: 'Riacho').missing, isNull);
      expect(const MatchFormData(homeTeam: 'Volta', awayTeam: 'Riacho', date: '18/10').missing, MatchFormMissing.time);
      expect(
        const MatchFormData(homeTeam: 'Volta', awayTeam: 'Riacho', date: '18/10', time: '16:45', selectedRegion: 'F')
            .canSubmit,
        isTrue,
      );
    });
  });

  group('MatchFormCubit', () {
    late _FakeRepository repository;
    late _FakeChampionship championship;
    late MatchFormCubit cubit;

    setUp(() async {
      repository = _FakeRepository();
      championship = _FakeChampionship();
      cubit = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        _FakeChampionships(),
      );
      await cubit.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
    });

    test('organizador: competição fixa, só os times inscritos e sem amistoso', () async {
      // A região tem outro campeonato; o do organizador é o único oferecido.
      final championships = _FakeChampionships()
        ..list = const [ChampionshipDTO(id: 'x', championshipId: 3, title: 'Outra')];
      final organizer = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        championships,
      );
      const mine = ChampionshipDTO(
        id: 'm',
        championshipId: 11,
        title: 'Copa Sol',
        region: 'Floresta',
        teams: ['Volta', 'Riacho'],
        teamIds: ['2', '3'],
        season: '2025',
      );
      await organizer.loadForChampionship(mine, now: DateTime(2026, 10, 18));
      final form = organizer.state.form;
      expect(form.selectedRegion, 'Floresta');
      expect(form.championships.map((c) => c.championshipId), [11]);
      expect(form.championshipId, 11);
      expect(form.isFriendly, isFalse);
      expect(form.teams.map((t) => t.name), ['Volta', 'Riacho']);

      organizer.selectTime('19:00');
      await organizer.submit();
      final created = repository.created.last;
      expect(created.championshipId, 11);
      expect({created.homeTeamId, created.awayTeamId}, {'2', '3'});
      expect(repository.seasons.last, '2025', reason: 'a temporada do campeonato, não a atual');
      await organizer.close();
    });

    test('partida de teste: a chave grava "teste" na partida criada', () async {
      cubit.setTest(true);
      cubit.selectTime('19:30');
      await cubit.submit();
      expect(repository.created.last.isTest, isTrue);
      expect(repository.created.last.toMap()['teste'], isTrue);
    });

    test('início automático: padrão pela configuração geral e a chave grava "inicioManual"', () async {
      // Sem a configuração (testes antigos): automático.
      expect(cubit.state.form.manualStart, isFalse);
      final manual = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        _FakeChampionships(),
        null,
        _FakeMatchSettings(const MatchSettingsDTO(autoStart: false)),
      );
      await manual.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
      expect(manual.state.form.manualStart, isTrue, reason: 'config/partidas.inicioAutomatico = false');
      manual.selectTime('19:30');
      await manual.submit();
      expect(repository.created.last.manualStart, isTrue);
      expect(repository.created.last.toMap()['inicioManual'], isTrue);

      // A chave da tela vale mais que o padrão.
      manual.setAutoStart(true);
      expect(manual.state.form.manualStart, isFalse);
      expect(manual.state.form.manualStartTouched, isTrue);
      await manual.close();

      // Configuração ligada: automático, sem o campo.
      final auto = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        _FakeChampionships(),
        null,
        _FakeMatchSettings(const MatchSettingsDTO()),
      );
      await auto.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
      expect(auto.state.form.manualStart, isFalse);
      auto.selectTime('20:30');
      await auto.submit();
      expect(repository.created.last.toMap().containsKey('inicioManual'), isFalse);
      await auto.close();
    });

    test('sem conexão: libera o formulário para o próximo registro', () async {
      repository.offline = true;
      cubit.selectTime('20:00');
      await cubit.submit();
      final state = cubit.state;
      expect(state, isA<SuccessMatchFormState>());
      expect((state as SuccessMatchFormState).offline, isTrue);
      expect(state.form.homeTeam, isNull, reason: 'times limpos para a próxima');
      expect(state.form.time, '20:00', reason: 'data/hora/local ficam');
    });

    test('duplicata: mesmo confronto no dia, em qualquer mando', () {
      const list = [MatchDTO(homeTeam: 'Lava Jato', awayTeam: 'Volta', date: '18/10', time: '15:00')];
      expect(MatchFormHints.duplicateOf(list, home: 'Volta', away: 'Lava Jato', date: '18/10'), isNotNull);
      expect(MatchFormHints.duplicateOf(list, home: 'Volta', away: 'Lava Jato', date: '19/10'), isNull);
      expect(MatchFormHints.duplicateOf(list, home: 'Volta', away: 'Riacho', date: '18/10'), isNull);
    });

    test('vários campeonatos: times do escolhido e id gravado na partida', () async {
      final championships = _FakeChampionships()
        ..list = const [
          ChampionshipDTO(id: 'a', championshipId: 5, title: 'Society', teams: ['Volta', 'Riacho']),
          ChampionshipDTO(id: 'b', championshipId: 6, title: 'Futsal'),
        ];
      final multi = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        championships,
      );
      await multi.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
      expect(multi.state.form.championshipId, 5);
      expect(multi.state.form.teams.map((t) => t.name), ['Volta', 'Riacho']);

      // Campeonato sem times marcados: todos da região.
      multi.selectChampionship(6);
      expect(multi.state.form.teams.length, 3);

      multi
        ..selectTime('20:00')
        ..selectHomeTeam('Lava Jato')
        ..selectAwayTeam('Volta');
      await multi.submit();
      expect(repository.created.last.championshipId, 6);

      // Amistoso: qualquer time da temporada, de qualquer região.
      multi.selectChampionship(null);
      expect(multi.state.form.teams.map((t) => t.name), contains('Furacão'));
      multi
        ..selectHomeTeam('Lava Jato')
        ..selectAwayTeam('Furacão');
      expect(multi.state.form.toMatch().awayTeamId, '9');
      await multi.close();
    });

    test('região sem campeonatos: sem campeonato continua só com os times da região', () {
      expect(cubit.state.form.teamsFor(null).map((t) => t.name), isNot(contains('Furacão')));
    });

    test('carrega a região: data de hoje, times e local mais usado', () {
      final form = cubit.state.form;
      expect(form.date, '18/10');
      expect([form.homeTeam, form.awayTeam], ['Lava Jato', 'Riacho']);
      expect(form.venue, 'Arena Orlandão');
      expect(form.existing.length, 3);
    });

    test('inverte o mando', () {
      cubit.swapTeams();
      expect([cubit.state.form.homeTeam, cubit.state.form.awayTeam], ['Riacho', 'Lava Jato']);
    });

    test('cadastra, mantém data/hora/local, limpa os times e passa a contar no conflito', () async {
      cubit.selectAwayTeam('Volta');
      cubit.selectTime('19:00');
      await cubit.submit();

      expect(repository.created.single.homeTeam, 'Lava Jato');
      expect(repository.created.single.championshipId, 1);
      final form = cubit.state.form;
      expect(cubit.state, isA<SuccessMatchFormState>());
      expect([form.homeTeam, form.awayTeam], [null, null]);
      expect([form.date, form.time, form.venue], ['18/10', '19:00', 'Arena Orlandão']);
      expect(form.existing.length, 4);
    });

    test('duração livre: 105 min vai para a partida; fora do limite, limitada', () async {
      cubit.selectAwayTeam('Volta');
      cubit.selectTime('19:00');
      cubit.selectDuration(105);
      expect(cubit.state.form.durationMinutes, 105);
      cubit.selectDuration(500);
      expect(cubit.state.form.durationMinutes, 180);
      cubit.selectDuration(105);
      await cubit.submit();
      expect(repository.created.single.toMap()['duracao'], 105);
    });

    test('data a definir: cadastra com a data e o horário vazios', () async {
      cubit.selectAwayTeam('Volta');
      cubit.selectDate(null);
      cubit.selectTime('');
      expect(cubit.state.form.missing, isNull);
      await cubit.submit();
      expect(repository.created.single.date, '');
      expect(repository.created.single.time, '');
      expect(repository.created.single.toMap()['data'], '');
    });

    test('local novo digitado', () {
      cubit.startCustomVenue();
      cubit.changeVenue('Campo Novo');
      expect(cubit.state.form.customVenue, isTrue);
      expect(cubit.state.form.toMatch().venue, 'Campo Novo');
    });
  });

  group('CreateMatchUseCase', () {
    const match = MatchDTO(homeTeam: 'Lava Jato', awayTeam: 'Volta', region: 'Floresta');

    test('usa o id do campeonato cadastrado da região', () async {
      final repository = _FakeRepository();
      final championship = _FakeChampionship()
        ..registered = const ChampionshipDTO(id: 'c', championshipId: 7, region: 'Floresta');
      await CreateMatchUseCase(repository, championship)(match);
      expect(repository.created.single.championshipId, 7);
    });

    test('sem campeonato cadastrado, cai na tabela fixa', () async {
      final repository = _FakeRepository();
      await CreateMatchUseCase(repository, _FakeChampionship())(match);
      expect(repository.created.single.championshipId, 1);
    });
  });

  test('intermunicipal: times de outra região e a partida vai para as duas regiões', () {
    RegionRegistry.configure(const [RegionRef(id: 'fl', name: 'Floresta'), RegionRef(id: 'si', name: 'Santo inacio')]);
    addTearDown(RegionRegistry.reset);
    const lavaJato = TeamDTO(id: '1', name: 'Lava Jato', region: 'Floresta');
    const parceiros = TeamDTO(id: '3', name: 'Parceiros', region: 'Santo inacio');
    const form = MatchFormData(
      selectedRegion: 'Floresta',
      regionTeams: [lavaJato],
      seasonTeams: [lavaJato, parceiros],
      championships: [
        ChampionshipDTO(
          id: 'c',
          championshipId: 5,
          teams: ['Lava Jato', 'Parceiros'],
          teamIds: ['1', '3'],
          scope: ChampionshipScope.intermunicipal,
        ),
        ChampionshipDTO(id: 'm', championshipId: 6, teams: ['Lava Jato', 'Parceiros'], teamIds: ['1', '3']),
      ],
    );
    expect(form.teamsFor(5).map((t) => t.name), ['Lava Jato', 'Parceiros']);
    // Municipal: só os da região, mesmo que a lista tenha outros.
    expect(form.teamsFor(6).map((t) => t.name), ['Lava Jato']);

    final match = form
        .copyWith(teams: form.teamsFor(5), championshipId: () => 5, homeTeam: 'Lava Jato', awayTeam: 'Parceiros')
        .toMatch();
    expect(match.regionIds.toSet(), {'fl', 'si'});
    expect(form.copyWith(teams: [lavaJato], homeTeam: 'Lava Jato', awayTeam: 'Lava Jato').toMatch().regionIds, isEmpty);
  });

  test('região da partida: sede do campeonato e times, não a do filtro', () {
    RegionRegistry.configure(const [RegionRef(id: 'fl', name: 'Floresta'), RegionRef(id: 'co', name: 'Colônia')]);
    addTearDown(RegionRegistry.reset);
    const pucas = TeamDTO(id: '1', name: 'Puças', region: 'Colônia');
    const invasao = TeamDTO(id: '2', name: 'Invasão', region: 'Colônia');
    const lavaJato = TeamDTO(id: '3', name: 'Lava Jato', region: 'Floresta');
    const copaVerde = ChampionshipDTO(
      id: 'cv',
      championshipId: 8,
      title: 'Copa Verde',
      region: 'Colônia',
      teams: ['Puças', 'Invasão', 'Lava Jato'],
      teamIds: ['1', '2', '3'],
      scope: ChampionshipScope.intermunicipal,
    );
    // Formulário em Floresta, Copa Verde (sede Colônia), dois times de Colônia.
    const form = MatchFormData(
      selectedRegion: 'Floresta',
      regionTeams: [lavaJato],
      seasonTeams: [pucas, invasao, lavaJato],
      championships: [copaVerde],
      championshipId: 8,
    );
    final local = form.copyWith(homeTeam: 'Puças', awayTeam: 'Invasão');
    expect(local.toMatch().region, 'Colônia');
    expect(local.toMatch().regionIds, isEmpty);
    expect(local.appearsIn, ['Colônia']);

    // Colônia × Floresta pela Copa Verde: as duas.
    final mixed = form.copyWith(homeTeam: 'Puças', awayTeam: 'Lava Jato');
    expect(mixed.toMatch().region, 'Colônia');
    expect(mixed.toMatch().regionIds.toSet(), {'co', 'fl'});

    // Amistoso de dois times de Colônia com o filtro em Floresta: o jogo é
    // em Floresta (local) e aparece também em Colônia.
    final friendly = local.copyWith(championshipId: () => null);
    expect(friendly.toMatch().region, 'Floresta');
    expect(friendly.toMatch().regionIds.toSet(), {'fl', 'co'});

    // Municipal da região do filtro: como antes.
    const florestaCup = ChampionshipDTO(id: 'fc', championshipId: 9, region: 'Floresta');
    final municipal = const MatchFormData(
      selectedRegion: 'Floresta',
      regionTeams: [lavaJato],
      championships: [florestaCup],
      championshipId: 9,
    ).copyWith(homeTeam: 'Lava Jato', awayTeam: 'Lava Jato');
    expect(municipal.toMatch().region, 'Floresta');
    expect(municipal.toMatch().regionIds, isEmpty);
  });

  test('amistoso: a região escolhida é o local do jogo e conta junto com as dos times', () {
    RegionRegistry.configure(const [
      RegionRef(id: 'fl', name: 'Floresta'),
      RegionRef(id: 'si', name: 'Santo inacio'),
      RegionRef(id: 'co', name: 'Colônia'),
    ]);
    addTearDown(RegionRegistry.reset);
    const santo = TeamDTO(id: '1', name: 'Santo FC', region: 'Santo inacio');
    const colonia = TeamDTO(id: '2', name: 'Colônia FC', region: 'Colônia');
    const base = MatchFormData(
      seasonTeams: [santo, colonia],
      championships: [ChampionshipDTO(id: 'x', championshipId: 3, region: 'Floresta')],
      homeTeam: 'Santo FC',
      awayTeam: 'Colônia FC',
    );
    // Floresta, sem nenhum time de lá: Floresta + as duas regiões dos times.
    final floresta = base.copyWith(selectedRegion: 'Floresta');
    expect(floresta.matchRegion, 'Floresta');
    expect(floresta.appearsIn, ['Floresta', 'Santo inacio', 'Colônia']);
    expect(floresta.toMatch().region, 'Floresta');
    expect(floresta.toMatch().regionIds.toSet(), {'fl', 'si', 'co'});
    // Região de um dos times: as duas, como antes.
    final santoInacio = base.copyWith(selectedRegion: 'Santo inacio');
    expect(santoInacio.matchRegion, 'Santo inacio');
    expect(santoInacio.toMatch().regionIds.toSet(), {'si', 'co'});
    // Sem região escolhida: a do mandante.
    expect(base.matchRegion, 'Santo inacio');
    // Campeonato: a sede, não o filtro.
    final cup = floresta.copyWith(
      championships: const [ChampionshipDTO(id: 'c', championshipId: 4, region: 'Colônia')],
      championshipId: () => 4,
    );
    expect(cup.matchRegion, 'Colônia');
  });

  group('campeonato da partida', () {
    test('um campeonato já vem escolhido; amistoso grava 0 sem a tabela fixa e com os ids dos times', () async {
      final repository = _FakeRepository();
      final championship = _FakeChampionship()
        ..registered = const ChampionshipDTO(id: 'r', championshipId: 9, region: 'Floresta');
      final championships = _FakeChampionships()
        ..list = const [
          ChampionshipDTO(
              id: 'c', championshipId: 5, title: 'Copa', teams: ['Lava Jato', 'Volta'], teamIds: ['1', '2']),
        ];
      final cubit = MatchFormCubit(
        CreateMatchUseCase(repository, championship),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        championships,
      );
      await cubit.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
      expect(cubit.state.form.championshipId, 5);
      expect(cubit.state.form.teams.map((t) => t.name), ['Lava Jato', 'Volta']);

      // Amistoso: todos os times da temporada (de qualquer região); os escolhidos continuam.
      cubit.selectChampionship(null);
      expect(cubit.state.form.isFriendly, isTrue);
      expect(cubit.state.form.teams.length, 4);
      expect([cubit.state.form.homeTeam, cubit.state.form.awayTeam], ['Lava Jato', 'Volta']);

      cubit
        ..selectTime('16:00')
        ..selectVenue('Campo');
      await cubit.submit();
      final created = repository.created.single;
      expect(created.championshipId, 0);
      expect([created.homeTeamId, created.awayTeamId], ['1', '2']);
      await cubit.close();
    });
  });

  group('Fase da partida', () {
    const copa = ChampionshipDTO(
      id: 'c',
      championshipId: 7,
      title: 'Copa Verde',
      region: 'Floresta',
      teams: ['Lava Jato', 'Volta', 'Riacho'],
      teamIds: ['1', '2', '3'],
    );

    Future<(MatchFormCubit, _FakeRepository)> build() async {
      final repository = _FakeRepository();
      final championships = _FakeChampionships()..list = const [copa];
      final cubit = MatchFormCubit(
        CreateMatchUseCase(repository, _FakeChampionship()),
        _FakeRegions(),
        _FakeTeams(),
        _regionMatches(repository),
        championships,
        _FakeGroups(),
      );
      await cubit.load(initialRegion: 'Floresta', now: DateTime(2026, 10, 18));
      await Future<void>.delayed(Duration.zero);
      return (cubit, repository);
    }

    test('sugere o grupo dos dois times; sem grupo em comum, sem fase', () async {
      final (cubit, _) = await build();
      addTearDown(cubit.close);
      expect(cubit.state.form.groups.map((g) => g.id), ['gA', 'gB']);
      cubit.selectHomeTeam('Lava Jato');
      cubit.selectAwayTeam('Volta');
      expect(cubit.state.form.round, const MatchRound.group(groupId: 'gA', groupName: 'A'));
      cubit.selectAwayTeam('Riacho');
      expect(cubit.state.form.round, isNull);
    });

    test('escolha do usuário fica; grupo sem os dois times avisa; a final vai na partida', () async {
      final (cubit, repository) = await build();
      addTearDown(cubit.close);
      cubit.selectHomeTeam('Lava Jato');
      cubit.selectAwayTeam('Riacho');
      cubit.selectRound(const MatchRound.group(groupId: 'gA', groupName: 'A'));
      expect(cubit.state.form.roundMismatch, isTrue);
      cubit.selectRound(const MatchRound.knockout(MatchStage.finalMatch));
      expect(cubit.state.form.roundMismatch, isFalse);
      cubit.selectTime('19:00');
      await cubit.submit();
      final created = repository.created.single;
      expect(created.round, const MatchRound.knockout(MatchStage.finalMatch));
      expect(created.toMap()['foraDosGrupos'], isTrue);
      expect(created.toMap()['fase'], 'final');
    });

    test('rodada escolhida vai na partida (campo `rodada`)', () async {
      final (cubit, repository) = await build();
      addTearDown(cubit.close);
      cubit.selectHomeTeam('Lava Jato');
      cubit.selectAwayTeam('Volta');
      cubit.selectMatchday(4);
      expect(cubit.state.form.matchdayManual, isTrue);
      cubit.selectTime('19:00');
      await cubit.submit();
      expect(repository.created.single.matchday, 4);
      expect(repository.created.single.toMap()['rodada'], 4);
    });
  });

  test('rodada sugerida: a do mesmo fim de semana; senão a maior antes + 1', () {
    MatchDTO m(String date, int? matchday, {int championship = 7}) => MatchDTO(
        id: date,
        homeTeam: 'A',
        awayTeam: 'B',
        date: date,
        time: '18:00',
        championshipId: championship,
        matchday: matchday);
    final matches = [m('07/11/2026', 1), m('14/11/2026', 2), m('15/11/2026', 2), m('14/11/2026', 9, championship: 8)];
    expect(MatchFormHints.suggestedMatchday(matches, championshipId: 7, date: '16/11/2026'), 2);
    expect(MatchFormHints.suggestedMatchday(matches, championshipId: 7, date: '21/11/2026'), 3);
    expect(MatchFormHints.suggestedMatchday(matches, championshipId: 7, date: '01/10/2026'), isNull);
    expect(MatchFormHints.suggestedMatchday(matches, championshipId: 9, date: '21/11/2026'), isNull);
    expect(MatchDTO.matchdayOf('3'), 3);
    expect(MatchDTO.matchdayOf(0), isNull);
  });

  test('MatchRound: lido e gravado; partida antiga sem fase', () {
    const group = MatchRound.group(groupId: 'gA', groupName: 'A');
    expect(MatchRound.fromMap(group.toMap()), group);
    const semi = MatchRound.knockout(MatchStage.semiFinal);
    expect(MatchRound.fromMap(semi.toMap()), semi);
    expect(MatchRound.fromMap(const {'foraDosGrupos': true}), const MatchRound.knockout(MatchStage.other));
    expect(MatchRound.fromMap(const {}), isNull);
    final fields = MatchesDataSource.roundFields(semi);
    expect(fields['fase'], 'semifinal');
    expect(fields['idGrupo'], isNotNull, reason: 'o grupo antigo é apagado');
  });
}

class _FakeGroups implements WatchChampionshipGroupsUseCase {
  @override
  Stream<Either<Failure, List<GroupDTO>>> call({required int championshipId, String? season}) => Stream.value(
        Right(championshipId == 7 ? const [_groupB, _groupA] : const []),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _groupA =
    GroupDTO(id: 'gA', description: 'A', teams: ['Lava Jato', 'Volta'], teamIds: ['1', '2'], championshipId: 7);
const _groupB = GroupDTO(id: 'gB', description: 'B', teams: ['Riacho'], teamIds: ['3'], championshipId: 7);

/// Configuração geral fixa (`config/partidas`).
class _FakeMatchSettings implements MatchSettingsCacheFirstUseCase {
  final MatchSettingsDTO settings;

  _FakeMatchSettings(this.settings);

  @override
  Future<MatchSettingsDTO> latest() async => settings;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
