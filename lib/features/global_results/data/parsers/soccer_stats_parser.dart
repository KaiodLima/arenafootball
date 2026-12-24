import 'dart:convert';

import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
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

  /// Página do jogo inteira: gols ([parseGoals]), os últimos resultados de
  /// cada time e os números deles na liga. Cada parte pode faltar.
  ///
  /// - Forma: a caixa cujo `h3` é "Latest results" tem duas `table` (mandante
  ///   e visitante); cada `tr.win-row|draw-row|loss-row` é um jogo, com o
  ///   placar no `span.score-badge`, a data no `td.mobile-hide` e os times
  ///   "A - B" com o próprio time em `strong`.
  /// - Números: `window.__matchTeamStatsHome/Away = {…};` (JSON) no script.
  ScrapedMatchDetailsDTO parseDetails(String html, {int formLimit = 8}) {
    final soup = BeautifulSoup(html);
    final forms = <List<ScrapedFormDTO>>[];
    final header = soup.findAll('h3').where((h) => _clean(h.text).toLowerCase() == 'latest results').firstOrNull;
    // A caixa tem outras classes ("custom-stat-box p-0"): procura pela classe.
    final box = header?.parents.where((p) => p.name == 'div' && p.classes.contains('custom-stat-box')).firstOrNull;
    if (box != null) {
      for (final table in box.findAll('table').take(2)) {
        forms.add([
          for (final row in table.findAll('tr'))
            if (_formRow(row) case final form?) form,
        ].take(formLimit).toList());
      }
    }
    return ScrapedMatchDetailsDTO(
      goals: parseGoals(html),
      homeForm: forms.isNotEmpty ? forms[0] : const [],
      awayForm: forms.length > 1 ? forms[1] : const [],
      homeStats: _teamStats(html, 'Home'),
      awayStats: _teamStats(html, 'Away'),
    );
  }

  ScrapedFormDTO? _formRow(Bs4Element row) {
    final classes = row.classes;
    final outcome = classes.contains('win-row')
        ? 'w'
        : classes.contains('draw-row')
            ? 'd'
            : classes.contains('loss-row')
                ? 'l'
                : null;
    if (outcome == null) return null;
    final score = _clean(row.find('span', class_: 'score-badge')?.text ?? '');
    final teamsCell = row.findAll('td').where((td) => td.find('strong') != null).firstOrNull;
    if (teamsCell == null || !_score.hasMatch(score)) return null;
    final own = _clean(teamsCell.find('strong')!.text);
    final sides = _clean(teamsCell.text).split(' - ').map((s) => s.trim()).toList();
    if (sides.length != 2) return null;
    final home = sides[0] == own;
    return ScrapedFormDTO(
      outcome: outcome,
      opponent: home ? sides[1] : sides[0],
      score: score,
      home: home,
      date: _clean(row.find('td', class_: 'mobile-hide')?.text ?? ''),
    );
  }

  static ScrapedTeamStatsDTO? _teamStats(String html, String side) {
    final match = RegExp('window\\.__matchTeamStats$side\\s*=\\s*(\\{.*?\\});', dotAll: true).firstMatch(html);
    if (match == null) return null;
    try {
      final json = jsonDecode(match.group(1)!);
      return json is Map ? ScrapedTeamStatsDTO.fromJson(Map<String, dynamic>.from(json)) : null;
    } catch (_) {
      return null;
    }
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
