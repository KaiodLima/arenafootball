import 'package:arena_soccer/core/utils/search_text.dart';

/// "England - Premier League" → país e nome da liga.
({String country, String name}) splitLeague(String league) {
  final parts = league.split(' - ');
  if (parts.length < 2) return (country: '', name: league.trim());
  return (country: parts.first.trim(), name: parts.sublist(1).join(' - ').trim());
}

class _Rule {
  /// País (sem acento/caixa); vazio = qualquer.
  final String country;

  /// Nomes aceitos (sem acento/caixa).
  final List<String> names;

  /// Aceita o nome que *contém* um dos [names] (competições continentais).
  final bool contains;

  const _Rule(this.names, {this.country = '', this.contains = false});

  bool matches(String country, String name) {
    if (this.country.isNotEmpty && this.country != country) return false;
    return contains ? names.any(name.contains) : names.contains(name);
  }
}

/// Ordem das principais ligas na tela "Resultados pelo mundo": as do Brasil e
/// as grandes da América do Sul e da Europa primeiro. O site escreve os nomes
/// em inglês ("Brazil - Serie A"); por isso há variações para cada uma.
class LeaguePriority {
  LeaguePriority._();

  static const List<_Rule> _rules = [
    _Rule(['serie a', 'brasileirao', 'serie a betano', 'brasileirao serie a'], country: 'brazil'),
    _Rule(['libertadores'], contains: true),
    _Rule(['uefa champions league'], contains: true),
    _Rule(['champions league'], country: 'europe'),
    _Rule(['copa do brasil', 'brazil cup', 'cup'], country: 'brazil'),
    _Rule(['serie b', 'brasileirao serie b'], country: 'brazil'),
    _Rule(['sudamericana'], contains: true),
    _Rule(['premier league'], country: 'england'),
    _Rule(['la liga', 'laliga', 'primera division'], country: 'spain'),
    _Rule(['serie a'], country: 'italy'),
    _Rule(['bundesliga'], country: 'germany'),
    _Rule(['ligue 1'], country: 'france'),
    _Rule(['uefa europa league'], contains: true),
    _Rule(['europa league'], country: 'europe'),
    _Rule(['liga portugal', 'primeira liga'], country: 'portugal'),
    _Rule(['liga profesional', 'primera division', 'liga profesional argentina'], country: 'argentina'),
    _Rule(['eredivisie'], country: 'netherlands'),
    _Rule(['mls', 'major league soccer'], country: 'usa'),
    _Rule(['pro league', 'saudi pro league'], country: 'saudi arabia'),
    _Rule(['championship'], country: 'england'),
    _Rule(['uefa conference league', 'conference league'], contains: true),
  ];

  /// Posição entre as principais (0 = a mais importante) ou nulo.
  static int? rankOf(String league) {
    final parts = splitLeague(league);
    final country = foldForSearch(parts.country).trim();
    final name = foldForSearch(parts.name).trim();
    for (var i = 0; i < _rules.length; i++) {
      if (_rules[i].matches(country, name)) return i;
    }
    return null;
  }

  static bool isTop(String league) => rankOf(league) != null;

  /// Ordem da lista: as principais pela [rankOf], depois as outras por país
  /// e liga em ordem alfabética.
  static int compare(String a, String b) {
    final rankA = rankOf(a);
    final rankB = rankOf(b);
    if (rankA != null || rankB != null) {
      if (rankA == null) return 1;
      if (rankB == null) return -1;
      if (rankA != rankB) return rankA.compareTo(rankB);
    }
    return foldForSearch(a).compareTo(foldForSearch(b));
  }
}
