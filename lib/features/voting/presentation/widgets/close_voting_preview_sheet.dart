import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/elected_player_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/set_best_player_sheet.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_ranking_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/voting_no_winner_card.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// O que quem gerencia escolheu na prévia da votação.
enum CloseVotingChoice {
  /// "Encerrar e divulgar": fecha a votação (as functions apuram e divulgam).
  publish,

  /// "Definir outro craque": abre a escolha manual.
  manual,
}

/// Prévia do resultado da votação, só para quem gerencia a partida, antes de
/// encerrar e liberar o craque ao público. Lê os votos de agora (sem cache).
/// Nulo = "Manter aberta" (ou fechou a folha).
Future<CloseVotingChoice?> showCloseVotingPreview(
  BuildContext context, {
  required MatchDTO match,
  String? season,
  bool canClose = true,
}) {
  return showModalBottomSheet<CloseVotingChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    builder: (_) => SafeArea(
      top: false,
      child: BlocProvider<ElectedPlayerCubit>(
        create: (_) =>
            ElectedPlayerCubit(sl())..load(match: match, season: season ?? SeasonCollection.currentSeason, force: true),
        child: CloseVotingPreviewSheet(canClose: canClose),
      ),
    ),
  );
}

/// Encerrar a votação passando pela prévia: "Encerrar e divulgar" chama
/// [onClose]; "Definir outro craque" abre a folha do craque e entrega a
/// partida gravada em [onManual]; "Manter aberta" não faz nada.
Future<void> confirmCloseVoting(
  BuildContext context, {
  required MatchDTO match,
  String? season,
  required Future<void> Function() onClose,
  void Function(MatchDTO saved)? onManual,
}) async {
  final choice = await showCloseVotingPreview(context, match: match, season: season);
  if (!context.mounted) return;
  switch (choice) {
    case CloseVotingChoice.publish:
      await onClose();
    case CloseVotingChoice.manual:
      final saved = await showSetBestPlayerSheet(context, match: match, season: season);
      if (saved != null) onManual?.call(saved);
    case null:
      break;
  }
}

/// Conteúdo da folha (público para o teste de widget).
class CloseVotingPreviewSheet extends StatelessWidget {
  /// Mostra "Encerrar e divulgar" (falso = só a parcial).
  final bool canClose;

  const CloseVotingPreviewSheet({super.key, this.canClose = true});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ElectedPlayerCubit, ElectedPlayerState>(
      builder: (context, state) {
        final result = state.result;
        final Widget body;
        if (state is LoadingElectedPlayerState) {
          body = const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.s40),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        } else if (state is ErrorElectedPlayerState || result == null) {
          body = ArenaEmptyState.error(message: l10n.votingLoadError);
        } else if (result.ranking.isEmpty) {
          body = ArenaEmptyState(message: l10n.votingNoVotesYet, icon: Icons.how_to_vote_outlined);
        } else {
          final elected = result.elected;
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              elected != null
                  ? ElectedPlayerCard(
                      key: ValueKey('preview-${elected.playerName}'),
                      elected: elected,
                      share: result.shareOf(elected.votes),
                    )
                  : VotingNoWinnerCard(outcome: result.outcome),
              const SizedBox(height: AppSizes.s20),
              Padding(
                padding: const EdgeInsets.only(left: AppSizes.s4, bottom: AppSizes.s10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(l10n.votingRankingTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                    const SizedBox(width: AppSizes.s8),
                    Text(
                      l10n.votingVotes(result.totalVotes),
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ],
                ),
              ),
              VoteRankingCard(result: result),
            ],
          );
        }

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.votingPreviewTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s20)),
                    const SizedBox(height: AppSizes.s6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppSizes.s20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.visibility_outlined, size: AppSizes.s14, color: AppColors.textPrimary),
                          const SizedBox(width: AppSizes.s4),
                          Text(
                            l10n.votingPreviewBadge,
                            style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                  child: body,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s12),
                child: Column(
                  children: [
                    if (canClose) ...[
                      ArenaButton.primary(
                        key: const ValueKey('voting-preview-publish'),
                        title: l10n.votingPreviewPublish,
                        function: result == null ? null : () => Navigator.pop(context, CloseVotingChoice.publish),
                      ),
                      const SizedBox(height: AppSizes.s8),
                    ],
                    ArenaButton.outlined(
                      key: const ValueKey('voting-preview-manual'),
                      title: l10n.votingPreviewSetOther,
                      function: () => Navigator.pop(context, CloseVotingChoice.manual),
                    ),
                    TextButton(
                      key: const ValueKey('voting-preview-keep'),
                      onPressed: () => Navigator.pop(context),
                      child: Text(canClose ? l10n.votingPreviewKeepOpen : l10n.commonClose),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
