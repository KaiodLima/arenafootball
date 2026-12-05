import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/blocking_progress.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';

/// Tempo mínimo do "Saindo da conta…" (não pisca na tela).
const Duration logoutMinProgress = Duration(milliseconds: 600);

/// "Sair da conta": confirmação → "Saindo da conta…" bloqueante enquanto
/// [signOut] roda → [onSignedOut] (vai para o login) → aviso "Você saiu da
/// conta". Cancelar não faz nada. Devolve se saiu.
Future<bool> runLogoutFlow(
  BuildContext context, {
  required Future<void> Function() signOut,
  required VoidCallback onSignedOut,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showArenaConfirm(
    context,
    title: l10n.logoutConfirmTitle,
    message: l10n.logoutConfirmMessage,
    confirmLabel: l10n.logoutConfirmAction,
    icon: Icons.logout_rounded,
    tone: ArenaAlertTone.danger,
  );
  if (!confirmed || !context.mounted) return false;

  // O messenger raiz (do MaterialApp) sobrevive à troca de rota.
  final messenger = ScaffoldMessenger.of(context);
  final close = showBlockingProgress(context, l10n.logoutProgress);
  await Future.wait([signOut(), Future<void>.delayed(logoutMinProgress)]);
  close();
  onSignedOut();
  // Aviso no padrão do app, pelo messenger raiz (já na tela de login).
  if (messenger.mounted) showSnackBarOn(messenger, message: l10n.logoutDone);
  return true;
}
