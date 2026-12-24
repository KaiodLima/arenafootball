import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';

/// Extrai as partidas do HTML do soccerstats.com. Estrutura usada (site novo,
/// conferida em dez/2026), igual para ontem, hoje e amanhã
/// (`/en-gb/dailymatches/<dia>/homevsaway/list`):
///
/// - Cada liga é um `details.dm-details`: no `summary`, a bandeira (`img`), o
///   país em `span` ("ALBANIA -") e o nome da liga no `a`.
/// - Cada jogo é um `tbody.match-row-item` com `data-utc` (início em UTC),
///   `data-t1`/`data-t2` (times) e o link da partida. A 1ª linha tem a classe
///   `played-row-bg` (já começou: o 1º `span` é o placar "1:1") ou
///   `unplayed-row-bg` (o `span` é o horário).
///
/// Se o site mudar, é aqui que quebra.
class SoccerStatsParser {
  static final RegExp _score = RegExp(r'^(\d+)\s*:\s*(\d+)$');
  static final RegExp _timelineMinute = RegExp(r'\((\d+(?:\+\d+)?)\)\s*$');
  static const String _baseUrl = 'https://www.soccerstats.com';

  List<ScrapedMatchDTO> parse(String html) {
    final matches = <ScrapedMatchDTO>[];
    for (final league in BeautifulSoup(html).findAll('details', class_: 'dm-details')) {
      final summary = league.find('summary');
      final name = summary == null ? '' : _leagueName(summary);
      final flag = summary?.find('img')?.attributes['src'] ?? '';
      for (final row in league.findAll('tbody', class_: 'match-row-item')) {
        final match = _match(row, name, flag);
        if (match != null) matches.add(match);
      }
    }
    return matches;
  }

  ScrapedMatchDTO? _match(Bs4Element row, String league, String flag) {
    final home = _clean(row.attributes['data-t1'] ?? '');
    final away = _clean(row.attributes['data-t2'] ?? '');
    if (home.isEmpty || away.isEmpty) return null;
    final utc = _utc(row.attributes['data-utc'] ?? '');
    final played = row.find('tr')?.classes.contains('played-row-bg') ?? false;
    final first = _clean(row.find('span')?.text ?? '');
    final score = played ? _score.firstMatch(first) : null;
    final link = row.find('a')?.attributes['href'] ?? '';
    final local = utc?.toLocal();
    return ScrapedMatchDTO(
      league: league,
      flagUrl: flag.startsWith('http') ? flag : '',
      kickoff: local == null ? '' : '${_two(local.hour)}:${_two(local.minute)}',
      kickoffUtc: utc,
      homeTeam: home,
      awayTeam: away,
      homeGoals: score == null ? null : int.parse(score.group(1)!),
      awayGoals: score == null ? null : int.parse(score.group(2)!),
      postponed: first.toLowerCase().startsWith('pp') || first.toLowerCase().startsWith('postp'),
      detailsUrl: link.isEmpty ? '' : (link.startsWith('http') ? link : '$_baseUrl$link'),
    );
  }

  /// Cronologia dos gols da página da partida: um `div.goal-event-row` por
  /// gol com 3 `div` — autor da casa | placar parcial "0:1" | autor do
  /// visitante, com o minuto "(29)". O lado preenchido diz de quem é o gol;
  /// "(o.g.)" é gol contra e "(pen.)", pênalti.
  List<ScrapedGoalDTO> parseGoals(String html) {
    final goals = <ScrapedGoalDTO>[];
    for (final row in BeautifulSoup(html).findAll('div', class_: 'goal-event-row')) {
      final cells = row.children.where((c) => c.name == 'div').toList();
      if (cells.length != 3) continue;
      final score = _score.firstMatch(_clean(cells[1].text));
      if (score == null) continue;
      final home = _clean(cells[0].text);
      final away = _clean(cells[2].text);
      if (home.isEmpty == away.isEmpty) continue;

      final text = home.isNotEmpty ? home : away;
      final minute = _timelineMinute.firstMatch(text)?.group(1) ?? '';
      final isOwnGoal = text.contains('(o.g.)');
      final isPenalty = text.contains('(pen.)');
      final scorer = text
          .replaceAll(_timelineMinute, '')
          .replaceAll('(o.g.)', '')
          .replaceAll('(pen.)', '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      goals.add(ScrapedGoalDTO(
        homeScore: int.parse(score.group(1)!),
        awayScore: int.parse(score.group(2)!),
        scorer: scorer,
        minute: minute,
        isHome: home.isNotEmpty,
        isOwnGoal: isOwnGoal,
        isPenalty: isPenalty,
      ));
    }
    return goals;
  }

  /// "Albania - Abissnet Superiore": o país vem em maiúsculas com o traço
  /// ("ALBANIA -") e o nome da liga no link.
  String _leagueName(Bs4Element summary) {
    final country = _clean(summary.find('span')?.text ?? '').replaceAll(RegExp(r'\s*-\s*$'), '');
    final name = _clean(summary.find('a')?.text ?? '');
    final pretty = country.isEmpty ? '' : _titleCase(country);
    if (pretty.isEmpty) return name;
    return name.isEmpty ? pretty : '$pretty - $name';
  }

  /// "BOSNIA-HERZEGOVINA" → "Bosnia-Herzegovina".
  static String _titleCase(String text) => text.toLowerCase().replaceAllMapped(
        RegExp(r"(^|[\s\-(])([a-zà-ÿ])"),
        (m) => '${m.group(1)}${m.group(2)!.toUpperCase()}',
      );

  /// "2026-12-23 12:30:00" em UTC.
  static DateTime? _utc(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    return DateTime.tryParse('${value.replaceFirst(' ', 'T')}Z');
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// Junta espaços (inclui `&nbsp;`) e apara.
  static String _clean(String text) =>
      text.replaceAll('&nbsp;', ' ').replaceAll('\u00a0', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}
