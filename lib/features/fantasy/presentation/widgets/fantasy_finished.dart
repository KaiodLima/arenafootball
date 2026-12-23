import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_ranking_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Abre os resultados de um Fantasy encerrado: o ranking na aba Geral (só
/// leitura; Rodada, Atletas e Histórico seguem nas abas).
void openFantasyResults(BuildContext context, FantasyConfigDTO config) {
  Navigator.pushNamed(
    context,
    AppRoutes.fantasyRankingPage,
    arguments: FantasyRankingArgs(config.toChampionship(), tab: FantasyRankingTab.overall),
  );
}

/// Texto do campeão do Fantasy encerrado ("Campeão: Ana · 120 pts"), ou os
/// participantes sem campeão.
String fantasyFinishedSummary(AppLocalizations l10n, FantasyConfigDTO config) {
  final champions = config.champions;
  if (champions.isEmpty) return l10n.fantasyFinishedParticipants(config.participants);
  final names = champions.map((c) => c.name).where((n) => n.isNotEmpty).join(', ');
  return '${l10n.fantasyFinishedChampion(names)} · ${fantasyPointsLabel(champions.first.points)} pts';
}
