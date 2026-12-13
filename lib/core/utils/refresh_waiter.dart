import 'dart:async';

/// "Puxar para atualizar" de um cubit que ouve streams: o [refresh] da tela
/// espera a 1ª resposta da escuta reaberta ([markResponded]), com um tempo
/// mínimo (a bolinha não pisca) e um limite (nunca fica presa).
///
/// Uso: `final done = startRefreshWait(); _resubscribe(); await done;` e
/// `markResponded()` em toda resposta (dados ou erro) do stream.
mixin RefreshWaiter {
  Completer<void>? _refreshWaiter;

  static const Duration minimumDuration = Duration(milliseconds: 600);
  static const Duration timeout = Duration(seconds: 10);

  /// Começa a esperar a próxima resposta. Chame antes de reabrir a escuta.
  Future<void> startRefreshWait({Duration minimum = minimumDuration, Duration limit = timeout}) async {
    markResponded();
    final waiter = _refreshWaiter = Completer<void>();
    await Future.wait([
      waiter.future.timeout(limit, onTimeout: () {}),
      Future<void>.delayed(minimum),
    ]);
  }

  /// A escuta respondeu (dados ou erro): libera quem espera.
  void markResponded() {
    final waiter = _refreshWaiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
    _refreshWaiter = null;
  }
}
