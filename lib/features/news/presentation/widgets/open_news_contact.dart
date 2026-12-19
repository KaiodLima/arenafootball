import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/news_contact.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';

/// "Entrar em contato" da notícia/publicidade [news]: abre a conversa no
/// WhatsApp de quem publicou com a mensagem padrão (cita o anúncio ou a
/// publicação). Sem conseguir abrir, avisa.
Future<void> openNewsContact(BuildContext context, NewsDTO news) async {
  final l10n = AppLocalizations.of(context);
  final uri = Uri.tryParse(newsContactLink(l10n, news));
  var opened = false;
  if (uri != null && uri.hasScheme) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLogger.e('WhatsApp da notícia ${news.id}', name: 'NewsContact', error: e);
    }
  }
  if (!opened && context.mounted) {
    showSnackBar(context: context, message: l10n.newsAdWhatsappOpenError, isSuccess: false);
  }
}
