import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_visuals.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Depois disso, a folha de espera avisa que está demorando e libera o "Fechar".
const Duration kPackWaitingSlowAfter = Duration(seconds: 15);

/// Abre a [PackWaitingSheet] sempre que o [AlbumCubit] passa a esperar o
/// sorteio de um pacote (`opening` liga: pacote do dia, extra, troca ou um
/// pendente retomado). A folha fecha sozinha.
class PackWaitingListener extends StatelessWidget {
  final Widget child;
  final Duration slowAfter;

  const PackWaitingListener({super.key, required this.child, this.slowAfter = kPackWaitingSlowAfter});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AlbumCubit, AlbumState>(
      listenWhen: (previous, current) => !previous.opening && current.opening,
      listener: (context, state) =>
          showPackWaitingSheet(context, BlocProvider.of<AlbumCubit>(context), slowAfter: slowAfter),
      child: child,
    );
  }
}

/// Folha bloqueante "Preparando seu pacotinho…" (até o sorteio do servidor).
Future<void> showPackWaitingSheet(
  BuildContext context,
  AlbumCubit cubit, {
  Duration slowAfter = kPackWaitingSlowAfter,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (_) => BlocProvider<AlbumCubit>.value(
      value: cubit,
      child: PackWaitingSheet(slowAfter: slowAfter),
    ),
  );
}

/// Espera do pacotinho: o mini pacote laminado chacoalhando com o brilho,
/// "Preparando seu pacotinho…" e, na troca, "Trocando N repetidas". Fecha
/// sozinha quando o pacote abre (a animação entra) ou é recusado (a mensagem
/// entra). Passado [slowAfter], avisa que está demorando e mostra "Fechar":
/// o pacote fica guardado e abre na volta ao álbum.
class PackWaitingSheet extends StatefulWidget {
  final Duration slowAfter;

  const PackWaitingSheet({super.key, this.slowAfter = kPackWaitingSlowAfter});

  @override
  State<PackWaitingSheet> createState() => _PackWaitingSheetState();
}

class _PackWaitingSheetState extends State<PackWaitingSheet> with SingleTickerProviderStateMixin {
  late final AnimationController _shake =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  Timer? _slowTimer;
  bool _slow = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(widget.slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
    // Já sorteado (ou falhou) antes de a folha montar: fecha logo.
    if (!BlocProvider.of<AlbumCubit>(context).state.opening) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations && !_shake.isAnimating) _shake.repeat();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _shake.dispose();
    super.dispose();
  }

  /// Sai da pilha mesmo que a abertura já tenha entrado por cima.
  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    if (route == null) return;
    if (route.isCurrent) {
      navigator.pop();
    } else if (route.isActive) {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AlbumCubit, AlbumState>(
      listenWhen: (previous, current) =>
          current is PackOpenedAlbumState || current is ErrorAlbumState || !current.opening,
      listener: (context, state) => _close(),
      child: PopScope(
        canPop: _slow,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Container(
              key: const ValueKey('album-pack-waiting'),
              width: double.infinity,
              margin: const EdgeInsets.all(AppSizes.s12),
              padding: const EdgeInsets.fromLTRB(AppSizes.s20, AppSizes.s28, AppSizes.s20, AppSizes.s20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.primaryMedium],
                ),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: BlocBuilder<AlbumCubit, AlbumState>(
                buildWhen: (previous, current) => previous.tradeCount != current.tradeCount,
                builder: (context, state) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _shake,
                      builder: (context, child) {
                        // Chacoalha no começo de cada ciclo e descansa no resto.
                        final t = (_shake.value / 0.45).clamp(0.0, 1.0);
                        final angle = -0.12 + math.sin(t * math.pi * 6) * (1 - t) * 0.16;
                        final bob = math.sin(_shake.value * math.pi * 2) * AppSizes.s4;
                        return Transform.translate(
                          offset: Offset(0, bob),
                          child: Transform.rotate(angle: angle, child: child),
                        );
                      },
                      child: Transform.scale(scale: 1.4, child: const AlbumMiniPack(dim: false)),
                    ),
                    const SizedBox(height: AppSizes.s36),
                    Text(
                      l10n.albumPackWaitingTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18),
                    ),
                    if (state.tradeCount > 0) ...[
                      const SizedBox(height: AppSizes.s4),
                      Text(
                        l10n.albumPackWaitingTrade(state.tradeCount),
                        key: const ValueKey('album-pack-waiting-trade'),
                        textAlign: TextAlign.center,
                        style: AppTypography.label(color: AppColors.gold).copyWith(fontSize: AppSizes.s14),
                      ),
                    ],
                    const SizedBox(height: AppSizes.s16),
                    if (!_slow)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.s4),
                        child: LinearProgressIndicator(
                          minHeight: AppSizes.s4,
                          color: AppColors.gold,
                          backgroundColor: AppColors.white.withValues(alpha: 0.15),
                        ),
                      )
                    else ...[
                      Text(
                        l10n.albumPackWaitingSlow,
                        key: const ValueKey('album-pack-waiting-slow'),
                        textAlign: TextAlign.center,
                        style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s14),
                      ),
                      const SizedBox(height: AppSizes.s16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const ValueKey('album-pack-waiting-close'),
                          onPressed: _close,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.primaryDark,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(l10n.commonClose),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
