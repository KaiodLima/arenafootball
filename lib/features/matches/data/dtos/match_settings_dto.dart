import 'package:equatable/equatable.dart';

/// Configuração geral das partidas (`config/partidas`), do admin; leitura
/// pública. Sem o doc = os padrões.
class MatchSettingsDTO extends Equatable {
  /// `inicioAutomatico`: valor inicial da chave "Início automático" no
  /// cadastro de partida (desligado = a partida nova sai com `inicioManual`).
  final bool autoStart;

  static const String autoStartField = 'inicioAutomatico';

  const MatchSettingsDTO({this.autoStart = true});

  /// Do doc (nulo = sem o doc, os padrões).
  factory MatchSettingsDTO.fromMap(Map<String, dynamic>? data) =>
      MatchSettingsDTO(autoStart: data?[autoStartField] != false);

  Map<String, dynamic> toMap() => {autoStartField: autoStart};

  factory MatchSettingsDTO.fromCache(Map<String, dynamic> json) => MatchSettingsDTO.fromMap(json);

  Map<String, dynamic> toCache() => toMap();

  @override
  List<Object?> get props => [autoStart];
}
