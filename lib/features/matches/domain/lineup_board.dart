import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';

/// Atletas de uma posição na aba Escalação (nula = "Sem posição").
typedef LineupBoardSection = ({PlayerPosition? position, List<PlayerDTO> players});

/// Titulares por linha do campo (resumo da aba Escalação).
typedef LineupLineCounts = ({int goalkeepers, int defenders, int midfielders, int forwards, int unknown});

/// Organização da aba Escalação da súmula: blocos por posição na ordem do
/// campo, contagem dos titulares por linha e a busca. Puro, para teste.
class LineupBoard {
  const LineupBoard._();

  /// Ordem dentro do setor: número da camisa (sem número no fim) e o nome
  /// sem acento ("Álvaro" junto dos "A").
  static int compare(PlayerDTO a, PlayerDTO b, Map<String, LineupEntry> entries) {
    final byNumber = (entries[a.id]?.number ?? 999).compareTo(entries[b.id]?.number ?? 999);
    return byNumber != 0 ? byNumber : foldForSearch(a.name).compareTo(foldForSearch(b.name));
  }

  /// [players] em blocos por posição: goleiros → atacantes, sem posição no fim.
  static List<LineupBoardSection> sections(List<PlayerDTO> players, List<LineupEntry> lineup) {
    final entries = {for (final e in lineup) e.playerId: e};
    int order(PlayerDTO p) => PlayerPosition.fromKey(p.position)?.index ?? PlayerPosition.values.length;
    final byOrder = <int, List<PlayerDTO>>{};
    for (final p in players) {
      byOrder.putIfAbsent(order(p), () => []).add(p);
    }
    final orders = byOrder.keys.toList()..sort();
    return [
      for (final o in orders)
        (
          position: o < PlayerPosition.values.length ? PlayerPosition.values[o] : null,
          players: byOrder[o]!..sort((a, b) => compare(a, b, entries)),
        ),
    ];
  }

  /// Os blocos do [sections] para a folha "Quem joga nesta vaga?": primeiro
  /// as posições que mais combinam com a vaga [slot] da [formation]
  /// ([Formation.fitOf]; empate = a ordem do campo), "Sem posição" no fim.
  static List<LineupBoardSection> sectionsForSlot(
    List<PlayerDTO> players,
    List<LineupEntry> lineup,
    Formation formation,
    int slot,
  ) {
    final blocks = sections(players, lineup);
    double fit(LineupBoardSection s) => s.position == null ? double.infinity : formation.fitOf(s.position, slot);
    final order = {for (final (i, s) in blocks.indexed) s: i};
    return blocks
      ..sort((a, b) {
        final byFit = fit(a).compareTo(fit(b));
        return byFit != 0 ? byFit : order[a]!.compareTo(order[b]!);
      });
  }

  /// Titulares por linha (goleiro, defesa, meio, ataque e sem posição).
  static LineupLineCounts lineCounts(List<PlayerDTO> starters) {
    var gk = 0, def = 0, mid = 0, fw = 0, unknown = 0;
    for (final p in starters) {
      switch (PitchLine.of(PlayerPosition.fromKey(p.position))) {
        case PitchLine.goalkeeper:
          gk++;
        case PitchLine.defense:
          def++;
        case PitchLine.midfield:
          mid++;
        case PitchLine.attack:
          fw++;
        case null:
          unknown++;
      }
    }
    return (goalkeepers: gk, defenders: def, midfielders: mid, forwards: fw, unknown: unknown);
  }

  /// Há titulares e nenhum é goleiro (aviso; não trava a confirmação). Com
  /// titular sem posição cadastrada, não dá para saber: sem aviso.
  static bool missingGoalkeeper(List<PlayerDTO> starters) {
    final counts = lineCounts(starters);
    return starters.isNotEmpty && counts.goalkeepers == 0 && counts.unknown == 0;
  }

  /// Busca pelo nome, sem acento nem maiúsculas; vazia = todos.
  static List<PlayerDTO> search(List<PlayerDTO> players, String query) {
    final folded = foldForSearch(query.trim());
    if (folded.isEmpty) return players;
    return [
      for (final p in players)
        if (foldForSearch(p.name).contains(folded)) p,
    ];
  }

  /// Os não relacionados começam recolhidos com o time já completo.
  static bool collapsedByDefault(int starters) => starters >= 11;

  /// Busca só aparece com muitos não relacionados.
  static const int searchFrom = 9;
}
