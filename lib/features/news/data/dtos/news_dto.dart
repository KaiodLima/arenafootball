import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/features/event_polls/domain/event_poll.dart';
import 'package:arena_soccer/features/news/data/dtos/fantasy_news_athlete.dart';
import 'package:arena_soccer/features/news/data/dtos/live_clock.dart';
import 'package:arena_soccer/features/news/data/dtos/live_event.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// Documento da coleção `noticias`. Notícias, cards de gol e anúncios
/// usam o mesmo documento; o que muda é a [tag].
class NewsDTO extends Equatable {
  /// Tag dos cards de gol (placar ao vivo).
  static const String goalTag = 'gol';

  /// Regiões envolvidas (cards de partida entre regiões diferentes).
  static const String regionIdsField = 'idsRegioes';

  /// "Republicar" (admin): hora do servidor da última republicação; as
  /// functions reenviam o push quando muda.
  static const String republishedAtField = 'republicadoEm';

  /// Card "ao vivo" da partida (`noticias/aovivo_<idPartida>`): um por
  /// partida, atualizado a cada lance da súmula e levado ao topo do feed.
  static const String liveTag = 'aovivo';

  /// Card oculto do cartão vermelho (só dispara o push "Expulso!").
  static const String bookingTag = 'cartao';

  /// Id do card ao vivo da partida [matchId].
  static String liveIdOf(String matchId) => 'aovivo_$matchId';

  /// Tag dos cards de publicidade.
  static const String adTag = 'publicidade';

  /// Card automático de resultado (Cloud Function ao fim da partida).
  static const String resultTag = 'resultado';

  /// Card automático "Vote no craque" (Cloud Function ~15 min antes do fim).
  static const String voteTag = 'votacao';

  /// Evento de votação do admin ("gol mais bonito da rodada").
  static const String eventTag = 'evento';

  /// Evento com inscrição ("Copa Açaí de Futsal Sub 14"): mapa `inscricao`.
  static const String registrationTag = 'inscricao';

  /// Card automático de campeão (Cloud Function ao encerrar a competição):
  /// campeão em `time_casa`/`escudo_casa`/`cor_casa`, vice em `time_fora`.
  static const String championTag = 'campeao';

  /// Card automático "Craques da rodada" do Arena Fantasy (Cloud Function ao
  /// finalizar a rodada): `rodada` e os 3 atletas em `craques_fantasy`.
  static const String fantasyTag = 'fantasy';

  /// Card do admin que divulga o Desafio de Falta (mini game) e leva ao jogo;
  /// vale para todas as regiões (`idsRegioes` = todas).
  static const String freeKickTag = 'desafio_falta';

  final String id;
  final DateTime? date;
  final String title;
  final String description;
  final String imageUrl;
  final String link;
  final bool isVisible;
  final String region;
  final String homeTeam;
  final String awayTeam;
  final String homeGoals;
  final String awayGoals;
  final String tag;
  final List<String> images;

  /// Card de gol: autor e quem deu o passe (id do jogador + nome no momento
  /// do gol) e a temporada dos jogadores. Vazios quando não informados.
  final String scorerId;
  final String scorerName;
  final String assistantId;
  final String assistantName;
  final String season;

  /// Card de gol: time que marcou e o escudo dele (gravado no card para o
  /// feed não precisar ler os times). Vazios quando não se sabe.
  final String scoringTeam;
  final String scoringTeamCrest;

  /// Ids dos times (`id_time_casa`, `id_time_fora`, `id_time_marcador`);
  /// vazios em cards antigos, quando valem os nomes.
  final String homeTeamId;
  final String awayTeamId;
  final String scoringTeamId;

  /// Cores do time que marcou no momento do gol (`cor_marcador`,
  /// `cor_marcador_secundaria`, hex): pintam o fundo do card. Vazias = verde.
  final String scoringTeamPrimaryColor;
  final String scoringTeamSecondaryColor;

  /// `id_campeonato` da competição do gol (card de gol; nulo = sem competição).
  final int? championshipId;

  /// Card de resultado: a partida (`id_partida`), escudos e cores principais
  /// dos dois times e o nome da competição (`campeonato`; vazio = amistoso).
  final String matchId;
  final String homeCrest;
  final String awayCrest;
  final String homeColor;
  final String awayColor;
  final String championshipTitle;

  /// `id_campeonato_doc`: doc da competição (card de campeão).
  final String championshipDocId;

  /// Card "Vote no craque": a votação da partida está aberta (`votacao`, string).
  final bool votingOpen;

  /// Card "Vote no craque" encerrado: a apuração já foi gravada pelas
  /// functions (`craque_apurado`); sem nome = sem craque eleito.
  final bool bestPlayerChecked;
  final String bestPlayerName;
  final String bestPlayerTeam;
  final int bestPlayerVotes;
  final int bestPlayerPercent;

  /// `idAutor`: uid de quem publicou (notícias novas). O parceiro só mexe nas
  /// dele; vazio (antigas e automáticas) = só o admin.
  final String authorId;

  /// `idDestaque`: id do destaque a que a notícia pertence (a `tag` é o título
  /// dele). Gravado pelo formulário novo; as regras exigem no parceiro que seja
  /// um destaque dele. A leitura pela página do destaque segue pela `tag`.
  final String highlightId;

  /// Card de gol lançado pelo "Editar placar": o id do gol na lista `gols`
  /// da partida (`id_gol`), para apagar/atualizar o card junto com o gol.
  final String goalId;

  /// Cards da partida (gol, resultado, votação) entre times de regiões
  /// diferentes: as regiões envolvidas (`idsRegioes`); o feed de cada uma mostra.
  final List<String> regionIds;

  /// Card ao vivo: o último lance (destaque) e todos, em ordem de minuto.
  final LiveEvent? lastEvent;
  final List<LiveEvent> liveEvents;

  /// Card ao vivo: fase da partida (`status_partida`: andamento, intervalo,
  /// encerrada; vazio = andamento). As functions marcam intervalo e fim.
  final String matchStatus;

  /// Card de partida de teste (`teste: true`): só o admin vê.
  final bool isTest;

  /// Card ao vivo: o relógio da partida (`relogio`) para o minuto corrido;
  /// nulo em card antigo (o minuto é o do último lance).
  final LiveClock? liveClock;

  /// Evento de votação (`tag: "evento"`): opções, prazo, parcial e encerrado.
  final EventPoll? event;

  /// Evento com inscrição (`tag: "inscricao"`): vagas, prazo, requisitos e perguntas.
  final RegistrationEvent? registration;

  /// Card do Fantasy: a rodada e os atletas que mais pontuaram.
  final int fantasyRound;
  final List<FantasyNewsAthlete> fantasyAthletes;

  /// Notícia comum ou publicidade com o botão "Entrar em contato"
  /// (`whatsapp`): o número do WhatsApp de quem publicou, só dígitos. Vazio =
  /// sem botão.
  final String whatsapp;

  static const String matchStatusFinished = 'encerrada';
  static const String matchStatusHalfTime = 'intervalo';
  static const String matchStatusLive = 'andamento';

  const NewsDTO({
    this.id = '',
    this.date,
    this.title = '',
    this.description = '',
    this.imageUrl = '',
    this.link = '',
    this.isVisible = false,
    this.region = '',
    this.homeTeam = '',
    this.awayTeam = '',
    this.homeGoals = '',
    this.awayGoals = '',
    this.tag = '',
    this.images = const [],
    this.scorerId = '',
    this.scorerName = '',
    this.assistantId = '',
    this.assistantName = '',
    this.season = '',
    this.scoringTeam = '',
    this.scoringTeamCrest = '',
    this.homeTeamId = '',
    this.awayTeamId = '',
    this.scoringTeamId = '',
    this.scoringTeamPrimaryColor = '',
    this.scoringTeamSecondaryColor = '',
    this.championshipId,
    this.matchId = '',
    this.homeCrest = '',
    this.awayCrest = '',
    this.homeColor = '',
    this.awayColor = '',
    this.championshipTitle = '',
    this.championshipDocId = '',
    this.votingOpen = false,
    this.bestPlayerChecked = false,
    this.bestPlayerName = '',
    this.bestPlayerTeam = '',
    this.bestPlayerVotes = 0,
    this.bestPlayerPercent = 0,
    this.authorId = '',
    this.highlightId = '',
    this.goalId = '',
    this.regionIds = const [],
    this.lastEvent,
    this.liveEvents = const [],
    this.matchStatus = '',
    this.liveClock,
    this.isTest = false,
    this.event,
    this.registration,
    this.fantasyRound = 0,
    this.fantasyAthletes = const [],
    this.whatsapp = '',
  });

  bool get hasScorer => scorerId.isNotEmpty && scorerName.isNotEmpty;

  bool get hasAssistant => assistantId.isNotEmpty && assistantName.isNotEmpty;

  bool get isGoal => tag == goalTag;

  bool get isAd => tag == adTag;

  bool get isResult => tag == resultTag;

  bool get isVoteCall => tag == voteTag;

  bool get isLive => tag == liveTag;

  bool get isBookingCard => tag == bookingTag;

  bool get isEvent => tag == eventTag;

  bool get isRegistration => tag == registrationTag;

  bool get isChampion => tag == championTag;

  bool get isFantasyRound => tag == fantasyTag;

  bool get isFreeKickPromo => tag == freeKickTag;

  /// Notícia comum ou publicidade com o botão "Entrar em contato"
  /// (WhatsApp). Cards especiais nunca têm o botão.
  bool get hasContact => !isSpecialCard && whatsapp.isNotEmpty;

  /// Card especial (gol, resultado, votação, ao vivo, vermelho, evento,
  /// inscrição, campeão, Fantasy, Desafio de Falta): oculto, não aparece no feed para ninguém.
  /// Fora daqui: notícia comum e publicidade.
  bool get isSpecialCard =>
      isGoal ||
      isResult ||
      isVoteCall ||
      isLive ||
      isBookingCard ||
      isEvent ||
      isRegistration ||
      isChampion ||
      isFantasyRound ||
      isFreeKickPromo;

  /// Notícia comum/publicidade com autor e "Exibir" desligado: no feed, só o
  /// autor e o admin a veem (apagada, com o selo "Oculta"). A comum antiga sem
  /// `idAutor` segue aparecendo para todos.
  bool get isHiddenPost => !isVisible && !isSpecialCard && authorId.isNotEmpty;

  factory NewsDTO.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    final rawImages = data['images'];
    return NewsDTO(
      id: doc.id,
      date: (data['data'] as Timestamp?)?.toDate(),
      title: data['titulo']?.toString() ?? '',
      description: data['descricao']?.toString() ?? '',
      imageUrl: data['urlImagem']?.toString() ?? '',
      link: data['link']?.toString() ?? '',
      // `exibir` é gravado como string ("true"/"false").
      isVisible: data['exibir']?.toString() == 'true',
      region: RegionRegistry.nameFromDoc(data),
      homeTeam: data['time_casa']?.toString() ?? '',
      awayTeam: data['time_fora']?.toString() ?? '',
      homeGoals: data['gol_time_casa']?.toString() ?? '',
      awayGoals: data['gol_time_fora']?.toString() ?? '',
      tag: data['tag']?.toString() ?? '',
      images: rawImages is List
          ? rawImages.map((item) => item.toString()).where((url) => url.isNotEmpty).toList()
          : const [],
      scorerId: data['autor_gol_id']?.toString() ?? '',
      scorerName: data['autor_gol']?.toString() ?? '',
      assistantId: data['assistencia_id']?.toString() ?? '',
      assistantName: data['assistencia']?.toString() ?? '',
      season: data['temporada']?.toString() ?? '',
      scoringTeam: data['time_marcador']?.toString() ?? '',
      scoringTeamCrest: data['escudo_marcador']?.toString() ?? '',
      homeTeamId: data['id_time_casa']?.toString() ?? '',
      awayTeamId: data['id_time_fora']?.toString() ?? '',
      scoringTeamId: data['id_time_marcador']?.toString() ?? '',
      scoringTeamPrimaryColor: data['cor_marcador']?.toString() ?? '',
      scoringTeamSecondaryColor: data['cor_marcador_secundaria']?.toString() ?? '',
      championshipId: (data['id_campeonato'] as num?)?.toInt(),
      matchId: data['id_partida']?.toString() ?? '',
      homeCrest: data['escudo_casa']?.toString() ?? '',
      awayCrest: data['escudo_fora']?.toString() ?? '',
      homeColor: data['cor_casa']?.toString() ?? '',
      awayColor: data['cor_fora']?.toString() ?? '',
      championshipTitle: data['campeonato']?.toString() ?? '',
      championshipDocId: data['id_campeonato_doc']?.toString() ?? '',
      votingOpen: data['votacao']?.toString() == 'true',
      bestPlayerChecked: data['craque_apurado'] == true,
      bestPlayerName: data['craque_nome']?.toString() ?? '',
      bestPlayerTeam: data['craque_time']?.toString() ?? '',
      bestPlayerVotes: (data['craque_votos'] as num?)?.round() ?? 0,
      bestPlayerPercent: (data['craque_percentual'] as num?)?.round() ?? 0,
      authorId: data['idAutor']?.toString() ?? '',
      highlightId: data['idDestaque']?.toString() ?? '',
      goalId: data['id_gol']?.toString() ?? '',
      regionIds: (data[regionIdsField] as List?)?.map((id) => id.toString()).toList() ?? const [],
      lastEvent: data['ultimo_lance'] is Map
          ? LiveEvent.fromMap(Map<String, dynamic>.from(data['ultimo_lance'] as Map))
          : null,
      liveEvents: LiveEvent.listFrom(data['lances']),
      matchStatus: data['status_partida']?.toString() ?? '',
      liveClock: LiveClock.fromMap(data['relogio']),
      isTest: data['teste'] == true,
      event: data['tag'] == eventTag
          ? EventPoll.fromMap(data, closesAt: (data['encerraEm'] as Timestamp?)?.toDate())
          : null,
      registration: data['tag'] == registrationTag ? _registrationFrom(data['inscricao']) : null,
      fantasyRound: (data['rodada'] as num?)?.toInt() ?? 0,
      fantasyAthletes: FantasyNewsAthlete.listFrom(data['craques_fantasy']),
      whatsapp: data['whatsapp']?.toString() ?? '',
    );
  }

  /// Cache local (ver `CacheStore`): data em ms; região pelo id, com o nome
  /// atual na leitura (como no `TeamDTO`).
  factory NewsDTO.fromCache(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';
    final date = json['date'] as num?;
    return NewsDTO(
      id: text('id'),
      date: date == null ? null : DateTime.fromMillisecondsSinceEpoch(date.toInt()),
      title: text('title'),
      description: text('description'),
      imageUrl: text('imageUrl'),
      link: text('link'),
      isVisible: json['isVisible'] == true,
      region: RegionRegistry.nameOf(text(RegionRegistry.idField), fallback: text('region')),
      homeTeam: text('homeTeam'),
      awayTeam: text('awayTeam'),
      homeGoals: text('homeGoals'),
      awayGoals: text('awayGoals'),
      tag: text('tag'),
      images: (json['images'] as List?)?.map((item) => item.toString()).toList() ?? const [],
      scorerId: text('scorerId'),
      scorerName: text('scorerName'),
      assistantId: text('assistantId'),
      assistantName: text('assistantName'),
      season: text('season'),
      scoringTeam: text('scoringTeam'),
      scoringTeamCrest: text('scoringTeamCrest'),
      homeTeamId: text('homeTeamId'),
      awayTeamId: text('awayTeamId'),
      scoringTeamId: text('scoringTeamId'),
      scoringTeamPrimaryColor: text('scoringTeamPrimaryColor'),
      scoringTeamSecondaryColor: text('scoringTeamSecondaryColor'),
      championshipId: (json['championshipId'] as num?)?.toInt(),
      matchId: text('matchId'),
      homeCrest: text('homeCrest'),
      awayCrest: text('awayCrest'),
      homeColor: text('homeColor'),
      awayColor: text('awayColor'),
      championshipTitle: text('championshipTitle'),
      championshipDocId: text('championshipDocId'),
      votingOpen: json['votingOpen'] == true,
      bestPlayerChecked: json['bestPlayerChecked'] == true,
      bestPlayerName: text('bestPlayerName'),
      bestPlayerTeam: text('bestPlayerTeam'),
      bestPlayerVotes: (json['bestPlayerVotes'] as num?)?.round() ?? 0,
      bestPlayerPercent: (json['bestPlayerPercent'] as num?)?.round() ?? 0,
      authorId: text('authorId'),
      highlightId: text('highlightId'),
      event: json['event'] is Map ? EventPoll.fromCache(Map<String, dynamic>.from(json['event'] as Map)) : null,
      registration: json['registration'] is Map
          ? RegistrationEvent.fromCache(Map<String, dynamic>.from(json['registration'] as Map))
          : null,
      liveClock: LiveClock.fromMap(json['liveClock']),
      isTest: json['isTest'] == true,
      fantasyRound: (json['fantasyRound'] as num?)?.toInt() ?? 0,
      fantasyAthletes: FantasyNewsAthlete.listFrom(json['fantasyAthletes']),
      whatsapp: text('whatsapp'),
    );
  }

  Map<String, dynamic> toCache() => {
        'id': id,
        'date': date?.millisecondsSinceEpoch,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'link': link,
        'isVisible': isVisible,
        RegionRegistry.idField: RegionRegistry.idOf(region),
        'region': region,
        'homeTeam': homeTeam,
        'awayTeam': awayTeam,
        'homeGoals': homeGoals,
        'awayGoals': awayGoals,
        'tag': tag,
        'images': images,
        'scorerId': scorerId,
        'scorerName': scorerName,
        'assistantId': assistantId,
        'assistantName': assistantName,
        'season': season,
        'scoringTeam': scoringTeam,
        'scoringTeamCrest': scoringTeamCrest,
        'homeTeamId': homeTeamId,
        'awayTeamId': awayTeamId,
        'scoringTeamId': scoringTeamId,
        'scoringTeamPrimaryColor': scoringTeamPrimaryColor,
        'scoringTeamSecondaryColor': scoringTeamSecondaryColor,
        if (championshipId != null) 'championshipId': championshipId,
        'matchId': matchId,
        'homeCrest': homeCrest,
        'awayCrest': awayCrest,
        'homeColor': homeColor,
        'awayColor': awayColor,
        'championshipTitle': championshipTitle,
        'championshipDocId': championshipDocId,
        'votingOpen': votingOpen,
        'bestPlayerChecked': bestPlayerChecked,
        'bestPlayerName': bestPlayerName,
        'bestPlayerTeam': bestPlayerTeam,
        'bestPlayerVotes': bestPlayerVotes,
        'bestPlayerPercent': bestPlayerPercent,
        if (authorId.isNotEmpty) 'authorId': authorId,
        if (highlightId.isNotEmpty) 'highlightId': highlightId,
        if (event != null) 'event': event!.toCache(),
        if (registration != null) 'registration': registration!.toCache(),
        if (liveClock != null) 'liveClock': liveClock!.toCache(),
        if (isTest) 'isTest': true,
        if (fantasyRound > 0) 'fantasyRound': fantasyRound,
        if (fantasyAthletes.isNotEmpty) 'fantasyAthletes': [for (final a in fantasyAthletes) a.toMap()],
        if (whatsapp.isNotEmpty) 'whatsapp': whatsapp,
      };

  /// `data` fica de fora: na criação o DataSource grava o horário do
  /// servidor; na edição, o original.
  /// `images` só é gravado quando há fotos (cards de gol/anúncio nunca
  /// tiveram esse campo).
  /// Gravação da edição (o doc inteiro): as regiões envolvidas só ficam se
  /// a região continua uma delas. Mudou de região, só a nova: senão o card
  /// seguiria no feed da região antiga (`whereRegionOrIn`).
  Map<String, dynamic> toEditMap() {
    final regionId = RegionRegistry.idOf(region);
    final keepRegionIds = regionIds.isNotEmpty && regionId.isNotEmpty && regionIds.contains(regionId);
    return {...toMap()}..removeWhere((key, _) => key == regionIdsField && !keepRegionIds);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'titulo': title,
        'descricao': description,
        'urlImagem': imageUrl,
        'link': link,
        'exibir': isVisible.toString(),
        ...RegionRegistry.fieldsFor(region),
        'time_casa': homeTeam,
        'time_fora': awayTeam,
        'gol_time_casa': homeGoals,
        'gol_time_fora': awayGoals,
        'tag': tag,
        if (images.isNotEmpty) 'images': images,
        // Só nos cards de gol com autor/assistência informados.
        if (scorerId.isNotEmpty) 'autor_gol_id': scorerId,
        if (scorerName.isNotEmpty) 'autor_gol': scorerName,
        if (assistantId.isNotEmpty) 'assistencia_id': assistantId,
        if (assistantName.isNotEmpty) 'assistencia': assistantName,
        if (season.isNotEmpty) 'temporada': season,
        if (scoringTeam.isNotEmpty) 'time_marcador': scoringTeam,
        if (scoringTeamCrest.isNotEmpty) 'escudo_marcador': scoringTeamCrest,
        if (homeTeamId.isNotEmpty) 'id_time_casa': homeTeamId,
        if (awayTeamId.isNotEmpty) 'id_time_fora': awayTeamId,
        if (scoringTeamId.isNotEmpty) 'id_time_marcador': scoringTeamId,
        if (scoringTeamPrimaryColor.isNotEmpty) 'cor_marcador': scoringTeamPrimaryColor,
        if (scoringTeamSecondaryColor.isNotEmpty) 'cor_marcador_secundaria': scoringTeamSecondaryColor,
        if (championshipId != null) 'id_campeonato': championshipId,
        // Só nos cards de resultado.
        if (matchId.isNotEmpty) 'id_partida': matchId,
        if (homeCrest.isNotEmpty) 'escudo_casa': homeCrest,
        if (awayCrest.isNotEmpty) 'escudo_fora': awayCrest,
        if (homeColor.isNotEmpty) 'cor_casa': homeColor,
        if (awayColor.isNotEmpty) 'cor_fora': awayColor,
        if (championshipTitle.isNotEmpty) 'campeonato': championshipTitle,
        if (championshipDocId.isNotEmpty) 'id_campeonato_doc': championshipDocId,
        if (isVoteCall) 'votacao': votingOpen.toString(),
        if (bestPlayerChecked) 'craque_apurado': true,
        if (bestPlayerName.isNotEmpty) 'craque_nome': bestPlayerName,
        if (bestPlayerTeam.isNotEmpty) 'craque_time': bestPlayerTeam,
        if (bestPlayerName.isNotEmpty) 'craque_votos': bestPlayerVotes,
        if (bestPlayerName.isNotEmpty) 'craque_percentual': bestPlayerPercent,
        if (authorId.isNotEmpty) 'idAutor': authorId,
        // Sem vínculo, o campo some (a edição grava o doc inteiro, sem merge).
        if (highlightId.isNotEmpty) 'idDestaque': highlightId,
        if (goalId.isNotEmpty) 'id_gol': goalId,
        if (regionIds.isNotEmpty) regionIdsField: regionIds,
        if (lastEvent != null) 'ultimo_lance': lastEvent!.toMap(),
        if (isLive) 'lances': [for (final e in liveEvents) e.toMap()],
        if (matchStatus.isNotEmpty) 'status_partida': matchStatus,
        if (liveClock != null) 'relogio': liveClock!.toMap(),
        if (isTest) 'teste': true,
        if (event != null) ...event!.toMap(),
        if (event?.closesAt != null) 'encerraEm': Timestamp.fromDate(event!.closesAt!),
        if (registration != null) registrationField: registrationMap(registration!),
        // Só na notícia comum/publicidade com o botão; sem ele a chave some
        // (a edição grava o doc inteiro, sem merge).
        if (hasContact) 'whatsapp': whatsapp,
      };

  /// Campo do mapa da inscrição no doc.
  static const String registrationField = 'inscricao';

  /// Mapa `inscricao` do doc (o prazo como Timestamp).
  static Map<String, dynamic> registrationMap(RegistrationEvent registration) => {
        ...registration.toMap(),
        if (registration.closesAt != null) 'encerraEm': Timestamp.fromDate(registration.closesAt!),
      };

  static RegistrationEvent _registrationFrom(Object? raw) {
    if (raw is! Map) return const RegistrationEvent();
    final map = Map<String, dynamic>.from(raw);
    return RegistrationEvent.fromMap(map, closesAt: (map['encerraEm'] as Timestamp?)?.toDate());
  }

  NewsDTO copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? description,
    String? imageUrl,
    String? link,
    bool? isVisible,
    String? region,
    String? homeTeam,
    String? awayTeam,
    String? homeGoals,
    String? awayGoals,
    String? tag,
    List<String>? images,
    String? scorerId,
    String? scorerName,
    String? assistantId,
    String? assistantName,
    String? season,
    String? scoringTeam,
    String? scoringTeamCrest,
    String? homeTeamId,
    String? awayTeamId,
    String? scoringTeamId,
    String? scoringTeamPrimaryColor,
    String? scoringTeamSecondaryColor,
    int? championshipId,
    String? matchId,
    String? homeCrest,
    String? awayCrest,
    String? homeColor,
    String? awayColor,
    String? championshipTitle,
    String? championshipDocId,
    bool? votingOpen,
    bool? bestPlayerChecked,
    String? bestPlayerName,
    String? bestPlayerTeam,
    int? bestPlayerVotes,
    int? bestPlayerPercent,
    String? authorId,
    String? highlightId,
    String? goalId,
    List<String>? regionIds,
    LiveEvent? lastEvent,
    List<LiveEvent>? liveEvents,
    String? matchStatus,
    LiveClock? liveClock,
    bool? isTest,
    EventPoll? event,
    RegistrationEvent? registration,
    int? fantasyRound,
    List<FantasyNewsAthlete>? fantasyAthletes,
    String? whatsapp,
  }) {
    return NewsDTO(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      link: link ?? this.link,
      isVisible: isVisible ?? this.isVisible,
      region: region ?? this.region,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      homeGoals: homeGoals ?? this.homeGoals,
      awayGoals: awayGoals ?? this.awayGoals,
      tag: tag ?? this.tag,
      images: images ?? this.images,
      scorerId: scorerId ?? this.scorerId,
      scorerName: scorerName ?? this.scorerName,
      assistantId: assistantId ?? this.assistantId,
      assistantName: assistantName ?? this.assistantName,
      season: season ?? this.season,
      scoringTeam: scoringTeam ?? this.scoringTeam,
      scoringTeamCrest: scoringTeamCrest ?? this.scoringTeamCrest,
      homeTeamId: homeTeamId ?? this.homeTeamId,
      awayTeamId: awayTeamId ?? this.awayTeamId,
      scoringTeamId: scoringTeamId ?? this.scoringTeamId,
      scoringTeamPrimaryColor: scoringTeamPrimaryColor ?? this.scoringTeamPrimaryColor,
      scoringTeamSecondaryColor: scoringTeamSecondaryColor ?? this.scoringTeamSecondaryColor,
      championshipId: championshipId ?? this.championshipId,
      matchId: matchId ?? this.matchId,
      homeCrest: homeCrest ?? this.homeCrest,
      awayCrest: awayCrest ?? this.awayCrest,
      homeColor: homeColor ?? this.homeColor,
      awayColor: awayColor ?? this.awayColor,
      championshipTitle: championshipTitle ?? this.championshipTitle,
      championshipDocId: championshipDocId ?? this.championshipDocId,
      votingOpen: votingOpen ?? this.votingOpen,
      bestPlayerChecked: bestPlayerChecked ?? this.bestPlayerChecked,
      bestPlayerName: bestPlayerName ?? this.bestPlayerName,
      bestPlayerTeam: bestPlayerTeam ?? this.bestPlayerTeam,
      bestPlayerVotes: bestPlayerVotes ?? this.bestPlayerVotes,
      bestPlayerPercent: bestPlayerPercent ?? this.bestPlayerPercent,
      authorId: authorId ?? this.authorId,
      highlightId: highlightId ?? this.highlightId,
      goalId: goalId ?? this.goalId,
      regionIds: regionIds ?? this.regionIds,
      lastEvent: lastEvent ?? this.lastEvent,
      liveEvents: liveEvents ?? this.liveEvents,
      matchStatus: matchStatus ?? this.matchStatus,
      liveClock: liveClock ?? this.liveClock,
      isTest: isTest ?? this.isTest,
      event: event ?? this.event,
      registration: registration ?? this.registration,
      fantasyRound: fantasyRound ?? this.fantasyRound,
      fantasyAthletes: fantasyAthletes ?? this.fantasyAthletes,
      whatsapp: whatsapp ?? this.whatsapp,
    );
  }

  @override
  List<Object?> get props => [
        id,
        date,
        title,
        description,
        imageUrl,
        link,
        isVisible,
        region,
        homeTeam,
        awayTeam,
        homeGoals,
        awayGoals,
        tag,
        images,
        scorerId,
        scorerName,
        assistantId,
        assistantName,
        season,
        scoringTeam,
        scoringTeamCrest,
        homeTeamId,
        awayTeamId,
        scoringTeamId,
        scoringTeamPrimaryColor,
        scoringTeamSecondaryColor,
        championshipId,
        matchId,
        homeCrest,
        awayCrest,
        homeColor,
        awayColor,
        championshipTitle,
        championshipDocId,
        votingOpen,
        bestPlayerChecked,
        bestPlayerName,
        bestPlayerTeam,
        bestPlayerVotes,
        bestPlayerPercent,
        authorId,
        highlightId,
        lastEvent,
        liveEvents,
        matchStatus,
        liveClock,
        isTest,
        event,
        registration,
        fantasyRound,
        fantasyAthletes,
        whatsapp,
      ];
}

/// Notícias da mais recente para a mais antiga pela `data`; sem data vão
/// para o fim e o empate fica pelo id (desc). O `id` é texto (automático ou
/// vaga do parceiro), então não serve para ordenar por data.
List<NewsDTO> newestFirst(Iterable<NewsDTO> news) {
  final list = [...news];
  list.sort((a, b) {
    final da = a.date;
    final db = b.date;
    if (da != null && db != null && da != db) return db.compareTo(da);
    if (da == null && db != null) return 1;
    if (db == null && da != null) return -1;
    return b.id.compareTo(a.id);
  });
  return list;
}
