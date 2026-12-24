import 'package:arena_soccer/core/services/share_service.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/results_day.dart';
import 'package:arena_soccer/features/global_results/domain/league_priority.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// "Inglaterra · Premier League" (país traduzido quando [portuguese]).
String globalLeagueLabel(String league, {required bool portuguese}) {
  final parts = splitLeague(league);
  if (parts.country.isEmpty) return parts.name;
  return '${countryLabel(parts.country, portuguese: portuguese)} · ${parts.name}';
}

/// Texto de compartilhar um jogo: encerrado, ao vivo ou a jogar, sempre com
/// o link do app no fim.
String globalMatchShareText(
  AppLocalizations l10n,
  GlobalMatch match, {
  required ResultsDay day,
  required bool portuguese,
}) {
  final league = globalLeagueLabel(match.league, portuguese: portuguese);
  if (match.hasScore) {
    final line = '${match.homeTeam} ${match.homeGoals} × ${match.awayGoals} ${match.awayTeam}';
    return match.isLive
        ? l10n.globalResultsShareLive(league, line, appLink)
        : l10n.globalResultsShareFinished(league, line, appLink);
  }
  final when = switch (day) {
    ResultsDay.yesterday => l10n.globalResultsYesterday,
    ResultsDay.today => l10n.globalResultsToday,
    ResultsDay.tomorrow => l10n.globalResultsTomorrow,
  }
      .toLowerCase();
  return l10n.globalResultsShareScheduled(
    league,
    '${match.homeTeam} x ${match.awayTeam}',
    when,
    match.kickoff.isEmpty ? '--:--' : match.kickoff,
    appLink,
  );
}

Future<void> shareGlobalMatch(
  AppLocalizations l10n,
  GlobalMatch match, {
  required ResultsDay day,
  required bool portuguese,
}) =>
    ShareService.shareText(globalMatchShareText(l10n, match, day: day, portuguese: portuguese));
