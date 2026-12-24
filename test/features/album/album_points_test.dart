import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_cards.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_points.dart';
import 'package:arena_soccer/features/album/domain/repositories/album_repository_interface.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/album/domain/usecases/manage_album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/manage_album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/page/manage_album_page.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_points_widgets.dart';
import 'package:arena_soccer/features/album/presentation/widgets/sticker_card.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';
import 'package:arena_soccer/features/referrals/domain/usecases/referral_usecases.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

const _stickers = [
  StickerDTO(id: 'a', number: 1, name: 'Dudu', teamId: 't1', team: 'Lava Jato'),
  StickerDTO(id: 'b', number: 2, name: 'Ana', teamId: 't1', team: 'Lava Jato'),
  StickerDTO(id: 'r', number: 3, name: 'Zico', teamId: 't2', team: 'Colônia', rare: true),
];
const _event = AlbumEventDTO(
  id: 'ev',
  title: 'Copa',
  active: true,
  teamIds: ['t1', 't2'],
  teams: ['Lava Jato', 'Colônia'],
  pointsPerPack: 2,
  stickerCost: 10,
  rareCost: 30,
);
const _album = UserAlbumDTO(counts: {'a': 1}, points: 12);

class _UseCase implements AlbumUseCase {
  final stickers = StreamController<Either<Failure, List<StickerDTO>>>.broadcast();
  final album = StreamController<Either<Failure, UserAlbumDTO>>.broadcast();
  final redeemStream = StreamController<Either<Failure, AlbumRedeemDTO?>>.broadcast();
  final requests = <String>[];

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => stickers.stream;

  @override
  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) => album.stream;

  @override
  Future<Either<Failure, String>> redeem({
    required String userId,
    required String eventId,
    required String stickerId,
  }) async {
    requests.add(stickerId);
    return Right('r${requests.length}');
  }

  @override
  Stream<Either<Failure, AlbumRedeemDTO?>> watchRedeem(String redeemId) => redeemStream.stream;

  @override
  Stream<Either<Failure, AlbumPackDTO?>> watchPack(String packId) => const Stream.empty();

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

/// A rara tem brilho animado: sem `pumpAndSettle`.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: child),
    );

const _style = StickerStyle(accent: AppColors.primary);

Future<AlbumCubit> _startedCubit(_UseCase useCase, {Duration timeout = const Duration(seconds: 30)}) async {
  final cubit = AlbumCubit(useCase, _Teams(), _Referral(), redeemTimeout: timeout);
  cubit.start(event: _event, userId: 'u1');
  useCase.stickers.add(const Right(_stickers));
  useCase.album.add(const Right(_album));
  await _tick();
  return cubit;
}

void main() {
  test('DTOs: config do evento com faixas e padrões; saldo do álbum; pontos do pacote', () {
    AlbumEventDTO parse(Map<String, dynamic> data) => AlbumEventDTO.fromMap('ev', data);
    expect(parse({}).pointsOn, isFalse);
    expect(parse({}).stickerCost, 10);
    expect(parse({}).rareCost, 30);
    expect(parse({'pontosPorPacote': 3}).pointsPerPack, 3);
    expect(parse({'pontosPorPacote': 21}).pointsOn, isFalse);
    expect(parse({'custoFigurinha': 0}).stickerCost, 10);
    expect(parse({'custoFigurinha': 50, 'custoRara': 20}).rareCost, 50, reason: 'rara nunca abaixo da comum');
    final map = _event.toMap();
    expect(map['pontosPorPacote'], 2);
    expect(map['custoFigurinha'], 10);
    expect(map['custoRara'], 30);
    expect(AlbumEventDTO.fromMap('ev', map).pointsPerPack, 2, reason: 'o cache relê pelo toMap');

    expect(UserAlbumDTO.fromMap({'pontos': 7}).points, 7);
    expect(UserAlbumDTO.fromMap({'pontos': -3}).points, 0);
    expect(UserAlbumDTO.fromMap({}).points, 0);
  });

  test('domínio: preço, saldo, faltam e as que faltam por página', () {
    const points = AlbumPoints(_event, _album);
    expect(points.enabled, isTrue);
    expect(points.balance, 12);
    expect(points.costOf(_stickers[1]), 10);
    expect(points.costOf(_stickers[2]), 30);
    expect(points.canRedeem(_stickers[1]), isTrue);
    expect(points.canRedeem(_stickers[0]), isFalse, reason: 'já colada');
    expect(points.canRedeem(_stickers[2]), isFalse, reason: 'rara acima do saldo');
    expect(points.missingForCheapest, 0);
    expect(points.progressToCheapest, 1);
    const poor = AlbumPoints(_event, UserAlbumDTO(points: 4));
    expect(poor.missingForCheapest, 6);
    expect(poor.progressToCheapest, closeTo(0.4, 0.001));
    expect(const AlbumPoints(AlbumEventDTO(), _album).canRedeem(_stickers[1]), isFalse, reason: 'desligado');

    final missing = AlbumPoints.missing(_event, _stickers, _album);
    expect(missing.map((p) => p.teamId), ['t1', 't2']);
    expect(missing.first.stickers.map((s) => s.id), ['b']);
    expect(AlbumPoints.search(missing, 'zico').single.stickers.single.id, 'r');
    expect(AlbumPoints.search(missing, 'colonia').single.teamId, 't2');
    expect(AlbumPoints.search(missing, '2').single.stickers.single.id, 'b');
    expect(AlbumPoints.search(missing, 'xyz'), isEmpty);
  });

  test('cubit: resgate aberto vira a revelação; recusado traz o motivo', () async {
    final useCase = _UseCase();
    final cubit = await _startedCubit(useCase);
    addTearDown(cubit.close);

    await cubit.redeem(_stickers[2]);
    expect(useCase.requests, isEmpty, reason: 'rara acima do saldo não pede');
    await cubit.redeem(_stickers[1]);
    expect(useCase.requests, ['b']);
    expect(cubit.state.redeemStatus, RedeemStatus.waiting);
    await cubit.redeem(_stickers[1]);
    expect(useCase.requests, ['b'], reason: 'um resgate por vez');

    useCase.redeemStream.add(const Right(AlbumRedeemDTO(id: 'r1', stickerId: 'b')));
    await _tick();
    expect(cubit.state.redeemStatus, RedeemStatus.waiting, reason: 'ainda pedido');
    useCase.redeemStream.add(const Right(AlbumRedeemDTO(id: 'r1', status: AlbumPackStatus.opened, stickerId: 'b', cost: 10)));
    await _tick();
    expect(cubit.state, isA<StickerRedeemedAlbumState>());
    expect((cubit.state as StickerRedeemedAlbumState).redeemedSticker?.name, 'Ana');
    expect(cubit.state.redeemStatus, RedeemStatus.idle);

    await cubit.redeem(_stickers[1]);
    useCase.redeemStream.add(const Right(AlbumRedeemDTO(id: 'r2', status: AlbumPackStatus.refused, refusal: 'saldo')));
    await _tick();
    expect(cubit.state, isA<ErrorAlbumState>());
    expect((cubit.state as ErrorAlbumState).redeemRefusal, 'saldo');
    expect(cubit.state.redeemStatus, RedeemStatus.idle);
  });

  test('cubit: resgate demorado avisa; álbum encerrado não resgata', () async {
    final useCase = _UseCase();
    final cubit = await _startedCubit(useCase, timeout: const Duration(milliseconds: 10));
    addTearDown(cubit.close);
    await cubit.redeem(_stickers[1]);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(cubit.state.redeemStatus, RedeemStatus.slow);
    useCase.redeemStream.add(const Right(AlbumRedeemDTO(id: 'r1', status: AlbumPackStatus.opened, stickerId: 'b')));
    await _tick();
    expect(cubit.state, isA<StickerRedeemedAlbumState>(), reason: 'a figurinha chega depois do aviso');

    final archived = _UseCase();
    final readOnly = AlbumCubit(archived, _Teams(), _Referral());
    addTearDown(readOnly.close);
    readOnly.start(event: _event, userId: 'u1', readOnly: true);
    archived.stickers.add(const Right(_stickers));
    archived.album.add(const Right(_album));
    await _tick();
    await readOnly.redeem(_stickers[1]);
    expect(archived.requests, isEmpty);
  });

  testWidgets('faixa: saldo, "faltam", toque sem saldo avisa e com saldo escolhe', (tester) async {
    var chose = 0;
    await tester.pumpWidget(_app(AlbumPointsCard(
      points: const AlbumPoints(_event, UserAlbumDTO(points: 4)),
      onChoose: () => chose++,
    )));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Faltam 6 pts · +2 por pacote'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-points-choose')));
    await tester.pump();
    expect(chose, 0);
    expect(find.text('Faltam 6 pontos para essa figurinha.'), findsOneWidget);

    await tester.pumpWidget(_app(AlbumPointsCard(points: const AlbumPoints(_event, _album), onChoose: () => chose++)));
    expect(find.text('Troca liberada · +2 por pacote'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-points-choose')));
    expect(chose, 1);
  });

  testWidgets('faixa: vídeo de pontos no lugar do "Trocar" apagado; com saldo, o "Trocar"', (tester) async {
    const videoEvent = AlbumEventDTO(id: 'ev', pointsPerPack: 2, stickerCost: 10, pointsPerVideo: 5);
    var watched = 0;
    await tester.pumpWidget(_app(AlbumPointsCard(
      points: const AlbumPoints(videoEvent, UserAlbumDTO(points: 4)),
      onChoose: () {},
      onWatchVideo: () => watched++,
      videosLeft: 2,
    )));
    expect(find.byKey(const ValueKey('album-points-choose')), findsNothing);
    expect(find.text('Assista e ganhe +5 pts · 2 hoje'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-points-video')));
    expect(watched, 1);

    // Esperando o servidor: ocupado e a mensagem.
    await tester.pumpWidget(_app(AlbumPointsCard(
      points: const AlbumPoints(videoEvent, UserAlbumDTO(points: 4)),
      onChoose: () {},
      onWatchVideo: () => watched++,
      videosLeft: 1,
      videoStatus: VideoRewardStatus.waiting,
    )));
    expect(find.text('Somando seus pontos…'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-points-video')));
    expect(watched, 1);

    // Sem vídeos hoje, ou com saldo: o "Trocar" de sempre.
    await tester.pumpWidget(_app(AlbumPointsCard(
      points: const AlbumPoints(videoEvent, UserAlbumDTO(points: 4)),
      onChoose: () {},
      onWatchVideo: () {},
    )));
    expect(find.byKey(const ValueKey('album-points-video')), findsNothing);
    await tester.pumpWidget(_app(AlbumPointsCard(
      points: const AlbumPoints(videoEvent, UserAlbumDTO(points: 12)),
      onChoose: () {},
      onWatchVideo: () {},
      videosLeft: 2,
    )));
    expect(find.byKey(const ValueKey('album-points-video')), findsNothing);
    expect(find.byKey(const ValueKey('album-points-choose')), findsOneWidget);
    // Álbum completo ou sem pontos por vídeo: nada de vídeo.
    expect(const AlbumPoints(videoEvent, UserAlbumDTO(complete: true)).canEarnByVideo, isFalse);
    expect(const AlbumPoints(_event, UserAlbumDTO()).canEarnByVideo, isFalse);
  });

  testWidgets('folha: "Assistir vídeo" no topo fecha a folha e começa o vídeo', (tester) async {
    const videoEvent = AlbumEventDTO(id: 'ev', pointsPerPack: 2, stickerCost: 10, pointsPerVideo: 5);
    var watched = 0;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => showRedeemStickerSheet(
          context,
          points: const AlbumPoints(videoEvent, _album),
          stickers: _stickers,
          styleOf: (_) => _style,
          onRedeem: (_) {},
          onWatchVideo: () => watched++,
        ),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await _settle(tester);
    expect(find.text('Assistir vídeo · +5 pts'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('album-redeem-video')));
    await _settle(tester);
    expect(watched, 1);
    expect(find.byKey(const ValueKey('album-redeem-video')), findsNothing);
  });

  testWidgets('faixa: 320 px com saldo de 3 dígitos não estoura e fica baixa', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(Padding(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: AlbumPointsCard(
        points: const AlbumPoints(_event, UserAlbumDTO(points: 999)),
        busy: true,
        onChoose: () {},
      ),
    )));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey('album-points-card'))).height, lessThan(80));
  });

  testWidgets('faixa: 320 px com a pílula do vídeo não estoura', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(Padding(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: AlbumPointsCard(
        points: const AlbumPoints(AlbumEventDTO(id: 'ev', pointsPerPack: 2, pointsPerVideo: 50), UserAlbumDTO(points: 4)),
        onChoose: () {},
        onWatchVideo: () {},
        videosLeft: 10,
      ),
    )));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey('album-points-card'))).height, lessThan(80));
  });

  testWidgets('prévia da faixa sob o cartão do pacotinho', (tester) async {
    Future<void> font(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final file = File(path);
        if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
      await loader.load();
    }

    await tester.runAsync(() async {
      await font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    Directory('build/album_points_previews').createSync(recursive: true);
    tester.view.physicalSize = const Size(720, 640);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final cases = {
      'sem_saldo': (const UserAlbumDTO(points: 4), false, false),
      'pronto': (_album, false, false),
      'ocupado': (_album, true, false),
      'video': (const UserAlbumDTO(points: 4), false, true),
    };
    for (final entry in cases.entries) {
      final key = GlobalKey();
      await tester.pumpWidget(KeyedSubtree(
        key: UniqueKey(),
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pt'),
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Scaffold(
              backgroundColor: AppColors.background,
              body: Padding(
                padding: const EdgeInsets.all(AppSizes.s16),
                child: Column(
                  children: [
                    PackCard(available: false, opening: false, onOpen: () {}, nextPackAt: DateTime.now().add(const Duration(hours: 5))),
                    const SizedBox(height: AppSizes.s8),
                    AlbumPointsCard(
                      points: AlbumPoints(_event.copyWith(pointsPerVideo: 5), entry.value.$1),
                      busy: entry.value.$2,
                      onChoose: () {},
                      onWatchVideo: entry.value.$3 ? () {} : null,
                      videosLeft: entry.value.$3 ? 3 : 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      File('build/album_points_previews/${entry.key}.png').writeAsBytesSync(png!);
    }
  }, skip: Platform.environment['ALBUM_POINTS_PREVIEW'] != '1');

  testWidgets('folha: só as que faltam, cara acima do saldo apagada e a confirmação', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    StickerDTO? redeemed;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => showRedeemStickerSheet(
          context,
          points: const AlbumPoints(_event, _album),
          stickers: _stickers,
          styleOf: (_) => _style,
          onRedeem: (s) => redeemed = s,
        ),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await _settle(tester);

    expect(find.byKey(const ValueKey('album-redeem-a')), findsNothing, reason: 'já colada');
    expect(find.byKey(const ValueKey('album-redeem-b')), findsOneWidget);
    final rare = tester.widget<Opacity>(
        find.descendant(of: find.byKey(const ValueKey('album-redeem-r')), matching: find.byType(Opacity)).first);
    expect(rare.opacity, lessThan(1));

    await tester.tap(find.byKey(const ValueKey('album-redeem-r')));
    await tester.pump();
    expect(redeemed, isNull);
    expect(find.text('Faltam 18 pontos para essa figurinha.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('album-redeem-b')));
    await _settle(tester);
    expect(find.text('Trocar 10 pontos pela figurinha #2 Ana?'), findsOneWidget);
    await tester.tap(find.text('Trocar').last);
    await _settle(tester);
    expect(redeemed?.id, 'b');
  });

  testWidgets('admin: −/+ dos pontos por pacote e os preços', (tester) async {
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _ManageRepo();
    final cubit = ManageAlbumCubit(ManageAlbumUseCase(repo, _Storage()), _Teams(), _Squads(), _Championships());
    addTearDown(cubit.close);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<ManageAlbumCubit>.value(value: cubit),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: ManageAlbumPage(),
      ),
    ));
    await tester.pumpAndSettle();
    cubit.edit(const AlbumEventDTO(id: 'ev', title: 'Copa', teamIds: ['t1'], teams: ['Lava Jato']));
    await tester.pumpAndSettle();

    expect(find.text('PONTOS DE TROCA'), findsOneWidget);
    expect(find.byKey(const ValueKey('album-points-cost-value')), findsNothing, reason: 'desligado');
    await tester.ensureVisible(find.byKey(const ValueKey('album-points-pack-more')));
    await tester.tap(find.byKey(const ValueKey('album-points-pack-more')));
    await tester.pumpAndSettle();
    expect(repo.saved.last.pointsPerPack, 1);

    await tester.ensureVisible(find.byKey(const ValueKey('album-points-cost-more')));
    await tester.tap(find.byKey(const ValueKey('album-points-cost-more')));
    await tester.pumpAndSettle();
    expect(repo.saved.last.stickerCost, 15);

    await tester.ensureVisible(find.byKey(const ValueKey('album-points-rare-less')));
    await tester.tap(find.byKey(const ValueKey('album-points-rare-less')));
    await tester.pumpAndSettle();
    expect(repo.saved.last.rareCost, 25);
  });

  testWidgets('aberto pela capa: já no editor do evento e o voltar sai da tela', (tester) async {
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = ManageAlbumCubit(ManageAlbumUseCase(_ManageRepo(), _Storage()), _Teams(), _Squads(), _Championships());
    addTearDown(cubit.close);
    const event = AlbumEventDTO(id: 'ev', title: 'Copa Teste', teamIds: ['t1'], teams: ['Lava Jato']);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<ManageAlbumCubit>.value(value: cubit),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute<void>(builder: (_) => const ManageAlbumPage(initialEvent: event))),
            child: const Text('capa'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('capa'));
    await tester.pumpAndSettle();
    expect(cubit.state.editing?.id, 'ev');
    expect(find.text('PONTOS DE TROCA'), findsOneWidget);

    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('capa'), findsOneWidget, reason: 'voltou para a capa, sem passar pela lista');
  });

  testWidgets('admin: tocar no número e digitar o valor (inválido não grava, fora da faixa ajusta)', (tester) async {
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _ManageRepo();
    final cubit = ManageAlbumCubit(ManageAlbumUseCase(repo, _Storage()), _Teams(), _Squads(), _Championships());
    addTearDown(cubit.close);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<ManageAlbumCubit>.value(value: cubit),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: ManageAlbumPage(),
      ),
    ));
    await tester.pumpAndSettle();
    cubit.edit(const AlbumEventDTO(id: 'ev', title: 'Copa', teamIds: ['t1'], teams: ['Lava Jato'], pointsPerPack: 2));
    await tester.pumpAndSettle();

    Future<void> type(String key, String text) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(find.textContaining('De '), findsWidgets);
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.text('SALVAR').last);
      await tester.pumpAndSettle();
    }

    await type('album-points-cost-value', '37');
    expect(repo.saved.last.stickerCost, 37);

    await type('album-points-rare-value', '9999');
    expect(repo.saved.last.rareCost, AlbumEventDTO.maxRareCost);

    final before = repo.saved.length;
    await type('album-points-pack-value', '');
    expect(repo.saved.length, before, reason: 'vazio não grava');
    expect(find.textContaining('Digite um número de 0 a'), findsOneWidget);
  });
}

class _ManageRepo implements IAlbumRepository {
  final saved = <AlbumEventDTO>[];

  @override
  Stream<Either<Failure, List<AlbumEventDTO>>> watchEvents() => Stream.value(const Right([]));

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => Stream.value(const Right([]));

  @override
  Future<Either<Failure, String>> saveEvent(AlbumEventDTO event) async {
    saved.add(event);
    return Right(event.id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements StorageUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Squads implements WatchTeamPlayersUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Championships implements GetSeasonChampionshipsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
