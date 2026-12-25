import 'package:equatable/equatable.dart';

/// Anúncios do AdMob (`config/anuncios`), do admin; leitura pública. Sem o
/// doc = desligado.
class AdsConfigDTO extends Equatable {
  /// `ativo`: liga os anúncios para quem não é admin nem parceiro.
  final bool enabled;

  /// `intervaloFeed`: um anúncio nativo a cada N notícias do feed.
  final int feedInterval;

  /// `banner`: banner no rodapé das telas secundárias.
  final bool banner;

  /// `videoPacote`: vídeo premiado no álbum (+1 pacotinho extra).
  final bool videoPack;

  /// `videosPorDia`: vídeos premiados por conta e dia de Brasília (1 a 5).
  final int videosPerDay;

  /// `videoTroca`: vídeo premiado que libera uma troca de repetidas a mais no álbum.
  final bool videoTrade;

  /// `trocasVideoPorDia`: trocas liberadas por vídeo por conta e dia de Brasília (1 a 10).
  final int tradeVideosPerDay;

  /// `videoPontos`: vídeo premiado que dá pontos de troca no álbum.
  final bool videoPoints;

  /// `pontosVideoPorDia`: vídeos de pontos por conta e dia de Brasília (1 a 10).
  final int pointsVideosPerDay;

  /// `videoFalta`: vídeo premiado que dá uma vida extra no Desafio de Falta
  /// (antes do 1º chute; prêmio só no aparelho).
  final bool videoFreeKick;

  /// `videosEspacoFalta`: vídeos para liberar um espaço extra de lance salvo
  /// no Desafio de Falta ("Meus lances").
  final int freeKickSlotVideos;

  static const String enabledField = 'ativo';
  static const String feedIntervalField = 'intervaloFeed';
  static const String bannerField = 'banner';
  static const String videoPackField = 'videoPacote';
  static const String videosPerDayField = 'videosPorDia';
  static const String videoTradeField = 'videoTroca';
  static const String tradeVideosPerDayField = 'trocasVideoPorDia';
  static const String videoPointsField = 'videoPontos';
  static const String pointsVideosPerDayField = 'pontosVideoPorDia';
  static const String videoFreeKickField = 'videoFalta';
  static const String freeKickSlotVideosField = 'videosEspacoFalta';

  static const int minFeedInterval = 5;
  static const int maxFeedInterval = 20;
  static const int defaultFeedInterval = 8;
  static const int minVideosPerDay = 1;
  static const int maxVideosPerDay = 5;
  static const int defaultVideosPerDay = 2;
  static const int minTradeVideosPerDay = 1;
  static const int maxTradeVideosPerDay = 10;
  static const int defaultTradeVideosPerDay = 3;
  static const int minPointsVideosPerDay = 1;
  static const int maxPointsVideosPerDay = 10;
  static const int defaultPointsVideosPerDay = 3;
  static const int minFreeKickSlotVideos = 1;
  static const int maxFreeKickSlotVideos = 10;
  static const int defaultFreeKickSlotVideos = 3;

  const AdsConfigDTO({
    this.enabled = false,
    this.feedInterval = defaultFeedInterval,
    this.banner = true,
    this.videoPack = false,
    this.videosPerDay = defaultVideosPerDay,
    this.videoTrade = false,
    this.tradeVideosPerDay = defaultTradeVideosPerDay,
    this.videoPoints = false,
    this.pointsVideosPerDay = defaultPointsVideosPerDay,
    this.videoFreeKick = false,
    this.freeKickSlotVideos = defaultFreeKickSlotVideos,
  });

  /// Do doc (nulo = sem o doc, desligado); intervalo fora da faixa = o padrão.
  factory AdsConfigDTO.fromMap(Map<String, dynamic>? data) {
    final interval = data?[feedIntervalField];
    final videos = data?[videosPerDayField];
    final tradeVideos = data?[tradeVideosPerDayField];
    final pointsVideos = data?[pointsVideosPerDayField];
    final slotVideos = data?[freeKickSlotVideosField];
    return AdsConfigDTO(
      enabled: data?[enabledField] == true,
      feedInterval: interval is num && interval >= minFeedInterval && interval <= maxFeedInterval
          ? interval.toInt()
          : defaultFeedInterval,
      banner: data?[bannerField] != false,
      videoPack: data?[videoPackField] == true,
      videosPerDay: videos is num && videos >= minVideosPerDay && videos <= maxVideosPerDay
          ? videos.toInt()
          : defaultVideosPerDay,
      videoTrade: data?[videoTradeField] == true,
      tradeVideosPerDay:
          tradeVideos is num && tradeVideos >= minTradeVideosPerDay && tradeVideos <= maxTradeVideosPerDay
              ? tradeVideos.toInt()
              : defaultTradeVideosPerDay,
      videoPoints: data?[videoPointsField] == true,
      pointsVideosPerDay:
          pointsVideos is num && pointsVideos >= minPointsVideosPerDay && pointsVideos <= maxPointsVideosPerDay
              ? pointsVideos.toInt()
              : defaultPointsVideosPerDay,
      videoFreeKick: data?[videoFreeKickField] == true,
      freeKickSlotVideos:
          slotVideos is num && slotVideos >= minFreeKickSlotVideos && slotVideos <= maxFreeKickSlotVideos
              ? slotVideos.toInt()
              : defaultFreeKickSlotVideos,
    );
  }

  Map<String, dynamic> toMap() => {
        enabledField: enabled,
        feedIntervalField: feedInterval,
        bannerField: banner,
        videoPackField: videoPack,
        videosPerDayField: videosPerDay,
        videoTradeField: videoTrade,
        tradeVideosPerDayField: tradeVideosPerDay,
        videoPointsField: videoPoints,
        pointsVideosPerDayField: pointsVideosPerDay,
        videoFreeKickField: videoFreeKick,
        freeKickSlotVideosField: freeKickSlotVideos,
      };

  factory AdsConfigDTO.fromCache(Map<String, dynamic> json) => AdsConfigDTO.fromMap(json);

  Map<String, dynamic> toCache() => toMap();

  AdsConfigDTO copyWith({
    bool? enabled,
    int? feedInterval,
    bool? banner,
    bool? videoPack,
    int? videosPerDay,
    bool? videoTrade,
    int? tradeVideosPerDay,
    bool? videoPoints,
    int? pointsVideosPerDay,
    bool? videoFreeKick,
    int? freeKickSlotVideos,
  }) =>
      AdsConfigDTO(
        enabled: enabled ?? this.enabled,
        feedInterval: feedInterval ?? this.feedInterval,
        banner: banner ?? this.banner,
        videoPack: videoPack ?? this.videoPack,
        videosPerDay: videosPerDay ?? this.videosPerDay,
        videoTrade: videoTrade ?? this.videoTrade,
        tradeVideosPerDay: tradeVideosPerDay ?? this.tradeVideosPerDay,
        videoPoints: videoPoints ?? this.videoPoints,
        pointsVideosPerDay: pointsVideosPerDay ?? this.pointsVideosPerDay,
        videoFreeKick: videoFreeKick ?? this.videoFreeKick,
        freeKickSlotVideos: freeKickSlotVideos ?? this.freeKickSlotVideos,
      );

  @override
  List<Object?> get props => [
        enabled,
        feedInterval,
        banner,
        videoPack,
        videosPerDay,
        videoTrade,
        tradeVideosPerDay,
        videoPoints,
        pointsVideosPerDay,
        videoFreeKick,
        freeKickSlotVideos,
      ];
}
