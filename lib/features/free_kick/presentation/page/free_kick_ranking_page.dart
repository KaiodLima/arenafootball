import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_ranking_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Argumentos da tela do ranking: a conta e a região escolhida no app.
class FreeKickRankingArgs {
  final String uid;
  final String regionId;
  final String regionName;

  const FreeKickRankingArgs({required this.uid, this.regionId = '', this.regionName = ''});
}

/// Ranking do Desafio de Falta: Semana (zera segunda 0h de Brasília) e Geral,
/// do app inteiro ou da região escolhida.
class FreeKickRankingPage extends StatefulWidget {
  final FreeKickRankingArgs args;

  const FreeKickRankingPage({super.key, required this.args});

  @override
  State<FreeKickRankingPage> createState() => _FreeKickRankingPageState();
}

class _FreeKickRankingPageState extends State<FreeKickRankingPage> {
  late final FreeKickRankingCubit _cubit = context.read<FreeKickRankingCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.load(uid: widget.args.uid, regionId: widget.args.regionId, regionName: widget.args.regionName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FreeKickRankingCubit, FreeKickRankingState>(
      builder: (context, state) {
        final hasMine = !state.guest;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.freeKickRankingTitle),
            actions: [
              if (state.canFilterRegion)
                Padding(
                  padding: const EdgeInsets.only(right: AppSizes.s12),
                  child: _RegionPill(
                    label: state.onlyRegion ? state.regionName : l10n.freeKickRankingAllApp,
                    onlyRegion: state.onlyRegion,
                    onTap: _cubit.toggleRegion,
                  ),
                ),
            ],
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, AppSizes.s6),
                    child: _ScopeToggle(scope: state.scope, onChanged: _cubit.selectScope),
                  ),
                  if (state.scope == FreeKickRankingScope.week)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                      child: Text(
                        _resets(l10n, FreeKickWeek.leftOf(_cubit.now)),
                        key: const ValueKey('free-kick-ranking-resets'),
                        textAlign: TextAlign.center,
                        style: AppTypography.subtitle(),
                      ),
                    ),
                  Expanded(child: _body(context, state)),
                ],
              ),
              if (hasMine && !state.loading && !state.failed)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _MyPositionCard(state: state),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _resets(AppLocalizations l10n, Duration left) {
    if (left.inDays >= 1) return l10n.freeKickRankingResetsDays(left.inDays, left.inHours % 24);
    return l10n.freeKickRankingResetsHours(left.inHours, left.inMinutes % 60);
  }

  Widget _body(BuildContext context, FreeKickRankingState state) {
    final l10n = AppLocalizations.of(context);
    if (state.loading && state.board.top.isEmpty) return const Center(child: CircularProgressIndicator());
    final top = state.board.top;
    final positions = freeKickRankingPositions(top);
    // Espaço do cartão "Sua posição" no fim da lista.
    final bottom = safeBottom(context, state.guest ? AppSizes.s16 : AppSizes.s120);
    return ArenaRefresh(
      onRefresh: _cubit.refresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, bottom),
        children: [
          if (state.guest) ...[
            _Notice(
              key: const ValueKey('free-kick-ranking-guest'),
              icon: Icons.login_rounded,
              text: l10n.freeKickRankingGuest,
            ),
            const SizedBox(height: AppSizes.s12),
          ],
          if (state.failed)
            _Notice(icon: Icons.wifi_off_rounded, text: l10n.freeKickRankingError)
          else if (top.isEmpty)
            _Notice(
              key: const ValueKey('free-kick-ranking-empty'),
              icon: Icons.emoji_events_outlined,
              text: l10n.freeKickRankingEmpty,
            )
          else ...[
            if (top.length >= 3) ...[
              _Podium(entries: top.take(3).toList(), positions: positions.take(3).toList(), uid: state.uid),
              const SizedBox(height: AppSizes.s12),
            ],
            for (var i = top.length >= 3 ? 3 : 0; i < top.length; i++)
              _Row(entry: top[i], position: positions[i], mine: top[i].uid == state.uid),
          ],
        ],
      ),
    );
  }
}

/// "Todo o app" ⇄ a região escolhida.
class _RegionPill extends StatelessWidget {
  final String label;
  final bool onlyRegion;
  final VoidCallback onTap;

  const _RegionPill({required this.label, required this.onlyRegion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.14),
      shape: const StadiumBorder(),
      child: InkWell(
        key: const ValueKey('free-kick-ranking-region'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.s120),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(onlyRegion ? Icons.place_rounded : Icons.public_rounded,
                    size: AppSizes.s16, color: AppColors.white),
                const SizedBox(width: AppSizes.s4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s12),
                  ),
                ),
                const Icon(Icons.swap_horiz_rounded, size: AppSizes.s18, color: AppColors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abas em pílula: Semana · Geral.
class _ScopeToggle extends StatelessWidget {
  final FreeKickRankingScope scope;
  final ValueChanged<FreeKickRankingScope> onChanged;

  const _ScopeToggle({required this.scope, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget option(FreeKickRankingScope value, String label, IconData icon) {
      final selected = scope == value;
      return Expanded(
        child: Material(
          color: selected ? AppColors.primaryDark : AppColors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.s20),
          child: InkWell(
            key: ValueKey('free-kick-ranking-${value.name}'),
            borderRadius: BorderRadius.circular(AppSizes.s20),
            onTap: () => onChanged(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.s10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: AppSizes.s16, color: selected ? AppColors.gold : AppColors.textSecondary),
                  const SizedBox(width: AppSizes.s6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label(color: selected ? AppColors.white : AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s24),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          option(FreeKickRankingScope.week, l10n.freeKickRankingWeek, Icons.date_range_rounded),
          option(FreeKickRankingScope.all, l10n.freeKickRankingAll, Icons.emoji_events_rounded),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppSizes.s10),
          Expanded(child: Text(text, style: AppTypography.subtitle(color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}

/// Foto da conta ou as iniciais num círculo.
class _Avatar extends StatelessWidget {
  final FreeKickRankingEntry entry;
  final double size;
  final Color ring;

  const _Avatar({required this.entry, required this.size, this.ring = AppColors.transparent});

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(
        initialsOf(entry.name),
        style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: size * 0.36),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        border: Border.all(color: ring, width: AppSizes.s2 + 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: entry.photoUrl.isEmpty
          ? initials
          : Image.network(entry.photoUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => initials),
    );
  }
}

/// Os 3 primeiros em degraus (2º · 1º · 3º).
class _Podium extends StatelessWidget {
  final List<FreeKickRankingEntry> entries;
  final List<int> positions;
  final String uid;

  const _Podium({required this.entries, required this.positions, required this.uid});

  static const _medals = [AppColors.gold, AppColors.medalSilverDark, AppColors.medalBronzeDark];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget step(int i, double height) {
      final e = entries[i];
      final medal = _medals[(positions[i] - 1).clamp(0, 2)];
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _Avatar(entry: e, size: i == 0 ? AppSizes.s64 : AppSizes.s48, ring: medal),
            const SizedBox(height: AppSizes.s4),
            Text(
              e.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: AppSizes.s12),
            ),
            if (e.uid == uid) ...[
              const SizedBox(height: AppSizes.s2),
              _YouBadge(label: l10n.freeKickRankingYou),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${e.points}', style: ArtFonts.displayStyle(AppSizes.s20, AppColors.white)),
            ),
            const SizedBox(height: AppSizes.s4),
            Container(
              height: height,
              decoration: BoxDecoration(
                color: medal,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.s8)),
              ),
              alignment: Alignment.center,
              child: Text('${positions[i]}º', style: ArtFonts.displayStyle(AppSizes.s22, AppColors.textPrimary)),
            ),
          ],
        ),
      );
    }

    return Container(
      key: const ValueKey('free-kick-ranking-podium'),
      padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s16, AppSizes.s12, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          step(1, AppSizes.s48),
          const SizedBox(width: AppSizes.s8),
          step(0, AppSizes.s64),
          const SizedBox(width: AppSizes.s8),
          step(2, AppSizes.s36),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final FreeKickRankingEntry entry;
  final int position;
  final bool mine;

  const _Row({required this.entry, required this.position, required this.mine});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final region = RegionRegistry.nameOf(entry.regionId);
    return Container(
      key: ValueKey('free-kick-ranking-row-${entry.uid}'),
      margin: const EdgeInsets.only(bottom: AppSizes.s8),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: mine ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        border: Border.all(color: mine ? AppColors.primary : AppColors.greyLight),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.s32,
            child: Text('$positionº', style: ArtFonts.displayStyle(AppSizes.s16, AppColors.textSecondary)),
          ),
          _Avatar(entry: entry, size: AppSizes.s36),
          const SizedBox(width: AppSizes.s10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppSizes.s14),
                      ),
                    ),
                    if (mine) ...[
                      const SizedBox(width: AppSizes.s6),
                      _YouBadge(label: l10n.freeKickRankingYou),
                    ],
                  ],
                ),
                Text(
                  region.isEmpty
                      ? l10n.freeKickRankingLevel(entry.level)
                      : '$region · ${l10n.freeKickRankingLevel(entry.level)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s8),
          Text(l10n.freeKickRankingPoints(entry.points),
              style: ArtFonts.displayStyle(AppSizes.s16, AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _YouBadge extends StatelessWidget {
  final String label;

  const _YouBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('free-kick-ranking-you'),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
      decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppSizes.s20)),
      child: Text(
        label,
        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w900, fontSize: AppSizes.s10),
      ),
    );
  }
}

/// Cartão flutuante "Sua posição".
class _MyPositionCard extends StatelessWidget {
  final FreeKickRankingState state;

  const _MyPositionCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final board = state.board;
    final mine = board.mine;
    final chased = board.chased(state.uid);
    final String detail;
    if (mine == null) {
      detail = l10n.freeKickRankingNotIn;
    } else if (chased != null) {
      detail = l10n.freeKickRankingChase(chased.$2, chased.$1.name);
    } else {
      detail = l10n.freeKickRankingLeading;
    }
    return SafeArea(
      top: false,
      child: Container(
        key: const ValueKey('free-kick-ranking-mine'),
        margin: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s12),
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.25), blurRadius: 12)],
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.s48,
              height: AppSizes.s48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.s4),
                  child: Text(
                    board.myPosition == null ? '–' : '${board.myPosition}º',
                    style: ArtFonts.displayStyle(AppSizes.s20, AppColors.textPrimary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.freeKickRankingMyPosition,
                    style: AppTypography.label(color: AppColors.gold).copyWith(fontSize: AppSizes.s12),
                  ),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.white, fontSize: AppSizes.s14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            if (mine != null) ...[
              const SizedBox(width: AppSizes.s8),
              Text(l10n.freeKickRankingPoints(mine.points),
                  style: ArtFonts.displayStyle(AppSizes.s18, AppColors.white)),
            ],
          ],
        ),
      ),
    );
  }
}
