import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/matches/domain/match_manage_access.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/set_best_player_sheet.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/championships/presentation/widgets/page_title_bar.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/elected_player_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/voting_no_winner_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/match_mvp_share_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/match_score_header.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/vote_ranking_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/share_image_frame.dart';
import 'package:arena_soccer/utils/components/share_image_sheet.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';

/// Craque da partida (votação encerrada): o placar no topo escuro, o cartão
/// do eleito sobreposto a ele e o ranking de todos os votados. Sem votos, o
/// placar continua e embaixo aparece o aviso.
class ElectedPlayerPage extends StatefulWidget {
  final MatchDTO match;
  final String season;

  const ElectedPlayerPage({super.key, required this.match, required this.season});

  @override
  State<ElectedPlayerPage> createState() => _ElectedPlayerPageState();
}

class _ElectedPlayerPageState extends State<ElectedPlayerPage> {
  /// Quanto o cartão do eleito sobe sobre o topo escuro.
  static const double _overlap = AppSizes.s48;

  /// A partida (atualizada depois do "Definir craque").
  late MatchDTO _match = widget.match;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ElectedPlayerCubit>(context).load(match: _match, season: widget.season);
  }

  /// Quem gerencia a partida (admin ou o organizador da competição).
  bool _canManage(BuildContext context) {
    final isAdmin = context.watch<SessionCubit>().state.isAdmin;
    final organizerIds = context.watch<OrganizerModeCubit>().state.championships.map((c) => c.championshipId);
    return canManageMatch(_match, isAdmin: isAdmin, organizerChampionshipIds: organizerIds);
  }

  Future<void> _setBestPlayer() async {
    final cubit = BlocProvider.of<ElectedPlayerCubit>(context);
    final saved = await showSetBestPlayerSheet(context, match: _match, season: widget.season);
    if (saved == null || !mounted) return;
    setState(() => _match = saved);
    await cubit.load(match: saved, season: widget.season);
  }

  /// Craque definido manualmente: sem os votos contabilizados em lugar nenhum.
  bool get _manual => _match.craque?.manual ?? false;

  /// Card com o placar, o eleito, o percentual de votos e os mais votados (o
  /// texto vira a legenda).
  void _share(AppLocalizations l10n, VotingResult result, ElectedPlayer elected) {
    final match = _match;
    final manual = _manual;
    final score = '${match.homeTeam} ${match.homeGoals} x ${match.awayGoals} ${match.awayTeam}';
    final slug = '${match.homeTeam}_${match.awayTeam}'.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    showShareImageSheet(
      context,
      title: l10n.votingShareTitle,
      fileName: 'craque_$slug',
      preview: ShareImageFrame(
        date: DateTime.now(),
        card: MatchMvpShareCard(match: match, result: result, showVotes: !manual),
      ),
      shareText: '${manual ? l10n.votingShareTextManual(elected.playerName, score) : l10n.votingShareText(
          elected.playerName,
          score,
          l10n.votingVotes(elected.votes),
        )}\n$appLink',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canManage = _canManage(context);

    return BlocConsumer<ElectedPlayerCubit, ElectedPlayerState>(
      // A partida lida pelo id (o card do feed só tem os dados dele): craque
      // manual, selo e arte seguem a de verdade.
      listener: (context, state) {
        final match = state is SuccessElectedPlayerState ? state.match : null;
        if (match != null && match != _match) setState(() => _match = match);
      },
      builder: (context, state) {
        final result = state.result;
        final elected = result?.elected;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PageTitleBar(
            title: l10n.votingElectedTitle,
            subtitle: l10n.votingMatchSubtitle(_match.homeTeam, _match.awayTeam),
            actions: [
              if (canManage)
                IconButton(
                  tooltip: l10n.setBestPlayerAction,
                  icon: const Icon(Icons.star_outline_rounded),
                  onPressed: _setBestPlayer,
                ),
              if (result != null && elected != null)
                IconButton(
                  tooltip: l10n.newsShare,
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => _share(l10n, result, elected),
                ),
            ],
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: ColoredBox(
                  color: AppColors.primaryDark,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.s16,
                      AppSizes.s8,
                      AppSizes.s16,
                      elected != null ? AppSizes.s24 : AppSizes.s28,
                    ),
                    child: MatchScoreHeader(
                      match: _match,
                      homeCrest: result?.homeCrest,
                      awayCrest: result?.awayCrest,
                    ),
                  ),
                ),
              ),
              ..._body(l10n, state, canManage: canManage),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _body(AppLocalizations l10n, ElectedPlayerState state, {required bool canManage}) {
    Widget fill(Widget child) => SliverFillRemaining(hasScrollBody: false, child: child);

    if (state is LoadingElectedPlayerState) {
      return [fill(const Center(child: CircularProgressIndicator(color: AppColors.primary)))];
    }
    final result = state.result;
    if (state is ErrorElectedPlayerState || result == null) {
      return [fill(ArenaEmptyState.error(message: l10n.votingLoadError))];
    }
    final elected = result.elected;
    // Craque definido na mão sem votos: o cartão aparece mesmo assim.
    if (result.ranking.isEmpty && elected == null) {
      return [fill(ArenaEmptyState(message: l10n.votingNoVotesYet, icon: Icons.how_to_vote_outlined))];
    }

    return [
      SliverToBoxAdapter(
        child: Stack(
          children: [
            // Faixa escura atrás do topo do cartão, para ele "subir" no placar.
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _overlap,
              child: ColoredBox(color: AppColors.primaryDark),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              // Filho não posicionado do Stack recebe restrição frouxa: força a largura toda.
              child: SizedBox(
                width: double.infinity,
                // Sem eleito (regras não atingidas): o motivo no lugar do cartão.
                child: elected != null
                    ? ElectedPlayerCard(
                        elected: elected,
                        share: result.shareOf(elected.votes),
                        showVotes: !_manual,
                      )
                    : VotingNoWinnerCard(outcome: result.outcome),
              ),
            ),
          ],
        ),
      ),
      // Só quem gerencia vê que o craque foi escolhido na mão.
      if (_match.craque?.manualBadgeVisible(canManage: canManage) ?? false)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const ManualBestPlayerBadge(),
                const Spacer(),
                // "Voltar para a votação" fica na folha do craque.
                TextButton.icon(
                  onPressed: _setBestPlayer,
                  icon: const Icon(Icons.star_outline_rounded, size: AppSizes.s18),
                  label: Text(l10n.setBestPlayerAction),
                ),
              ],
            ),
          ),
        ),
      if (_manual) SliverToBoxAdapter(child: SizedBox(height: safeBottom(context, AppSizes.s32))),
      if (result.ranking.isNotEmpty && !_manual)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s24, AppSizes.s16, safeBottom(context, AppSizes.s32)),
          sliver: SliverList.list(
            children: [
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
          ),
        ),
    ];
  }
}
