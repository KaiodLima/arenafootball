import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievements_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/achievement_labels.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_tab.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_gold_avatar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// XP das conquistas da conta (nulo = sem o cubit ou carregando).
int? accountXp(BuildContext context) {
  final cubit = maybeCubit<AchievementsCubit>(context);
  if (cubit == null || cubit.state.loading) return null;
  return cubit.state.board.xp;
}

/// Faixa da conta acima do perfil do atleta na aba Perfil: foto, nome, nível e
/// os atalhos da conta (carteirinha, conquistas e "Minha conta").
class ProfileAccountStrip extends StatelessWidget {
  final UserDTO user;

  const ProfileAccountStrip({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final xp = accountXp(context);
    final subtitle = xp != null
        ? '${fanLevelLabel(l10n, FanLevel.of(xp))} · ${l10n.achievementsXp(xp)}'
        : user.hasFavoriteTeam
            ? l10n.drawerFanOf(user.favoriteTeam)
            : '';
    return Material(
      key: const ValueKey('profile-account-strip'),
      color: AppColors.surface,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s16, AppSizes.s12, AppSizes.s12),
          child: Row(
            children: [
              ArenaGoldAvatar(image: user.photoUrl, radius: AppSizes.s20),
              const SizedBox(width: AppSizes.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s16),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                      ),
                  ],
                ),
              ),
              _StripAction(
                icon: Icons.badge_rounded,
                tooltip: l10n.fanCardMenu,
                color: AppColors.teamBlue,
                onTap: () => Navigator.pushNamed(context, AppRoutes.fanCardPage),
              ),
              _StripAction(
                icon: Icons.military_tech_rounded,
                tooltip: l10n.drawerAchievements,
                color: AppColors.medalGoldDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.achievementsPage),
              ),
              _StripAction(
                icon: Icons.manage_accounts_rounded,
                tooltip: l10n.profileTabAccount,
                color: AppColors.primaryDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _StripAction({required this.icon, required this.tooltip, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: color, size: AppSizes.s22),
    );
  }
}
