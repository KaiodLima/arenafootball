import 'package:flutter/material.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Faixa verde do WhatsApp no rodapé dos cards do feed (publicidade e notícia
/// comum): "Entrar em contato". O toque é só dela (não abre o card).
class ContactStrip extends StatelessWidget {
  final VoidCallback onTap;

  /// Chave do toque (testes): uma por tipo de card.
  final Key tapKey;

  const ContactStrip({super.key, required this.onTap, this.tapKey = const Key('news-contact-strip')});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.whatsapp,
      child: InkWell(
        key: tapKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chat_rounded, color: AppColors.white, size: AppSizes.s20),
              const SizedBox(width: AppSizes.s8),
              Flexible(
                child: Text(
                  l10n.newsAdContactButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
