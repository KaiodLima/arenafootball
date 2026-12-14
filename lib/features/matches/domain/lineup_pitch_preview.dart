import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_report_dtos.dart';
import 'package:arena_soccer/features/matches/domain/formation.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';

/// Lugar de um titular na prévia do campo da súmula: [x] da esquerda para a
/// direita e [y] de cima (ataque) para baixo (goleiro), de 0 a 1 no meio
/// campo; [slot] = vaga da formação (nula = layout automático).
typedef LineupPreviewSpot = ({LineupEntry entry, double x, double y, int? slot});

/// Prévia do campo ao tocar num titular na aba Escalação (puro): os titulares
/// de um time no meio campo, com o mesmo cálculo do campinho do detalhe da
/// partida ([MatchPitch.side]) — na vaga da formação quando ela está completa,
/// senão pelas linhas da posição. Substituições e expulsões não entram.
class LineupPitchPreview {
  const LineupPitchPreview._();

  /// [lineup]: a escalação do time; [formationCode]: a formação da súmula
  /// (nula = livre); [positions]: id do atleta → chave da posição.
  static List<LineupPreviewSpot> spots(
    List<LineupEntry> lineup,
    String? formationCode,
    Map<String, String> positions,
  ) {
    final starters = [
      for (final e in lineup)
        if (e.starter) e,
    ];
    if (starters.isEmpty) return const [];
    final match = MatchDTO(
      id: 'preview',
      homeTeam: '',
      awayTeam: '',
      lineup: MatchLineup(home: starters),
      formations: {if (formationCode != null && formationCode.isNotEmpty) MatchSide.home: formationCode},
    );
    return [
      // O mandante fica na metade de baixo do campo inteiro: vira o meio campo.
      for (final spot in MatchPitch.side(match, MatchSide.home, positions))
        (entry: spot.entry, x: spot.x, y: ((spot.y - 0.5) * 2).clamp(0.0, 1.0), slot: spot.slot),
    ];
  }

  /// As vagas livres da formação [formationCode] no meio campo (mesma escala
  /// dos [spots]); vazia sem formação ou com titular fora das vagas (aí o
  /// campinho segue pelas linhas da posição).
  static List<({int slot, double x, double y})> emptySpots(List<LineupEntry> lineup, String? formationCode) {
    final formation = Formation.parse(formationCode);
    if (formation == null) return const [];
    final starters = [
      for (final e in lineup)
        if (e.starter) e,
    ];
    final match = MatchDTO(id: 'preview', homeTeam: '', awayTeam: '', lineup: MatchLineup(home: starters));
    if (MatchPitch.slotsOnField(match, MatchSide.home, formation, starters) == null) return const [];
    return [
      for (final slot in formation.freeSlots(starters))
        if (formation.slotPlace(slot, MatchSide.home) case final place)
          (slot: slot, x: place.x, y: ((place.y - 0.5) * 2).clamp(0.0, 1.0)),
    ];
  }

  /// A formação usada na prévia (nula = livre ou vagas incompletas).
  static Formation? formationOf(List<LineupPreviewSpot> spots, String? formationCode) =>
      spots.every((s) => s.slot != null) ? Formation.parse(formationCode) : null;
}
