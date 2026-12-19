import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// Idade em anos completos em [now] (só para exibir: a faixa é informativa).
int registrationAge(DateTime birth, DateTime now) {
  var age = now.year - birth.year;
  if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) age--;
  return age;
}

/// "2012-05-10" → data; inválida = nula.
DateTime? parseBirthDate(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

/// Data → "2012-05-10" (o formato gravado e conferido pelas regras).
String formatBirthDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Só os dígitos do telefone (gravado assim; abre o `wa.me`).
String phoneDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

/// WhatsApp aceito: 10 a 13 dígitos (DDD + número, com ou sem o 55).
bool validWhatsapp(String value) {
  final digits = phoneDigits(value);
  return digits.length >= 10 && digits.length <= 13;
}

/// Link do WhatsApp do número (Brasil: sem o 55, ele entra na frente).
String whatsappLink(String value) {
  final digits = phoneDigits(value);
  return 'https://wa.me/${digits.length <= 11 ? '55$digits' : digits}';
}

/// Inscrição de uma conta (`noticias/{id}/inscricoes/{uid}`). O dono grava os
/// dados; as functions, o status inicial e a [order]; o admin, o status e o
/// [reason].
class RegistrationEntry extends Equatable {
  final String uid;
  final String name;

  /// "AAAA-MM-DD".
  final String birthDate;
  final String whatsapp;
  final String guardianName;
  final String guardianWhatsapp;

  /// "Meu responsável autoriza a inscrição".
  final bool authorized;

  /// Chave da posição (`PlayerPosition.key`: goleiro, zagueiro...).
  final String position;
  final String currentTeam;
  final String imageUrl;

  /// Respostas às perguntas extras, por id.
  final Map<String, String> answers;

  /// Nulo = recém-enviada (as functions ainda não puseram o status).
  final RegistrationStatus? status;
  final String reason;

  /// Ordem de chegada (ms da criação), gravada pelas functions.
  final int order;
  final DateTime? createdAt;

  const RegistrationEntry({
    required this.uid,
    this.name = '',
    this.birthDate = '',
    this.whatsapp = '',
    this.guardianName = '',
    this.guardianWhatsapp = '',
    this.authorized = false,
    this.position = '',
    this.currentTeam = '',
    this.imageUrl = '',
    this.answers = const {},
    this.status,
    this.reason = '',
    this.order = 0,
    this.createdAt,
  });

  DateTime? get birthday => parseBirthDate(birthDate);

  int? ageAt(DateTime now) {
    final birth = birthday;
    return birth == null ? null : registrationAge(birth, now);
  }

  /// O dono ainda edita/cancela: sem status (recém-enviada), pendente ou na espera.
  bool get editable => status == null || status!.editable;

  /// Os campos que o dono grava (as horas o DataSource põe).
  Map<String, dynamic> toOwnerMap() => {
        'uid': uid,
        'nome': name,
        'nascimento': birthDate,
        'whatsapp': whatsapp,
        'responsavel': {'nome': guardianName, 'whatsapp': guardianWhatsapp},
        'autorizado': authorized,
        'posicao': position,
        'timeAtual': currentTeam,
        'urlImagem': imageUrl,
        'respostas': answers,
      };

  factory RegistrationEntry.fromMap(String uid, Map<String, dynamic> data, {DateTime? createdAt}) {
    final guardian = data['responsavel'];
    final rawAnswers = data['respostas'];
    return RegistrationEntry(
      uid: data['uid']?.toString().isNotEmpty == true ? data['uid'].toString() : uid,
      name: data['nome']?.toString() ?? '',
      birthDate: data['nascimento']?.toString() ?? '',
      whatsapp: data['whatsapp']?.toString() ?? '',
      guardianName: guardian is Map ? guardian['nome']?.toString() ?? '' : '',
      guardianWhatsapp: guardian is Map ? guardian['whatsapp']?.toString() ?? '' : '',
      authorized: data['autorizado'] == true,
      position: data['posicao']?.toString() ?? '',
      currentTeam: data['timeAtual']?.toString() ?? '',
      imageUrl: data['urlImagem']?.toString() ?? '',
      answers: rawAnswers is Map
          ? {for (final entry in rawAnswers.entries) entry.key.toString(): entry.value?.toString() ?? ''}
          : const {},
      status: RegistrationStatus.fromKey(data['status']?.toString()),
      reason: data['motivo']?.toString() ?? '',
      order: (data['ordem'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
    );
  }

  RegistrationEntry copyWith({RegistrationStatus? status, String? reason}) => RegistrationEntry(
        uid: uid,
        name: name,
        birthDate: birthDate,
        whatsapp: whatsapp,
        guardianName: guardianName,
        guardianWhatsapp: guardianWhatsapp,
        authorized: authorized,
        position: position,
        currentTeam: currentTeam,
        imageUrl: imageUrl,
        answers: answers,
        status: status ?? this.status,
        reason: reason ?? this.reason,
        order: order,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [
        uid,
        name,
        birthDate,
        whatsapp,
        guardianName,
        guardianWhatsapp,
        authorized,
        position,
        currentTeam,
        imageUrl,
        answers,
        status,
        reason,
        order,
        createdAt,
      ];
}

/// Inscrições na ordem de chegada (sem a ordem ainda, no fim, pelo nome).
List<RegistrationEntry> byArrival(Iterable<RegistrationEntry> entries) {
  final list = [...entries];
  list.sort((a, b) {
    final oa = a.order == 0 ? 1 << 62 : a.order;
    final ob = b.order == 0 ? 1 << 62 : b.order;
    if (oa != ob) return oa.compareTo(ob);
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return list;
}

/// Pode aprovar [entry] sem passar das vagas: sem limite, sempre; a pendente
/// já ocupa vaga (só não passa das aprovadas); da espera ou rejeitada, só com
/// vaga sobrando entre pendentes + aprovadas.
bool canApproveRegistration(List<RegistrationEntry> entries, int slots, RegistrationEntry entry) {
  if (entry.status == RegistrationStatus.approved) return false;
  if (slots <= 0) return true;
  final approved = entries.where((e) => e.status == RegistrationStatus.approved).length;
  if (entry.status == null || entry.status == RegistrationStatus.pending) return approved < slots;
  final holding = entries.where((e) => e.status?.holdsSlot ?? false).length;
  return holding < slots;
}

/// O que falta no formulário de inscrição (o primeiro encontrado).
enum RegistrationFormError {
  name,
  birthDate,
  whatsapp,
  guardianName,
  guardianWhatsapp,
  position,
  photo,
  answer,
  authorization,
}

/// Formulário de inscrição preenchido pelo próprio atleta. [photo] = foto
/// nova escolhida no aparelho (enviada ao salvar); [imageUrl], a já salva.
class RegistrationFormData extends Equatable {
  static const int minAge = 3;
  static const int maxAge = 99;

  final String name;
  final DateTime? birthDate;
  final String whatsapp;
  final String guardianName;
  final String guardianWhatsapp;
  final bool authorized;
  final String position;
  final String currentTeam;
  final String imageUrl;
  final File? photo;
  final Map<String, String> answers;

  const RegistrationFormData({
    this.name = '',
    this.birthDate,
    this.whatsapp = '',
    this.guardianName = '',
    this.guardianWhatsapp = '',
    this.authorized = false,
    this.position = '',
    this.currentTeam = '',
    this.imageUrl = '',
    this.photo,
    this.answers = const {},
  });

  /// Inscrição nova, com o nome da conta.
  factory RegistrationFormData.blank({String name = ''}) => RegistrationFormData(name: name);

  /// Editando a inscrição enviada.
  factory RegistrationFormData.of(RegistrationEntry entry) => RegistrationFormData(
        name: entry.name,
        birthDate: entry.birthday,
        whatsapp: entry.whatsapp,
        guardianName: entry.guardianName,
        guardianWhatsapp: entry.guardianWhatsapp,
        authorized: entry.authorized,
        position: entry.position,
        currentTeam: entry.currentTeam,
        imageUrl: entry.imageUrl,
        answers: entry.answers,
      );

  bool get hasPhoto => photo != null || imageUrl.isNotEmpty;

  /// Primeiro problema e, nas perguntas, o id dela.
  ({RegistrationFormError error, String question})? validate(RegistrationEvent event, DateTime now) {
    ({RegistrationFormError error, String question}) fail(RegistrationFormError error, [String question = '']) =>
        (error: error, question: question);
    final cleanName = name.trim();
    if (cleanName.length < 3 || cleanName.length > 80) return fail(RegistrationFormError.name);
    final birth = birthDate;
    if (birth == null || birth.isAfter(now)) return fail(RegistrationFormError.birthDate);
    final age = registrationAge(birth, now);
    if (age < minAge || age > maxAge) return fail(RegistrationFormError.birthDate);
    if (!validWhatsapp(whatsapp)) return fail(RegistrationFormError.whatsapp);
    final guardian = guardianName.trim();
    if (guardian.length < 3 || guardian.length > 80) return fail(RegistrationFormError.guardianName);
    if (!validWhatsapp(guardianWhatsapp)) return fail(RegistrationFormError.guardianWhatsapp);
    if (position.isEmpty) return fail(RegistrationFormError.position);
    if (!hasPhoto) return fail(RegistrationFormError.photo);
    for (final question in event.questions) {
      final answer = (answers[question.id] ?? '').trim();
      if ((question.required && answer.isEmpty) || answer.length > 300) {
        return fail(RegistrationFormError.answer, question.id);
      }
    }
    if (!authorized) return fail(RegistrationFormError.authorization);
    return null;
  }

  /// A inscrição a gravar ([imageUrl] = a foto já enviada). Respostas só das
  /// perguntas do evento e preenchidas.
  RegistrationEntry toEntry({required String uid, required RegistrationEvent event, required String imageUrl}) {
    final questionIds = {for (final q in event.questions) q.id};
    return RegistrationEntry(
      uid: uid,
      name: name.trim(),
      birthDate: birthDate == null ? '' : formatBirthDate(birthDate!),
      whatsapp: phoneDigits(whatsapp),
      guardianName: guardianName.trim(),
      guardianWhatsapp: phoneDigits(guardianWhatsapp),
      authorized: authorized,
      position: position,
      currentTeam: currentTeam.trim(),
      imageUrl: imageUrl,
      answers: {
        for (final entry in answers.entries)
          if (questionIds.contains(entry.key) && entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
      },
    );
  }

  RegistrationFormData copyWith({
    String? name,
    DateTime? birthDate,
    String? whatsapp,
    String? guardianName,
    String? guardianWhatsapp,
    bool? authorized,
    String? position,
    String? currentTeam,
    File? photo,
    Map<String, String>? answers,
  }) =>
      RegistrationFormData(
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
        whatsapp: whatsapp ?? this.whatsapp,
        guardianName: guardianName ?? this.guardianName,
        guardianWhatsapp: guardianWhatsapp ?? this.guardianWhatsapp,
        authorized: authorized ?? this.authorized,
        position: position ?? this.position,
        currentTeam: currentTeam ?? this.currentTeam,
        imageUrl: imageUrl,
        photo: photo ?? this.photo,
        answers: answers ?? this.answers,
      );

  @override
  List<Object?> get props => [
        name,
        birthDate,
        whatsapp,
        guardianName,
        guardianWhatsapp,
        authorized,
        position,
        currentTeam,
        imageUrl,
        photo?.path,
        answers,
      ];
}
