import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_day.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/features/matches/domain/match_time.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';

/// Recorte da arte da lista de jogos. [upcoming] traz também os jogos ao vivo,
/// os aguardando e os sem data.
enum MatchesArtScope { upcoming, results, all }

/// O que a tela "Todos os jogos" passa para a arte (sem leitura nova): as
/// partidas visíveis (já com o filtro de time), escudos e cores por nome
/// normalizado ([normalizeTeamName]) e o recorte da página.
class MatchesArtArgs extends Equatable {
  final List<MatchDTO> matches;
  final Map<String, String> crests;
  final Map<String, String> colors;
  final String region;
  final String season;

  /// Competição da rota (nula = todas): título e logos pelo cache.
  final int? championshipId;

  /// Time do filtro da tela (nome como gravado na partida); nulo = todos.
  final String? teamFilter;

  /// Título e logos da competição (completados pelo cubit).
  final String championship;
  final List<String> logoUrls;

  /// Cor secundária por id ou nome normalizado do time (completada pelo cubit).
  final Map<String, String> secondaryColors;

  const MatchesArtArgs({
    required this.matches,
    this.crests = const {},
    this.colors = const {},
    this.region = '',
    this.season = '',
    this.championshipId,
    this.teamFilter,
    this.championship = '',
    this.logoUrls = const [],
    this.secondaryColors = const {},
  });

  MatchesArtArgs _copy({String? championship, List<String>? logoUrls, Map<String, String>? secondaryColors}) =>
      MatchesArtArgs(
        matches: matches,
        crests: crests,
        colors: colors,
        region: region,
        season: season,
        championshipId: championshipId,
        teamFilter: teamFilter,
        championship: championship ?? this.championship,
        logoUrls: logoUrls ?? this.logoUrls,
        secondaryColors: secondaryColors ?? this.secondaryColors,
      );

  /// Com o campeonato da rota (título e logos das artes).
  MatchesArtArgs withChampionship(String title, List<String> logos) => _copy(championship: title, logoUrls: logos);

  /// Com as cores dos times ({id ou nome: (primária, secundária)}): só a
  /// secundária entra (a principal já vem da tela).
  MatchesArtArgs withTeamColors(Map<String, (String, String)> colors) => _copy(secondaryColors: {
        ...secondaryColors,
        for (final e in colors.entries)
          if (e.value.$2.isNotEmpty) ...{e.key: e.value.$2, normalizeTeamName(e.key): e.value.$2},
      });

  ArtTeam teamOf(String name, String id) {
    final key = normalizeTeamName(name);
    return ArtTeam(
      name: name.trim(),
      crestUrl: crests[key] ?? '',
      primaryColor: colors[key] ?? '',
      secondaryColor: secondaryColors[id] ?? secondaryColors[key] ?? '',
    );
  }

  @override
  List<Object?> get props =>
      [matches, crests, colors, region, season, championshipId, teamFilter, championship, logoUrls, secondaryColors];
}

/// Situação do jogo na arte.
enum MatchesArtStatus { scheduled, undated, waiting, live, halfTime, finished }

/// Um jogo na arte: os times, o horário ou o placar, a situação, a fase, a
/// rodada e o local.
class MatchesArtRow extends Equatable {
  final String id;
  final ArtTeam home;
  final ArtTeam away;
  final String time;
  final int homeGoals;
  final int awayGoals;
  final MatchesArtStatus status;
  final MatchRound? round;
  final int? matchday;
  final String venue;

  /// "dd/MM" da partida (vazio = a definir).
  final String date;

  const MatchesArtRow({
    this.id = '',
    required this.home,
    required this.away,
    this.time = '',
    this.homeGoals = 0,
    this.awayGoals = 0,
    this.status = MatchesArtStatus.scheduled,
    this.round,
    this.matchday,
    this.venue = '',
    this.date = '',
  });

  /// Mostra o placar (ao vivo, intervalo ou encerrado); senão, o horário.
  bool get showsScore =>
      status == MatchesArtStatus.live || status == MatchesArtStatus.halfTime || status == MatchesArtStatus.finished;

  bool get isLive => status == MatchesArtStatus.live || status == MatchesArtStatus.halfTime;

  /// Vencedor no placar final (nulo = empate ou não terminou).
  ArtSide? get winner {
    if (status != MatchesArtStatus.finished || homeGoals == awayGoals) return null;
    return homeGoals > awayGoals ? ArtSide.home : ArtSide.away;
  }

  @override
  List<Object?> get props => [id, home, away, time, homeGoals, awayGoals, status, round, matchday, venue, date];
}

/// Jogos de um dia na arte. [day] nulo = data a definir; [offset] = dias de
/// hoje até ele (0 hoje, 1 amanhã, -1 ontem).
class MatchesArtDay extends Equatable {
  final String date;
  final DateTime? day;
  final int? offset;
  final List<MatchesArtRow> rows;

  const MatchesArtDay({required this.date, this.day, this.offset, required this.rows});

  bool get undated => day == null;

  @override
  List<Object?> get props => [date, day, offset, rows];
}

/// Dados da arte da lista de jogos: os dias do recorte na ordem da tela, até
/// a [capacity] do modelo ([hiddenCount] = os que ficaram de fora), o
/// campeonato, o time do filtro e o link do app para o QR.
class MatchesArtData extends Equatable {
  final MatchesArtScope scope;
  final String region;
  final String season;
  final String championship;
  final List<String> logoUrls;
  final String teamFilter;
  final List<MatchesArtDay> days;
  final int hiddenCount;
  final String link;

  const MatchesArtData({
    this.scope = MatchesArtScope.upcoming,
    this.region = '',
    this.season = '',
    this.championship = '',
    this.logoUrls = const [],
    this.teamFilter = '',
    this.days = const [],
    this.hiddenCount = 0,
    this.link = appLink,
  });

  /// Situação de uma partida pelo [MatchCardStatus] (o mesmo do card).
  static MatchesArtStatus statusOf(MatchDTO match, DateTime now) {
    final status = MatchCardStatus.of(match, now);
    if (status.halfTime) return MatchesArtStatus.halfTime;
    if (status.live) return MatchesArtStatus.live;
    if (status.waiting) return MatchesArtStatus.waiting;
    if (status.undated) return MatchesArtStatus.undated;
    if (status.upcoming) return MatchesArtStatus.scheduled;
    return MatchesArtStatus.finished;
  }

  static bool _inScope(MatchesArtScope scope, MatchesArtStatus status) => switch (scope) {
        MatchesArtScope.all => true,
        MatchesArtScope.upcoming => status != MatchesArtStatus.finished,
        MatchesArtScope.results => status == MatchesArtStatus.finished,
      };

  /// Quantos jogos de cada recorte há nas [matches].
  static int countIn(List<MatchDTO> matches, MatchesArtScope scope, DateTime now) =>
      matches.where((m) => _inScope(scope, statusOf(m, now))).length;

  /// Recorte padrão: os próximos, se houver; senão, os resultados.
  static MatchesArtScope defaultScope(List<MatchDTO> matches, DateTime now) =>
      countIn(matches, MatchesArtScope.upcoming, now) > 0 ? MatchesArtScope.upcoming : MatchesArtScope.results;

  /// Monta os dias do [scope] pelo [groupMatchesByDate] (próximos do mais
  /// perto ao mais longe, sem data, já jogados do mais recente ao mais
  /// antigo) e corta na [capacity]: cada jogo vale 1 e cada cabeçalho de dia
  /// vale [headerCost]; um dia só entra com pelo menos um jogo.
  factory MatchesArtData.of(
    MatchesArtArgs args, {
    required MatchesArtScope scope,
    required DateTime now,
    double capacity = double.infinity,
    double headerCost = 0,
  }) {
    final statuses = {for (final m in args.matches) m: statusOf(m, now)};
    final inScope = [
      for (final m in args.matches)
        if (_inScope(scope, statuses[m]!)) m,
    ];
    final year = int.tryParse(args.season) ?? MatchTime.today(now).year;
    final today = MatchTime.today(now);
    final todayDate = DateTime(today.year, today.month, today.day);

    final days = <MatchesArtDay>[];
    var used = 0.0;
    var shown = 0;
    for (final group in groupMatchesByDate(inScope, now: now)) {
      if (used + headerCost + 1 > capacity) break;
      used += headerCost;
      final rows = <MatchesArtRow>[];
      for (final m in group.matches) {
        if (used + 1 > capacity) break;
        used += 1;
        rows.add(MatchesArtRow(
          id: m.id,
          home: args.teamOf(m.homeTeam, m.homeTeamId),
          away: args.teamOf(m.awayTeam, m.awayTeamId),
          time: m.time.trim(),
          homeGoals: m.homeGoals,
          awayGoals: m.awayGoals,
          status: statuses[m]!,
          round: m.round,
          matchday: m.matchday,
          venue: m.venue.trim(),
          date: group.date,
        ));
      }
      shown += rows.length;
      final day = group.date.isEmpty ? null : matchDateOf(group.date, year: year);
      days.add(MatchesArtDay(
        date: group.date,
        day: day,
        offset: day == null ? null : DateTime(day.year, day.month, day.day).difference(todayDate).inDays,
        rows: rows,
      ));
      if (rows.length < group.matches.length) break;
    }

    return MatchesArtData(
      scope: scope,
      region: args.region,
      season: args.season,
      championship: args.championship,
      logoUrls: args.logoUrls,
      teamFilter: args.teamFilter?.trim() ?? '',
      days: days,
      hiddenCount: inScope.length - shown,
    );
  }

  /// Todos os jogos mostrados, na ordem.
  List<MatchesArtRow> get rows => [for (final d in days) ...d.rows];

  int get shownCount => rows.length;

  int get totalCount => shownCount + hiddenCount;

  bool get isEmpty => days.isEmpty;

  @override
  List<Object?> get props => [scope, region, season, championship, logoUrls, teamFilter, days, hiddenCount, link];
}
