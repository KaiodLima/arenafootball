import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/background_remover.dart';
import 'package:arena_soccer/core/services/cutout_cache.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/usecases/save_player_cutout_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/player_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/player_cutout_usecase.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/player_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_controls.dart';

class _FakeRemover implements BackgroundRemover {
  int calls = 0;
  Uint8List? result;
  Uint8List? ready;

  /// Simula o plugin nativo ausente (hot restart sem o build novo).
  bool throwMissing = false;

  @override
  bool unavailable = false;

  _FakeRemover([this.result]);

  @override
  Future<Uint8List?> remove(Uint8List bytes) async {
    calls++;
    if (throwMissing) throw MissingPluginException('vision#closeSelfieSegmenter');
    return result;
  }

  @override
  Future<Uint8List?> alreadyCutout(Uint8List bytes) async => ready;
}

class _FakeLoader extends ImageBytesLoader {
  final loaded = <String>[];

  @override
  Future<Uint8List?> load(String source) async {
    loaded.add(source);
    return Uint8List.fromList([1, 2, 3]);
  }
}

class _FakeSave implements SavePlayerCutoutUseCase {
  final saved = <(String, String, String)>[];

  @override
  Future<Either<Failure, String>> call({
    required String playerId,
    required File cutout,
    required String source,
    String? season,
  }) async {
    saved.add((playerId, cutout.path, source));
    return const Right('https://storage/recorte.png');
  }
}

void main() {
  late Directory dir;
  late _FakeRemover remover;
  late _FakeLoader loader;
  late _FakeSave save;
  late PlayerCutoutUseCase useCase;
  final png = Uint8List.fromList([9, 9, 9]);
  const photo = 'https://example.com/foto.jpg';

  setUp(() {
    dir = Directory.systemTemp.createTempSync('recortes');
    remover = _FakeRemover(png);
    loader = _FakeLoader();
    save = _FakeSave();
    useCase = PlayerCutoutUseCase(remover, CutoutCache(() async => dir), loader, save);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('recorte guardado e válido: usa direto, sem processar', () async {
    const player =
        PlayerDTO(id: 'p1', name: 'R', team: '', imageUrl: photo, cutoutUrl: 'https://x/r.png', cutoutOf: photo);
    expect(player.hasValidCutout, isTrue);
    final result = await useCase(PlayerCutoutRequest.of(player, season: '2026', canSave: true));
    expect(result.right, const PlayerCutout('https://x/r.png'));
    expect(remover.calls, 0);
    expect(loader.loaded, isEmpty);
  });

  test('recorte velho (recorteDe de outra foto) é refeito e enviado por quem pode', () async {
    const player = PlayerDTO(
        id: 'p1', name: 'R', team: '', imageUrl: photo, cutoutUrl: 'https://x/r.png', cutoutOf: 'https://velha.jpg');
    expect(player.hasValidCutout, isFalse);
    final request = PlayerCutoutRequest.of(player, season: '2026', canSave: true);
    final result = await useCase(request);
    expect(remover.calls, 1);
    expect(result.right.uploadPending, isTrue);
    expect(File(result.right.source).readAsBytesSync(), png);
    final uploaded = await useCase.upload(request, result.right.source);
    expect(uploaded.right, 'https://storage/recorte.png');
    expect(save.saved.single.$1, 'p1');
    expect(save.saved.single.$3, photo);
  });

  test('cache no aparelho pela URL: abrir de novo não reprocessa; foto nova reprocessa', () async {
    const request = PlayerCutoutRequest(photoUrl: photo, playerId: 'p1');
    final first = await useCase(request);
    final second = await useCase(request);
    expect(remover.calls, 1);
    expect(second.right.source, first.right.source);
    await useCase(const PlayerCutoutRequest(photoUrl: 'https://example.com/nova.jpg', playerId: 'p1'));
    expect(remover.calls, 2);
    expect(CutoutCache.keyOf(photo), CutoutCache.keyOf(photo));
    expect(CutoutCache.keyOf(photo), isNot(CutoutCache.keyOf('https://example.com/nova.jpg')));
  });

  test('sem permissão: só no aparelho', () async {
    const request = PlayerCutoutRequest(photoUrl: photo, playerId: 'p1');
    final result = await useCase(request);
    expect(result.right.uploadPending, isFalse);
    expect((await useCase.upload(request, result.right.source)).isLeft, isTrue);
    expect(save.saved, isEmpty);
  });

  test('falha do recorte ou sem foto: Left (a arte usa a foto normal)', () async {
    remover.result = null;
    expect((await useCase(const PlayerCutoutRequest(photoUrl: photo))).isLeft, isTrue);
    expect((await useCase(const PlayerCutoutRequest(photoUrl: ''))).isLeft, isTrue);
  });

  test('foto da galeria: PNG sem fundo vale como recorte, sem o modelo', () async {
    remover.ready = Uint8List.fromList([7]);
    final result = await useCase.local('/tmp/galeria.png');
    expect(result.isRight, isTrue);
    expect(remover.calls, 0);
    expect(File(result.right).readAsBytesSync(), [7]);
  });

  test('quem pode gravar o recorte: admin, atleta, dono e organizador', () {
    const player = PlayerDTO(
      id: 'p1',
      name: 'R',
      team: 'A',
      teamId: 'tA',
      userId: 'u1',
      enrollments: [PlayerEnrollment(championshipId: 7, teamId: 'tB', team: 'B', goals: 0)],
      hasEnrollmentField: true,
    );
    bool can({bool admin = false, String uid = '', String owned = '', Set<int> orgs = const {}}) => canSavePlayerCutout(
          player: player,
          isAdmin: admin,
          uid: uid,
          ownsTeam: (id, _) => id.isNotEmpty && id == owned,
          organizerChampionships: orgs,
        );
    expect(can(admin: true), isTrue);
    expect(can(uid: 'u1'), isTrue);
    expect(can(owned: 'tA'), isTrue);
    expect(can(owned: 'tB'), isTrue);
    expect(can(orgs: {7}), isTrue);
    expect(can(uid: 'u2', owned: 'tC', orgs: {8}), isFalse);
  });

  test('composição: PNG sem fundo de verdade é detectado e cortado na pessoa', () {
    final fixture = File('test/fixtures/athlete_cutout.png').readAsBytesSync();
    expect(CutoutComposer.isTransparentPng(fixture), isTrue);
    // Foto sem transparência (JPEG): não é recorte.
    final opaque = img.encodeJpg(img.Image(width: 40, height: 40)..clear(img.ColorRgb8(200, 10, 10)));
    expect(CutoutComposer.isTransparentPng(opaque), isFalse);
    // Pessoa opaca no meio de um PNG 100×100 transparente → cortada nela (+ margem).
    final person = img.Image(width: 100, height: 100, numChannels: 4);
    img.fillRect(person, x1: 30, y1: 20, x2: 69, y2: 99, color: img.ColorRgba8(10, 200, 10, 255));
    final cutout = img.decodePng(CutoutComposer.trim(person)!)!;
    expect(cutout.width, inInclusiveRange(40, 50));
    expect(cutout.height, inInclusiveRange(80, 86));
    expect(cutout.getPixel(0, 0).a, 0);
    // Nada opaco: sem recorte.
    expect(CutoutComposer.trim(img.Image(width: 100, height: 100, numChannels: 4)), isNull);
  });

  test('cubit: "Recortando…", troca pelo recorte e a chave "Sem fundo"', () async {
    final cubit =
        PlayerArtCubit(const PlayerArtData(name: 'R', team: ArtTeam(name: 'A'), photoUrl: photo), cutouts: useCase);
    final busy = <bool>[];
    final sub = cubit.stream.listen((s) => busy.add(s.cutoutBusy));
    await cubit.startCutout(const PlayerCutoutRequest(photoUrl: photo, playerId: 'p1'));
    await Future<void>.delayed(Duration.zero);
    expect(busy, [true, false]);
    expect(cubit.state.activeCutout, isNotNull);
    cubit.toggleCutout(false);
    expect(cubit.state.activeCutout, isNull);
    cubit.toggleCutout(true);
    // Falha: fica sem recorte (a foto normal).
    remover.result = null;
    await cubit.startCutout(const PlayerCutoutRequest(photoUrl: 'https://example.com/outra.jpg'));
    expect(cubit.state.cutout, isNull);
    expect(cubit.state.cutoutBusy, isFalse);
    await sub.cancel();
    await cubit.close();
  });

  test('plugin nativo ausente (MissingPluginException): foto normal, sem exceção, indisponível', () async {
    remover.throwMissing = true;
    final result = await useCase(const PlayerCutoutRequest(photoUrl: photo, playerId: 'p1'));
    expect(result.isLeft, isTrue);
    expect(PlayerCutoutUseCase.isUnavailable(result.left), isTrue);
    // Na sessão, não tenta de novo.
    await useCase(const PlayerCutoutRequest(photoUrl: 'https://example.com/outra.jpg'));
    expect(remover.calls, 1);
  });

  test('simulador (unsupported): nem processa; a chave "Sem fundo" fica desabilitada', () async {
    remover.unavailable = true;
    final cubit =
        PlayerArtCubit(const PlayerArtData(name: 'R', team: ArtTeam(name: 'A'), photoUrl: photo), cutouts: useCase);
    await cubit.startCutout(const PlayerCutoutRequest(photoUrl: photo, playerId: 'p1'));
    expect(remover.calls, 0);
    expect(cubit.state.cutout, isNull);
    expect(cubit.state.activeCutout, isNull);
    expect(cubit.state.cutoutBusy, isFalse);
    expect(cubit.state.cutoutUnavailable, isTrue);
    await cubit.close();
  });

  test('falha comum (não achou ninguém) não marca indisponível', () async {
    remover.result = null;
    final result = await useCase(const PlayerCutoutRequest(photoUrl: photo));
    expect(PlayerCutoutUseCase.isUnavailable(result.left), isFalse);
  });

  testWidgets('chave "Sem fundo" desabilitada com a dica quando indisponível', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ArtCutoutSwitch(
          label: 'Sem fundo',
          subtitle: 'Recorte indisponível neste aparelho',
          value: true,
          available: false,
          busy: false,
          onChanged: (_) {},
        ),
      ),
    ));
    expect(find.text('Recorte indisponível neste aparelho'), findsOneWidget);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.onChanged, isNull);
    expect(tile.value, isFalse);
  });

  group('canal nativo arena/background_remover', () {
    const channel = MethodChannel('arena/background_remover_teste');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final photoJpeg = img.encodeJpg(img.Image(width: 60, height: 80)..clear(img.ColorRgb8(120, 120, 120)));
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('PNG do nativo → recorte cortado na pessoa', () async {
      final fixture = File('test/fixtures/athlete_cutout.png').readAsBytesSync();
      final padded = img.Image(width: 600, height: 900, numChannels: 4);
      img.compositeImage(padded, img.decodePng(fixture)!, dstX: 100, dstY: 60);
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'removeBackground');
        expect((call.arguments as Map)['bytes'], isA<Uint8List>());
        return img.encodePng(padded);
      });
      final remover = DeviceBackgroundRemover(channel: channel);
      final png = await remover.remove(photoJpeg);
      final cutout = img.decodePng(png!)!;
      expect(cutout.height, lessThanOrEqualTo(cutoutMaxSide));
      expect(cutout.width, lessThan(600));
      expect(remover.unavailable, isFalse);
    });

    test('unsupported (simulador, iOS < 17, Android sem modelo) → nulo e indisponível', () async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls++;
        throw PlatformException(code: 'unsupported', message: 'simulador', details: 'simulator');
      });
      final remover = DeviceBackgroundRemover(channel: channel);
      expect(await remover.remove(photoJpeg), isNull);
      expect(remover.unavailable, isTrue);
      // Não tenta de novo na sessão.
      expect(await remover.remove(photoJpeg), isNull);
      expect(calls, 1);
    });

    test('canal ausente (MissingPluginException) → nulo, sem exceção', () async {
      final remover = DeviceBackgroundRemover(channel: channel);
      expect(await remover.remove(photoJpeg), isNull);
      expect(remover.unavailable, isTrue);
    });

    test('ninguém na foto → nulo, mas segue disponível', () async {
      messenger.setMockMethodCallHandler(channel, (call) async => throw PlatformException(code: 'no_subject'));
      final remover = DeviceBackgroundRemover(channel: channel);
      expect(await remover.remove(photoJpeg), isNull);
      expect(remover.unavailable, isFalse);
    });
  });
}
