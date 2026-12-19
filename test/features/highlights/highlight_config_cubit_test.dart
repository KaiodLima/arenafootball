import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';

class _Watch implements WatchHighlightConfigUseCase {
  final controller = StreamController<Either<Failure, HighlightConfigDTO>>();
  int calls = 0;

  @override
  Stream<Either<Failure, HighlightConfigDTO>> call() {
    calls++;
    return controller.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('HighlightConfigCubit', () {
    test('escuta o config/destaques ao vivo: desligado → ligado sem reiniciar', () async {
      final watch = _Watch();
      final cubit = HighlightConfigCubit(watch)..start();
      expect(cubit.state.enabled, isFalse);

      watch.controller.add(const Right(HighlightConfigDTO()));
      await _flush();
      expect(cubit.state.enabled, isFalse);

      watch.controller.add(const Right(HighlightConfigDTO(enabled: true, initialDays: 10)));
      await _flush();
      expect(cubit.state.enabled, isTrue);
      expect(cubit.state.initialDays, 10);

      watch.controller.add(const Right(HighlightConfigDTO()));
      await _flush();
      expect(cubit.state.enabled, isFalse);

      await cubit.close();
      await watch.controller.close();
    });

    test('falha mantém o último valor; start de novo não abre outra escuta', () async {
      final watch = _Watch();
      final cubit = HighlightConfigCubit(watch)..start();
      watch.controller.add(const Right(HighlightConfigDTO(enabled: true)));
      await _flush();
      watch.controller.add(Left(ErrorWithMessage('offline')));
      await _flush();
      expect(cubit.state.enabled, isTrue);

      cubit.start();
      expect(watch.calls, 1);

      await cubit.close();
      expect(watch.controller.hasListener, isFalse, reason: 'close cancela a escuta');
      await watch.controller.close();
    });
  });
}
