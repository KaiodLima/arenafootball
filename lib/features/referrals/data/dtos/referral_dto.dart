import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Recusa da indicação, gravada pelas functions (`indicacoes/{uid}.recusa`).
enum ReferralRefusal {
  code('codigo'),
  own('propria'),
  oldAccount('conta_antiga');

  final String key;

  const ReferralRefusal(this.key);

  static ReferralRefusal? fromKey(String? key) => values.where((r) => r.key == key).firstOrNull;
}

/// `indicacoes/{uid}` (só as functions gravam): saldo de pacotinhos extras,
/// quantos amigos a conta indicou e se a indicação dela valeu.
class ReferralDTO extends Equatable {
  final int invited;
  final int extraPacks;
  final int extraPacksEarned;
  final bool validated;
  final ReferralRefusal? refusal;

  /// Vídeos premiados (`videosDia` {dia, qtd}, dia de Brasília "AAAA-M-D").
  final String videoDay;
  final int videosOnDay;

  /// Trocas de repetidas liberadas por vídeo e ainda não usadas (`trocasExtras`).
  final int extraTrades;

  /// Total de trocas já liberadas por vídeo (`trocasVideo`): sobe a cada vídeo (sinal do app).
  final int tradeVideos;

  /// Vídeos de troca do dia (`videosTrocaDia` {dia, qtd}, dia de Brasília "AAAA-M-D").
  final String tradeVideoDay;
  final int tradeVideosOnDay;

  /// Vídeos de pontos de troca do dia (`videosPontosDia` {dia, qtd}, dia de Brasília).
  final String pointsVideoDay;
  final int pointsVideosOnDay;

  const ReferralDTO({
    this.invited = 0,
    this.extraPacks = 0,
    this.extraPacksEarned = 0,
    this.validated = false,
    this.refusal,
    this.videoDay = '',
    this.videosOnDay = 0,
    this.extraTrades = 0,
    this.tradeVideos = 0,
    this.tradeVideoDay = '',
    this.tradeVideosOnDay = 0,
    this.pointsVideoDay = '',
    this.pointsVideosOnDay = 0,
  });

  factory ReferralDTO.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const ReferralDTO();
    int count(Object? value) => value is num ? value.toInt() : 0;
    final videos = data['videosDia'];
    final tradeVideos = data['videosTrocaDia'];
    final pointsVideos = data['videosPontosDia'];
    return ReferralDTO(
      invited: count(data['indicados']),
      extraPacks: count(data['pacotesExtras']),
      extraPacksEarned: count(data['pacotesExtrasGanhos']),
      validated: data['validadaEm'] != null,
      refusal: ReferralRefusal.fromKey(data['recusa']?.toString()),
      videoDay: videos is Map ? (videos['dia'] ?? '').toString() : '',
      videosOnDay: videos is Map ? count(videos['qtd']) : 0,
      extraTrades: count(data['trocasExtras']),
      tradeVideos: count(data['trocasVideo']),
      tradeVideoDay: tradeVideos is Map ? (tradeVideos['dia'] ?? '').toString() : '',
      tradeVideosOnDay: tradeVideos is Map ? count(tradeVideos['qtd']) : 0,
      pointsVideoDay: pointsVideos is Map ? (pointsVideos['dia'] ?? '').toString() : '',
      pointsVideosOnDay: pointsVideos is Map ? count(pointsVideos['qtd']) : 0,
    );
  }

  @override
  List<Object?> get props => [
        invited,
        extraPacks,
        extraPacksEarned,
        validated,
        refusal,
        videoDay,
        videosOnDay,
        extraTrades,
        tradeVideos,
        tradeVideoDay,
        tradeVideosOnDay,
        pointsVideoDay,
        pointsVideosOnDay,
      ];
}

/// `config/indicacao`: o admin liga/desliga o "Indique amigos" (sem o doc =
/// desligado).
class ReferralConfigDTO extends Equatable {
  final bool enabled;

  const ReferralConfigDTO({this.enabled = false});

  factory ReferralConfigDTO.fromMap(Map<String, dynamic>? data) => ReferralConfigDTO(enabled: data?['ativo'] == true);

  @override
  List<Object?> get props => [enabled];
}

/// Amigo que entrou pelo convite (`indicacoes/{uid}/indicados/{uidAmigo}`).
class ReferredFriendDTO extends Equatable {
  final String id;
  final String name;
  final DateTime? at;

  const ReferredFriendDTO({required this.id, required this.name, this.at});

  factory ReferredFriendDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    final at = data['em'];
    return ReferredFriendDTO(
      id: doc.id,
      name: (data['nome'] ?? '').toString(),
      at: at is Timestamp ? at.toDate() : null,
    );
  }

  @override
  List<Object?> get props => [id, name, at];
}
