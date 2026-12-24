import 'package:equatable/equatable.dart';

/// Pé dominante do atleta (`peDominante`); vazio = não informado.
enum DominantFoot {
  right('direito'),
  left('esquerdo'),
  both('ambos');

  final String key;

  const DominantFoot(this.key);

  static DominantFoot? fromKey(Object? key) {
    for (final foot in values) {
      if (foot.key == key) return foot;
    }
    return null;
  }
}

/// Redes sociais da vitrine (`redes`).
enum ShowcaseNetwork {
  instagram('instagram'),
  tiktok('tiktok'),
  youtube('youtube');

  final String key;

  const ShowcaseNetwork(this.key);
}

/// Colocação de um título declarado (`titulos[].colocacao`).
enum DeclaredPlacement {
  champion('campeao'),
  runnerUp('vice'),
  third('terceiro'),
  topScorer('artilheiro'),
  bestPlayer('craque'),
  other('outro');

  final String key;

  const DeclaredPlacement(this.key);

  static DeclaredPlacement fromKey(Object? key) {
    for (final placement in values) {
      if (placement.key == key) return placement;
    }
    return DeclaredPlacement.other;
  }
}

int _int(Object? value) => value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

String _text(Object? value) => value?.toString() ?? '';

/// Uma foto da galeria.
class ShowcasePhoto extends Equatable {
  final String id;
  final String url;
  final String caption;

  /// Quando entrou (ms desde a época).
  final int addedAt;

  const ShowcasePhoto({required this.id, required this.url, this.caption = '', this.addedAt = 0});

  factory ShowcasePhoto.fromMap(Map<dynamic, dynamic> map) => ShowcasePhoto(
        id: _text(map['id']),
        url: _text(map['url']),
        caption: _text(map['legenda']),
        addedAt: _int(map['em']),
      );

  Map<String, dynamic> toMap() => {'id': id, 'url': url, 'legenda': caption, 'em': addedAt};

  ShowcasePhoto copyWith({String? url, String? caption}) =>
      ShowcasePhoto(id: id, url: url ?? this.url, caption: caption ?? this.caption, addedAt: addedAt);

  @override
  List<Object?> get props => [id, url, caption, addedAt];
}

/// Um vídeo de destaque (link do Instagram, YouTube, TikTok…).
class ShowcaseVideo extends Equatable {
  final String id;
  final String url;
  final String title;
  final int addedAt;

  const ShowcaseVideo({required this.id, required this.url, this.title = '', this.addedAt = 0});

  factory ShowcaseVideo.fromMap(Map<dynamic, dynamic> map) => ShowcaseVideo(
        id: _text(map['id']),
        url: _text(map['url']),
        title: _text(map['titulo']),
        addedAt: _int(map['em']),
      );

  Map<String, dynamic> toMap() => {'id': id, 'url': url, 'titulo': title, 'em': addedAt};

  @override
  List<Object?> get props => [id, url, title, addedAt];
}

/// Título que o próprio atleta cadastrou (fora do app): aparece com o selo
/// "Declarado".
class DeclaredTitle extends Equatable {
  final String id;
  final String title;
  final String competition;
  final int year;
  final DeclaredPlacement placement;

  const DeclaredTitle({
    required this.id,
    required this.title,
    this.competition = '',
    this.year = 0,
    this.placement = DeclaredPlacement.champion,
  });

  factory DeclaredTitle.fromMap(Map<dynamic, dynamic> map) => DeclaredTitle(
        id: _text(map['id']),
        title: _text(map['titulo']),
        competition: _text(map['competicao']),
        year: _int(map['ano']),
        placement: DeclaredPlacement.fromKey(map['colocacao']),
      );

  Map<String, dynamic> toMap() =>
      {'id': id, 'titulo': title, 'competicao': competition, 'ano': year, 'colocacao': placement.key};

  DeclaredTitle copyWith({String? title, String? competition, int? year, DeclaredPlacement? placement}) =>
      DeclaredTitle(
        id: id,
        title: title ?? this.title,
        competition: competition ?? this.competition,
        year: year ?? this.year,
        placement: placement ?? this.placement,
      );

  @override
  List<Object?> get props => [id, title, competition, year, placement];
}

/// Vitrine do atleta (`vitrines_atleta/{uid}`): o que ele mesmo monta no
/// perfil — bio e dados de jogador, redes, capa, galeria, vídeos de destaque e
/// títulos de fora do app. É da **conta** e vale em todas as temporadas.
class ShowcaseDTO extends Equatable {
  static const String collection = 'vitrines_atleta';

  final String userId;
  final String bio;
  final DominantFoot? foot;

  /// Altura em cm; 0 = não informada.
  final int height;
  final String city;

  /// Link de cada rede (só as preenchidas).
  final Map<ShowcaseNetwork, String> links;
  final String coverUrl;
  final List<ShowcasePhoto> photos;
  final List<ShowcaseVideo> videos;
  final List<DeclaredTitle> titles;

  const ShowcaseDTO({
    required this.userId,
    this.bio = '',
    this.foot,
    this.height = 0,
    this.city = '',
    this.links = const {},
    this.coverUrl = '',
    this.photos = const [],
    this.videos = const [],
    this.titles = const [],
  });

  /// Nada preenchido (a aba mostra a chamada "Monte sua vitrine").
  bool get isEmpty =>
      bio.trim().isEmpty &&
      foot == null &&
      height == 0 &&
      city.trim().isEmpty &&
      links.values.every((l) => l.trim().isEmpty) &&
      coverUrl.isEmpty &&
      photos.isEmpty &&
      videos.isEmpty &&
      titles.isEmpty;

  /// Tem algo para a aba Vitrine (bio, dados, redes, fotos ou vídeos).
  bool get hasProfileContent =>
      bio.trim().isNotEmpty ||
      foot != null ||
      height > 0 ||
      city.trim().isNotEmpty ||
      links.values.any((l) => l.trim().isNotEmpty) ||
      photos.isNotEmpty ||
      videos.isNotEmpty;

  factory ShowcaseDTO.fromMap(String userId, Map<String, dynamic> data) {
    List<T> list<T>(Object? raw, T Function(Map<dynamic, dynamic>) of) => [
          if (raw is List)
            for (final item in raw)
              if (item is Map) of(item)
        ];
    final rawLinks = data['redes'];
    return ShowcaseDTO(
      userId: userId,
      bio: _text(data['bio']),
      foot: DominantFoot.fromKey(data['peDominante']),
      height: _int(data['altura']),
      city: _text(data['cidade']),
      links: {
        if (rawLinks is Map)
          for (final network in ShowcaseNetwork.values)
            if (_text(rawLinks[network.key]).trim().isNotEmpty) network: _text(rawLinks[network.key]).trim(),
      },
      coverUrl: _text(data['capa']),
      photos: list(data['fotos'], ShowcasePhoto.fromMap),
      videos: list(data['videos'], ShowcaseVideo.fromMap),
      titles: list(data['titulos'], DeclaredTitle.fromMap),
    );
  }

  /// O doc inteiro (sem `atualizadoEm`, que o datasource põe com a hora do
  /// servidor). Gravado com `set`: o que saiu da vitrine sai do doc.
  Map<String, dynamic> toMap() => {
        'uid': userId,
        'bio': bio.trim(),
        'peDominante': foot?.key ?? '',
        'altura': height,
        'cidade': city.trim(),
        'redes': {
          for (final entry in links.entries)
            if (entry.value.trim().isNotEmpty) entry.key.key: entry.value.trim(),
        },
        'capa': coverUrl,
        'fotos': [for (final photo in photos) photo.toMap()],
        'videos': [for (final video in videos) video.toMap()],
        'titulos': [for (final title in titles) title.toMap()],
      };

  ShowcaseDTO copyWith({
    String? bio,
    DominantFoot? foot,
    bool clearFoot = false,
    int? height,
    String? city,
    Map<ShowcaseNetwork, String>? links,
    String? coverUrl,
    List<ShowcasePhoto>? photos,
    List<ShowcaseVideo>? videos,
    List<DeclaredTitle>? titles,
  }) =>
      ShowcaseDTO(
        userId: userId,
        bio: bio ?? this.bio,
        foot: clearFoot ? null : (foot ?? this.foot),
        height: height ?? this.height,
        city: city ?? this.city,
        links: links ?? this.links,
        coverUrl: coverUrl ?? this.coverUrl,
        photos: photos ?? this.photos,
        videos: videos ?? this.videos,
        titles: titles ?? this.titles,
      );

  @override
  List<Object?> get props => [userId, bio, foot, height, city, links, coverUrl, photos, videos, titles];
}
