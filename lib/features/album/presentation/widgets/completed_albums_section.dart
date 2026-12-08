import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Álbuns completos" em "Minhas conquistas": um cartão por álbum que a conta
/// completou (mesmo de evento já encerrado); o toque abre o álbum.
class CompletedAlbumsSection extends StatelessWidget {
  final List<CompletedAlbumDTO> albums;
  final ValueChanged<CompletedAlbumDTO> onOpen;

  const CompletedAlbumsSection({super.key, required this.albums, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      key: const ValueKey('completed-albums'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSizes.s4, bottom: AppSizes.s8),
          child: Text(l10n.completedAlbumsTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
        ),
        for (final album in albums)
          ArenaCard(
            key: ValueKey('completed-album-${album.event.id}'),
            margin: const EdgeInsets.only(bottom: AppSizes.s10),
            onTap: () => onOpen(album),
            padding: const EdgeInsets.all(AppSizes.s12),
            child: Row(
              children: [
                Container(
                  width: AppSizes.s48,
                  height: AppSizes.s48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFE082), AppColors.gold, Color(0xFFB8860B)],
                    ),
                  ),
                  child: const Icon(Icons.collections_bookmark_rounded, color: AppColors.primaryDark),
                ),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        album.event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                      ),
                      Text(
                        [
                          l10n.completedAlbumStickers(album.stickers),
                          if (album.completedAt != null)
                            l10n.completedAlbumOn(DateFormat('dd/MM/yyyy', locale).format(album.completedAt!)),
                        ].join(' · '),
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s2),
                  decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppSizes.s10)),
                  child: Text(
                    l10n.completedAlbumBadge,
                    style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              ],
            ),
          ),
      ],
    );
  }
}
