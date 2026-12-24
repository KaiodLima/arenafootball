import 'package:either_dart/either.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/league_priority.dart';
import 'package:arena_soccer/features/global_results/domain/repositories/global_results_repository_interface.dart';
import 'package:arena_soccer/features/global_results/domain/results_view.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_cached_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_cache_first_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_usecase.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/save_global_results_cache_usecase.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/global_match_share.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

GlobalMatch _m(
  String league,
  String home,
  String away, {
  MatchStatus status = MatchStatus.scheduled,
  int? homeGoals,
  int? awayGoals,
  String kickoff = '16:00',
  String flag = '',
}) =>
    GlobalMatch(
      league: league,
      homeTeam: home,
      awayTeam: away,
      status: status,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
      kickoff: kickoff,
      flagUrl: flag,
    );

const _albania = 'Albania - Abissnet Superiore';
const _premier = 'England - Premier League';
const _brazil = 'Brazil - Serie A';
const _championship = 'England - Championship';
const _ghana = 'Ghana - Premier League';

final _day = [
  _m(_albania, 'Laci', 'Vora', status: MatchStatus.finished, homeGoals: 1, awayGoals: 1, flag: 'al.png'),
  _m(_ghana, 'Hearts', 'Kotoko', status: MatchStatus.live, homeGoals: 0, awayGoals: 2, flag: 'gh.png'),
  _m(_premier, 'Arsenal', 'Chelsea', status: MatchStatus.finished, homeGoals: 2, awayGoals: 1, flag: 'en.png'),
  _m(_premier, 'Leeds', 'Everton', kickoff: '17:30', flag: 'en.png'),
  _m(_championship, 'Leicester', 'Hull', status: MatchStatus.live, homeGoals: 1, awayGoals: 0, flag: 'en.png'),
  _m(_brazil, 'Flamengo', 'Palmeiras', kickoff: '21:00', flag: 'br.png'),
];

class _FakeRepository implements IGlobalResultsRepository {
  @override
  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day) async => const Right([]);

  @override
  Future<Either<Failure, CachedValue<List<ScrapedMatchDTO>>?>> getCachedMatches(ResultsDay day) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> saveMatchesCache(ResultsDay day, List<ScrapedMatchDTO> matches) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GlobalResultsCubit _cubit({PreferencesService? preferences}) {
  final repository = _FakeRepository();
  return GlobalResultsCubit(
    GetGlobalResultsCacheFirstUseCase(
      GetGlobalResultsUseCase(repository),
      GetCachedGlobalResultsUseCase(repository),
      SaveGlobalResultsCacheUseCase(repository),
    ),
    preferences: preferences,
  );
}

void main() {
  group('LeaguePriority', () {
    test('as principais na ordem própria; o resto depois, por país e liga', () {
      expect(LeaguePriority.rankOf(_brazil), 0);
      expect(LeaguePriority.isTop(_premier), isTrue);
      expect(LeaguePriority.isTop('Italy - Serie A'), isTrue);
      expect(LeaguePriority.isTop('Italy - Serie B'), isFalse);
      expect(LeaguePriority.isTop('Germany - 2. Bundesliga'), isFalse);
      expect(LeaguePriority.isTop('South America - Copa Libertadores'), isTrue);
      expect(LeaguePriority.isTop(_ghana), isFalse, reason: 'Premier League de outro país');

      final leagues = [_ghana, _albania, _championship, _premier, _brazil]..sort(LeaguePriority.compare);
      expect(leagues, [_brazil, _premier, _championship, _albania, _ghana]);
    });

    test('splitLeague separa o país do nome (nome com traço fica inteiro)', () {
      expect(splitLeague('England - Premier League'), (country: 'England', name: 'Premier League'));
      expect(splitLeague('Bosnia-Herzegovina - Premijer Liga - Play-off').name, 'Premijer Liga - Play-off');
      expect(splitLeague('Friendlies'), (country: '', name: 'Friendlies'));
    });
  });

  test('countryLabel: em português os conhecidos; o resto e o inglês como no site', () {
    expect(countryLabel('England', portuguese: true), 'Inglaterra');
    expect(countryLabel('Viet Nam', portuguese: true), 'Vietnã');
    expect(countryLabel('Bosnia-Herzegovina', portuguese: true), 'Bósnia e Herzegovina');
    expect(countryLabel('Narnia', portuguese: true), 'Narnia');
    expect(countryLabel('England', portuguese: false), 'England');
  });

  group('ResultsView', () {
    test('favoritas no topo, depois as principais e as outras; resumo do dia inteiro', () {
      final view = ResultsView.of(_day, favorites: {_albania});
      expect(view.sections.map((s) => s.kind),
          [ResultsSectionKind.favorites, ResultsSectionKind.top, ResultsSectionKind.others]);
      expect(view.sections[0].groups.single.league, _albania);
      expect(view.sections[1].groups.map((g) => g.league), [_brazil, _premier, _championship]);
      expect(view.sections[2].groups.single.league, _ghana);
      expect(view.summary, const DaySummary(matches: 6, live: 2, finished: 2, goals: 8));
      expect(view.filtered, isFalse);
    });

    test('destaques: ao vivo das principais, outros ao vivo, depois principais a jogar e encerradas', () {
      final featured = ResultsView.featuredOf(_day, const {});
      expect(featured.map((m) => m.homeTeam), ['Leicester', 'Hearts', 'Flamengo', 'Leeds', 'Arsenal']);
      expect(ResultsView.featuredOf([_day.first], const {}), isEmpty, reason: 'só uma liga comum encerrada');
      expect(ResultsView.featuredOf([_day.first], {_albania}).single.homeTeam, 'Laci', reason: 'favorita entra');
    });

    test('filtros: país, busca (também pelo país em português) e ao vivo', () {
      final england = ResultsView.of(_day, country: 'England');
      expect(england.groups.map((g) => g.league), [_premier, _championship]);
      expect(england.filtered, isTrue);
      expect(england.summary.matches, 6, reason: 'o resumo é do dia');

      expect(ResultsView.of(_day, query: 'inglaterra').groups.map((g) => g.league), [_premier, _championship]);
      expect(ResultsView.of(_day, query: 'flamen').groups.single.matches.single.awayTeam, 'Palmeiras');
      expect(ResultsView.of(_day, liveOnly: true).groups.expand((g) => g.matches).map((m) => m.homeTeam),
          ['Leicester', 'Hearts']);
    });

    test('países do dia com contagem e bandeira', () {
      final countries = ResultsView.countriesOf(_day);
      expect(countries.map((c) => c.country), ['Albania', 'Brazil', 'England', 'Ghana']);
      expect(countries[2], const CountryCount(country: 'England', flagUrl: 'en.png', matches: 3));
    });

    test('recolher: as outras a partir da 6ª liga começam recolhidas; a escolha do usuário vence', () {
      final many = [
        for (var i = 0; i < 8; i++) _m('Country$i - League', 'A$i', 'B$i'),
        _m(_premier, 'Arsenal', 'Chelsea'),
      ];
      final view = ResultsView.of(many);
      expect(view.isCollapsed(_premier), isFalse);
      expect(view.isCollapsed('Country0 - League'), isFalse);
      expect(view.isCollapsed('Country3 - League'), isFalse, reason: '5ª liga da lista (a Premier é a 1ª)');
      expect(view.isCollapsed('Country4 - League'), isTrue);
      expect(view.isCollapsed('Country4 - League', expanded: {'Country4 - League'}), isFalse);
      expect(view.isCollapsed(_premier, collapsed: {_premier}), isTrue);
      expect(ResultsView.of(many, query: 'a').isCollapsed('Country7 - League'), isFalse, reason: 'com filtro, aberta');
    });
  });

  group('compartilhar', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));

    test('encerrado, ao vivo e a jogar, sempre com o link do app', () {
      final finished = globalMatchShareText(l10n, _day[2], day: ResultsDay.yesterday, portuguese: true);
      expect(finished, contains('Inglaterra · Premier League'));
      expect(finished, contains('Arsenal 2 × 1 Chelsea'));
      expect(finished, contains('Fim de jogo'));
      expect(finished, endsWith(appLink));

      final live = globalMatchShareText(l10n, _day[4], day: ResultsDay.today, portuguese: true);
      expect(live, contains('Ao vivo'));
      expect(live, contains('Leicester 1 × 0 Hull'));

      final scheduled = globalMatchShareText(l10n, _day[5], day: ResultsDay.tomorrow, portuguese: true);
      expect(scheduled, contains('Brasil · Serie A'));
      expect(scheduled, contains('Flamengo x Palmeiras · amanhã às 21:00'));
    });
  });

  test('TeamInitialsBadge: iniciais sem "FC" e cor estável', () {
    expect(TeamInitialsBadge.initialsOf('Manchester United'), 'MU');
    expect(TeamInitialsBadge.initialsOf('Arsenal'), 'AR');
    expect(TeamInitialsBadge.initialsOf('FC Porto'), 'PO');
    expect(TeamInitialsBadge.initialsOf('KF. LAC'), 'LA');
    expect(TeamInitialsBadge.colorOf('Arsenal'), TeamInitialsBadge.colorOf('arsenal'));
  });

  group('GlobalResultsCubit', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('favoritar e recolher gravam no aparelho e voltam ao reabrir', () async {
      final preferences = PreferencesService();
      final cubit = _cubit(preferences: preferences);
      await cubit.load(ResultsDay.today);

      expect(await cubit.toggleFavorite(_premier), isTrue);
      await cubit.toggleCollapsed(_ghana, collapsedNow: false);
      await cubit.toggleCollapsed(_albania, collapsedNow: true);
      expect(cubit.state.favorites, {_premier});
      expect(cubit.state.collapsed, {_ghana});
      expect(cubit.state.expanded, {_albania});

      final reopened = _cubit(preferences: preferences);
      await reopened.load(ResultsDay.today);
      expect(reopened.state.favorites, {_premier});
      expect(reopened.state.collapsed, {_ghana});
      expect(reopened.state.expanded, {_albania});

      expect(await reopened.toggleFavorite(_premier), isFalse);
      expect(await preferences.getFavoriteLeagues(), isEmpty);
    });

    test('país do filtro sobrevive à troca de dia', () async {
      final cubit = _cubit();
      await cubit.load(ResultsDay.today);
      cubit.setCountry('England');
      await cubit.load(ResultsDay.tomorrow);
      expect(cubit.state.country, 'England');
      cubit.setCountry('');
      expect(cubit.state.country, isEmpty);
    });
  });
}
