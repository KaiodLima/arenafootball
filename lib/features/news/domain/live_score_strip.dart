import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/news/data/dtos/live_clock.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';

/// Regras da faixa fixa de placares no topo do feed (`LiveScoresBar`): quais
/// jogos ao vivo entram e quando ela aparece. Puro, para teste.
class LiveScoreStrip {
  const LiveScoreStrip._();

  /// Card ao vivo encerrado (pelo `status_partida` ou pelo relógio copiado),
  /// a mesma regra do `LiveMatchCard`.
  static bool finished(NewsDTO news) =>
      news.matchStatus == NewsDTO.matchStatusFinished || news.liveClock?.status == NewsDTO.matchStatusFinished;

  /// Os jogos da faixa: os cards ao vivo do feed que ainda não acabaram, na
  /// ordem do feed.
  static List<NewsDTO> matchesOf(List<NewsDTO> feed) => [
        for (final news in feed)
          if (news.isLive && news.isVisible && !finished(news)) news,
      ];

  /// A faixa aparece com jogo ao vivo, nenhum card ao vivo à vista
  /// ([anyCardVisible]) e a rolagem ([offset]) já passou do fim de algum
  /// card ao vivo ([passedAt]: a rolagem em que o fim de cada card chega ao
  /// topo da lista).
  static bool visible({
    required bool hasMatches,
    required double offset,
    required Iterable<double> passedAt,
    required bool anyCardVisible,
  }) =>
      hasMatches && !anyCardVisible && passedAt.any((at) => offset >= at);
}

/// Minuto mostrado embaixo do placar ao vivo: pelo relógio da partida
/// ([clock]; "Intervalo" parado = [halfTimeLabel]) ou, card antigo sem
/// relógio, o minuto do último lance ([lastMinute]). Nulo = sem minuto.
String? liveMinuteLabel({
  required LiveClock? clock,
  required bool halfTime,
  required int? lastMinute,
  required DateTime now,
  required String halfTimeLabel,
}) {
  if (clock == null) return lastMinute == null ? null : "$lastMinute'";
  if (halfTime) return halfTimeLabel;
  final state = MatchClock.of(clock.toMatch(), now);
  if (state.phase == MatchClockPhase.halfTime) return halfTimeLabel;
  return state.minuteLabel;
}
