import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_state.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/utils/components/section_header.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Destaques no topo do feed, no formato "stories". Sem destaques, ou se a
/// leitura falhar, não ocupa espaço. Reabre a consulta quando o feed é
/// puxado para atualizar ([RefreshSignal]).
class HighlightsCarousel extends StatefulWidget {
  const HighlightsCarousel({super.key});

  @override
  State<HighlightsCarousel> createState() => _HighlightsCarouselState();
}

class _HighlightsCarouselState extends State<HighlightsCarousel> {
  final HighlightsCubit _cubit = HighlightsCubit(sl())..watch();
  int? _refreshToken;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final token = RefreshSignal.tokenOf(context);
    if (_refreshToken != null && token != _refreshToken) _cubit.watch(quiet: true);
    _refreshToken = token;
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HighlightsCubit>.value(value: _cubit, child: const _HighlightsRow());
  }
}

class _HighlightsRow extends StatelessWidget {
  const _HighlightsRow();

  static const double _rowHeight = AppSizes.storySize + AppSizes.s30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Gerais (admin) + os dos parceiros da região escolhida.
    final region = context.watch<RegionCubit>().state.selectedRegion;

    return BlocBuilder<HighlightsCubit, HighlightsState>(
      builder: (context, state) {
        final highlights = highlightsForRegion(state.highlights, region);
        final loading = state is LoadingHighlightsState && state.highlights.isEmpty;
        if (!loading && highlights.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l10n.homeHighlights),
            SizedBox(
              height: _rowHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                itemCount: loading ? 4 : highlights.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.s8),
                itemBuilder: (context, index) {
                  if (loading) return const HighlightAvatar.skeleton();
                  final highlight = highlights[index];
                  return HighlightAvatar(
                    imageUrl: highlight.imageUrl,
                    title: highlight.title,
                    heroTag: highlightHeroTag(highlight.id),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.highlightDetailsPage,
                      arguments: {'highlight': highlight},
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSizes.s12),
          ],
        );
      },
    );
  }
}
