import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/widgets/showcase_labels.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/player_navigation.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_card.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/photo_gallery_page.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

/// Topo do perfil do atleta: capa (da vitrine ou nas cores do time), a foto
/// grande, nome, time, os dados de jogador em fichas, os números rápidos e
/// "Editar vitrine" para o dono e o admin.
class AthleteProfileHeader extends StatelessWidget {
  final PlayerDTO player;
  final TeamDTO? team;
  final ShowcaseDTO? showcase;

  /// Títulos de campeão (automáticos + declarados de campeão).
  final int titles;
  final bool saving;

  /// O próprio atleta: selo de câmera na foto e "Trocar minha foto".
  final VoidCallback? onChangeOwnPhoto;

  /// Dono da conta ou admin: "Editar vitrine".
  final VoidCallback? onEditShowcase;
  final Key? editKey;

  /// Ações sobre a capa, no canto direito (perfil embutido na aba Perfil,
  /// que não tem AppBar própria): compartilhar, vincular...
  final List<AthleteHeaderAction> actions;

  const AthleteProfileHeader({
    super.key,
    required this.player,
    this.team,
    this.showcase,
    this.titles = 0,
    this.saving = false,
    this.onChangeOwnPhoto,
    this.onEditShowcase,
    this.editKey,
    this.actions = const [],
  });

  static const double _coverHeight = 150;
  static const double _avatar = 108;

  /// Fundo do cabeçalho: a cor do time escurecida (sem cor, o verde da marca).
  static Color baseColor(TeamDTO? team) {
    final color = team == null ? null : TeamColor.fromHex(team.primaryColor)?.color;
    if (color == null) return AppColors.primaryDark;
    return Color.lerp(color, AppColors.black, 0.45) ?? AppColors.primaryDark;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    final base = baseColor(team);
    final cover = showcase?.coverUrl ?? '';
    final position = PlayerPosition.fromKey(player.position);
    final chips = <(IconData, String)>[
      if (position != null) (Icons.sports_rounded, playerPositionLabel(l10n, position)),
      if ((showcase?.height ?? 0) > 0)
        (Icons.height_rounded, heightLabel(l10n, showcase!.height, portuguese: portuguese)),
      if (showcase?.foot != null) (Icons.directions_run_rounded, footLabel(l10n, showcase!.foot!)),
      if ((showcase?.city ?? '').trim().isNotEmpty) (Icons.place_outlined, showcase!.city.trim()),
    ];

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppSizes.s24)),
      child: ColoredBox(
        color: base,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _coverHeight,
              child: _Cover(url: cover, base: base, team: team),
            ),
            if (actions.isNotEmpty)
              Positioned(
                top: AppSizes.s12,
                right: AppSizes.s12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final action in actions)
                      Padding(padding: const EdgeInsets.only(left: AppSizes.s8), child: action),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.s16, _coverHeight - _avatar / 2 - AppSizes.s12, AppSizes.s16, AppSizes.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _Avatar(player: player, saving: saving, onChangeOwnPhoto: onChangeOwnPhoto)),
                  const SizedBox(height: AppSizes.s10),
                  Text(
                    player.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.display(color: AppColors.white).copyWith(fontSize: AppSizes.s24),
                  ),
                  if (player.team.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.s8),
                    Center(child: _TeamPill(player: player, team: team)),
                  ],
                  if (chips.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.s10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSizes.s6,
                      runSpacing: AppSizes.s6,
                      children: [for (final (icon, text) in chips) _InfoChip(icon: icon, text: text)],
                    ),
                  ],
                  const SizedBox(height: AppSizes.s14),
                  _QuickStats(
                    items: [
                      (player.goals, l10n.athleteQuickGoals),
                      (player.assists, l10n.athleteQuickAssists),
                      (titles, l10n.athleteQuickTitles),
                    ],
                  ),
                  if (onEditShowcase != null || onChangeOwnPhoto != null) ...[
                    const SizedBox(height: AppSizes.s12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSizes.s8,
                      runSpacing: AppSizes.s4,
                      children: [
                        if (onEditShowcase != null)
                          FilledButton.icon(
                            key: editKey,
                            onPressed: onEditShowcase,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: base,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.auto_awesome_rounded, size: AppSizes.s18),
                            label: Text(l10n.athleteEditShowcase),
                          ),
                        if (onChangeOwnPhoto != null)
                          TextButton.icon(
                            onPressed: saving ? null : onChangeOwnPhoto,
                            icon: const Icon(Icons.photo_camera_outlined, size: AppSizes.s18),
                            label: Text(l10n.playerChangeOwnPhoto),
                            style: TextButton.styleFrom(foregroundColor: AppColors.white),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Capa: a foto da vitrine ou o degradê nas cores do time com o escudo
/// apagado; embaixo, some no fundo do cabeçalho.
class _Cover extends StatelessWidget {
  final String url;
  final Color base;
  final TeamDTO? team;

  const _Cover({required this.url, required this.base, this.team});

  @override
  Widget build(BuildContext context) {
    final accent = team == null ? null : TeamColor.fromHex(team!.primaryColor)?.color;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent ?? AppColors.primaryMedium, base],
        ),
      ),
      child: (team?.imageUrl ?? '').isEmpty
          ? null
          : Align(
              alignment: const Alignment(1.1, -0.2),
              child: Opacity(opacity: 0.18, child: TeamCrest(imageUrl: team!.imageUrl, size: 150)),
            ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url.isEmpty)
          fallback
        else
          GestureDetector(
            onTap: () => PhotoGalleryPage.open(context, images: [url]),
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, __) => fallback,
              errorWidget: (_, __, ___) => fallback,
            ),
          ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.55, 1],
                colors: [AppColors.black.withValues(alpha: 0.15), base.withValues(alpha: 0.2), base],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final PlayerDTO player;
  final bool saving;
  final VoidCallback? onChangeOwnPhoto;

  const _Avatar({required this.player, required this.saving, this.onChangeOwnPhoto});

  @override
  Widget build(BuildContext context) {
    const size = AthleteProfileHeader._avatar;
    return GestureDetector(
      onTap: player.imageUrl.isEmpty ? null : () => PhotoGalleryPage.open(context, images: [player.imageUrl]),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s4),
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.25), blurRadius: AppSizes.s12)],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PlayerAvatar(player: player, size: size),
            if (onChangeOwnPhoto != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(side: BorderSide(color: AppColors.white, width: 2)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: saving ? null : onChangeOwnPhoto,
                    child: const Padding(
                      padding: EdgeInsets.all(AppSizes.s8),
                      child: Icon(Icons.photo_camera_rounded, size: AppSizes.s18, color: AppColors.white),
                    ),
                  ),
                ),
              ),
            if (saving)
              const SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
              ),
          ],
        ),
      ),
    );
  }
}

class _TeamPill extends StatelessWidget {
  final PlayerDTO player;
  final TeamDTO? team;

  const _TeamPill({required this.player, this.team});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteMuted,
      borderRadius: BorderRadius.circular(AppSizes.s20),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.s20),
        onTap: team == null ? null : () => openTeamRoster(context, {'team': team}),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s6, AppSizes.s4, AppSizes.s8, AppSizes.s4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TeamCrest(imageUrl: team?.imageUrl, size: AppSizes.s24),
              const SizedBox(width: AppSizes.s6),
              Flexible(
                child: Text(
                  player.team,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s14),
                ),
              ),
              if (team != null) const Icon(Icons.chevron_right_rounded, size: AppSizes.s18, color: AppColors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.s20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.s14, color: AppColors.white),
          const SizedBox(width: AppSizes.s4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gols · Assistências · Títulos, em números grandes.
class _QuickStats extends StatelessWidget {
  final List<(int, String)> items;

  const _QuickStats({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppSizes.s16),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Container(width: 1, height: AppSizes.s32, color: AppColors.white.withValues(alpha: 0.2)),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${items[i].$1}',
                    style: AppTypography.display(color: AppColors.white).copyWith(fontSize: AppSizes.s22),
                  ),
                  Text(
                    items[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.white.withValues(alpha: 0.8))
                        .copyWith(fontSize: AppSizes.s12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Botão redondo translúcido sobre a capa (o mesmo do cabeçalho da home).
class AthleteHeaderAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const AthleteHeaderAction({super.key, required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.black.withValues(alpha: 0.28),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: AppSizes.s40,
            height: AppSizes.s40,
            child: Icon(icon, color: AppColors.white, size: AppSizes.s20),
          ),
        ),
      ),
    );
  }
}
