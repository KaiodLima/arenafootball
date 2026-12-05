import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/players/presentation/widgets/squad_player_row.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/match_report.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/page_title_bar.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/voting/domain/usecases/cast_vote_usecase.dart';
import 'package:arena_soccer/features/matches/domain/match_manage_access.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/close_voting_preview_sheet.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/set_best_player_sheet.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/match_score_header.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_action_bar.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_player_tile.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_success_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_search_field.dart';
import 'package:arena_soccer/utils/components/arena_segmented_pill.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/team_crest.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Votação de melhor jogador da partida: o placar no topo escuro, um seletor
/// para alternar os elencos, busca e a lista com seleção; a barra fixa
/// embaixo envia o voto. O voto usa o uid do usuário logado: convidado vê os
/// elencos e o convite para entrar. Quem já votou vê o voto atual marcado.
class VoteBestPlayerPage extends StatefulWidget {
  final MatchDTO match;
  final String season;

  const VoteBestPlayerPage({super.key, required this.match, required this.season});

  @override
  State<VoteBestPlayerPage> createState() => _VoteBestPlayerPageState();
}

class _VoteBestPlayerPageState extends State<VoteBestPlayerPage> {
  late final VoteBestPlayerCubit _cubit;

  String get _voterId => BlocProvider.of<SessionCubit>(context).state.user?.id ?? '';

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<VoteBestPlayerCubit>(context);
    _cubit.watch(match: widget.match, season: widget.season, voterId: _voterId);
  }

  String _errorText(ErrorVoteBestPlayerState state, AppLocalizations l10n) {
    // A regra recusou porque a votação foi pausada.
    if (state.votingPaused) return l10n.matchesVotingPaused;
    switch (state.errorCode) {
      case CastVoteUseCase.loginRequiredCode:
        return l10n.votingLoginRequired;
      case CastVoteUseCase.blankVoteCode:
        return l10n.votingBlankVote;
      default:
        return state.errorMessage;
    }
  }

  /// Quem gerencia a partida (admin ou o organizador da competição).
  bool _canManage(BuildContext context) {
    final isAdmin = context.watch<SessionCubit>().state.isAdmin;
    final organizerIds = context.watch<OrganizerModeCubit>().state.championships.map((c) => c.championshipId);
    return canManageMatch(widget.match, isAdmin: isAdmin, organizerChampionshipIds: organizerIds);
  }

  /// Parcial só para quem gerencia: o resultado de agora, sem encerrar (o
  /// encerramento fica no menu da partida). "Definir outro craque" grava o
  /// manual e leva à tela do eleito.
  Future<void> _showPartial() async {
    final choice = await showCloseVotingPreview(context, match: widget.match, season: widget.season, canClose: false);
    if (choice != CloseVotingChoice.manual || !mounted) return;
    final saved = await showSetBestPlayerSheet(context, match: widget.match, season: widget.season);
    if (saved == null || !mounted) return;
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.electedPlayerPage,
      arguments: {'match': saved, 'season': widget.season},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canManage = _canManage(context);
    final isGuest = !context.watch<SessionCubit>().state.isAuthenticated;
    final match = widget.match;
    final title = match.votingTitle.isNotEmpty ? match.votingTitle : l10n.votingTitle;

    return BlocConsumer<VoteBestPlayerCubit, VoteBestPlayerState>(
      listener: (context, state) {
        if (state is SuccessVoteBestPlayerState && state.selected != null) {
          VoteSuccessSheet.show(context, state.selected!);
        }
        if (state is ErrorVoteBestPlayerState) {
          showSnackBar(context: context, message: _errorText(state, l10n), isSuccess: false);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PageTitleBar(
            title: title,
            subtitle: l10n.votingMatchSubtitle(match.homeTeam, match.awayTeam),
            actions: [
              // Divulgar a votação (todos): só com ela aberta, pausada inclusive.
              if (match.isVotingOpen)
                IconButton(
                  key: const ValueKey('voting-share-art'),
                  tooltip: l10n.voteArtTitle,
                  icon: const Icon(Icons.ios_share_rounded),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.voteCallArtPage,
                    arguments: {
                      'match': match,
                      'season': widget.season,
                      'homePlayers': state.homePlayers,
                      'awayPlayers': state.awayPlayers,
                    },
                  ),
                ),
              if (canManage)
                IconButton(
                  key: const ValueKey('voting-partial'),
                  tooltip: l10n.votingPreviewPartial,
                  icon: const Icon(Icons.leaderboard_outlined),
                  onPressed: _showPartial,
                ),
            ],
          ),
          bottomNavigationBar: VoteActionBar(
            state: state,
            isGuest: isGuest,
            onVote: () => _cubit.vote(voterId: _voterId),
            onLogin: () => Navigator.pushNamed(context, AppRoutes.loginPage),
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _Header(match: match, state: state, onTeamChanged: _cubit.setShowAway)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s4, AppSizes.s16, AppSizes.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: AppSizes.s16, color: AppColors.textSecondary),
                          const SizedBox(width: AppSizes.s6),
                          Expanded(
                            child: Text(
                              l10n.votingHint,
                              style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                            ),
                          ),
                        ],
                      ),
                      if (state.votingPaused) ...[
                        const SizedBox(height: AppSizes.s12),
                        const VotingPausedBanner(),
                      ],
                      if (state.currentSquad.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.s12),
                        // A chave zera o campo ao trocar de time (a busca também é zerada).
                        ArenaSearchField(
                          key: ValueKey(state.showAway),
                          hint: l10n.votingSearchHint,
                          onChanged: _cubit.setQuery,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ..._players(l10n, state, isGuest),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _players(AppLocalizations l10n, VoteBestPlayerState state, bool isGuest) {
    Widget fill(Widget child) => SliverFillRemaining(hasScrollBody: false, child: child);

    if (state is LoadingVoteBestPlayerState && state.homePlayers.isEmpty && state.awayPlayers.isEmpty) {
      return [fill(const Center(child: CircularProgressIndicator(color: AppColors.primary)))];
    }
    if (state.currentSquad.isEmpty) {
      return [fill(ArenaEmptyState(message: l10n.votingEmptySquad, icon: Icons.groups_outlined))];
    }
    final players = state.visiblePlayers;
    if (players.isEmpty) {
      return [fill(ArenaEmptyState(message: l10n.votingNoSearchResults, icon: Icons.search_off_rounded))];
    }
    // Só quem participou (o time tem escalação na súmula): avisa.
    final onlyParticipants =
        MatchReport.participants(widget.match, state.showAway ? MatchSide.away : MatchSide.home) != null;
    final rows = <Object>[
      for (final section in votingSections(players)) ...[section.position ?? '', ...section.players],
    ];
    final counts = {for (final s in votingSections(players)) s.position ?? '': s.players.length};
    return [
      if (onlyParticipants)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: AppSizes.s16, color: AppColors.textSecondary),
                const SizedBox(width: AppSizes.s6),
                Expanded(
                  child: Text(l10n.votingOnlyParticipants,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                ),
              ],
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s24),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            if (row is! PlayerDTO) {
              // Título do setor ("GOLEIROS · 1").
              final position = row is PlayerPosition ? row : null;
              return Padding(
                padding: EdgeInsets.fromLTRB(AppSizes.s4, index == 0 ? 0 : AppSizes.s12, AppSizes.s4, AppSizes.s6),
                child: Text(
                  '${squadSectionTitle(l10n, position).toUpperCase()}  ·  ${counts[row] ?? 0}',
                  style: AppTypography.label(color: AppColors.textSecondary)
                      .copyWith(fontSize: AppSizes.s12, letterSpacing: 0.6),
                ),
              );
            }
            final player = row;
            // O atleta da própria conta não pode ser votado por ela.
            final isSelf = !isGuest && player.userId.isNotEmpty && player.userId == _voterId;
            return VotePlayerTile(
              player: player,
              selected: !isGuest && !isSelf && state.isSelected(player),
              isMyVote: state.isMyVote(player),
              isSelf: isSelf,
              onTap: isGuest || isSelf ? null : () => _cubit.select(player),
            );
          },
        ),
      ),
    ];
  }
}

/// Topo escuro: placar, seletor de elenco e a borda arredondada da folha
/// clara que vem embaixo.
class _Header extends StatelessWidget {
  final MatchDTO match;
  final VoteBestPlayerState state;
  final ValueChanged<bool> onTeamChanged;

  const _Header({required this.match, required this.state, required this.onTeamChanged});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryDark,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s8, AppSizes.s16, AppSizes.s20),
            child: MatchScoreHeader(match: match, homeCrest: state.homeCrest, awayCrest: state.awayCrest),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
            child: ArenaSegmentedPill(
              segments: [
                ArenaSegment(
                  label: match.homeTeam,
                  leading: TeamCrest(imageUrl: state.homeCrest, size: AppSizes.s24),
                ),
                ArenaSegment(
                  label: match.awayTeam,
                  leading: TeamCrest(imageUrl: state.awayCrest, size: AppSizes.s24),
                ),
              ],
              selectedIndex: state.showAway ? 1 : 0,
              onChanged: (index) => onTeamChanged(index == 1),
            ),
          ),
          const SizedBox(height: AppSizes.s20),
          Container(
            height: AppSizes.sheetOverlap,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa "Votação pausada · volta em instantes" (quem gerencia pausou; os
/// votos já dados continuam valendo).
class VotingPausedBanner extends StatelessWidget {
  const VotingPausedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('voting-paused-banner'),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s12),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.pause_circle_filled_rounded, size: AppSizes.s20, color: AppColors.grey),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(
              l10n.matchesVotingPausedBanner,
              style: AppTypography.label(color: AppColors.textPrimary).copyWith(fontSize: AppSizes.s14),
            ),
          ),
        ],
      ),
    );
  }
}
