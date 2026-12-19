import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_event_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_trade_widgets.dart';
import 'package:arena_soccer/features/album/presentation/widgets/pack_waiting_sheet.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';
import 'package:arena_soccer/features/referrals/domain/usecases/referral_usecases.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _stickers = [
  StickerDTO(id: 'a', number: 1),
  StickerDTO(id: 'b', number: 2),
  StickerDTO(id: 'c', number: 3),
];
const _album = UserAlbumDTO(counts: {'a': 2, 'b': 3, 'c': 1}, packs: 3);
const _event = AlbumEventDTO(id: 'ev', active: true, tradeSize: 2, tradesPerDay: 1);

/// Um stream por pacote (o doc `album_pacotes/{id}`).
class _UseCase implements AlbumUseCase {
  final stickers = StreamController<Either<Failure, List<StickerDTO>>>.broadcast();
  final album = StreamController<Either<Failure, UserAlbumDTO>>.broadcast();
  final packs = <String, StreamController<Either<Failure, AlbumPackDTO?>>>{};
  final watched = <String>[];

  StreamController<Either<Failure, AlbumPackDTO?>> pack(String id) =>
      packs.putIfAbsent(id, () => StreamController<Either<Failure, AlbumPackDTO?>>.broadcast());

  @override
  Stream<Either<Failure, List<AlbumEventDTO>>> watchActiveEvents() => Stream.value(const Right([_event]));

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => stickers.stream;

  @override
  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) => album.stream;

  @override
  Stream<Either<Failure, AlbumPackDTO?>> watchPack(String packId) {
    watched.add(packId);
    return pack(packId).stream;
  }

  @override
  Future<Either<Failure, String>> openPack({
    required String userId,
    required String eventId,
    required int opened,
    bool extra = false,
    List<String> trade = const [],
  }) async =>
      Right('${eventId}_${userId}_${opened + 1}');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.value(const Right([]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Referral implements WatchReferralUseCase {
  @override
  Stream<Either<Failure, ReferralDTO>> call(String uid) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Pendentes do aparelho em memória.
class _Prefs implements PreferencesService {
  final data = <String, List<String>>{};

  String _key(String uid, String eventId) => '$uid|$eventId';

  @override
  Future<List<String>> getPendingPacks(String uid, String eventId) async => [...?data[_key(uid, eventId)]];

  @override
  Future<void> addPendingPack(String uid, String eventId, String packId) async {
    final list = data.putIfAbsent(_key(uid, eventId), () => []);
    if (!list.contains(packId)) list.add(packId);
  }

  @override
  Future<void> removePendingPack(String uid, String eventId, String packId) async =>
      data[_key(uid, eventId)]?.remove(packId);

  List<String> pending() => data[_key('u1', 'ev')] ?? const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _opened = AlbumPackDTO(id: 'ev_u1_4', status: AlbumPackStatus.opened, stickers: ['a', 'b'], newOnes: ['b']);

Future<void> _tick() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<AlbumCubit> _started(_UseCase useCase, _Prefs prefs) async {
  final cubit = AlbumCubit(useCase, _Teams(), _Referral(), preferences: prefs);
  cubit.start(event: _event, userId: 'u1');
  await _tick();
  useCase.stickers.add(const Right(_stickers));
  useCase.album.add(const Right(_album));
  await _tick();
  return cubit;
}

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: child),
    );

void main() {
  test('troca: guarda o pendente; aberto = abertura; revelado sai da lista', () async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);

    await cubit.tradeDuplicates(['a', 'b']);
    expect(prefs.pending(), ['ev_u1_4']);
    expect(cubit.state.opening, isTrue);
    expect(cubit.state.tradeCount, 2);

    useCase.pack('ev_u1_4').add(const Right(AlbumPackDTO(id: 'ev_u1_4')));
    await _tick();
    expect(cubit.state.opening, isTrue, reason: 'ainda pedido');

    useCase.pack('ev_u1_4').add(const Right(_opened));
    await _tick();
    expect(cubit.state, isA<PackOpenedAlbumState>());
    expect((cubit.state as PackOpenedAlbumState).arrived, isFalse);
    expect(cubit.state.opening, isFalse);
    expect(prefs.pending(), ['ev_u1_4'], reason: 'só sai depois da animação');

    await cubit.revealed('ev_u1_4');
    expect(prefs.pending(), isEmpty);
  });

  test('pacote do dia também fica pendente até ser revelado', () async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);

    await cubit.openPack();
    expect(prefs.pending(), ['ev_u1_4']);
    expect(cubit.state.tradeCount, 0);
  });

  test('saiu antes do sorteio: o cubit novo mostra a abertura com "chegou"', () async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    final first = await _started(useCase, prefs);
    await first.tradeDuplicates(['a', 'b']);
    await first.close();
    expect(prefs.pending(), ['ev_u1_4']);

    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);
    expect(cubit.state.opening, isTrue, reason: 'retoma o pendente');
    expect(useCase.watched.last, 'ev_u1_4');

    useCase.pack('ev_u1_4').add(const Right(_opened));
    await _tick();
    expect(cubit.state, isA<PackOpenedAlbumState>());
    expect((cubit.state as PackOpenedAlbumState).arrived, isTrue);
    await cubit.revealed('ev_u1_4');
    expect(prefs.pending(), isEmpty);
  });

  test('vários pendentes: um por vez', () async {
    final useCase = _UseCase();
    final prefs = _Prefs()..data['u1|ev'] = ['p1', 'p2'];
    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);
    expect(useCase.watched, ['p1']);

    useCase.pack('p1').add(const Right(AlbumPackDTO(id: 'p1', status: AlbumPackStatus.opened)));
    await _tick();
    expect((cubit.state as PackOpenedAlbumState).pack.id, 'p1');
    await cubit.revealed('p1');
    await _tick();
    expect(useCase.watched, ['p1', 'p2']);
    expect(cubit.state.opening, isTrue);
  });

  test('pendente recusado: mostra a recusa uma vez e sai da lista', () async {
    final useCase = _UseCase();
    final prefs = _Prefs()..data['u1|ev'] = ['p1'];
    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);
    final states = <AlbumState>[];
    final sub = cubit.stream.listen(states.add);
    addTearDown(sub.cancel);

    useCase.pack('p1').add(const Right(AlbumPackDTO(id: 'p1', status: AlbumPackStatus.refused, refusal: 'limite_dia')));
    await _tick();
    expect(states.whereType<ErrorAlbumState>().single.refusal, 'limite_dia');
    expect(cubit.state.opening, isFalse);
    expect(prefs.pending(), isEmpty);
  });

  test('pendente sem o doc: sai da lista sem abertura', () async {
    final useCase = _UseCase();
    final prefs = _Prefs()..data['u1|ev'] = ['p1'];
    final cubit = await _started(useCase, prefs);
    addTearDown(cubit.close);

    useCase.pack('p1').add(const Right(null));
    await _tick();
    expect(cubit.state, isNot(isA<PackOpenedAlbumState>()));
    expect(cubit.state.opening, isFalse);
    expect(prefs.pending(), isEmpty);
  });

  testWidgets('confirmar a troca abre a espera; demora = aviso com "Fechar"', (tester) async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    late AlbumCubit cubit;
    await tester.runAsync(() async => cubit = await _started(useCase, prefs));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(BlocProvider<AlbumCubit>.value(
      value: cubit,
      child: const PackWaitingListener(slowAfter: Duration(seconds: 3), child: SizedBox.expand()),
    )));

    await tester.runAsync(() => cubit.tradeDuplicates(['a', 'b']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Preparando seu pacotinho…'), findsOneWidget);
    expect(find.text('Trocando 2 repetidas'), findsOneWidget);
    expect(find.byKey(const ValueKey('album-pack-waiting-close')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('album-pack-waiting-slow')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-pack-waiting-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('album-pack-waiting')), findsNothing);
    expect(cubit.state.opening, isTrue, reason: 'fechar a folha não cancela o pedido');
  });

  testWidgets('a espera fecha sozinha quando o pacote abre', (tester) async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    late AlbumCubit cubit;
    await tester.runAsync(() async => cubit = await _started(useCase, prefs));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(BlocProvider<AlbumCubit>.value(
      value: cubit,
      child: const PackWaitingListener(child: SizedBox.expand()),
    )));
    await tester.runAsync(() => cubit.tradeDuplicates(['a', 'b']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('album-pack-waiting')), findsOneWidget);

    await tester.runAsync(() async {
      useCase.pack('ev_u1_4').add(const Right(_opened));
      await _tick();
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(cubit.state, isA<PackOpenedAlbumState>());
    expect(find.byKey(const ValueKey('album-pack-waiting')), findsNothing);
  });

  test('selo da home: pendente no aparelho = "Abrir!" mesmo antes das 24 h', () async {
    final useCase = _UseCase();
    final prefs = _Prefs();
    final cubit = AlbumEventCubit(useCase, preferences: prefs)..follow('u1');
    addTearDown(cubit.close);
    await _tick();
    useCase.album.add(Right(UserAlbumDTO(packs: 1, lastPackAt: DateTime.now())));
    await _tick();
    expect(cubit.state.packAvailable, isFalse);

    prefs.data['u1|ev'] = ['p1'];
    await cubit.refresh();
    expect(cubit.state.packAvailable, isTrue);

    prefs.data['u1|ev'] = [];
    await cubit.refresh();
    expect(cubit.state.packAvailable, isFalse);
  });

  testWidgets('cartão da troca: progresso no lugar do botão durante o pedido', (tester) async {
    await tester.pumpWidget(_app(AlbumTradeCard(
      size: 2,
      distinctDuplicates: 3,
      tradesLeft: 1,
      opening: true,
      onStart: () {},
    )));
    expect(find.byKey(const ValueKey('album-trade-progress')), findsOneWidget);
    expect(find.byKey(const ValueKey('album-trade-start')), findsNothing);
    expect(find.text('Preparando o pacotinho…'), findsOneWidget);
  });
}
