import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:arena_soccer/features/home/presentation/bloc/home_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Barra de navegação inferior (Material 3) com as cinco abas da home; a
/// última, Perfil, mostra a foto da conta (atleta > conta) quando tem.
class HomeBottomBar extends StatelessWidget {
  final HomeTab selected;
  final ValueChanged<HomeTab> onSelected;

  /// Modo organizador: a aba de campeonatos vira "Meus campeonatos".
  final bool organizerMode;

  /// Foto no ícone da aba Perfil ('' = o ícone de pessoa).
  final String profilePhotoUrl;

  /// Alvo do tour da aba Perfil.
  final Key? profileKey;

  const HomeBottomBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.organizerMode = false,
    this.profilePhotoUrl = '',
    this.profileKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s20, offset: Offset(0, -AppSizes.s2))],
      ),
      child: NavigationBar(
        selectedIndex: HomeTab.values.indexOf(selected),
        onDestinationSelected: (index) => onSelected(HomeTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.homeTabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events_rounded),
            // Rótulo curto: com 5 abas, "Campeonatos" quebra em duas linhas.
            label: organizerMode ? l10n.homeTabMyChampionships : l10n.homeTabChampionshipsShort,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shield_outlined),
            selectedIcon: const Icon(Icons.shield_rounded),
            label: l10n.homeTabTeams,
          ),
          NavigationDestination(
            icon: const Icon(Icons.leaderboard_outlined),
            selectedIcon: const Icon(Icons.leaderboard_rounded),
            label: l10n.homeTabTables,
          ),
          NavigationDestination(
            icon: KeyedSubtree(key: profileKey, child: _ProfileIcon(photoUrl: profilePhotoUrl, selected: false)),
            selectedIcon: _ProfileIcon(photoUrl: profilePhotoUrl, selected: true),
            label: l10n.homeTabProfile,
          ),
        ],
      ),
    );
  }
}

/// Ícone da aba Perfil: a foto num círculo (anel verde quando selecionada) ou
/// o ícone de pessoa.
class _ProfileIcon extends StatelessWidget {
  final String photoUrl;
  final bool selected;

  const _ProfileIcon({required this.photoUrl, required this.selected});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(selected ? Icons.person_rounded : Icons.person_outline_rounded);
    if (photoUrl.trim().isEmpty) return fallback;
    return Container(
      key: const ValueKey('home-profile-photo'),
      width: AppSizes.s24 + AppSizes.s4,
      height: AppSizes.s24 + AppSizes.s4,
      padding: const EdgeInsets.all(AppSizes.s2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.primary : AppColors.greyLight,
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: photoUrl.trim(),
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => const ColoredBox(
            color: AppColors.primarySoft,
            child: Icon(Icons.person_rounded, size: AppSizes.s16, color: AppColors.primaryDark),
          ),
          placeholder: (_, __) => const ColoredBox(color: AppColors.primarySoft),
        ),
      ),
    );
  }
}
