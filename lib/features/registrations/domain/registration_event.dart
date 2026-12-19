import 'package:equatable/equatable.dart';

/// Pergunta extra do admin no formulário de inscrição ("Tamanho da camisa").
class RegistrationQuestion extends Equatable {
  final String id;
  final String title;

  /// Obrigatória: a inscrição só vai com a resposta.
  final bool required;

  const RegistrationQuestion({required this.id, this.title = '', this.required = false});

  /// Id curto e único no evento.
  static String newId() => 'p${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  factory RegistrationQuestion.fromMap(Map<String, dynamic> data) => RegistrationQuestion(
        id: data['id']?.toString() ?? '',
        title: data['titulo']?.toString() ?? '',
        required: data['obrigatoria'] == true,
      );

  Map<String, dynamic> toMap() => {'id': id, 'titulo': title, 'obrigatoria': required};

  RegistrationQuestion copyWith({String? title, bool? required}) =>
      RegistrationQuestion(id: id, title: title ?? this.title, required: required ?? this.required);

  @override
  List<Object?> get props => [id, title, required];
}

/// Requisitos para se inscrever, configurados pelo admin: assistir [videos]
/// vídeos premiados (contados pelo servidor) e ter o perfil completo (time do
/// coração e foto). As regras do Firestore conferem os dois na criação.
class RegistrationRequirements extends Equatable {
  static const int maxVideos = 10;

  final int videos;
  final bool completeProfile;

  const RegistrationRequirements({this.videos = 0, this.completeProfile = false});

  bool get isEmpty => videos == 0 && !completeProfile;

  factory RegistrationRequirements.fromMap(Map<String, dynamic> data) {
    final videos = (data['videos'] as num?)?.toInt() ?? 0;
    return RegistrationRequirements(
      videos: videos.clamp(0, maxVideos),
      completeProfile: data['perfilCompleto'] == true,
    );
  }

  Map<String, dynamic> toMap() => {'videos': videos, 'perfilCompleto': completeProfile};

  @override
  List<Object?> get props => [videos, completeProfile];
}

/// Evento com inscrição (card `tag: "inscricao"` em `noticias`, mapa
/// `inscricao`): faixa etária (só informativa), vagas, prazo, requisitos,
/// perguntas extras e o regulamento.
class RegistrationEvent extends Equatable {
  static const int maxQuestions = 5;
  static const int maxSlots = 500;

  /// "Sub 14" (só informativa: quem decide é o admin).
  final String ageGroup;

  /// Vagas; 0 = sem limite. Cheias, as novas vão para a lista de espera.
  final int slots;

  /// Fim das inscrições (`encerraEm`); nulo = só pelo "Encerrar agora".
  final DateTime? closesAt;

  /// "Encerrar agora" do admin (`encerrado`).
  final bool closed;
  final RegistrationRequirements requirements;
  final List<RegistrationQuestion> questions;

  /// Regulamento em texto.
  final String rules;

  const RegistrationEvent({
    this.ageGroup = '',
    this.slots = 0,
    this.closesAt,
    this.closed = false,
    this.requirements = const RegistrationRequirements(),
    this.questions = const [],
    this.rules = '',
  });

  bool get hasSlotLimit => slots > 0;

  /// Aberto: não encerrado na mão e antes do prazo.
  bool isOpenAt(DateTime now) => !closed && (closesAt == null || now.isBefore(closesAt!));

  /// Campos do mapa `inscricao` (o prazo vai como Timestamp pelo DTO). As
  /// listas de ids servem às regras do Firestore (respostas só das perguntas,
  /// obrigatórias preenchidas).
  Map<String, dynamic> toMap() => {
        'faixa': ageGroup,
        'vagas': slots,
        'encerrado': closed,
        'requisitos': requirements.toMap(),
        'perguntas': [for (final q in questions) q.toMap()],
        'idsPerguntas': [for (final q in questions) q.id],
        'idsObrigatorias': [
          for (final q in questions)
            if (q.required) q.id,
        ],
        'regulamento': rules,
      };

  factory RegistrationEvent.fromMap(Map<String, dynamic> data, {DateTime? closesAt}) {
    final rawQuestions = data['perguntas'];
    final rawRequirements = data['requisitos'];
    return RegistrationEvent(
      ageGroup: data['faixa']?.toString() ?? '',
      slots: ((data['vagas'] as num?)?.toInt() ?? 0).clamp(0, maxSlots),
      closesAt: closesAt,
      closed: data['encerrado'] == true,
      requirements: rawRequirements is Map
          ? RegistrationRequirements.fromMap(Map<String, dynamic>.from(rawRequirements))
          : const RegistrationRequirements(),
      questions: rawQuestions is List
          ? [
              for (final item in rawQuestions)
                if (item is Map) RegistrationQuestion.fromMap(Map<String, dynamic>.from(item)),
            ]
          : const [],
      rules: data['regulamento']?.toString() ?? '',
    );
  }

  /// Cache local: o prazo em ms.
  Map<String, dynamic> toCache() => {...toMap(), 'closesAt': closesAt?.millisecondsSinceEpoch};

  factory RegistrationEvent.fromCache(Map<String, dynamic> json) {
    final ms = json['closesAt'] as num?;
    return RegistrationEvent.fromMap(json,
        closesAt: ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms.toInt()));
  }

  RegistrationEvent copyWith({
    String? ageGroup,
    int? slots,
    DateTime? closesAt,
    bool? closed,
    RegistrationRequirements? requirements,
    List<RegistrationQuestion>? questions,
    String? rules,
  }) =>
      RegistrationEvent(
        ageGroup: ageGroup ?? this.ageGroup,
        slots: slots ?? this.slots,
        closesAt: closesAt ?? this.closesAt,
        closed: closed ?? this.closed,
        requirements: requirements ?? this.requirements,
        questions: questions ?? this.questions,
        rules: rules ?? this.rules,
      );

  @override
  List<Object?> get props => [ageGroup, slots, closesAt, closed, requirements, questions, rules];
}

/// Situação da inscrição, gravada pelas functions (pendente/espera) e pelo
/// admin (aprovada/rejeitada).
enum RegistrationStatus {
  pending('pendente'),
  waiting('espera'),
  approved('aprovada'),
  rejected('rejeitada');

  final String key;

  const RegistrationStatus(this.key);

  static RegistrationStatus? fromKey(String? key) {
    for (final status in values) {
      if (status.key == key) return status;
    }
    return null;
  }

  /// Ocupa vaga: pendente (esperando o admin) ou aprovada.
  bool get holdsSlot => this == pending || this == approved;

  /// O dono ainda pode editar ou cancelar.
  bool get editable => this == pending || this == waiting;
}

/// Contagem das inscrições (`noticias/{id}/apuracao/inscricoes`, gravada
/// pelas functions; leitura pública): o "12/20 vagas" do card.
class RegistrationTally extends Equatable {
  final int total;
  final int pending;
  final int approved;
  final int waiting;
  final int rejected;

  const RegistrationTally({this.total = 0, this.pending = 0, this.approved = 0, this.waiting = 0, this.rejected = 0});

  /// Vagas ocupadas: pendentes + aprovadas.
  int get taken => pending + approved;

  /// Vagas que sobram; sem limite = nulo.
  int? slotsLeft(int slots) => slots <= 0 ? null : (slots - taken).clamp(0, slots);

  /// Vagas cheias: a próxima inscrição cai na lista de espera.
  bool isFull(int slots) => slots > 0 && taken >= slots;

  factory RegistrationTally.fromMap(Map<String, dynamic> data) {
    int n(String key) => (data[key] as num?)?.toInt() ?? 0;
    return RegistrationTally(
      total: n('total'),
      pending: n('pendentes'),
      approved: n('aprovadas'),
      waiting: n('espera'),
      rejected: n('rejeitadas'),
    );
  }

  @override
  List<Object?> get props => [total, pending, approved, waiting, rejected];
}

/// Quanto dos requisitos a conta já cumpriu.
class RegistrationProgress extends Equatable {
  final int videosRequired;
  final int videosDone;
  final bool profileRequired;
  final bool profileComplete;

  const RegistrationProgress({
    this.videosRequired = 0,
    this.videosDone = 0,
    this.profileRequired = false,
    this.profileComplete = false,
  });

  /// [videosDone] = `requisitos/{uid}.videos`; [profileComplete] = time do
  /// coração e foto no perfil da sessão.
  factory RegistrationProgress.of(
    RegistrationRequirements requirements, {
    required int videosDone,
    required bool profileComplete,
  }) =>
      RegistrationProgress(
        videosRequired: requirements.videos,
        videosDone: videosDone.clamp(0, requirements.videos),
        profileRequired: requirements.completeProfile,
        profileComplete: profileComplete,
      );

  bool get videosMet => videosDone >= videosRequired;

  bool get profileMet => !profileRequired || profileComplete;

  bool get allMet => videosMet && profileMet;

  int get videosLeft => (videosRequired - videosDone).clamp(0, videosRequired);

  @override
  List<Object?> get props => [videosRequired, videosDone, profileRequired, profileComplete];
}

/// Perfil completo para o requisito: time do coração e foto (o mesmo que as
/// regras do Firestore conferem).
bool registrationProfileComplete({required String teamId, required String teamName, required String photoUrl}) =>
    (teamId.trim().isNotEmpty || teamName.trim().isNotEmpty) && photoUrl.trim().isNotEmpty;

/// `custom_data` do vídeo premiado da inscrição: o servidor conta o vídeo
/// em `noticias/{id}/requisitos/{uid}` (`rewardKind` das functions).
const String registrationRewardPrefix = 'inscricao:';
