import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Formulário da publicidade e da notícia comum: chave do botão "Entrar em
/// contato" e, ligada, o número do WhatsApp e a mensagem com que a conversa
/// começa.
class AdContactField extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onEnabledChanged;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Mensagem que o cliente verá já escrita.
  final String message;
  final String? errorText;

  /// Texto embaixo da chave; nulo = o da publicidade.
  final String? hint;

  const AdContactField({
    super.key,
    required this.enabled,
    required this.onEnabledChanged,
    required this.controller,
    required this.onChanged,
    required this.message,
    this.errorText,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('news-ad-contact-switch'),
          borderRadius: BorderRadius.circular(AppSizes.s12),
          onTap: () => onEnabledChanged(!enabled),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.s6),
            child: Row(
              children: [
                Icon(
                  Icons.chat_rounded,
                  color: enabled ? AppColors.whatsapp : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.newsAdContactSwitch,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                      ),
                      const SizedBox(height: AppSizes.s2),
                      Text(hint ?? l10n.newsAdContactSwitchHint,
                          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                    ],
                  ),
                ),
                Switch(value: enabled, onChanged: onEnabledChanged, activeTrackColor: AppColors.primary),
              ],
            ),
          ),
        ),
        if (enabled) ...[
          const SizedBox(height: AppSizes.s10),
          TextField(
            key: const Key('news-ad-whatsapp'),
            controller: controller,
            onChanged: onChanged,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9()+\- ]')),
              LengthLimitingTextInputFormatter(20)
            ],
            autocorrect: false,
            style: AppTypography.body(),
            decoration: arenaInputDecoration(
              label: l10n.newsAdWhatsappLabel,
              icon: Icons.phone_rounded,
              errorText: errorText,
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          Container(
            padding: const EdgeInsets.all(AppSizes.s12),
            decoration: BoxDecoration(
              color: AppColors.whatsapp.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.s12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.newsAdWhatsappPreview, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                const SizedBox(height: AppSizes.s4),
                Text(
                  message,
                  key: const Key('news-ad-whatsapp-message'),
                  style: AppTypography.body().copyWith(fontSize: AppSizes.s14),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
