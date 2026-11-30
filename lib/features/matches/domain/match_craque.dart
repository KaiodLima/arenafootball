import 'package:equatable/equatable.dart';

/// `partidas.craque`: o craque da partida. Eleito pelos votos (gravado pelas
/// functions quando a votação fecha) ou **definido manualmente** por quem
/// gerencia a partida (`manual: true`, `definidoPor`, `definidoEm`). Para o
/// público os dois aparecem iguais; só quem gerencia vê a diferença
/// ([manualBadgeVisible]).
class MatchCraque extends Equatable {
  static const nameField = 'nome';
  static const playerIdField = 'idJogador';
  static const teamIdField = 'idTime';
  static const votesField = 'votos';
  static const percentField = 'percentual';
  static const manualField = 'manual';
  static const setByField = 'definidoPor';
  static const setAtField = 'definidoEm';

  final String playerId;
  final String playerName;
  final String teamId;

  /// Votos reais do atleta (no manual, contados pelo app na escolha; 0 sem votos).
  final int votes;

  /// Porcentagem (0–100) dos votos válidos.
  final int percent;

  /// Escolhido por quem gerencia a partida (não pelos votos).
  final bool manual;

  /// Uid de quem escolheu (só no manual).
  final String setBy;

  /// Hora do servidor da escolha (só no manual).
  final DateTime? setAt;

  const MatchCraque({
    this.playerId = '',
    required this.playerName,
    this.teamId = '',
    this.votes = 0,
    this.percent = 0,
    this.manual = false,
    this.setBy = '',
    this.setAt,
  });

  static int _int(Object? value) => value is num ? value.round() : int.tryParse(value?.toString() ?? '') ?? 0;

  /// Lê o mapa gravado (Firestore ou cache); [timeOf] converte a hora.
  /// Sem nome nem id = nulo.
  static MatchCraque? fromMap(Object? raw, DateTime? Function(Object?) timeOf) {
    if (raw is! Map) return null;
    final id = raw[playerIdField]?.toString().trim() ?? '';
    final name = raw[nameField]?.toString().trim() ?? '';
    if (id.isEmpty && name.isEmpty) return null;
    return MatchCraque(
      playerId: id,
      playerName: name,
      teamId: raw[teamIdField]?.toString() ?? '',
      votes: _int(raw[votesField]).clamp(0, 1 << 30),
      percent: _int(raw[percentField]).clamp(0, 100),
      manual: raw[manualField] == true,
      setBy: raw[setByField]?.toString() ?? '',
      setAt: timeOf(raw[setAtField]),
    );
  }

  /// Campos gravados na escolha manual (a hora do servidor entra no DataSource).
  Map<String, Object> toManualMap() => {
        nameField: playerName,
        playerIdField: playerId,
        teamIdField: teamId,
        votesField: votes,
        percentField: percent,
        manualField: true,
        setByField: setBy,
      };

  /// Para o cache local (hora em milissegundos).
  Map<String, Object?> toCache() => {
        nameField: playerName,
        playerIdField: playerId,
        teamIdField: teamId,
        votesField: votes,
        percentField: percent,
        if (manual) manualField: true,
        if (setBy.isNotEmpty) setByField: setBy,
        if (setAt != null) setAtField: setAt!.millisecondsSinceEpoch,
      };

  /// O selo "Definido manualmente" (e o "Voltar para a votação") só para quem
  /// gerencia a partida; o público vê como qualquer eleito.
  bool manualBadgeVisible({required bool canManage}) => manual && canManage;

  @override
  List<Object?> get props => [playerId, playerName, teamId, votes, percent, manual, setBy, setAt];
}
