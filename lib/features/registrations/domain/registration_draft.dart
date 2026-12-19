import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// O que falta no formulário do evento (o primeiro encontrado).
enum RegistrationDraftError { title, region, closesAt, question }

/// Formulário do evento com inscrição (admin).
class RegistrationDraft extends Equatable {
  final String title;
  final String description;
  final String region;
  final String ageGroup;
  final int slots;
  final DateTime? closesAt;
  final int videos;
  final bool completeProfile;
  final List<RegistrationQuestion> questions;
  final String rules;

  const RegistrationDraft({
    this.title = '',
    this.description = '',
    this.region = '',
    this.ageGroup = '',
    this.slots = 0,
    this.closesAt,
    this.videos = 0,
    this.completeProfile = false,
    this.questions = const [],
    this.rules = '',
  });

  /// Novo: inscrições por 7 dias (até 23:59), perfil completo pedido.
  factory RegistrationDraft.blank({required String region, required DateTime now}) {
    final day = now.add(const Duration(days: 7));
    return RegistrationDraft(
      region: region,
      closesAt: DateTime(day.year, day.month, day.day, 23, 59),
      completeProfile: true,
    );
  }

  factory RegistrationDraft.of(NewsDTO news) {
    final event = news.registration ?? const RegistrationEvent();
    return RegistrationDraft(
      title: news.title,
      description: news.description,
      region: news.region,
      ageGroup: event.ageGroup,
      slots: event.slots,
      closesAt: event.closesAt,
      videos: event.requirements.videos,
      completeProfile: event.requirements.completeProfile,
      questions: event.questions,
      rules: event.rules,
    );
  }

  /// Primeiro problema e, nas perguntas, o índice dela. [editing]: o prazo
  /// pode ficar no passado (evento já encerrado sendo corrigido).
  ({RegistrationDraftError error, int index})? validate(DateTime now, {bool editing = false}) {
    if (title.trim().isEmpty) return (error: RegistrationDraftError.title, index: -1);
    if (region.trim().isEmpty) return (error: RegistrationDraftError.region, index: -1);
    if (closesAt == null || (!editing && !closesAt!.isAfter(now))) {
      return (error: RegistrationDraftError.closesAt, index: -1);
    }
    for (var i = 0; i < questions.length; i++) {
      if (questions[i].title.trim().isEmpty) return (error: RegistrationDraftError.question, index: i);
    }
    return null;
  }

  /// Card do evento (notícia `tag: "inscricao"`): título/descrição legíveis
  /// no app antigo; [base] = o card em edição (id, data e encerrado ficam).
  NewsDTO toNews({NewsDTO? base, String authorId = '', String imageUrl = ''}) {
    final previous = base?.registration ?? const RegistrationEvent();
    return (base ?? const NewsDTO()).copyWith(
      title: title.trim(),
      description: description.trim(),
      region: region,
      imageUrl: imageUrl,
      tag: NewsDTO.registrationTag,
      isVisible: true,
      authorId: base == null ? authorId : null,
      registration: RegistrationEvent(
        ageGroup: ageGroup.trim(),
        slots: slots.clamp(0, RegistrationEvent.maxSlots),
        closesAt: closesAt,
        closed: previous.closed,
        requirements: RegistrationRequirements(
          videos: videos.clamp(0, RegistrationRequirements.maxVideos),
          completeProfile: completeProfile,
        ),
        questions: [
          for (final q in questions) q.copyWith(title: q.title.trim()),
        ],
        rules: rules.trim(),
      ),
    );
  }

  RegistrationDraft copyWith({
    String? title,
    String? description,
    String? region,
    String? ageGroup,
    int? slots,
    DateTime? closesAt,
    int? videos,
    bool? completeProfile,
    List<RegistrationQuestion>? questions,
    String? rules,
  }) =>
      RegistrationDraft(
        title: title ?? this.title,
        description: description ?? this.description,
        region: region ?? this.region,
        ageGroup: ageGroup ?? this.ageGroup,
        slots: slots ?? this.slots,
        closesAt: closesAt ?? this.closesAt,
        videos: videos ?? this.videos,
        completeProfile: completeProfile ?? this.completeProfile,
        questions: questions ?? this.questions,
        rules: rules ?? this.rules,
      );

  @override
  List<Object?> get props =>
      [title, description, region, ageGroup, slots, closesAt, videos, completeProfile, questions, rules];
}
