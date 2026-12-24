/// Dia consultado no soccerstats.com (lista do dia, `dailymatches`). Cada
/// página traz jogos de uns três dias em UTC e o site filtra pela data local
/// no navegador; o app faz o mesmo pelo [offset] (dias a partir de hoje).
enum ResultsDay {
  yesterday('https://www.soccerstats.com/en-gb/dailymatches/yesterday/homevsaway/list', -1),
  today('https://www.soccerstats.com/en-gb/dailymatches/today/homevsaway/list', 0),
  tomorrow('https://www.soccerstats.com/en-gb/dailymatches/tomorrow/homevsaway/list', 1);

  final String url;
  final int offset;

  const ResultsDay(this.url, this.offset);
}
