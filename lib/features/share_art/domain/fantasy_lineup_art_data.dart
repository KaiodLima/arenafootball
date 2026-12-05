import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_athlete_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_ranking_dtos.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_lineup.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';

/// Situação da escalação mostrada na arte.
enum FantasyLineupArtPhase {
  /// Rodada aberta: o time montado (sem pontos).
  open,

  /// Rodada travada (em andamento): a escalação gravada e os pontos parciais.
  locked,

  /// Resultado da rodada (a anterior, já apurada).
  result,
}

/// Modelos da arte da escalação.
enum FantasyLineupArtTemplate { pitch, captain, list }

/// Frases de impacto (a arte e o texto do compartilhamento).
enum FantasyLineupArtPhrase { ready, dare, captainCall, bestTeam, join, scored, beatMe }

/// Um atleta da escalação na arte.
class FantasyLineupArtPlayer extends Equatable {
  final String id;
  final FantasySlot slot;

  /// Linha no campo (a LIVRE vai para a linha da posição do atleta).
  final FantasySlot line;
  final String name;
  final String photoUrl;
  final ArtTeam team;
  final bool captain;

  /// Pontos na rodada já com o capitão (nulo = sem apuração ou não jogou).
  final double? points;

  const FantasyLineupArtPlayer({
    required this.id,
    required this.slot,
    required this.line,
    required this.name,
    this.photoUrl = '',
    this.team = const ArtTeam(name: ''),
    this.captain = false,
    this.points,
  });

  /// "Ângelo" de "Ângelo Atacante da Silva": o primeiro nome (ou o apelido).
  String get shortName {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first;
    // Primeiro nome curto ("Zé", "Edu") vem com o sobrenome.
    return parts.first.length <= 3 ? '${parts.first} ${parts[1]}' : parts.first;
  }

  @override
  List<Object?> get props => [id, slot, line, name, photoUrl, team, captain, points];
}

/// Dados da arte da escalação do Arena Fantasy, montados do que a tela de
/// escalação já carregou (sem leitura nova). O link abre a escalação no app.
class FantasyLineupArtData extends Equatable {
  final FantasyLineupArtPhase phase;
  final int round;
  final String championship;
  final List<String> logoUrls;
  final String userName;
  final String userPhotoUrl;

  /// Na ordem das vagas (GOL, ZAG, MEI, ATA, LIVRE).
  final List<FantasyLineupArtPlayer> players;

  /// Total da rodada (nulo = antes da apuração).
  final double? totalPoints;
  final double captainMultiplier;
  final String link;

  const FantasyLineupArtData({
    required this.phase,
    this.round = 0,
    this.championship = '',
    this.logoUrls = const [],
    this.userName = '',
    this.userPhotoUrl = '',
    this.players = const [],
    this.totalPoints,
    this.captainMultiplier = 1.5,
    this.link = '',
  });

  /// Da [lineup] com os atletas e times carregados; [points] = pontos por
  /// atleta já com o capitão (só de quem jogou). Vaga vazia fica de fora.
  factory FantasyLineupArtData.of({
    required FantasyLineupArtPhase phase,
    required FantasyLineup lineup,
    required Map<String, FantasyAthleteDTO> athletes,
    Map<String, TeamDTO> teams = const {},
    Map<String, double> points = const {},
    double? totalPoints,
    required int round,
    required String championship,
    List<String> logoUrls = const [],
    required String championshipDocId,
    String userName = '',
    String userPhotoUrl = '',
    double captainMultiplier = 1.5,
  }) {
    final players = <FantasyLineupArtPlayer>[];
    for (final spot in lineup.spots) {
      final id = lineup.idAt(spot) ?? '';
      if (id.isEmpty) continue;
      final athlete = athletes[id];
      final team = teams[athlete?.teamId ?? ''];
      players.add(FantasyLineupArtPlayer(
        id: id,
        slot: spot.slot,
        line: spot.slot == FantasySlot.flex ? fantasyFlexLine(athlete?.position) : spot.slot,
        name: athlete?.name ?? '',
        photoUrl: athlete?.photoUrl ?? '',
        team: ArtTeam(
          name: team?.name.isNotEmpty == true ? team!.name : (athlete?.team ?? ''),
          crestUrl: team?.imageUrl ?? '',
          primaryColor: team?.primaryColor ?? '',
          secondaryColor: team?.secondaryColor ?? '',
        ),
        captain: id == lineup.captainId,
        points: phase == FantasyLineupArtPhase.open ? null : points[id],
      ));
    }
    return FantasyLineupArtData(
      phase: phase,
      round: round,
      championship: championship,
      logoUrls: logoUrls,
      userName: userName,
      userPhotoUrl: userPhotoUrl,
      players: players,
      totalPoints: phase == FantasyLineupArtPhase.open ? null : totalPoints,
      captainMultiplier: captainMultiplier,
      link: championshipDocId.isEmpty ? '' : fantasyLink(championshipDocId),
    );
  }

  bool get isEmpty => players.isEmpty;

  bool get hasPoints => totalPoints != null;

  FantasyLineupArtPlayer? get captain => players.where((p) => p.captain).firstOrNull;

  /// Linhas do campinho, do ataque (em cima) ao gol (embaixo).
  List<List<FantasyLineupArtPlayer>> get pitchRows => [
        for (final line in const [
          FantasySlot.forward,
          FantasySlot.midfielder,
          FantasySlot.defender,
          FantasySlot.goalkeeper,
        ])
          if (players.any((p) => p.line == line))
            [
              for (final p in players)
                if (p.line == line) p
            ],
      ];

  /// Frases oferecidas nesta situação (a 1ª é a padrão).
  List<FantasyLineupArtPhrase> get phrases => phrasesFor(phase, hasPoints: hasPoints);

  static List<FantasyLineupArtPhrase> phrasesFor(FantasyLineupArtPhase phase, {bool hasPoints = false}) =>
      phase == FantasyLineupArtPhase.result || (phase == FantasyLineupArtPhase.locked && hasPoints)
          ? const [
              FantasyLineupArtPhrase.scored,
              FantasyLineupArtPhrase.beatMe,
              FantasyLineupArtPhrase.captainCall,
              FantasyLineupArtPhrase.dare,
            ]
          : const [
              FantasyLineupArtPhrase.ready,
              FantasyLineupArtPhrase.dare,
              FantasyLineupArtPhrase.captainCall,
              FantasyLineupArtPhrase.bestTeam,
              FantasyLineupArtPhrase.join,
            ];

  /// "25", "12,5".
  static String pointsText(double points) => fantasyPointsLabel(points);

  @override
  List<Object?> get props =>
      [phase, round, championship, logoUrls, userName, userPhotoUrl, players, totalPoints, captainMultiplier, link];
}
