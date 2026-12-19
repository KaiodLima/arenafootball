import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/domain/usecases/highlight_expiry_usecases.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_settings_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/page/highlight_settings_page.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _Get implements GetHighlightConfigUseCase {
  final HighlightConfigDTO config;

  _Get(this.config);

  @override
  Future<Either<Failure, HighlightConfigDTO>> call() async => Right(config);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Save implements SaveHighlightConfigUseCase {
  final saved = <HighlightConfigDTO>[];
  bool fail = false;

  @override
  Future<Either<Failure, void>> call(HighlightConfigDTO config) async {
    if (fail) return Left(ErrorWithMessage('sem permissão'));
    saved.add(config);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('HighlightSettingsCubit', () {
    test('liga e grava; −/+ dentro da faixa', () async {
      final save = _Save();
      final cubit = HighlightSettingsCubit(_Get(const HighlightConfigDTO()), save);
      await cubit.load();
      expect(cubit.state.loaded, isTrue);

      await cubit.setEnabled(true);
      expect(save.saved.last.enabled, isTrue);
      expect(cubit.state.result, HighlightSettingsSaveResult.saved);

      await cubit.change(HighlightSettingsField.initialDays, 1);
      expect(save.saved.last.initialDays, 8);
      await cubit.change(HighlightSettingsField.daysPerVideo, -1);
      expect(save.saved.length, 2, reason: 'no mínimo (1) não grava');
      await cubit.change(HighlightSettingsField.videosPerDay, 1);
      expect(save.saved.last.videosPerDay, 6);
      await cubit.close();
    });

    test('falha volta ao valor anterior', () async {
      final save = _Save()..fail = true;
      final cubit = HighlightSettingsCubit(_Get(const HighlightConfigDTO(enabled: true)), save);
      await cubit.load();
      await cubit.change(HighlightSettingsField.reactivateVideos, 1);
      expect(cubit.state.config.reactivateVideos, HighlightConfigDTO.defaultReactivateVideos);
      expect(cubit.state.result, HighlightSettingsSaveResult.failed);
      await cubit.close();
    });
  });

  group('HighlightSettingsPage', () {
    Future<_Save> pump(WidgetTester tester, HighlightConfigDTO config) async {
      final save = _Save();
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: BlocProvider<HighlightSettingsCubit>(
          create: (_) => HighlightSettingsCubit(_Get(config), save),
          child: const HighlightSettingsPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return save;
    }

    testWidgets('desligado: só a chave; ligar mostra os números', (tester) async {
      final save = await pump(tester, const HighlightConfigDTO());
      expect(find.text('Destaques dos parceiros'), findsOneWidget);
      expect(find.byKey(const ValueKey('highlight-settings-initialDays-plus')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('highlight-settings-enabled')));
      await tester.pumpAndSettle();
      expect(save.saved.single.enabled, isTrue);
      expect(find.byKey(const ValueKey('highlight-settings-initialDays-plus')), findsOneWidget);
    });

    testWidgets('−/+ grava o número', (tester) async {
      final save = await pump(tester, const HighlightConfigDTO(enabled: true));
      await tester.tap(find.byKey(const ValueKey('highlight-settings-reactivateVideos-plus')));
      await tester.pumpAndSettle();
      expect(save.saved.single.reactivateVideos, 4);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('highlight-settings-reactivateVideos-value'))).data,
        '4',
      );
      // No mínimo, o "−" fica desligado.
      final minus = tester.widget<IconButton>(find.byKey(const ValueKey('highlight-settings-daysPerVideo-minus')));
      expect(minus.onPressed, isNull);
    });
  });
}
