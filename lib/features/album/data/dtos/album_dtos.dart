import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Estado do evento no painel: desligado, em teste (só o admin vê) ou
/// liberado para todos.
enum AlbumEventMode { off, test, all }

/// Tipo do álbum: páginas = os times do evento (padrão, `tipo` ausente) ou
/// páginas livres de um campeonato (`tipo: "campeonato"`), com as fotos que o
/// admin sobe.
enum AlbumKind {
  teams(''),
  championship('campeonato');

  final String key;

  const AlbumKind(this.key);

  static AlbumKind fromKey(String? key) => key == championship.key ? championship : teams;
}

/// Página do álbum por campeonato (`paginas[]`): id estável (`p1`, `p2`…) e o
/// título que o admin dá.
class AlbumPageDef extends Equatable {
  final String id;
  final String title;

  const AlbumPageDef({required this.id, this.title = ''});

  factory AlbumPageDef.fromMap(Map data) =>
      AlbumPageDef(id: data['id']?.toString() ?? '', title: data['titulo']?.toString() ?? '');

  Map<String, dynamic> toMap() => {'id': id, 'titulo': title};

  AlbumPageDef copyWith({String? title}) => AlbumPageDef(id: id, title: title ?? this.title);

  @override
  List<Object?> get props => [id, title];
}

/// `album_eventos/{id}`: o evento do álbum de figurinhas (vários podem ficar ativos ao mesmo tempo).
class AlbumEventDTO extends Equatable {
  static const int defaultPerPack = 5;

  /// Troca de repetidas: de [minTradeSize] a [maxTradeSize] repetidas por
  /// pacote (0 = desligada) e até [maxTradesPerDay] trocas por dia (iguais às
  /// functions, `tradeConfig`).
  static const int minTradeSize = 2;
  static const int maxTradeSize = 30;
  static const int maxTradesPerDay = 10;

  /// Pontos de troca: até [maxPointsPerPack] por pacotinho (0 = desligado),
  /// a comum de 1 a [maxStickerCost] (padrão [defaultStickerCost]) e a rara de
  /// 1 a [maxRareCost] (padrão [defaultRareCost], nunca abaixo da comum).
  /// Iguais às functions (`pointsConfig`) e às regras.
  static const int maxPointsPerPack = 20;
  static const int maxPointsPerVideo = 50;
  static const int maxStickerCost = 500;
  static const int maxRareCost = 1000;
  static const int defaultStickerCost = 10;
  static const int defaultRareCost = 30;

  /// Álbum por campeonato: até [maxPages] páginas e de 1 a [maxPerPage]
  /// figurinhas por página.
  static const int maxPages = 30;
  static const int maxPerPage = 20;
  static const int defaultPerPage = 6;

  final String id;
  final String title;
  final String description;
  final bool active;

  /// Modo teste (`somenteAdmin`): ativo, mas só o admin vê.
  final bool adminOnly;

  /// Times do álbum (páginas), na ordem; [teams] = nomes (cópia).
  final List<String> teamIds;
  final List<String> teams;
  final int perPack;

  /// Repetidas diferentes por pacotinho na troca (`trocaQtd`; 0 = desligada)
  /// e quantas trocas cada conta faz por dia (`trocasPorDia`, Brasília).
  final int tradeSize;
  final int tradesPerDay;

  /// Pontos de troca (`pontosPorPacote`, 0 = desligado), o preço da comum
  /// (`custoFigurinha`) e o da rara (`custoRara`).
  final int pointsPerPack;
  final int stickerCost;
  final int rareCost;

  /// Pontos por vídeo premiado (`pontosPorVideo`, 0 a 50; 0 = sem vídeo de pontos).
  final int pointsPerVideo;
  final DateTime? createdAt;

  /// Figurinhas do catálogo (`total`, gravado pelo painel; 0 = sem o campo).
  final int total;

  /// Tipo do álbum ([AlbumKind]; o antigo é por times).
  final AlbumKind kind;

  /// Álbum por campeonato: o doc do campeonato e as cópias do título e da
  /// logo (visual das páginas e das figurinhas).
  final String championshipDocId;
  final String championshipTitle;
  final String championshipLogo;

  /// Álbum por campeonato: as páginas na ordem e as figurinhas por página.
  final List<AlbumPageDef> pages;
  final int perPage;

  const AlbumEventDTO({
    this.id = '',
    this.title = '',
    this.description = '',
    this.active = false,
    this.adminOnly = false,
    this.teamIds = const [],
    this.teams = const [],
    this.perPack = defaultPerPack,
    this.tradeSize = 0,
    this.tradesPerDay = 1,
    this.pointsPerPack = 0,
    this.stickerCost = defaultStickerCost,
    this.rareCost = defaultRareCost,
    this.pointsPerVideo = 0,
    this.createdAt,
    this.total = 0,
    this.kind = AlbumKind.teams,
    this.championshipDocId = '',
    this.championshipTitle = '',
    this.championshipLogo = '',
    this.pages = const [],
    this.perPage = defaultPerPage,
  });

  bool get isChampionship => kind == AlbumKind.championship;

  /// Título da página [pageId] (álbum por campeonato).
  String pageTitle(String pageId) {
    for (final page in pages) {
      if (page.id == pageId) return page.title;
    }
    return '';
  }

  /// A troca de repetidas está ligada.
  bool get tradeOn => tradeSize >= minTradeSize;

  /// Os pontos de troca estão ligados.
  bool get pointsOn => pointsPerPack > 0;

  /// O vídeo premiado dá pontos neste álbum (pontos ligados + `pontosPorVideo`).
  bool get pointsVideoOn => pointsOn && pointsPerVideo > 0;

  factory AlbumEventDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AlbumEventDTO.fromMap(doc.id, doc.data() ?? const {});

  factory AlbumEventDTO.fromMap(String id, Map<String, dynamic> data) {
    List<String> list(String key) => (data[key] as List?)?.map((e) => e.toString()).toList() ?? const [];
    return AlbumEventDTO(
      id: id,
      title: data['titulo']?.toString() ?? '',
      description: data['descricao']?.toString() ?? '',
      active: data['ativo'] == true,
      adminOnly: data['somenteAdmin'] == true,
      teamIds: list('idsTimes'),
      teams: list('times'),
      perPack: (data['porPacote'] as num?)?.toInt() ?? defaultPerPack,
      tradeSize: _tradeSizeOf(data['trocaQtd']),
      tradesPerDay: ((data['trocasPorDia'] as num?)?.toInt() ?? 1).clamp(1, maxTradesPerDay),
      pointsPerPack: _pointsPerPackOf(data['pontosPorPacote']),
      stickerCost: _costOf(data['custoFigurinha'], maxStickerCost, defaultStickerCost),
      rareCost: _rareCostOf(data),
      pointsPerVideo: _pointsPerVideoOf(data['pontosPorVideo']),
      createdAt: (data['criadoEm'] as Timestamp?)?.toDate(),
      total: (data['total'] as num?)?.toInt() ?? 0,
      kind: AlbumKind.fromKey(data['tipo']?.toString()),
      championshipDocId: data['idCampeonatoDoc']?.toString() ?? '',
      championshipTitle: data['campeonato']?.toString() ?? '',
      championshipLogo: data['logoCampeonato']?.toString() ?? '',
      pages: (data['paginas'] as List?)?.whereType<Map>().map(AlbumPageDef.fromMap).toList() ?? const [],
      perPage: ((data['porPagina'] as num?)?.toInt() ?? defaultPerPage).clamp(1, maxPerPage),
    );
  }

  static int _pointsPerPackOf(Object? value) {
    final n = value is int ? value : 0;
    return n >= 0 && n <= maxPointsPerPack ? n : 0;
  }

  static int _pointsPerVideoOf(Object? value) {
    final n = value is int ? value : 0;
    return n >= 0 && n <= maxPointsPerVideo ? n : 0;
  }

  static int _costOf(Object? value, int max, int fallback) {
    final n = value is int ? value : 0;
    return n >= 1 && n <= max ? n : fallback;
  }

  static int _rareCostOf(Map<String, dynamic> data) {
    final common = _costOf(data['custoFigurinha'], maxStickerCost, defaultStickerCost);
    final rare = _costOf(data['custoRara'], maxRareCost, defaultRareCost);
    return rare < common ? common : rare;
  }

  static int _tradeSizeOf(Object? value) {
    final size = value is num ? value.toInt() : 0;
    return size >= minTradeSize && size <= maxTradeSize ? size : 0;
  }

  Map<String, dynamic> toMap() => {
        'titulo': title,
        'descricao': description,
        'ativo': active,
        'somenteAdmin': adminOnly,
        'idsTimes': teamIds,
        'times': teams,
        'porPacote': perPack,
        'trocaQtd': tradeSize,
        'trocasPorDia': tradesPerDay,
        'pontosPorPacote': pointsPerPack,
        'custoFigurinha': stickerCost,
        'custoRara': rareCost,
        'pontosPorVideo': pointsPerVideo,
        if (isChampionship) ...{
          'tipo': kind.key,
          'idCampeonatoDoc': championshipDocId,
          'campeonato': championshipTitle,
          'logoCampeonato': championshipLogo,
          'paginas': [for (final page in pages) page.toMap()],
          'porPagina': perPage,
        },
      };

  AlbumEventMode get mode => !active
      ? AlbumEventMode.off
      : adminOnly
          ? AlbumEventMode.test
          : AlbumEventMode.all;

  /// Nome do time [teamId] (cópia gravada no evento).
  String teamName(String teamId) {
    final index = teamIds.indexOf(teamId);
    return index >= 0 && index < teams.length ? teams[index] : '';
  }

  AlbumEventDTO copyWith({
    String? id,
    String? title,
    String? description,
    bool? active,
    List<String>? teamIds,
    List<String>? teams,
    int? perPack,
    int? tradeSize,
    int? tradesPerDay,
    int? pointsPerPack,
    int? stickerCost,
    int? rareCost,
    int? pointsPerVideo,
    AlbumKind? kind,
    String? championshipDocId,
    String? championshipTitle,
    String? championshipLogo,
    List<AlbumPageDef>? pages,
    int? perPage,
  }) {
    return AlbumEventDTO(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      active: active ?? this.active,
      adminOnly: adminOnly,
      teamIds: teamIds ?? this.teamIds,
      teams: teams ?? this.teams,
      perPack: perPack ?? this.perPack,
      tradeSize: tradeSize ?? this.tradeSize,
      tradesPerDay: tradesPerDay ?? this.tradesPerDay,
      pointsPerPack: pointsPerPack ?? this.pointsPerPack,
      stickerCost: stickerCost ?? this.stickerCost,
      rareCost: rareCost ?? this.rareCost,
      pointsPerVideo: pointsPerVideo ?? this.pointsPerVideo,
      createdAt: createdAt,
      total: total,
      kind: kind ?? this.kind,
      championshipDocId: championshipDocId ?? this.championshipDocId,
      championshipTitle: championshipTitle ?? this.championshipTitle,
      championshipLogo: championshipLogo ?? this.championshipLogo,
      pages: pages ?? this.pages,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        active,
        adminOnly,
        teamIds,
        teams,
        perPack,
        tradeSize,
        tradesPerDay,
        pointsPerPack,
        stickerCost,
        rareCost,
        pointsPerVideo,
        createdAt,
        total,
        kind,
        championshipDocId,
        championshipTitle,
        championshipLogo,
        pages,
        perPage,
      ];
}

/// Tipo da figurinha: o escudo do time ou um atleta.
enum StickerKind {
  crest('escudo'),
  athlete('atleta');

  final String key;

  const StickerKind(this.key);

  static StickerKind fromKey(String? key) => key == crest.key ? crest : athlete;
}

/// `album_eventos/{id}/figurinhas/{idFig}`: uma figurinha do álbum.
class StickerDTO extends Equatable {
  final String id;

  /// Número no álbum (sequencial).
  final int number;
  final StickerKind kind;
  final String name;
  final String teamId;
  final String team;
  final String playerId;
  final String imageUrl;

  /// Ordem na página do time.
  final int order;

  /// Rara (`rara`, marcada pelo admin): sai bem menos no pacotinho e tem a
  /// moldura dourada.
  final bool rare;

  /// Álbum por campeonato: a página (`idPagina`) e a legenda opcional
  /// (`legenda`, ex.: time, posição).
  final String pageId;
  final String caption;

  static const int maxCaption = 40;

  const StickerDTO({
    this.id = '',
    this.number = 0,
    this.kind = StickerKind.athlete,
    this.name = '',
    this.teamId = '',
    this.team = '',
    this.playerId = '',
    this.imageUrl = '',
    this.order = 0,
    this.rare = false,
    this.pageId = '',
    this.caption = '',
  });

  /// Página da figurinha: a do álbum por campeonato ou o time.
  String get pageKey => pageId.isNotEmpty ? pageId : teamId;

  /// Texto de apoio (faixa da figurinha, detalhe): a legenda ou o time.
  String get subtitle => caption.isNotEmpty ? caption : team;

  factory StickerDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return StickerDTO(
      id: doc.id,
      number: (data['numero'] as num?)?.toInt() ?? 0,
      kind: StickerKind.fromKey(data['tipo']?.toString()),
      name: data['nome']?.toString() ?? '',
      teamId: data['idTime']?.toString() ?? '',
      team: data['time']?.toString() ?? '',
      playerId: data['idJogador']?.toString() ?? '',
      imageUrl: data['urlImagem']?.toString() ?? '',
      order: (data['ordem'] as num?)?.toInt() ?? 0,
      rare: data['rara'] == true,
      pageId: data['idPagina']?.toString() ?? '',
      caption: data['legenda']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'numero': number,
        'tipo': kind.key,
        'nome': name,
        'idTime': teamId,
        'time': team,
        if (playerId.isNotEmpty) 'idJogador': playerId,
        'urlImagem': imageUrl,
        'ordem': order,
        'rara': rare,
        if (pageId.isNotEmpty) 'idPagina': pageId,
        if (pageId.isNotEmpty) 'legenda': caption,
      };

  StickerDTO copyWith({
    String? id,
    int? number,
    String? name,
    String? imageUrl,
    int? order,
    bool? rare,
    String? caption,
  }) {
    return StickerDTO(
      id: id ?? this.id,
      number: number ?? this.number,
      kind: kind,
      name: name ?? this.name,
      teamId: teamId,
      team: team,
      playerId: playerId,
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
      rare: rare ?? this.rare,
      pageId: pageId,
      caption: caption ?? this.caption,
    );
  }

  @override
  List<Object?> get props => [id, number, kind, name, teamId, team, playerId, imageUrl, order, rare, pageId, caption];
}

/// `usuarios/{uid}/album/{idEvento}`: as figurinhas da conta (só as functions
/// gravam). [counts]: idFig → quantidade (2+ = repetida).
class UserAlbumDTO extends Equatable {
  final Map<String, int> counts;
  final List<String> completedPages;
  final bool complete;

  /// Pacotes já abertos (`pacotes`) e a hora do último pedido
  /// (`ultimoPacote`): o próximo libera 24 h depois (`AlbumPackId`).
  final int packs;
  final DateTime? lastPackAt;

  /// Trocas de repetidas do dia (`trocasDia` {dia "AAAA-M-D" de Brasília, qtd}).
  final String tradeDay;
  final int tradeCount;

  /// Saldo de pontos de troca do álbum (`pontos`).
  final int points;

  /// Vídeos de pontos já premiados neste álbum (`pontosVideo`): sobe a cada vídeo (sinal do app).
  final int pointsVideos;

  const UserAlbumDTO({
    this.counts = const {},
    this.completedPages = const [],
    this.complete = false,
    this.packs = 0,
    this.lastPackAt,
    this.tradeDay = '',
    this.tradeCount = 0,
    this.points = 0,
    this.pointsVideos = 0,
  });

  factory UserAlbumDTO.fromMap(Map<String, dynamic> data) {
    final raw = data['figurinhas'] as Map? ?? const {};
    return UserAlbumDTO(
      counts: {
        for (final entry in raw.entries)
          if ((entry.value as num?) != null && (entry.value as num) > 0)
            entry.key.toString(): (entry.value as num).toInt(),
      },
      completedPages: (data['paginasCompletas'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      complete: data['completo'] == true,
      packs: (data['pacotes'] as num?)?.toInt() ?? 0,
      lastPackAt: (data['ultimoPacote'] as Timestamp?)?.toDate(),
      tradeDay: (data['trocasDia'] as Map?)?['dia']?.toString() ?? '',
      tradeCount: ((data['trocasDia'] as Map?)?['qtd'] as num?)?.toInt() ?? 0,
      points: math.max(0, (data['pontos'] as num?)?.toInt() ?? 0),
      pointsVideos: (data['pontosVideo'] as num?)?.toInt() ?? 0,
    );
  }

  /// Trocas já feitas no dia [day] (Brasília).
  int tradesOn(String day) => tradeDay == day ? tradeCount : 0;

  bool has(String stickerId) => (counts[stickerId] ?? 0) > 0;

  int countOf(String stickerId) => counts[stickerId] ?? 0;

  /// Figurinhas diferentes coladas, entre as do catálogo [stickers].
  int collected(List<StickerDTO> stickers) => stickers.where((s) => has(s.id)).length;

  /// Repetidas (as cópias além da colada), entre as do catálogo.
  int duplicates(List<StickerDTO> stickers) =>
      stickers.fold(0, (acc, s) => acc + (countOf(s.id) > 1 ? countOf(s.id) - 1 : 0));

  @override
  List<Object?> get props => [counts, completedPages, complete, packs, lastPackAt, tradeDay, tradeCount, points, pointsVideos];
}

/// Situação do pacote do dia (`status`).
enum AlbumPackStatus {
  requested('pedido'),
  opened('aberto'),
  refused('recusado'),
  error('erro');

  final String key;

  const AlbumPackStatus(this.key);

  static AlbumPackStatus fromKey(String? key) {
    for (final status in values) {
      if (status.key == key) return status;
    }
    return requested;
  }
}

/// `album_pacotes/{idEvento}_{uid}_{dia}`: o pacotinho do dia (sorteado pelas
/// functions).
class AlbumPackDTO extends Equatable {
  final String id;
  final AlbumPackStatus status;

  /// Figurinhas do pacote, na ordem; [newOnes] = as que eram novas.
  final List<String> stickers;
  final List<String> newOnes;

  /// Motivo da recusa da troca (`motivo`: desligada, tamanho, repetida,
  /// sem_repetida, limite_dia); vazio = sem motivo.
  final String refusal;

  /// Pontos de troca que o pacote deu (`pontos`; 0 = desligado).
  final int points;

  const AlbumPackDTO({
    this.id = '',
    this.status = AlbumPackStatus.requested,
    this.stickers = const [],
    this.newOnes = const [],
    this.refusal = '',
    this.points = 0,
  });

  factory AlbumPackDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    List<String> list(String key) => (data[key] as List?)?.map((e) => e.toString()).toList() ?? const [];
    return AlbumPackDTO(
      id: doc.id,
      status: AlbumPackStatus.fromKey(data['status']?.toString()),
      stickers: list('figurinhas'),
      newOnes: list('novas'),
      refusal: data['motivo']?.toString() ?? '',
      points: (data['pontos'] as num?)?.toInt() ?? 0,
    );
  }

  bool get isOpened => status == AlbumPackStatus.opened;

  @override
  List<Object?> get props => [id, status, stickers, newOnes, refusal, points];
}

/// `album_eventos/{evento}/ranking/{uid}`: o colecionador no ranking do
/// álbum (gravado pelas functions a cada pacote; leitura pública).
class AlbumRankingEntryDTO extends Equatable {
  final String userId;
  final String name;
  final String imageUrl;

  /// Figurinhas diferentes coladas e, entre elas, as raras.
  final int collected;
  final int rares;
  final bool complete;

  /// Quando chegou na contagem atual (desempate: quem chegou primeiro).
  final DateTime? reachedAt;

  const AlbumRankingEntryDTO({
    required this.userId,
    this.name = '',
    this.imageUrl = '',
    this.collected = 0,
    this.rares = 0,
    this.complete = false,
    this.reachedAt,
  });

  factory AlbumRankingEntryDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return AlbumRankingEntryDTO(
      userId: doc.id,
      name: data['nome']?.toString() ?? '',
      imageUrl: data['urlImagem']?.toString() ?? '',
      collected: (data['coladas'] as num?)?.toInt() ?? 0,
      rares: (data['raras'] as num?)?.toInt() ?? 0,
      complete: data['completo'] == true,
      reachedAt: (data['alcancadoEm'] as Timestamp?)?.toDate(),
    );
  }

  /// Ordem do ranking: mais coladas; empate = quem chegou primeiro; depois o nome.
  static List<AlbumRankingEntryDTO> sorted(List<AlbumRankingEntryDTO> entries) => [...entries]..sort((a, b) {
      final byCount = b.collected.compareTo(a.collected);
      if (byCount != 0) return byCount;
      final at = a.reachedAt;
      final bt = b.reachedAt;
      if (at != null && bt != null && at != bt) return at.compareTo(bt);
      if ((at == null) != (bt == null)) return at == null ? 1 : -1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  Map<String, dynamic> toCache() => {
        'userId': userId,
        'name': name,
        'imageUrl': imageUrl,
        'collected': collected,
        'rares': rares,
        'complete': complete,
        'reachedAt': reachedAt?.millisecondsSinceEpoch,
      };

  factory AlbumRankingEntryDTO.fromCache(Map<String, dynamic> json) => AlbumRankingEntryDTO(
        userId: json['userId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        imageUrl: json['imageUrl']?.toString() ?? '',
        collected: (json['collected'] as num?)?.toInt() ?? 0,
        rares: (json['rares'] as num?)?.toInt() ?? 0,
        complete: json['complete'] == true,
        reachedAt:
            json['reachedAt'] is num ? DateTime.fromMillisecondsSinceEpoch((json['reachedAt'] as num).toInt()) : null,
      );

  @override
  List<Object?> get props => [userId, name, imageUrl, collected, rares, complete, reachedAt];
}

/// Ranking pronto para a tela: o top e a conta (nula = ainda não coleciona).
class AlbumRankingView extends Equatable {
  final List<AlbumRankingEntryDTO> top;
  final AlbumRankingEntryDTO? me;
  final int? myPosition;

  const AlbumRankingView({this.top = const [], this.me, this.myPosition});

  Map<String, dynamic> toCache() => {
        'top': [for (final entry in top) entry.toCache()],
        'me': me?.toCache(),
        'myPosition': myPosition,
      };

  factory AlbumRankingView.fromCache(Map<String, dynamic> json) => AlbumRankingView(
        top: [
          for (final item in (json['top'] as List?) ?? const [])
            AlbumRankingEntryDTO.fromCache(Map<String, dynamic>.from(item as Map)),
        ],
        me: json['me'] is Map ? AlbumRankingEntryDTO.fromCache(Map<String, dynamic>.from(json['me'] as Map)) : null,
        myPosition: (json['myPosition'] as num?)?.toInt(),
      );

  @override
  List<Object?> get props => [top, me, myPosition];
}

/// Um álbum que a conta completou ("Minhas conquistas"): o evento (mesmo
/// encerrado), as figurinhas coladas e quando completou (nulo = álbum antigo).
class CompletedAlbumDTO extends Equatable {
  final AlbumEventDTO event;
  final int stickers;
  final DateTime? completedAt;

  const CompletedAlbumDTO({required this.event, this.stickers = 0, this.completedAt});

  Map<String, dynamic> toCache() => {
        'id': event.id,
        'event': event.toMap(),
        'stickers': stickers,
        if (completedAt != null) 'completedAt': completedAt!.millisecondsSinceEpoch,
      };

  factory CompletedAlbumDTO.fromCache(Map<String, dynamic> json) => CompletedAlbumDTO(
        event: AlbumEventDTO.fromMap(
            json['id']?.toString() ?? '', Map<String, dynamic>.from((json['event'] as Map?) ?? const {})),
        stickers: (json['stickers'] as num?)?.toInt() ?? 0,
        completedAt: json['completedAt'] is num
            ? DateTime.fromMillisecondsSinceEpoch((json['completedAt'] as num).toInt())
            : null,
      );

  @override
  List<Object?> get props => [event, stickers, completedAt];
}

/// `album_resgates/{id}`: pedido de figurinha com os pontos de troca (as
/// functions conferem e colam). Usa os mesmos status do pacote.
class AlbumRedeemDTO extends Equatable {
  final String id;
  final AlbumPackStatus status;
  final String stickerId;

  /// Pontos gastos (`custo`, quando aberto).
  final int cost;

  /// Motivo da recusa (`motivo`: evento, desligado, sem_figurinha, ja_tem, saldo).
  final String refusal;

  const AlbumRedeemDTO({
    this.id = '',
    this.status = AlbumPackStatus.requested,
    this.stickerId = '',
    this.cost = 0,
    this.refusal = '',
  });

  factory AlbumRedeemDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return AlbumRedeemDTO(
      id: doc.id,
      status: AlbumPackStatus.fromKey(data['status']?.toString()),
      stickerId: data['idFigurinha']?.toString() ?? '',
      cost: (data['custo'] as num?)?.toInt() ?? 0,
      refusal: data['motivo']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [id, status, stickerId, cost, refusal];
}
