import 'package:equatable/equatable.dart';

/// Prazo de exibição dos destaques dos parceiros (`config/destaques`), do
/// admin; leitura pública. Sem o doc = desligado. Faixas e padrões iguais aos
/// do `functions/src/highlight_expiry.ts` e às regras.
class HighlightConfigDTO extends Equatable {
  /// `prazoAtivo`: liga o prazo (só os destaques com `idAutor`).
  final bool enabled;

  /// `diasIniciais`: dias no ar depois de criado.
  final int initialDays;

  /// `videosReativar`: vídeos para o vencido voltar.
  final int reactivateVideos;

  /// `diasReativar`: dias no ar depois de reativado.
  final int reactivateDays;

  /// `diasPorVideo`: dias a mais por vídeo ("+1 dia") com o destaque no ar.
  final int daysPerVideo;

  /// `videosPorDia`: vídeos por parceiro e dia de Brasília (reativar + "+1 dia").
  final int videosPerDay;

  static const String enabledField = 'prazoAtivo';
  static const String initialDaysField = 'diasIniciais';
  static const String reactivateVideosField = 'videosReativar';
  static const String reactivateDaysField = 'diasReativar';
  static const String daysPerVideoField = 'diasPorVideo';
  static const String videosPerDayField = 'videosPorDia';

  static const int minInitialDays = 1;
  static const int maxInitialDays = 60;
  static const int defaultInitialDays = 7;
  static const int minReactivateVideos = 1;
  static const int maxReactivateVideos = 10;
  static const int defaultReactivateVideos = 3;
  static const int minReactivateDays = 1;
  static const int maxReactivateDays = 60;
  static const int defaultReactivateDays = 7;
  static const int minDaysPerVideo = 1;
  static const int maxDaysPerVideo = 7;
  static const int defaultDaysPerVideo = 1;
  static const int minVideosPerDay = 1;
  static const int maxVideosPerDay = 20;
  static const int defaultVideosPerDay = 5;

  const HighlightConfigDTO({
    this.enabled = false,
    this.initialDays = defaultInitialDays,
    this.reactivateVideos = defaultReactivateVideos,
    this.reactivateDays = defaultReactivateDays,
    this.daysPerVideo = defaultDaysPerVideo,
    this.videosPerDay = defaultVideosPerDay,
  });

  static int _intIn(Object? value, int min, int max, int fallback) =>
      value is num && value == value.roundToDouble() && value >= min && value <= max ? value.toInt() : fallback;

  /// Do doc (nulo = sem o doc, desligado); fora da faixa = o padrão.
  factory HighlightConfigDTO.fromMap(Map<String, dynamic>? data) => HighlightConfigDTO(
        enabled: data?[enabledField] == true,
        initialDays: _intIn(data?[initialDaysField], minInitialDays, maxInitialDays, defaultInitialDays),
        reactivateVideos:
            _intIn(data?[reactivateVideosField], minReactivateVideos, maxReactivateVideos, defaultReactivateVideos),
        reactivateDays: _intIn(data?[reactivateDaysField], minReactivateDays, maxReactivateDays, defaultReactivateDays),
        daysPerVideo: _intIn(data?[daysPerVideoField], minDaysPerVideo, maxDaysPerVideo, defaultDaysPerVideo),
        videosPerDay: _intIn(data?[videosPerDayField], minVideosPerDay, maxVideosPerDay, defaultVideosPerDay),
      );

  Map<String, dynamic> toMap() => {
        enabledField: enabled,
        initialDaysField: initialDays,
        reactivateVideosField: reactivateVideos,
        reactivateDaysField: reactivateDays,
        daysPerVideoField: daysPerVideo,
        videosPerDayField: videosPerDay,
      };

  HighlightConfigDTO copyWith({
    bool? enabled,
    int? initialDays,
    int? reactivateVideos,
    int? reactivateDays,
    int? daysPerVideo,
    int? videosPerDay,
  }) =>
      HighlightConfigDTO(
        enabled: enabled ?? this.enabled,
        initialDays: initialDays ?? this.initialDays,
        reactivateVideos: reactivateVideos ?? this.reactivateVideos,
        reactivateDays: reactivateDays ?? this.reactivateDays,
        daysPerVideo: daysPerVideo ?? this.daysPerVideo,
        videosPerDay: videosPerDay ?? this.videosPerDay,
      );

  @override
  List<Object?> get props => [enabled, initialDays, reactivateVideos, reactivateDays, daysPerVideo, videosPerDay];
}
