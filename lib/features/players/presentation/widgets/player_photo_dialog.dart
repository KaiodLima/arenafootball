import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Troca da foto do atleta numa folha simples: a foto no centro ("Foto atual"
/// ou "Nova foto"), as opções Câmera / Galeria lado a lado e um único
/// "Salvar foto", travado até escolher. Devolve o arquivo escolhido ao salvar
/// (nulo ao fechar no ✕ ou arrastando).
abstract final class PlayerPhotoDialog {
  /// Só nos testes: troca o seletor de imagens do aparelho.
  @visibleForTesting
  static Future<File?> Function(ImageSource source)? debugPick;

  static Future<File?> show(BuildContext context, {PlayerDTO? player}) {
    return showModalBottomSheet<File>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.s24))),
      builder: (_) => _PhotoSheet(player: player ?? const PlayerDTO(name: '', team: '')),
    );
  }
}

class _PhotoSheet extends StatefulWidget {
  final PlayerDTO player;

  const _PhotoSheet({required this.player});

  @override
  State<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends State<_PhotoSheet> {
  File? _file;

  Future<void> _pick(ImageSource source) async {
    final File? file;
    final override = PlayerPhotoDialog.debugPick;
    if (override != null) {
      file = await override(source);
    } else {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1920);
      file = picked == null ? null : File(picked.path);
    }
    if (file == null || !mounted) return;
    setState(() => _file = file);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = _file != null;
    final divider =
        Divider(height: AppSizes.s1, thickness: AppSizes.s1, color: AppColors.greyLight.withValues(alpha: 0.6));

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s10, AppSizes.s16, AppSizes.s20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Alça.
              Center(
                child: Container(
                  width: AppSizes.s40,
                  height: AppSizes.s4,
                  margin: const EdgeInsets.only(bottom: AppSizes.s12),
                  decoration:
                      BoxDecoration(color: AppColors.greyLight, borderRadius: BorderRadius.circular(AppSizes.s2)),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.playersPhotoHeader,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                  ),
                ],
              ),
              divider,
              const SizedBox(height: AppSizes.s24),
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(AppSizes.s4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: picked ? AppColors.primary : AppColors.greyLight, width: 3),
                  ),
                  child: PlayerAvatar(player: widget.player, photoFile: _file, size: 132),
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              Center(child: _StatusTag(picked: picked)),
              if (widget.player.name.isNotEmpty) ...[
                const SizedBox(height: AppSizes.s6),
                Text(
                  widget.player.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle(),
                ),
              ],
              const SizedBox(height: AppSizes.s24),
              Row(
                children: [
                  Expanded(
                    child: _SourceOption(
                      key: const ValueKey('player-photo-camera'),
                      icon: Icons.photo_camera_outlined,
                      label: l10n.playersPhotoCamera,
                      onTap: () => _pick(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: _SourceOption(
                      key: const ValueKey('player-photo-gallery'),
                      icon: Icons.photo_library_outlined,
                      label: l10n.commonGallery,
                      onTap: () => _pick(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s20),
              // O ArenaButton desabilitado tem a mesma cor: apagado até escolher.
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: picked ? 1 : 0.4,
                child: ArenaButton.primary(
                  key: const ValueKey('player-photo-save'),
                  title: l10n.playersPhotoSaveCta,
                  function: picked ? () => Navigator.pop(context, _file) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Foto atual" (cinza) ou "Nova foto" (verde, com o ✓).
class _StatusTag extends StatelessWidget {
  final bool picked;

  const _StatusTag({required this.picked});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = picked ? AppColors.primaryDark : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: picked ? AppColors.primarySoft : AppColors.greyLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (picked) ...[
            Icon(Icons.check_rounded, size: AppSizes.s16, color: color),
            const SizedBox(width: AppSizes.s4),
          ],
          Text(
            picked ? l10n.playersPhotoNew : l10n.playersPhotoCurrent,
            style: AppTypography.label(color: color),
          ),
        ],
      ),
    );
  }
}

/// Cartão claro com o ícone em cima e o texto embaixo (Câmera / Galeria).
class _SourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceOption({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppSizes.s14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.s14, horizontal: AppSizes.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.primaryDark, size: AppSizes.s28),
              const SizedBox(height: AppSizes.s6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
