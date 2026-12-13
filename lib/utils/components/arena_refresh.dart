import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/themes/arena_palette.dart';

/// "Puxar para atualizar" das abas: arrastar a lista para baixo chama
/// [onRefresh] e a bolinha gira até ele terminar. Na cor da paleta da tela
/// (verde; azul no modo organizador).
class ArenaRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const ArenaRefresh({super.key, required this.onRefresh, required this.child});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ArenaPalette.of(context).primary,
      backgroundColor: AppColors.surface,
      onRefresh: onRefresh,
      child: child,
    );
  }
}

/// Estado de carregando/erro/vazio que ocupa a tela e ainda aceita o gesto
/// de puxar (um `Center` sozinho não rola, então o [ArenaRefresh] não pega).
class RefreshableFill extends StatelessWidget {
  final Widget child;

  const RefreshableFill({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Avisa os pedaços da tela que têm o próprio cubit (ex.: destaques no topo
/// do feed) que o usuário puxou para atualizar: o [token] muda a cada gesto.
class RefreshSignal extends InheritedWidget {
  final int token;

  const RefreshSignal({super.key, required this.token, required super.child});

  /// 0 sem o sinal na árvore.
  static int tokenOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<RefreshSignal>()?.token ?? 0;

  @override
  bool updateShouldNotify(RefreshSignal oldWidget) => token != oldWidget.token;
}
