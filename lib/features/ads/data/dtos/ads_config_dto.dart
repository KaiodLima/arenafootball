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

  static const String enabledField = 'ativo';
  static const String feedIntervalField = 'intervaloFeed';
  static const String bannerField = 'banner';

  static const int minFeedInterval = 5;
  static const int maxFeedInterval = 20;
  static const int defaultFeedInterval = 8;

  const AdsConfigDTO({this.enabled = false, this.feedInterval = defaultFeedInterval, this.banner = true});

  /// Do doc (nulo = sem o doc, desligado); intervalo fora da faixa = o padrão.
  factory AdsConfigDTO.fromMap(Map<String, dynamic>? data) {
    final interval = data?[feedIntervalField];
    return AdsConfigDTO(
      enabled: data?[enabledField] == true,
      feedInterval: interval is num && interval >= minFeedInterval && interval <= maxFeedInterval
          ? interval.toInt()
          : defaultFeedInterval,
      banner: data?[bannerField] != false,
    );
  }

  Map<String, dynamic> toMap() => {enabledField: enabled, feedIntervalField: feedInterval, bannerField: banner};

  factory AdsConfigDTO.fromCache(Map<String, dynamic> json) => AdsConfigDTO.fromMap(json);

  Map<String, dynamic> toCache() => toMap();

  AdsConfigDTO copyWith({bool? enabled, int? feedInterval, bool? banner}) => AdsConfigDTO(
        enabled: enabled ?? this.enabled,
        feedInterval: feedInterval ?? this.feedInterval,
        banner: banner ?? this.banner,
      );

  @override
  List<Object?> get props => [enabled, feedInterval, banner];
}
