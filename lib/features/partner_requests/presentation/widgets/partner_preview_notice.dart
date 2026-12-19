import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Modo parceiro do admin (parceiro simulado): a tela está na prévia. Sem o
/// [PartnerCubit] na árvore (testes de widget), falso.
bool isPartnerPreview(BuildContext context) {
  try {
    // `context.read` repassa o ProviderNotFoundException (o BlocProvider.of
    // troca por um FlutterError).
    return context.read<PartnerCubit>().state.preview;
  } on ProviderNotFoundException {
    return false;
  }
}

/// Na prévia do parceiro, avisa que nada é publicado e devolve `true` (quem
/// chama não grava). Fora dela, `false`.
bool blockPartnerPreview(BuildContext context) {
  if (!isPartnerPreview(context)) return false;
  showSnackBar(context: context, message: AppLocalizations.of(context).partnerPreviewReadOnly, isSuccess: false);
  return true;
}

/// Aviso fixo das telas na prévia do parceiro: "nada é publicado".
class PartnerPreviewNotice extends StatelessWidget {
  const PartnerPreviewNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSizes.s12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_outlined, size: AppSizes.s20, color: AppColors.textPrimary),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(l10n.partnerPreviewFormNotice, style: AppTypography.body().copyWith(fontSize: AppSizes.s12)),
          ),
        ],
      ),
    );
  }
}
