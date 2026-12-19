import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';

/// Global: o prazo de exibição dos destaques dos parceiros (`config/destaques`
/// **ao vivo**: ligar ou desligar no painel chega na hora). Usado pelo
/// carrossel, pela área do parceiro, pelo detalhe e pelo formulário do
/// destaque. Sem o cubit na árvore (testes), sem prazo.
class HighlightConfigCubit extends Cubit<HighlightConfigDTO> {
  final WatchHighlightConfigUseCase _watch;
  StreamSubscription<Either<Failure, HighlightConfigDTO>>? _subscription;

  HighlightConfigCubit(this._watch) : super(const HighlightConfigDTO());

  /// Começa a escutar (uma vez só). Falha mantém o último valor.
  void start() {
    if (_subscription != null) return;
    _subscription = _watch().listen((response) {
      if (isClosed || response.isLeft) return;
      emit(response.right);
    });
  }

  /// Do contexto, se houver (sem o cubit = desligado). [listen] falso = `read`.
  static HighlightConfigDTO of(BuildContext context, {bool listen = true}) {
    try {
      return listen ? context.watch<HighlightConfigCubit>().state : context.read<HighlightConfigCubit>().state;
    } catch (_) {
      return const HighlightConfigDTO();
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
