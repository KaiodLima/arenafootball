import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlights_state.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_avatar.dart';
import 'package:arena_soccer/features/highlights/presentation/widgets/highlight_partner_shortcut.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_refresh.dart';
import 'package:arena_soccer/utils/components/section_header.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Destaques no topo do feed, no formato "stories". Sem destaques, ou se a
/// leitura falhar, não ocupa espaço. Reabre a consulta quando o feed é
/// puxado para atualizar ([RefreshSignal]). O parceiro logado vê também os
/// próprios destaques ocultos, apagados e com a marca "Oculto" (ou "Vencido",
/// pelo prazo de exibição). O vencido pelo relógio some na hora para os
/// outros, antes mesmo da limpeza do servidor. Para o parceiro aprovado (fora
/// da prévia do admin), o 1º círculo é o atalho da "Área do parceiro", com o
/// selo dos destaques dele vencidos; com ele, a seção aparece mesmo vazia.
class HighlightsCarousel extends StatefulWidget {
  const HighlightsCarousel({super.key});

  @override
  State<HighlightsCarousel> createState() => _HighlightsCarouselState();
}

class _HighlightsCarouselState extends State<HighlightsCarousel> {
  late final HighlightsCubit _cubit;
  int? _refreshToken;

  @override
  void initState() {
    super.initState();
    _cubit = HighlightsCubit(sl(), sl())..watch(authorId: _authorOf(_partnerCubit()?.state));
  }

  /// Cubit global, se houver (testes montam o carrossel sem ele).
  PartnerCubit? _partnerCubit() {
    try {
      return BlocProvider.of<PartnerCubit>(context);
    } catch (_) {
      return null;
    }
  }

  /// Só o parceiro aprovado de verdade (na prévia do admin, nada é dele).
  static String? _authorOf(PartnerState? state) {
    if (state == null || state.preview) return null;
    return state.partner?.userId;
  }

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
    final row = BlocProvider<HighlightsCubit>.value(value: _cubit, child: const _HighlightsRow());
    final partner = _partnerCubit();
    if (partner == null) return row;
    return BlocListener<PartnerCubit, PartnerState>(
      bloc: partner,
      listenWhen: (previous, current) => _authorOf(previous) != _authorOf(current),
      listener: (_, state) => _cubit.follow(_authorOf(state)),
      child: row,
    );
  }
}

class _HighlightsRow extends StatelessWidget {
  const _HighlightsRow();

  /// Uid do parceiro dono (só o aprovado de verdade; nulo sem o cubit).
  static String? _ownerOf(BuildContext context) {
    try {
      return _HighlightsCarouselState._authorOf(context.watch<PartnerCubit>().state);
    } catch (_) {
      return null;
    }
  }

  // Círculo + espaço + até 2 linhas de legenda.
  static const double _rowHeight = AppSizes.storySize + AppSizes.s40;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Gerais (admin) + os dos parceiros da região escolhida.
    final region = context.watch<RegionCubit>().state.selectedRegion;
    final config = HighlightConfigCubit.of(context);
    final owner = _ownerOf(context);

    return BlocBuilder<HighlightsCubit, HighlightsState>(
      builder: (context, state) {
        final now = DateTime.now();
        // Vencido pelo relógio: só o dono continua vendo (apagado).
        final highlights = highlightsForRegion(state.highlights, region)
            .where((h) => (owner != null && h.authorId == owner) || highlightOnCarousel(h, config, now))
            .toList();
        final loading = state is LoadingHighlightsState && state.highlights.isEmpty;
        // Atalho do parceiro: 1º círculo, antes dos destaques.
        final shortcut = owner != null ? 1 : 0;
        if (!loading && highlights.isEmpty && shortcut == 0) return const SizedBox.shrink();
        // Vencidos do próprio parceiro, pelo que o cubit já tem (sem leitura nova).
        final expiredCount = owner == null
            ? 0
            : state.highlights.where((h) => h.authorId == owner && HighlightExpiry.of(h, config, now).isExpired).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l10n.homeHighlights),
            SizedBox(
              height: _rowHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                itemCount: shortcut + (loading ? 4 : highlights.length),
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.s8),
                itemBuilder: (context, index) {
                  if (index < shortcut) {
                    return HighlightPartnerShortcut(
                      key: const ValueKey('highlights-partner-shortcut'),
                      expiredCount: expiredCount,
                      // Mesma rota do menu lateral, sem argumentos.
                      onTap: () => Navigator.pushNamed(context, AppRoutes.partnerRequestPage),
                    );
                  }
                  if (loading) return const HighlightAvatar.skeleton();
                  final highlight = highlights[index - shortcut];
                  final expired = HighlightExpiry.of(highlight, config, now).isExpired;
                  return HighlightAvatar(
                    imageUrl: highlight.imageUrl,
                    title: highlight.title,
                    heroTag: highlightHeroTag(highlight.id),
                    // Só o dono recebe os ocultos (`HighlightsCubit.follow`).
                    hidden: !highlight.isVisible,
                    expired: expired,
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
