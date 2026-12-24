import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_picker.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_event_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/open_album.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _UseCase implements AlbumUseCase {
  final List<AlbumEventDTO> events;

  /// Escuta que só responde quando o teste manda (abertura a frio).
  final StreamController<Either<Failure, List<AlbumEventDTO>>>? late;

  _UseCase(this.events, {this.late});

  @override
  Stream<Either<Failure, List<AlbumEventDTO>>> watchActiveEvents() => late?.stream ?? Stream.value(Right(events));

  @override
  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) =>
      Stream.value(const Right(UserAlbumDTO()));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _copa = AlbumEventDTO(id: 'ev1', title: 'Copa', active: true, total: 40);
const _liga = AlbumEventDTO(id: 'ev2', title: 'Liga', active: true, total: 20);

Future<List<AlbumEventDTO?>> _pump(
  WidgetTester tester,
  List<AlbumEventDTO> events, {
  String? eventId,
  StreamController<Either<Failure, List<AlbumEventDTO>>>? late,
}) async {
  final opened = <AlbumEventDTO?>[];
  final cubit = AlbumEventCubit(_UseCase(events, late: late))..follow('u1');
  addTearDown(cubit.close);
  await tester.pumpWidget(BlocProvider<AlbumEventCubit>.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.albumPage) opened.add(settings.arguments as AlbumEventDTO?);
        return MaterialPageRoute(builder: (_) => const SizedBox());
      },
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => openAlbum(context, eventId: eventId),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  ));
  await tester.pump();
  await tester.tap(find.text('abrir'));
  // O pacotinho liberado brilha sem parar: tempo fixo no lugar do settle.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  return opened;
}

void main() {
  testWidgets('um álbum ativo: abre direto', (tester) async {
    final opened = await _pump(tester, [_copa]);
    expect(find.byKey(const ValueKey('album-picker')), findsNothing);
    expect(opened, [_copa]);
  });

  testWidgets('vários álbuns: a folha de escolha abre o tocado', (tester) async {
    final opened = await _pump(tester, [_copa, _liga]);
    expect(find.byKey(const ValueKey('album-picker')), findsOneWidget);
    expect(find.text('0 de 40 figurinhas'), findsOneWidget);
    expect(opened, isEmpty);
    await tester.tap(find.byKey(const ValueKey('album-picker-ev2')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(opened, [_liga]);
  });

  testWidgets('com o id do push: abre aquele álbum sem a folha', (tester) async {
    final opened = await _pump(tester, [_copa, _liga], eventId: 'ev2');
    expect(find.byKey(const ValueKey('album-picker')), findsNothing);
    expect(opened, [_liga]);
  });

  testWidgets('push com o app fechado: espera os álbuns chegarem e abre o certo', (tester) async {
    final late = StreamController<Either<Failure, List<AlbumEventDTO>>>.broadcast();
    addTearDown(late.close);
    final opened = await _pump(tester, const [], eventId: 'ev2', late: late);
    // Ainda sem a resposta: nada aberto e nenhum aviso de álbum desligado.
    expect(opened, isEmpty);
    expect(find.byType(SnackBar), findsNothing);

    late.add(const Right([_copa, _liga]));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(opened, [_liga]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('push com o app fechado e nenhum álbum ativo: só o aviso', (tester) async {
    final late = StreamController<Either<Failure, List<AlbumEventDTO>>>.broadcast();
    addTearDown(late.close);
    final opened = await _pump(tester, const [], late: late);
    late.add(const Right([]));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(opened, isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  group('só os 2 mais novos + "Ver mais"', () {
    const copaVelha = AlbumEventDTO(id: 'ev3', title: 'Copa 2025', active: true, total: 30);
    const ligaVelha = AlbumEventDTO(id: 'ev4', title: 'Liga 2025', active: true, total: 30);
    const four = [_copa, _liga, copaVelha, ligaVelha];

    test('albumPickerView: 1, 2 e 5 álbuns; expandida mostra todos', () {
      bool none(String _) => false;
      final one = albumPickerView(const [_copa], expanded: false, hasPack: none);
      expect(one.visible, [_copa]);
      expect(one.canExpand, isFalse);
      final two = albumPickerView(const [_copa, _liga], expanded: false, hasPack: none);
      expect(two.visible.length, 2);
      expect(two.canExpand, isFalse);
      const five = [...four, AlbumEventDTO(id: 'ev5', title: 'Antigo', active: true)];
      final closed = albumPickerView(five, expanded: false, hasPack: none);
      expect(closed.visible, [_copa, _liga]);
      expect(closed.hidden, 3);
      expect(closed.canExpand, isTrue);
      final open = albumPickerView(five, expanded: true, hasPack: none);
      expect(open.visible.length, 5);
      expect(open.hidden, 0);
      expect(open.canExpand, isTrue);
    });

    test('albumPickerView: pacote num escondido conta, num visível não', () {
      final view = albumPickerView(four, expanded: false, hasPack: (id) => id == 'ev1' || id == 'ev4');
      expect(view.hiddenWithPack, 1);
    });

    testWidgets('4 álbuns: os 2 mais novos, "Ver mais" mostra os outros e abre o antigo', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final opened = await _pump(tester, four);
      expect(find.byKey(const ValueKey('album-picker-ev1')), findsOneWidget);
      expect(find.byKey(const ValueKey('album-picker-ev2')), findsOneWidget);
      expect(find.byKey(const ValueKey('album-picker-ev3')), findsNothing);
      expect(find.text('Ver mais álbuns (2)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('album-picker-more')));
      await tester.pump();
      expect(find.byKey(const ValueKey('album-picker-ev3')), findsOneWidget);
      expect(find.byKey(const ValueKey('album-picker-ev4')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Ver menos'),
        100,
        scrollable: find.descendant(of: find.byKey(const ValueKey('album-picker')), matching: find.byType(Scrollable)),
      );
      expect(find.text('Ver menos'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byKey(const ValueKey('album-picker-ev4')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('album-picker-ev4')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(opened, [ligaVelha]);
    });

    testWidgets('2 álbuns: sem o "Ver mais"', (tester) async {
      await _pump(tester, const [_copa, _liga]);
      expect(find.byKey(const ValueKey('album-picker-more')), findsNothing);
    });
  });
}
