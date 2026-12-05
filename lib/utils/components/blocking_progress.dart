import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Diálogo de progresso que bloqueia a tela (sem voltar nem fechar pelo
/// fundo) com o spinner e [message]. Devolve a função que o fecha.
VoidCallback showBlockingProgress(BuildContext context, String message) {
  final navigator = Navigator.of(context, rootNavigator: true);
  var open = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.cardRadius)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24, vertical: AppSizes.s24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: AppSizes.s28,
                height: AppSizes.s28,
                child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
              ),
              const SizedBox(width: AppSizes.s16),
              Flexible(
                child: Text(
                  message,
                  style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return () {
    if (!open) return;
    open = false;
    navigator.pop();
  };
}
