/// Utilitários de WhatsApp (números brasileiros gravados só com os dígitos).
library;

/// Só os dígitos do telefone (gravado assim; abre o `wa.me`).
String phoneDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

/// WhatsApp aceito: 10 a 13 dígitos (DDD + número, com ou sem o 55).
bool validWhatsapp(String value) {
  final digits = phoneDigits(value);
  return digits.length >= 10 && digits.length <= 13;
}

/// Número no formato internacional do `wa.me` (Brasil: até 11 dígitos = sem
/// o 55, ele entra na frente).
String _internationalDigits(String value) {
  final digits = phoneDigits(value);
  return digits.length <= 11 ? '55$digits' : digits;
}

/// Link do WhatsApp do número.
String whatsappLink(String value) => 'https://wa.me/${_internationalDigits(value)}';

/// Link da conversa com o número e a [message] já escrita.
String whatsappChatLink(String number, String message) {
  final base = whatsappLink(number);
  if (message.isEmpty) return base;
  return '$base?text=${Uri.encodeComponent(message)}';
}
