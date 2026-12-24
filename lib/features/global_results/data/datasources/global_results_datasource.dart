import 'package:either_dart/either.dart';
import 'package:http/http.dart' as http;
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_details_dto.dart';
import 'package:arena_soccer/features/global_results/data/dtos/scraped_match_dto.dart';
import 'package:arena_soccer/features/global_results/data/parsers/soccer_stats_parser.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';

/// Baixa as páginas do soccerstats.com e extrai as partidas e os gols.
class GlobalResultsDataSource {
  final http.Client _client;
  final SoccerStatsParser _parser;

  GlobalResultsDataSource(this._client, this._parser);

  static const String _logName = 'GlobalResultsDataSource';
  static const String _userAgent =
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36';

  /// Código da falha quando o site barra o acesso (Cloudflare).
  static const String blockedCode = '403';

  /// Cabeçalhos de navegador: o Cloudflare do site responde 403 (desafio)
  /// para pedido só com o User-Agent; com o conjunto completo, deixa passar.
  /// O cookie `tz` (minutos em relação ao UTC) fica por garantia; os
  /// horários saem do `data-utc` de cada jogo.
  static Map<String, String> headers() => {
        'User-Agent': _userAgent,
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'pt-BR,pt;q=0.9,en;q=0.8',
        'Referer': 'https://www.soccerstats.com/en-gb/',
        'Sec-Fetch-Dest': 'document',
        'Sec-Fetch-Mode': 'navigate',
        'Sec-Fetch-Site': 'same-origin',
        'Upgrade-Insecure-Requests': '1',
        'Cookie': 'tz=${DateTime.now().timeZoneOffset.inMinutes}',
      };

  Future<Either<Failure, List<ScrapedMatchDTO>>> getMatches(ResultsDay day) =>
      _fetch(day.url, 'Não foi possível carregar os resultados.', _parser.parse);

  /// Página do jogo: gols, últimos resultados e números dos dois times.
  Future<Either<Failure, ScrapedMatchDetailsDTO>> getMatchDetails(String url) =>
      _fetch(url, 'Não foi possível carregar o jogo.', _parser.parseDetails);

  Future<Either<Failure, T>> _fetch<T>(String url, String fallback, T Function(String html) parse) async {
    try {
      final response = await _client.get(Uri.parse(url), headers: headers());
      if (response.statusCode != 200) {
        AppLogger.e('GET $url status=${response.statusCode}', name: _logName);
        return Left(ErrorWithMessage(fallback, code: '${response.statusCode}'));
      }
      return Right(parse(response.body));
    } catch (e) {
      AppLogger.e('GET $url', name: _logName, error: e);
      return Left(ErrorWithMessage(fallback));
    }
  }
}
