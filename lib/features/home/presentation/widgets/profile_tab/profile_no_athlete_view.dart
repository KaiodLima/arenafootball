import 'package:flutter/material.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/achievement_labels.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_account_strip.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_tab.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/showcase_teaser.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_config_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_card.dart';
import 'package:arena_soccer/utils/components/arena_gold_avatar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Aba Perfil da conta logada sem atleta: a conta, o convite "Sou jogador"
/// (com a situação do pedido) e os atalhos.
class ProfileNoAthleteView extends StatelessWidget {
  final UserDTO user;
  final PlayerRequestDTO? request;

  const ProfileNoAthleteView({super.key, required this.user, this.request});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final referrals = maybeCubit<ReferralConfigCubit>(context)?.state.enabled ?? false;
    void open(String route) => Navigator.pushNamed(context, route);

    return ListView(
      key: const ValueKey('profile-no-athlete'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s28, AppSizes.s16, AppSizes.s32),
      children: [
        _AccountCard(user: user, onTap: () => open(AppRoutes.profilePage)),
        const SizedBox(height: AppSizes.s16),
        _ShowcaseInvite(request: request, onOpen: () => open(AppRoutes.playerRequestPage)),
        const SizedBox(height: AppSizes.s20),
        _SectionLabel(l10n.profileTabShortcuts),
        _ShortcutGrid(
          items: [
            (Icons.badge_rounded, l10n.fanCardMenu, AppColors.teamBlue, AppRoutes.fanCardPage),
            (Icons.military_tech_rounded, l10n.drawerAchievements, AppColors.medalGoldDark, AppRoutes.achievementsPage),
            (
              Icons.scoreboard_rounded,
              l10n.drawerPredictions,
              AppColors.primaryStrong,
              AppRoutes.predictionRankingPage
            ),
            if (referrals) (Icons.group_add_rounded, l10n.referralTitle, AppColors.teamPurple, AppRoutes.referralPage),
            (Icons.manage_accounts_rounded, l10n.profileTabAccount, AppColors.primaryDark, AppRoutes.profilePage),
            (Icons.settings_rounded, l10n.settingsTitle, AppColors.grey, AppRoutes.settingsPage),
          ],
          onOpen: open,
        ),
      ],
    );
  }
}

/// Aba Perfil do convidado: a prévia da vitrine e "Entrar".
class ProfileGuestView extends StatelessWidget {
  const ProfileGuestView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      key: const ValueKey('profile-guest'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s28, AppSizes.s16, AppSizes.s32),
      children: [
        ArenaCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ShowcaseTeaser(),
              const SizedBox(height: AppSizes.s16),
              Text(l10n.profileTabGuestTitle, style: AppTypography.title()),
              const SizedBox(height: AppSizes.s6),
              Text(l10n.profileTabGuestBody, style: AppTypography.subtitle()),
              const SizedBox(height: AppSizes.s16),
              ArenaButton.primary(
                key: const ValueKey('profile-guest-login'),
                title: l10n.profileTabGuestCta,
                function: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.loginPage, (_) => false),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cartão verde da conta: foto, nome, time do coração e o nível das conquistas.
class _AccountCard extends StatelessWidget {
  final UserDTO user;
  final VoidCallback onTap;

  const _AccountCard({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final xp = accountXp(context);
    final level = xp == null ? null : FanLevel.of(xp);
    final radius = BorderRadius.circular(AppSizes.s20);
    return Material(
      key: const ValueKey('profile-account-card'),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryStrong, AppColors.primaryDark],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ArenaGoldAvatar(image: user.photoUrl),
                    const SizedBox(width: AppSizes.s14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(color: AppColors.white),
                          ),
                          if (user.hasFavoriteTeam) ...[
                            const SizedBox(height: AppSizes.s2),
                            Text(
                              l10n.drawerFanOf(user.favoriteTeam),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.subtitle(color: AppColors.whiteSoft),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.whiteSoft),
                  ],
                ),
                if (xp != null && level != null) ...[
                  const SizedBox(height: AppSizes.s14),
                  Row(
                    children: [
                      const Icon(Icons.military_tech_rounded, color: AppColors.gold, size: AppSizes.s20),
                      const SizedBox(width: AppSizes.s6),
                      Expanded(
                        child: Text(
                          '${fanLevelLabel(l10n, level)} · ${l10n.achievementsXp(xp)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: AppColors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.s4),
                    child: LinearProgressIndicator(
                      value: level.progressOf(xp),
                      minHeight: AppSizes.s6,
                      color: AppColors.gold,
                      backgroundColor: AppColors.white.withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Convite para virar atleta: prévia da vitrine, o texto e o botão pela
/// situação do pedido "Sou jogador" (sem, pendente ou rejeitado).
class _ShowcaseInvite extends StatelessWidget {
  final PlayerRequestDTO? request;
  final VoidCallback onOpen;

  const _ShowcaseInvite({required this.request, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = request?.status == PlayerRequestStatus.pending;
    final rejected = request?.status == PlayerRequestStatus.rejected;
    return ArenaCard(
      key: const ValueKey('profile-showcase-invite'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ShowcaseTeaser(),
          const SizedBox(height: AppSizes.s16),
          Text(l10n.profileTabShowcaseTitle, style: AppTypography.title()),
          const SizedBox(height: AppSizes.s6),
          Text(l10n.profileTabShowcaseBody, style: AppTypography.subtitle()),
          if (pending || rejected) ...[
            const SizedBox(height: AppSizes.s12),
            _RequestStatus(
              pending: pending,
              team: request!.team,
              reason: rejected ? request!.reason : '',
            ),
          ],
          const SizedBox(height: AppSizes.s16),
          if (pending)
            ArenaButton.outlined(
              key: const ValueKey('profile-player-request'),
              title: l10n.profileTabRequestView,
              function: onOpen,
            )
          else
            ArenaButton.primary(
              key: const ValueKey('profile-player-request'),
              title: rejected ? l10n.profileTabRequestAgain : l10n.profileTabShowcaseCta,
              function: onOpen,
            ),
        ],
      ),
    );
  }
}

class _RequestStatus extends StatelessWidget {
  final bool pending;
  final String team;
  final String reason;

  const _RequestStatus({required this.pending, required this.team, required this.reason});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = pending ? AppColors.warning : AppColors.danger;
    final title = pending ? l10n.profileTabRequestPending : l10n.profileTabRequestRejected;
    final detail = pending ? team.trim() : reason.trim();
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.s12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(pending ? Icons.hourglass_top_rounded : Icons.info_outline_rounded, color: color, size: AppSizes.s20),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
                if (detail.isNotEmpty) Text(detail, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s4, 0, AppSizes.s4, AppSizes.s10),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: AppColors.textSecondary).copyWith(letterSpacing: 1),
      ),
    );
  }
}

/// Atalhos em lista num cartão: ícone colorido, título e a seta.
class _ShortcutGrid extends StatelessWidget {
  final List<(IconData, String, Color, String)> items;
  final ValueChanged<String> onOpen;

  const _ShortcutGrid({required this.items, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, (icon, title, color, route)) in items.indexed) ...[
            if (index > 0) const Divider(height: 1, indent: AppSizes.s64),
            ListTile(
              key: ValueKey('profile-shortcut-$route'),
              onTap: () => onOpen(route),
              leading: Container(
                width: AppSizes.s36,
                height: AppSizes.s36,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: AppSizes.s20),
              ),
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(color: AppColors.textPrimary),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
