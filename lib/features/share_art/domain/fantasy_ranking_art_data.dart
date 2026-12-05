import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_score_dto.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_ranking_view.dart';

/// De qual aba do ranking do Fantasy a arte saiu.
enum FantasyRankingArtKind { round, overall, athletes }

/// Modelos da arte do ranking ([mine] só com a conta no ranking).
enum FantasyRankingArtTemplate { table, podium, leader, mine }

/// Uma linha da arte: participante (rodada/geral) ou atleta (craques da rodada).
class FantasyRankingArtRow extends Equatable {
  final int position;
  final String name;
  final String photoUrl;
  final double points;

  /// A conta logada (destaque "VOCÊ").
  final bool mine;

  /// Divide a posição com outra linha.
  final bool tied;

  /// Campeão do Fantasy (aba Geral com a competição encerrada).
  final bool champion;

  /// Só nos atletas: o time e a vaga (`gol`/`zag`/`mei`/`ata`).
  final String team;
  final String positionKey;

  /// 0..1: pontos em relação aos do líder (a barra da linha).
  final double fraction;

  const FantasyRankingArtRow({
    required this.position,
    required this.name,
    this.photoUrl = '',
    this.points = 0,
    this.mine = false,
    this.tied = false,
    this.champion = false,
    this.team = '',
    this.positionKey = '',
    this.fraction = 0,
  });

  @override
  List<Object?> get props => [position, name, photoUrl, points, mine, tied, champion, team, positionKey, fraction];
}

/// A posição da conta (modelo "Minha posição").
class FantasyRankingArtMine extends Equatable {
  final int position;
  final double points;
  final String name;
  final String photoUrl;

  /// Quem a conta persegue (vazio = lidera) e quantos pontos faltam.
  final String chaseName;
  final double chaseGap;

  const FantasyRankingArtMine({
    required this.position,
    required this.points,
    this.name = '',
    this.photoUrl = '',
    this.chaseName = '',
    this.chaseGap = 0,
  });

  bool get leads => chaseName.isEmpty;

  @override
  List<Object?> get props => [position, points, name, photoUrl, chaseName, chaseGap];
}

/// Dados da arte do ranking do Arena Fantasy, montados do que a tela de
/// ranking já carregou (sem leitura nova). O link leva ao Fantasy do campeonato.
class FantasyRankingArtData extends Equatable {
  /// Linhas que a arte mostra no máximo.
  static const int maxRows = 10;

  final FantasyRankingArtKind kind;

  /// Rodada mostrada (0 no geral).
  final int round;
  final String championship;
  final List<String> logoUrls;
  final List<FantasyRankingArtRow> rows;

  /// Participantes (rodada/geral) ou atletas pontuados (atletas).
  final int participants;
  final FantasyRankingArtMine? mine;
  final String link;

  const FantasyRankingArtData({
    required this.kind,
    this.round = 0,
    this.championship = '',
    this.logoUrls = const [],
    this.rows = const [],
    this.participants = 0,
    this.mine,
    this.link = '',
  });

  /// Rodada ou Geral: as [entries] já ordenadas (`sortFantasyRanking`), a conta
  /// [uid] com a posição/pontos dela (nulos = fora do ranking) e os campeões
  /// (só no geral).
  factory FantasyRankingArtData.participants({
    required FantasyRankingArtKind kind,
    int round = 0,
    required String championship,
    List<String> logoUrls = const [],
    required String championshipDocId,
    required List<FantasyRankingEntry> entries,
    String uid = '',
    int? myPosition,
    double? myPoints,
    String myName = '',
    String myPhotoUrl = '',
    int totalParticipants = 0,
    Set<String> championUids = const {},
  }) {
    final positions = fantasyPositions(entries);
    final count = entries.length < maxRows ? entries.length : maxRows;
    final rows = [
      for (var i = 0; i < count; i++)
        FantasyRankingArtRow(
          position: positions[i],
          name: entries[i].name,
          photoUrl: entries[i].photoUrl,
          points: entries[i].points,
          mine: uid.isNotEmpty && entries[i].uid == uid,
          tied: FantasyRankingView.isTied(positions, i),
          champion: championUids.contains(entries[i].uid),
          fraction: FantasyRankingView.barFraction(entries, i),
        ),
    ];
    FantasyRankingArtMine? mine;
    if (uid.isNotEmpty && myPosition != null && myPoints != null) {
      final own = entries.where((e) => e.uid == uid).firstOrNull;
      final chase = FantasyRankingView.chase(entries, uid, myPoints);
      mine = FantasyRankingArtMine(
        position: myPosition,
        points: myPoints,
        name: own?.name.isNotEmpty == true ? own!.name : myName,
        photoUrl: own?.photoUrl.isNotEmpty == true ? own!.photoUrl : myPhotoUrl,
        chaseName: chase?.name ?? '',
        chaseGap: chase?.gap ?? 0,
      );
    }
    return FantasyRankingArtData(
      kind: kind,
      round: kind == FantasyRankingArtKind.overall ? 0 : round,
      championship: championship,
      logoUrls: logoUrls,
      rows: rows,
      participants: FantasyRankingView.participants(entries, total: totalParticipants),
      mine: mine,
      link: championshipDocId.isEmpty ? '' : fantasyLink(championshipDocId),
    );
  }

  /// Craques da rodada: os atletas em ordem de total (o top da aba Atletas).
  factory FantasyRankingArtData.athletes({
    required int round,
    required String championship,
    List<String> logoUrls = const [],
    required String championshipDocId,
    required List<FantasyAthleteScoreDTO> athletes,
  }) {
    final positions = <int>[];
    for (var i = 0; i < athletes.length; i++) {
      positions.add(i > 0 && athletes[i].total == athletes[i - 1].total ? positions[i - 1] : i + 1);
    }
    final leader = athletes.isEmpty ? 0.0 : athletes.first.total;
    final count = athletes.length < maxRows ? athletes.length : maxRows;
    return FantasyRankingArtData(
      kind: FantasyRankingArtKind.athletes,
      round: round,
      championship: championship,
      logoUrls: logoUrls,
      rows: [
        for (var i = 0; i < count; i++)
          FantasyRankingArtRow(
            position: positions[i],
            name: athletes[i].name,
            photoUrl: athletes[i].photoUrl,
            points: athletes[i].total,
            tied: FantasyRankingView.isTied(positions, i),
            team: athletes[i].team,
            positionKey: athletes[i].position ?? '',
            fraction: leader <= 0 ? 0 : (athletes[i].total / leader).clamp(0.0, 1.0),
          ),
      ],
      participants: athletes.length,
      link: championshipDocId.isEmpty ? '' : fantasyLink(championshipDocId),
    );
  }

  bool get isEmpty => rows.isEmpty;

  FantasyRankingArtRow? get leader => rows.isEmpty ? null : rows.first;

  /// Modelos que fazem sentido com estes dados, na ordem das fichas.
  List<FantasyRankingArtTemplate> get availableTemplates => [
        FantasyRankingArtTemplate.table,
        if (rows.length >= 3) FantasyRankingArtTemplate.podium,
        FantasyRankingArtTemplate.leader,
        if (mine != null) FantasyRankingArtTemplate.mine,
      ];

  /// O modelo inicial: o pódio, se houver; senão a tabela.
  FantasyRankingArtTemplate get defaultTemplate =>
      rows.length >= 3 ? FantasyRankingArtTemplate.podium : FantasyRankingArtTemplate.table;

  /// "25", "12,5" (vírgula, sem casas à toa).
  static String pointsText(double points) => fantasyPointsLabel(points);

  @override
  List<Object?> get props => [kind, round, championship, logoUrls, rows, participants, mine, link];
}
