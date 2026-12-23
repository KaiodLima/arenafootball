import 'package:flutter/material.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/card_menu_button.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';

/// Item "Republicar" do menu do admin (feed e página do destaque).
CardMenuAction republishNewsMenuAction(
  BuildContext context,
  NewsDTO news,
  Future<bool> Function(String id) run,
) {
  return CardMenuAction(
    icon: Icons.upgrade_rounded,
    label: AppLocalizations.of(context).newsRepublish,
    onSelected: () => confirmRepublishNews(context, news, run),
  );
}

/// "Republicar": confirma e sobe o card ao topo do feed ([run] grava). Push
/// só da notícia visível (publicidade e oculta nunca mandam, como na criação).
Future<void> confirmRepublishNews(
  BuildContext context,
  NewsDTO news,
  Future<bool> Function(String id) run,
) async {
  final l10n = AppLocalizations.of(context);
  final pushes = !news.isAd && news.isVisible;
  final confirmed = await showArenaConfirm(
    context,
    title: l10n.newsRepublishTitle,
    message: pushes ? l10n.newsRepublishMessage : l10n.newsRepublishNoPushMessage,
    confirmLabel: l10n.newsRepublish,
    icon: Icons.upgrade_rounded,
  );
  if (!confirmed) return;
  final done = await run(news.id);
  if (done && context.mounted) showSnackBar(context: context, message: l10n.newsRepublished);
}
