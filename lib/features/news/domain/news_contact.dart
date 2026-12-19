import 'package:arena_soccer/core/utils/whatsapp.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

/// Mensagem que já vem escrita na conversa do botão "Entrar em contato" da
/// publicidade: cita o anúncio (pelo [title]) e o app.
String adWhatsappMessage(AppLocalizations l10n, String title) {
  final clean = title.trim();
  return clean.isEmpty ? l10n.newsAdWhatsappMessageNoTitle : l10n.newsAdWhatsappMessage(clean);
}

/// Mensagem do botão "Entrar em contato" da notícia comum: cita a
/// publicação (pelo [title]) e o app.
String newsWhatsappMessage(AppLocalizations l10n, String title) {
  final clean = title.trim();
  return clean.isEmpty ? l10n.newsWhatsappMessageNoTitle : l10n.newsWhatsappMessage(clean);
}

/// Mensagem pelo tipo: publicidade cita o anúncio; notícia, a publicação.
String contactMessage(AppLocalizations l10n, {required bool isAd, required String title}) =>
    isAd ? adWhatsappMessage(l10n, title) : newsWhatsappMessage(l10n, title);

/// Link do WhatsApp da notícia/publicidade [news] com a mensagem padrão;
/// vazio = sem botão (sem número ou card especial).
String newsContactLink(AppLocalizations l10n, NewsDTO news) {
  if (!news.hasContact) return '';
  return whatsappChatLink(news.whatsapp, contactMessage(l10n, isAd: news.isAd, title: news.title));
}
