import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// Textos da lista exportada (vêm do `AppLocalizations`, a função é pura).
class RegistrationExportTexts {
  final String order;
  final String status;
  final String name;
  final String birthDate;
  final String age;
  final String whatsapp;
  final String guardian;
  final String guardianWhatsapp;
  final String position;
  final String currentTeam;
  final String reason;
  final String photo;
  final String Function(RegistrationStatus? status) statusLabel;
  final String Function(String positionKey) positionLabel;

  const RegistrationExportTexts({
    required this.order,
    required this.status,
    required this.name,
    required this.birthDate,
    required this.age,
    required this.whatsapp,
    required this.guardian,
    required this.guardianWhatsapp,
    required this.position,
    required this.currentTeam,
    required this.reason,
    required this.photo,
    required this.statusLabel,
    required this.positionLabel,
  });
}

/// "10/05/2012" do "2012-05-10" (inválida = como está).
String displayBirthDate(String value) {
  final date = parseBirthDate(value);
  if (date == null) return value;
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Linhas da lista (cabeçalho + uma por inscrição, na ordem de chegada):
/// a mesma tabela do CSV e do PDF.
List<List<String>> registrationRows(
  List<RegistrationEntry> entries,
  RegistrationEvent event,
  RegistrationExportTexts texts, {
  required DateTime now,
}) {
  final header = [
    texts.order,
    texts.status,
    texts.name,
    texts.birthDate,
    texts.age,
    texts.whatsapp,
    texts.guardian,
    texts.guardianWhatsapp,
    texts.position,
    texts.currentTeam,
    for (final q in event.questions) q.title,
    texts.reason,
    texts.photo,
  ];
  final sorted = byArrival(entries);
  return [
    header,
    for (var i = 0; i < sorted.length; i++)
      [
        '${i + 1}',
        texts.statusLabel(sorted[i].status),
        sorted[i].name,
        displayBirthDate(sorted[i].birthDate),
        sorted[i].ageAt(now)?.toString() ?? '',
        sorted[i].whatsapp,
        sorted[i].guardianName,
        sorted[i].guardianWhatsapp,
        sorted[i].position.isEmpty ? '' : texts.positionLabel(sorted[i].position),
        sorted[i].currentTeam,
        for (final q in event.questions) sorted[i].answers[q.id] ?? '',
        sorted[i].reason,
        sorted[i].imageUrl,
      ],
  ];
}

/// Célula do CSV: entre aspas quando tem separador, aspas ou quebra de linha.
/// Começando com = + - @ (fórmula na planilha), ganha um apóstrofo na frente.
String csvCell(String value, {String separator = ';'}) {
  var text = value;
  if (text.isNotEmpty && '=+-@'.contains(text[0])) text = "'$text";
  final quote = text.contains(separator) || text.contains('"') || text.contains('\n') || text.contains('\r');
  return quote ? '"${text.replaceAll('"', '""')}"' : text;
}

/// CSV com ";" (abre certo no Excel em português) e o BOM do UTF-8 (acentos).
String registrationsCsv(
  List<RegistrationEntry> entries,
  RegistrationEvent event,
  RegistrationExportTexts texts, {
  required DateTime now,
}) {
  final rows = registrationRows(entries, event, texts, now: now);
  final body = rows.map((row) => row.map(csvCell).join(';')).join('\r\n');
  return '\uFEFF$body\r\n';
}

/// Nome do arquivo exportado: "inscricoes_copa_acai_sub_14".
String registrationExportName(String title) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'é': 'e', 'ê': 'e', 'è': 'e', 'ë': 'e', 'í': 'i', 'ì': 'i',
    'î': 'i', 'ï': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c', 'ñ': 'n',
  };
  final plain = title.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  final slug = plain.replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return slug.isEmpty ? 'inscricoes' : 'inscricoes_$slug';
}
