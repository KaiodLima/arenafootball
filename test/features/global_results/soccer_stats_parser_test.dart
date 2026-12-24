import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/http2_client.dart';
import 'package:arena_soccer/features/global_results/data/datasources/global_results_datasource.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/data/parsers/soccer_stats_parser.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_global_results_usecase.dart';

/// Um jogo no formato da lista do dia (`dailymatches`), como no site (dez/2026).
String _row({
  required String utc,
  required String t1,
  required String t2,
  required bool played,
  required String first,
  String link = '/en-gb/leagues/albania/abissnet-superiore/albania/matches/laci-vs-skenderbeu-korce/2',
}) =>
    '''
<tbody class="match-row-item" data-matchid="2" data-utc="$utc" data-leaguecode="albania" data-t1="$t1" data-t2="$t2">
  <tr class="${played ? 'played' : 'unplayed'}-row-bg">
    <td rowspan="2" class="freeze-col-1">
      <div style="display: flex;">
        <div style="margin-right: 12px; text-align: center; width: 35px;"><span style="color: #2563eb;">$first</span></div>
        <a href="$link" class="mobile-team-btn"><div>$t1</div><div>$t2</div></a>
      </div>
    </td>
    <td class="freeze-col-2">home</td>
    <td><span class="export-val">1.11</span></td>
  </tr>
</tbody>''';

String _league({required String flag, required String country, required String name, required List<String> rows}) =>
    '''
<details class="box mb-4 p-0 dm-details" data-league-index="0" open>
  <summary class="dm-comp-summary is-clickable">
    <div><div>
      <img src="$flag" alt="AL">
      <span style="color: #64748b;">$country</span>
      <a href="/en-gb/leagues/x" onclick="event.stopPropagation();">$name</a>
    </div>
    <div>Played: <strong>88</strong> &nbsp;|&nbsp; Avg Goals: <strong>2.43</strong></div></div>
  </summary>
  <div class="scrollable-table-wrapper"><table class="table"><thead><tr><th>Match</th></tr></thead>
  ${rows.join()}
  </table></div>
</details>''';

final _dayHtml = '<html><body>${[
  _league(
    flag: 'https://flagcdn.com/24x18/al.png',
    country: 'ALBANIA -',
    name: 'Abissnet Superiore',
    rows: [
      _row(utc: '2026-12-23 12:30:00', t1: 'Laci', t2: 'Skenderbeu Korce', played: true, first: '1:1'),
      _row(utc: '2026-12-24 18:00:00', t1: 'Vora', t2: 'Tirana', played: false, first: '15:00'),
    ],
  ),
  _league(
    flag: 'https://flagcdn.com/24x18/ba.png',
    country: 'BOSNIA-HERZEGOVINA -',
    name: 'Premijer Liga',
    rows: [
      _row(utc: '2026-12-24 15:00:00', t1: 'Borac &amp; Co', t2: 'Sarajevo', played: true, first: '2:0'),
      _row(utc: '2026-12-24 17:00:00', t1: 'Zrinjski', t2: 'Velez', played: false, first: 'pp.'),
    ],
  ),
].join()}</body></html>';

const _matchHtml = '''
<div class="custom-stat-box">
  <div class="goal-event-row" style="display: flex;">
    <div style="flex: 1;"></div>
    <div style="width: 40px;"><strong>0:1</strong></div>
    <div style="flex: 1;"><a href="/p/1">Nikola Velichkovski</a> <span>(29)</span></div>
  </div>
  <div style="border-bottom: 1px dashed;"></div>
  <div class="goal-event-row" style="display: flex;">
    <div style="flex: 1;"><a href="/p/2">Fatlind Azizi</a> <span>(pen.)</span> <span>(90+2)</span></div>
    <div style="width: 40px;"><strong>1:1</strong></div>
    <div style="flex: 1;"></div>
  </div>
  <div class="goal-event-row" style="display: flex;">
    <div style="flex: 1;"></div>
    <div style="width: 40px;"><strong>1:2</strong></div>
    <div style="flex: 1;"><a href="/p/3">Ivan Silva</a> <span>(o.g.)</span> <span>(85)</span></div>
  </div>
</div>''';

void main() {
  final parser = SoccerStatsParser();

  group('SoccerStatsParser (site novo, dailymatches)', () {
    test('liga com o país, a bandeira e cada jogo com horário em UTC, placar e link', () {
      final matches = parser.parse(_dayHtml);
      expect(matches, hasLength(4));

      final laci = matches.first;
      expect(laci.league, 'Albania - Abissnet Superiore');
      expect(laci.flagUrl, 'https://flagcdn.com/24x18/al.png');
      expect(laci.homeTeam, 'Laci');
      expect(laci.awayTeam, 'Skenderbeu Korce');
      expect((laci.homeGoals, laci.awayGoals), (1, 1));
      expect(laci.kickoffUtc, DateTime.utc(2026, 12, 23, 12, 30));
      final local = DateTime.utc(2026, 12, 23, 12, 30).toLocal();
      expect(laci.kickoff, '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}');
      expect(laci.detailsUrl,
          'https://www.soccerstats.com/en-gb/leagues/albania/abissnet-superiore/albania/matches/laci-vs-skenderbeu-korce/2');

      final vora = matches[1];
      expect(vora.homeGoals, isNull, reason: 'não jogado: o span é o horário');
      expect(vora.postponed, isFalse);

      final borac = matches[2];
      expect(borac.league, 'Bosnia-Herzegovina - Premijer Liga');
      expect(borac.homeTeam, 'Borac & Co');
      expect((borac.homeGoals, borac.awayGoals), (2, 0));

      expect(matches[3].postponed, isTrue);
    });

    test('página sem ligas (site mudou de novo) = lista vazia', () {
      expect(parser.parse('<html><body><table><tr><td>x</td></tr></table></body></html>'), isEmpty);
    });

    test('cronologia da página da partida: lado, minuto, pênalti e gol contra', () {
      final goals = parser.parseGoals(_matchHtml);
      expect(goals, hasLength(3));
      expect(goals[0].scorer, 'Nikola Velichkovski');
      expect(goals[0].minute, '29');
      expect(goals[0].isHome, isFalse);
      expect((goals[0].homeScore, goals[0].awayScore), (0, 1));
      expect(goals[1].scorer, 'Fatlind Azizi');
      expect(goals[1].minute, '90+2');
      expect(goals[1].isHome, isTrue);
      expect(goals[1].isPenalty, isTrue);
      expect(goals[2].isOwnGoal, isTrue);
      expect(goals[2].scorer, 'Ivan Silva');
    });
  });

  group('GetGlobalResultsUseCase.toMatches', () {
    ScrapedMatchDTO dto(DateTime utc, {int? home, int? away, bool postponed = false}) => ScrapedMatchDTO(
          homeTeam: 'A',
          awayTeam: 'B',
          kickoffUtc: utc,
          homeGoals: home,
          awayGoals: away,
          postponed: postponed,
        );

    test('só os jogos do dia pela data local (a página traz os vizinhos)', () {
      final now = DateTime(2026, 12, 24, 10);
      final yesterday = DateTime(2026, 12, 23, 20).toUtc();
      final today = DateTime(2026, 12, 24, 15).toUtc();
      final tomorrow = DateTime(2026, 12, 25, 9).toUtc();
      final scraped = [dto(yesterday), dto(today), dto(tomorrow), const ScrapedMatchDTO(homeTeam: 'X', awayTeam: 'Y')];
      expect(GetGlobalResultsUseCase.toMatches(scraped, ResultsDay.today, now: now), hasLength(2),
          reason: 'o de hoje + o sem horário');
      expect(GetGlobalResultsUseCase.toMatches(scraped, ResultsDay.yesterday, now: now), hasLength(2));
      expect(GetGlobalResultsUseCase.toMatches(scraped, ResultsDay.tomorrow, now: now), hasLength(2));
    });

    test('com placar: ao vivo dentro da janela, depois encerrado; sem placar: agendado ou adiado', () {
      final start = DateTime(2026, 12, 24, 15);
      List<GlobalMatch> at(DateTime now, ScrapedMatchDTO d) =>
          GetGlobalResultsUseCase.toMatches([d], ResultsDay.today, now: now);

      final scored = dto(start.toUtc(), home: 1, away: 0);
      expect(at(start.add(const Duration(minutes: 30)), scored).single.status, MatchStatus.live);
      expect(at(start.add(const Duration(minutes: 30)), scored).single.minute, isEmpty);
      expect(at(start.add(const Duration(hours: 3)), scored).single.status, MatchStatus.finished);
      expect(at(start.add(const Duration(hours: 3)), scored).single.canLoadGoals, isFalse, reason: 'sem link');

      expect(at(start, dto(start.toUtc())).single.status, MatchStatus.scheduled);
      expect(at(start, dto(start.toUtc(), postponed: true)).single.status, MatchStatus.postponed);
    });

    test('cache: volta igual', () {
      final original = ScrapedMatchDTO(
        homeTeam: 'A',
        awayTeam: 'B',
        league: 'Albania - X',
        flagUrl: 'https://flagcdn.com/24x18/al.png',
        kickoff: '09:30',
        kickoffUtc: DateTime.utc(2026, 12, 23, 12, 30),
        homeGoals: 1,
        awayGoals: 2,
        detailsUrl: 'https://www.soccerstats.com/x',
      );
      expect(ScrapedMatchDTO.fromCache(original.toCache()), original);
    });
  });

  group('Http2Client', () {
    test('cabeçalhos em minúsculas, sem os proibidos no HTTP/2 e pedindo gzip', () {
      final headers = Http2Client.requestHeaders({
        ...GlobalResultsDataSource.headers(),
        'Connection': 'keep-alive',
        'Host': 'www.soccerstats.com',
      });
      expect(headers.keys.every((k) => k == k.toLowerCase()), isTrue);
      expect(headers.containsKey('connection'), isFalse);
      expect(headers.containsKey('host'), isFalse);
      expect(headers['accept-encoding'], 'gzip');
      expect(headers['user-agent'], contains('Chrome'));
      expect(headers['sec-fetch-mode'], 'navigate');
    });
  });

  group('GlobalResultsDataSource', () {
    test('manda os cabeçalhos de navegador e lê a lista do dia', () async {
      http.Request? sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response(_dayHtml, 200, headers: {'content-type': 'text/html; charset=utf-8'});
      });
      final source = GlobalResultsDataSource(client, parser);
      final response = await source.getMatches(ResultsDay.today);
      expect(response.isRight, isTrue);
      expect(response.right, hasLength(4));
      expect(sent!.url.toString(), ResultsDay.today.url);
      expect(sent!.headers['Accept'], contains('text/html'));
      expect(sent!.headers['Accept-Language'], isNotEmpty);
      expect(sent!.headers['User-Agent'], contains('Chrome'));
      expect(sent!.headers['Sec-Fetch-Mode'], 'navigate');
    });

    test('403 (bloqueio do site) = falha com o código próprio', () async {
      final source = GlobalResultsDataSource(MockClient((_) async => http.Response('challenge', 403)), parser);
      final Either<Failure, List<ScrapedMatchDTO>> response = await source.getMatches(ResultsDay.today);
      expect(response.isLeft, isTrue);
      expect((response.left as ErrorWithMessage).code, GlobalResultsDataSource.blockedCode);
    });
  });
}
