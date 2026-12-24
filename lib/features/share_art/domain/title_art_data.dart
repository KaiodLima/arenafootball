import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/core/utils/team_key.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';

/// Dados da arte de comemoração de um título do atleta (aba Títulos do
/// perfil): só o que o perfil já carregou, sem leitura nova.
class TitleArtData extends Equatable {
  final AthleteTitleKind kind;
  final String name;
  final String photoUrl;

  /// Time do título: o do pódio (campeão/vice), senão o do perfil quando o
  /// nome bate, senão só o nome.
  final ArtTeam team;

  /// Competição (vazio no craque da partida, que é da temporada).
  final String championship;
  final List<String> championshipLogos;
  final String season;

  /// Gols (artilheiro), assistências (rei das assistências) ou vezes eleito
  /// (craque da partida); 0 nos outros.
  final int value;

  /// Link público do atleta (QR e texto).
  final String link;

  const TitleArtData({
    required this.kind,
    required this.name,
    required this.team,
    required this.season,
    this.photoUrl = '',
    this.championship = '',
    this.championshipLogos = const [],
    this.value = 0,
    this.link = '',
  });

  List<String> get _words => name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  /// "Ronaldo" de "Ronaldo Nazário Lima" (vazio com um nome só).
  String get firstName {
    final words = _words;
    return words.length > 1 ? words.first : '';
  }

  /// O destaque: o resto do nome, ou o nome inteiro se for um só.
  String get highlightName {
    final words = _words;
    return words.length > 1 ? words.sublist(1).join(' ') : name.trim();
  }

  /// Iniciais (silhueta quando não há foto).
  String get initials => ArtTeam(name: name).initials;

  /// Prata no vice; ouro nos outros.
  bool get silver => kind == AthleteTitleKind.runnerUp;

  /// [playerSeason] = a temporada do cadastro [player] (o id do atleta muda
  /// por temporada); sem ela, a do título.
  factory TitleArtData.of({
    required AthleteTitle title,
    required PlayerDTO player,
    TeamDTO? profileTeam,
    String? playerSeason,
  }) {
    final teamName = title.team.trim();
    final ArtTeam team;
    if (title.crestUrl.isNotEmpty || title.primaryColor.isNotEmpty) {
      team = ArtTeam(
        name: teamName,
        crestUrl: title.crestUrl,
        primaryColor: title.primaryColor,
        secondaryColor: title.secondaryColor,
      );
    } else if (profileTeam != null && (teamName.isEmpty || sameTeam(nameA: teamName, nameB: profileTeam.name))) {
      team = ArtTeam(
        name: profileTeam.name,
        crestUrl: profileTeam.imageUrl,
        primaryColor: profileTeam.primaryColor,
        secondaryColor: profileTeam.secondaryColor,
      );
    } else {
      team = ArtTeam(name: teamName);
    }
    return TitleArtData(
      kind: title.kind,
      name: player.name,
      photoUrl: player.imageUrl.trim(),
      team: team,
      championship: title.championship,
      championshipLogos: title.logoUrl.isEmpty ? const [] : [title.logoUrl],
      season: title.season,
      value: title.value,
      link: player.id.isEmpty ? appLink : athleteLink(playerSeason ?? title.season, player.id),
    );
  }

  @override
  List<Object?> get props => [kind, name, photoUrl, team, championship, championshipLogos, season, value, link];
}
