import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/league_group.dart';
import 'package:arena_soccer/features/global_results/domain/league_priority.dart';

/// Bloco da lista: as ligas favoritas do usuário, as principais e as outras.
enum ResultsSectionKind { favorites, top, others }

class ResultsSection extends Equatable {
  final ResultsSectionKind kind;
  final List<LeagueGroup> groups;

  const ResultsSection(this.kind, this.groups);

  @override
  List<Object?> get props => [kind, groups];
}

/// Números do dia inteiro (sem os filtros).
class DaySummary extends Equatable {
  final int matches;
  final int live;
  final int finished;
  final int goals;

  const DaySummary({this.matches = 0, this.live = 0, this.finished = 0, this.goals = 0});

  @override
  List<Object?> get props => [matches, live, finished, goals];
}

/// Um país do dia com a bandeira e quantos jogos tem.
class CountryCount extends Equatable {
  /// Como no site ("England"): é o valor do filtro.
  final String country;
  final String flagUrl;
  final int matches;

  const CountryCount({required this.country, required this.matches, this.flagUrl = ''});

  @override
  List<Object?> get props => [country, flagUrl, matches];
}

/// O que a tela "Resultados pelo mundo" mostra para um dia: o resumo, os
/// destaques, os países para o filtro e as ligas na ordem da tela.
class ResultsView extends Equatable {
  /// Quantos jogos cabem na faixa "Em destaque".
  static const int featuredLimit = 10;

  /// Sem filtros, as "outras ligas" a partir desta posição na lista começam
  /// recolhidas (as favoritas e as principais, nunca).
  static const int openLeagues = 5;

  final DaySummary summary;
  final List<GlobalMatch> featured;
  final List<CountryCount> countries;
  final List<ResultsSection> sections;

  /// Algum filtro ligado (busca, país ou ao vivo): nada recolhe sozinho e a
  /// faixa de destaques sai.
  final bool filtered;

  const ResultsView({
    this.summary = const DaySummary(),
    this.featured = const [],
    this.countries = const [],
    this.sections = const [],
    this.filtered = false,
  });

  List<LeagueGroup> get groups => [for (final section in sections) ...section.groups];

  factory ResultsView.of(
    List<GlobalMatch> matches, {
    String query = '',
    bool liveOnly = false,
    String country = '',
    Set<String> favorites = const {},
    bool portuguese = true,
  }) {
    final term = foldForSearch(query.trim());
    bool matchesQuery(GlobalMatch m) {
      if (term.isEmpty) return true;
      final country = splitLeague(m.league).country;
      return foldForSearch(m.homeTeam).contains(term) ||
          foldForSearch(m.awayTeam).contains(term) ||
          foldForSearch(m.league).contains(term) ||
          foldForSearch(countryLabel(country, portuguese: portuguese)).contains(term);
    }

    final visible = matches
        .where((m) =>
            (!liveOnly || m.isLive) && (country.isEmpty || splitLeague(m.league).country == country) && matchesQuery(m))
        .toList();

    final favoriteGroups = <LeagueGroup>[];
    final topGroups = <LeagueGroup>[];
    final otherGroups = <LeagueGroup>[];
    for (final group in LeagueGroup.of(visible)) {
      if (favorites.contains(group.league)) {
        favoriteGroups.add(group);
      } else if (LeaguePriority.isTop(group.league)) {
        topGroups.add(group);
      } else {
        otherGroups.add(group);
      }
    }
    // Principais pela ordem própria; o resto pelo país como aparece na tela
    // (em português, "Escócia" antes de "Marrocos") e pela liga.
    String sortKey(String league) {
      final parts = splitLeague(league);
      return foldForSearch('${countryLabel(parts.country, portuguese: portuguese)} ${parts.name}');
    }

    int byLeague(LeagueGroup a, LeagueGroup b) {
      final rankA = LeaguePriority.rankOf(a.league);
      final rankB = LeaguePriority.rankOf(b.league);
      if (rankA != null || rankB != null) {
        if (rankA == null) return 1;
        if (rankB == null) return -1;
        if (rankA != rankB) return rankA.compareTo(rankB);
      }
      return sortKey(a.league).compareTo(sortKey(b.league));
    }

    favoriteGroups.sort(byLeague);
    topGroups.sort(byLeague);
    otherGroups.sort(byLeague);

    return ResultsView(
      summary: summaryOf(matches),
      featured: featuredOf(matches, favorites),
      countries: countriesOf(matches),
      filtered: term.isNotEmpty || liveOnly || country.isNotEmpty,
      sections: [
        if (favoriteGroups.isNotEmpty) ResultsSection(ResultsSectionKind.favorites, favoriteGroups),
        if (topGroups.isNotEmpty) ResultsSection(ResultsSectionKind.top, topGroups),
        if (otherGroups.isNotEmpty) ResultsSection(ResultsSectionKind.others, otherGroups),
      ],
    );
  }

  static DaySummary summaryOf(List<GlobalMatch> matches) => DaySummary(
        matches: matches.length,
        live: matches.where((m) => m.isLive).length,
        finished: matches.where((m) => m.status == MatchStatus.finished).length,
        goals: matches.fold(0, (sum, m) => sum + (m.homeGoals ?? 0) + (m.awayGoals ?? 0)),
      );

  /// Faixa "Em destaque": os ao vivo das favoritas/principais, os outros ao
  /// vivo, depois os demais jogos das favoritas/principais (a jogar antes dos
  /// encerrados). Sem favoritas/principais nem ao vivo = vazia.
  static List<GlobalMatch> featuredOf(List<GlobalMatch> matches, Set<String> favorites) {
    bool important(GlobalMatch m) => favorites.contains(m.league) || LeaguePriority.isTop(m.league);
    int rank(GlobalMatch m) => favorites.contains(m.league) ? -1 : LeaguePriority.rankOf(m.league) ?? 999;
    int tier(GlobalMatch m) {
      if (m.isLive) return important(m) ? 0 : 1;
      if (!important(m)) return 9;
      return switch (m.status) {
        MatchStatus.scheduled => 2,
        MatchStatus.finished => 3,
        _ => 4,
      };
    }

    final picked = matches.where((m) => tier(m) < 9 && m.status != MatchStatus.postponed).toList()
      ..sort((a, b) {
        final byTier = tier(a).compareTo(tier(b));
        if (byTier != 0) return byTier;
        final byRank = rank(a).compareTo(rank(b));
        if (byRank != 0) return byRank;
        return a.kickoff.compareTo(b.kickoff);
      });
    return picked.take(featuredLimit).toList();
  }

  /// Países do dia, em ordem alfabética do site, com a bandeira e a contagem.
  static List<CountryCount> countriesOf(List<GlobalMatch> matches) {
    final counts = <String, int>{};
    final flags = <String, String>{};
    for (final match in matches) {
      final country = splitLeague(match.league).country;
      if (country.isEmpty) continue;
      counts[country] = (counts[country] ?? 0) + 1;
      if ((flags[country] ?? '').isEmpty) flags[country] = match.flagUrl;
    }
    final names = counts.keys.toList()..sort((a, b) => foldForSearch(a).compareTo(foldForSearch(b)));
    return [for (final name in names) CountryCount(country: name, flagUrl: flags[name] ?? '', matches: counts[name]!)];
  }

  /// A liga começa recolhida? Com escolha do usuário, vale a escolha; senão,
  /// só as "outras" a partir da posição [openLeagues] e sem filtro ligado.
  bool isCollapsed(String league, {Set<String> collapsed = const {}, Set<String> expanded = const {}}) {
    if (expanded.contains(league)) return false;
    if (collapsed.contains(league)) return true;
    if (filtered) return false;
    var index = 0;
    for (final section in sections) {
      for (final group in section.groups) {
        if (group.league == league) return section.kind == ResultsSectionKind.others && index >= openLeagues;
        index++;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => [summary, featured, countries, sections, filtered];
}
