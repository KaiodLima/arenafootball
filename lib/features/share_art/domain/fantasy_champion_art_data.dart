import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/news/data/dtos/fantasy_news_athlete.dart';

/// Dados da arte do campeão do Arena Fantasy (sem leitura: o `campeao` do
/// Fantasy e a classificação geral que o ranking já carregou). Os
/// participantes usam o [FantasyNewsAthlete] (nome, foto, pontos e colocação)
/// para reaproveitar as peças das artes do Fantasy.
class FantasyChampionArtData extends Equatable {
  /// Os campeões (empate = vários, até 3), colocação 1.
  final List<FantasyNewsAthlete> champions;

  /// O pódio: os campeões e os seguintes do geral, até 3 (empate = mesma colocação).
  final List<FantasyNewsAthlete> podium;
  final String championship;
  final List<String> logos;
  final String season;

  /// Participantes do Fantasy (0 = não mostra).
  final int participants;

  /// `/fantasy/<idDocCampeonato>` (QR e texto); vazio = sem link.
  final String link;

  const FantasyChampionArtData({
    this.champions = const [],
    this.podium = const [],
    this.championship = '',
    this.logos = const [],
    this.season = '',
    this.participants = 0,
    this.link = '',
  });

  factory FantasyChampionArtData.of({
    required List<FantasyChampionDTO> champions,
    List<FantasyRankingEntry> entries = const [],
    String championship = '',
    List<String> logos = const [],
    String season = '',
    int participants = 0,
    String championshipDocId = '',
  }) {
    final winners = [
      for (final c in champions.take(3))
        FantasyNewsAthlete(id: c.uid, name: c.name, photoUrl: c.photoUrl, points: c.points, rank: 1),
    ];
    final ids = {for (final c in champions) c.uid};
    final others = entries.where((e) => !ids.contains(e.uid)).toList()..sort((a, b) => b.points.compareTo(a.points));
    final podium = [...winners];
    for (final e in others) {
      if (podium.length >= 3) break;
      final previous = podium.isEmpty ? null : podium.last;
      // Empate com o anterior = a mesma colocação; senão, a posição na lista.
      final rank = previous != null && previous.points == e.points ? previous.rank : podium.length + 1;
      podium.add(FantasyNewsAthlete(id: e.uid, name: e.name, photoUrl: e.photoUrl, points: e.points, rank: rank));
    }
    return FantasyChampionArtData(
      champions: winners,
      podium: podium,
      championship: championship,
      logos: logos,
      season: season,
      participants: participants,
      link: championshipDocId.isEmpty ? '' : fantasyLink(championshipDocId),
    );
  }

  bool get isEmpty => champions.isEmpty;

  /// Mais de um campeão (empate).
  bool get tied => champions.length > 1;

  /// O pódio só faz sentido com alguém além dos campeões.
  bool get hasPodium => podium.length > champions.length;

  @override
  List<Object?> get props => [champions, podium, championship, logos, season, participants, link];
}
