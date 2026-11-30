import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';

/// O que a arte precisa para o recorte do atleta (foto sem fundo).
class PlayerCutoutRequest extends Equatable {
  /// `urlImagem` do atleta (vazio = sem foto, sem recorte).
  final String photoUrl;
  final String playerId;
  final String season;

  /// Recorte já guardado no atleta (`urlImagemRecorte`) e a foto de onde saiu (`recorteDe`).
  final String storedUrl;
  final String storedOf;

  /// Quem abre pode gravar o atleta ([canSavePlayerCutout]): o recorte novo
  /// vai para o Storage e para o cadastro (todos passam a usar).
  final bool canSave;

  const PlayerCutoutRequest({
    required this.photoUrl,
    this.playerId = '',
    this.season = '',
    this.storedUrl = '',
    this.storedOf = '',
    this.canSave = false,
  });

  factory PlayerCutoutRequest.of(PlayerDTO player, {required String season, required bool canSave}) =>
      PlayerCutoutRequest(
        photoUrl: player.imageUrl.trim(),
        playerId: player.id,
        season: season,
        storedUrl: player.cutoutUrl,
        storedOf: player.cutoutOf,
        canSave: canSave && player.id.isNotEmpty,
      );

  /// O recorte guardado ainda é da foto atual: usa direto, sem processar.
  bool get hasValidStored => photoUrl.isNotEmpty && storedUrl.isNotEmpty && storedOf == photoUrl;

  @override
  List<Object?> get props => [photoUrl, playerId, season, storedUrl, storedOf, canSave];
}

/// Recorte pronto: [source] = URL (guardado no atleta) ou caminho do arquivo
/// no aparelho; [uploadPending] = ainda falta enviar para todos.
class PlayerCutout extends Equatable {
  final String source;
  final bool uploadPending;

  const PlayerCutout(this.source, {this.uploadPending = false});

  bool get isRemote => source.startsWith('http://') || source.startsWith('https://');

  @override
  List<Object?> get props => [source, uploadPending];
}

/// Quem abre a arte pode gravar o recorte no atleta? As mesmas pessoas que as
/// regras deixam mexer no cadastro: o admin, o dono do time (principal ou de
/// uma inscrição), o organizador de uma competição em que ele está inscrito e
/// o próprio atleta (conta vinculada).
bool canSavePlayerCutout({
  required PlayerDTO player,
  required bool isAdmin,
  required String uid,
  required bool Function(String id, String name) ownsTeam,
  Set<int> organizerChampionships = const {},
}) {
  if (player.id.isEmpty) return false;
  if (isAdmin) return true;
  if (uid.isNotEmpty && player.userId == uid) return true;
  if (ownsTeam(player.teamId, player.team)) return true;
  if (player.enrollments.any((e) => ownsTeam(e.teamId, e.team))) return true;
  return player.enrollments.any((e) => organizerChampionships.contains(e.championshipId));
}
