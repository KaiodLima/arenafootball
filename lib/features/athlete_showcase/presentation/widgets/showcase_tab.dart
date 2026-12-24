import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/core/utils/social_link.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/photo_gallery_page.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Abre o link da vitrine fora do app (o app da rede, se instalado).
void openShowcaseLink(String link) {
  final uri = Uri.tryParse(link.trim());
  if (uri != null) EventLinkOpener.open(uri);
}

/// Título de seção das abas do perfil, em versalete.
class ProfileSectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const ProfileSectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s20, AppSizes.s20, AppSizes.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppTypography.label(color: AppColors.textSecondary)
                  .copyWith(fontSize: AppSizes.s12, letterSpacing: 1),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Aba "Vitrine" do perfil: sobre (bio e redes), vídeos de destaque e galeria.
class ShowcaseTabContent extends StatelessWidget {
  final ShowcaseDTO? showcase;
  final bool loaded;

  /// O atleta tem conta vinculada (sem conta não há vitrine).
  final bool hasAccount;

  /// Quem vê é o dono (chamada "Monte sua vitrine") .
  final bool owner;
  final String playerName;
  final VoidCallback? onEdit;

  const ShowcaseTabContent({
    super.key,
    required this.showcase,
    required this.loaded,
    required this.hasAccount,
    required this.owner,
    required this.playerName,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!hasAccount) {
      return _Notice(icon: Icons.link_off_rounded, text: l10n.athleteShowcaseNoAccount);
    }
    if (!loaded) {
      return const Padding(
        padding: EdgeInsets.all(AppSizes.s32),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final data = showcase;
    if (data == null || !data.hasProfileContent) {
      if (owner) return _BuildCallout(onEdit: onEdit);
      final first = playerName.trim().split(RegExp(r'\s+')).first;
      return _Notice(icon: Icons.auto_awesome_outlined, text: l10n.athleteShowcaseEmpty(first));
    }
    final links = [
      for (final network in ShowcaseNetwork.values)
        if ((data.links[network] ?? '').isNotEmpty) (network, data.links[network]!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.bio.trim().isNotEmpty || links.isNotEmpty) ...[
          ProfileSectionLabel(l10n.showcaseAbout),
          ArenaCard(
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
            padding: const EdgeInsets.all(AppSizes.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.bio.trim().isNotEmpty)
                  Text(data.bio.trim(), style: AppTypography.body().copyWith(fontSize: AppSizes.s14, height: 1.4)),
                if (data.bio.trim().isNotEmpty && links.isNotEmpty) const SizedBox(height: AppSizes.s12),
                if (links.isNotEmpty)
                  Wrap(
                    spacing: AppSizes.s8,
                    runSpacing: AppSizes.s8,
                    children: [for (final (network, link) in links) _NetworkChip(network: network, link: link)],
                  ),
              ],
            ),
          ),
        ],
        if (data.videos.isNotEmpty) ...[
          ProfileSectionLabel(l10n.showcaseVideos),
          for (final video in data.videos) _VideoTile(video: video),
        ],
        if (data.photos.isNotEmpty) ...[
          ProfileSectionLabel(l10n.showcaseGallery),
          _Gallery(photos: data.photos),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s32, AppSizes.s40, AppSizes.s32, AppSizes.s16),
      child: Column(
        children: [
          Icon(icon, size: AppSizes.s40, color: AppColors.textSecondary),
          const SizedBox(height: AppSizes.s12),
          Text(text, textAlign: TextAlign.center, style: AppTypography.subtitle()),
        ],
      ),
    );
  }
}

/// Vitrine vazia vista pelo dono.
class _BuildCallout extends StatelessWidget {
  final VoidCallback? onEdit;

  const _BuildCallout({this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ArenaCard(
      margin: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s20, AppSizes.s16, 0),
      padding: const EdgeInsets.all(AppSizes.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: AppSizes.s56,
            height: AppSizes.s56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primaryDark, size: AppSizes.s28),
          ),
          const SizedBox(height: AppSizes.s12),
          Text(
            l10n.athleteShowcaseEmptyOwnerTitle,
            textAlign: TextAlign.center,
            style: AppTypography.title().copyWith(fontSize: AppSizes.s18),
          ),
          const SizedBox(height: AppSizes.s6),
          Text(
            l10n.athleteShowcaseEmptyOwnerBody,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14),
          ),
          if (onEdit != null) ...[
            const SizedBox(height: AppSizes.s16),
            ArenaButton.primary(
              key: const ValueKey('showcase-build'),
              title: l10n.athleteEditShowcase,
              function: onEdit,
            ),
          ],
        ],
      ),
    );
  }
}

String showcaseNetworkName(ShowcaseNetwork network) => switch (network) {
      ShowcaseNetwork.instagram => 'Instagram',
      ShowcaseNetwork.tiktok => 'TikTok',
      ShowcaseNetwork.youtube => 'YouTube',
    };

IconData showcaseNetworkIcon(ShowcaseNetwork network) => switch (network) {
      ShowcaseNetwork.instagram => Icons.camera_alt_rounded,
      ShowcaseNetwork.tiktok => Icons.music_note_rounded,
      ShowcaseNetwork.youtube => Icons.smart_display_rounded,
    };

Color showcaseNetworkColor(ShowcaseNetwork network) => switch (network) {
      ShowcaseNetwork.instagram => socialNetworkColor(SocialNetwork.instagram),
      ShowcaseNetwork.tiktok => socialNetworkColor(SocialNetwork.tiktok),
      ShowcaseNetwork.youtube => socialNetworkColor(SocialNetwork.youtube),
    };

class _NetworkChip extends StatelessWidget {
  final ShowcaseNetwork network;
  final String link;

  const _NetworkChip({required this.network, required this.link});

  @override
  Widget build(BuildContext context) {
    final color = showcaseNetworkColor(network);
    return Material(
      color: color.withValues(alpha: 0.1),
      shape: const StadiumBorder(),
      child: InkWell(
        key: ValueKey('showcase-link-${network.key}'),
        customBorder: const StadiumBorder(),
        onTap: () => openShowcaseLink(link),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(showcaseNetworkIcon(network), size: AppSizes.s16, color: color),
              const SizedBox(width: AppSizes.s6),
              Text(
                showcaseNetworkName(network),
                style: AppTypography.label(color: color).copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  final ShowcaseVideo video;

  const _VideoTile({required this.video});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final network = SocialLink.of(video.url) ?? SocialNetwork.other;
    final name = socialNetworkName(network);
    final color = socialNetworkColor(network);
    final title = video.title.trim().isNotEmpty
        ? video.title.trim()
        : (name.isEmpty ? l10n.eventPollOpenLink : l10n.eventPollWatchOn(name));
    return ArenaCard(
      margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
      padding: EdgeInsets.zero,
      onTap: () => openShowcaseLink(video.url),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s12),
        child: Row(
          children: [
            Container(
              width: AppSizes.s48,
              height: AppSizes.s48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, Color.lerp(color, AppColors.black, 0.35) ?? color]),
                borderRadius: BorderRadius.circular(AppSizes.s12),
              ),
              child: const Icon(Icons.play_arrow_rounded, color: AppColors.white, size: AppSizes.s30),
            ),
            const SizedBox(width: AppSizes.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
                  ),
                  if (name.isNotEmpty) Text(name, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ],
              ),
            ),
            const Icon(Icons.open_in_new_rounded, size: AppSizes.s18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  final List<ShowcasePhoto> photos;

  const _Gallery({required this.photos});

  @override
  Widget build(BuildContext context) {
    final urls = [for (final p in photos) p.url];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: AppSizes.s6,
          crossAxisSpacing: AppSizes.s6,
        ),
        itemCount: photos.length,
        itemBuilder: (context, index) {
          final photo = photos[index];
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.s12),
            child: GestureDetector(
              key: ValueKey('showcase-photo-${photo.id}'),
              onTap: () => PhotoGalleryPage.open(context, images: urls, initialIndex: index),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: photo.url,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const ColoredBox(color: AppColors.primarySoft),
                    errorWidget: (_, __, ___) => const ColoredBox(
                      color: AppColors.primarySoft,
                      child: Icon(Icons.broken_image_outlined, color: AppColors.textSecondary),
                    ),
                  ),
                  if (photo.caption.isNotEmpty)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s12, AppSizes.s6, AppSizes.s4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.black.withValues(alpha: 0), AppColors.black.withValues(alpha: 0.7)],
                          ),
                        ),
                        child: Text(
                          photo.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
