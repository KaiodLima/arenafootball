import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/widgets/player_card.dart';
import 'package:arena_soccer/features/players/presentation/widgets/squad_player_row.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/set_best_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_state.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Definir craque" (quem gerencia a partida, `canManageMatch`): os
/// participantes dos dois times, por time e posição como na votação, com os
/// votos de agora. Com a votação aberta, confirma "Isso encerra a votação".
/// Com o craque já definido manualmente, "Voltar para a votação" apaga a
/// escolha. Devolve a partida gravada (nulo = fechou sem mudar).
Future<MatchDTO?> showSetBestPlayerSheet(BuildContext context, {required MatchDTO match, String? season}) async {
  final l10n = AppLocalizations.of(context);
  final saved = await showModalBottomSheet<MatchDTO>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => SafeArea(
      top: false,
      child: BlocProvider<SetBestPlayerCubit>(
        create: (_) => SetBestPlayerCubit(sl(), sl(), sl())..load(match: match, season: season),
        child: SetBestPlayerSheet(match: match),
      ),
    ),
  );
  if (saved != null && context.mounted) {
    showSnackBar(
      context: context,
      message: saved.craque?.manual == true ? l10n.setBestPlayerSaved : l10n.setBestPlayerUndone,
    );
  }
  return saved;
}

/// Conteúdo da folha (público para o teste de widget).
class SetBestPlayerSheet extends StatelessWidget {
  final MatchDTO match;

  const SetBestPlayerSheet({super.key, required this.match});

  Future<void> _pick(BuildContext context, PlayerDTO player, MatchSide side) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SetBestPlayerCubit>();
    final uid = context.read<SessionCubit>().state.user?.id ?? '';
    if (match.isVotingOpen) {
      final confirmed = await showArenaConfirm(
        context,
        title: l10n.setBestPlayerClosesVoting,
        message: l10n.setBestPlayerClosesVotingMessage(player.name),
        confirmLabel: l10n.setBestPlayerAction,
        icon: Icons.how_to_vote_rounded,
        tone: ArenaAlertTone.warning,
      );
      if (!confirmed) return;
    }
    await cubit.pick(player, side, setBy: uid);
  }

  Future<void> _undo(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SetBestPlayerCubit>();
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.setBestPlayerUndoTitle,
      message: l10n.setBestPlayerUndoMessage,
      confirmLabel: l10n.setBestPlayerUndo,
      icon: Icons.undo_rounded,
    );
    if (confirmed) await cubit.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = match.craque;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: BlocConsumer<SetBestPlayerCubit, SetBestPlayerState>(
        listenWhen: (a, b) => a.saved != b.saved || (a.errorMessage != b.errorMessage && b.errorMessage != null),
        listener: (context, state) {
          if (state.saved != null) {
            Navigator.of(context).pop(state.saved);
          } else {
            showSnackBar(context: context, message: state.errorMessage!, isSuccess: false);
          }
        },
        builder: (context, state) {
          final cubit = context.read<SetBestPlayerCubit>();
          final rows = <Widget>[];
          for (final side in MatchSide.values) {
            final players = state.playersOf(side);
            if (players.isEmpty) continue;
            rows.add(Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s16, AppSizes.s4, AppSizes.s4),
              child: Text(
                side == MatchSide.home ? match.homeTeam : match.awayTeam,
                style: AppTypography.title().copyWith(fontSize: AppSizes.s16),
              ),
            ));
            for (final section in votingSections(players)) {
              rows.add(Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s4, AppSizes.s8, AppSizes.s4, AppSizes.s6),
                child: Text(
                  '${squadSectionTitle(l10n, section.position).toUpperCase()}  ·  ${section.players.length}',
                  style: AppTypography.label(color: AppColors.textSecondary)
                      .copyWith(fontSize: AppSizes.s12, letterSpacing: 0.6),
                ),
              ));
              for (final player in section.players) {
                final isCurrent = current != null &&
                    ((current.playerId.isNotEmpty && current.playerId == player.id) ||
                        (current.playerId.isEmpty && current.playerName == player.name));
                rows.add(_CandidateTile(
                  player: player,
                  votes: cubit.votesOf(player, side),
                  current: isCurrent,
                  onTap: state.saving ? null : () => _pick(context, player, side),
                ));
              }
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s4),
                child: Text(l10n.setBestPlayerTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20),
                child: Text(l10n.setBestPlayerHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              ),
              if (match.isVotingOpen)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s8, AppSizes.s20, 0),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: AppSizes.s16, color: AppColors.warning),
                      const SizedBox(width: AppSizes.s6),
                      Expanded(
                        child: Text(
                          l10n.setBestPlayerOpenVoting,
                          style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                        ),
                      ),
                    ],
                  ),
                ),
              if (current?.manual == true)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, 0),
                  child: Row(
                    children: [
                      const ManualBestPlayerBadge(),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: state.saving ? null : () => _undo(context),
                        icon: const Icon(Icons.undo_rounded, size: AppSizes.s18),
                        label: Text(l10n.setBestPlayerUndo),
                      ),
                    ],
                  ),
                ),
              if (state.saving) const LinearProgressIndicator(color: AppColors.primary),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : rows.isEmpty
                        ? ArenaEmptyState(message: l10n.setBestPlayerEmpty, icon: Icons.groups_outlined)
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s24),
                            children: rows,
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  final PlayerDTO player;
  final int votes;
  final bool current;
  final VoidCallback? onTap;

  const _CandidateTile({required this.player, required this.votes, required this.current, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.s8),
      decoration: BoxDecoration(
        color: current ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: current ? AppColors.primary : AppColors.greyLight),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.s16)),
        leading: PlayerAvatar(player: player, size: AppSizes.s40),
        title: Text(
          player.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
        ),
        subtitle: Text(
          current ? '${l10n.setBestPlayerCurrent}  ·  ${l10n.votingVotes(votes)}' : l10n.votingVotes(votes),
          style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
        ),
        trailing: Icon(
          current ? Icons.star_rounded : Icons.star_outline_rounded,
          color: current ? AppColors.gold : AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Selo "Definido manualmente" (só para quem gerencia a partida).
class ManualBestPlayerBadge extends StatelessWidget {
  const ManualBestPlayerBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.edit_rounded, size: AppSizes.s14, color: AppColors.primaryDark),
          const SizedBox(width: AppSizes.s4),
          Text(
            l10n.setBestPlayerManualBadge,
            style: AppTypography.label(color: AppColors.primaryDark).copyWith(fontSize: AppSizes.s12),
          ),
        ],
      ),
    );
  }
}
