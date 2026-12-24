// Arte de comemoração dos títulos do atleta (aba Títulos).
// Prévia em PNG fora do CI:
//   TITLE_ART_PREVIEW=1 flutter test test/features/share_art/title_art_test.dart
//   → build/title_art_previews/ (ART_CASE filtra; ART_PALETTE muda a paleta)

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_photo_framing.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/title_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/title_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/title_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/title/title_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

const _player =
    PlayerDTO(id: 'p1', name: 'Eduardo Santos', team: 'Lava Jato', teamId: 't1', imageUrl: 'https://img/p1.jpg');

const _champion = AthleteTitle(
  kind: AthleteTitleKind.champion,
  season: '2025',
  championship: 'Copa Floresta de Futsal',
  championshipId: 11,
  logoUrl: 'memoria://logo',
  team: 'Lava Jato',
  crestUrl: 'memoria://escuro',
  primaryColor: '#0D47A1',
  secondaryColor: '#FFC107',
);

ArtTeam _team(String name, String crest, String primary, String secondary) =>
    ArtTeam(name: name, crestUrl: crest, primaryColor: primary, secondaryColor: secondary);

/// Casos da prévia: o tipo do título, o time e se tem foto/recorte.
final _cases = <String, (TitleArtData, bool, bool)>{
  'campeao_recorte': (
    TitleArtData(
      kind: AthleteTitleKind.champion,
      name: 'Eduardo Santos',
      photoUrl: 'memoria://foto',
      team: _team('Lava Jato', 'memoria://escuro', '#0D47A1', '#FFC107'),
      championship: 'Copa Floresta de Futsal',
      championshipLogos: const ['memoria://logo'],
      season: '2025',
      link: 'https://arenasoccerflutter.web.app/atleta/2025/p1',
    ),
    true,
    true
  ),
  'vice_foto': (
    TitleArtData(
      kind: AthleteTitleKind.runnerUp,
      name: 'Eduardo Santos',
      photoUrl: 'memoria://foto',
      team: _team('Associação Atlética Branca', 'memoria://claro', '#FFFFFF', '#111111'),
      championship: 'Campeonato Intermunicipal de Santo Inácio',
      season: '2024',
      link: 'https://arenasoccerflutter.web.app/atleta/2024/p1',
    ),
    true,
    false
  ),
  'artilheiro_semfoto': (
    TitleArtData(
      kind: AthleteTitleKind.topScorer,
      name: 'Dudu',
      team: const ArtTeam(name: 'Sem Cor FC'),
      championship: 'Copa Verão',
      season: '2025',
      value: 12,
    ),
    false,
    false
  ),
  'assistencias_recorte': (
    TitleArtData(
      kind: AthleteTitleKind.topAssists,
      name: 'Carlos Eduardo de Souza Lima',
      photoUrl: 'memoria://foto',
      team: _team('Amarelo EC', 'memoria://amarelo', '#FDD835', '#1B5E20'),
      championship: 'Copa Floresta de Futsal',
      championshipLogos: const ['memoria://logo'],
      season: '2025',
      value: 8,
    ),
    true,
    true
  ),
  'craque_foto': (
    TitleArtData(
      kind: AthleteTitleKind.bestPlayer,
      name: 'Eduardo Santos',
      photoUrl: 'memoria://foto',
      team: _team('Lava Jato', 'memoria://escuro', '#0D47A1', '#FFC107'),
      season: '2025',
      value: 5,
    ),
    true,
    false
  ),
};

Color? _hex(String hex) => hex.isEmpty ? null : Color(int.parse('FF${hex.substring(1)}', radix: 16));

Future<MemoryImage> _crest(String primary, String secondary) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final shield = Path()
    ..moveTo(20, 16)
    ..lineTo(236, 16)
    ..lineTo(236, 130)
    ..quadraticBezierTo(236, 210, 128, 244)
    ..quadraticBezierTo(20, 210, 20, 130)
    ..close();
  canvas.save();
  canvas.clipPath(shield);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 256, 256), Paint()..color = _hex(primary)!);
  canvas.drawRect(const Rect.fromLTWH(98, 0, 60, 256), Paint()..color = _hex(secondary)!);
  canvas.restore();
  canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..color = const Color(0xFF111111));
  final image = await recorder.endRecording().toImage(256, 256);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(bytes!.buffer.asUint8List());
}

Future<MemoryImage> _photo() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 300, 400), Paint()..color = const Color(0xFF9AA4AE));
  canvas.drawCircle(const Offset(150, 150), 70, Paint()..color = const Color(0xFFC68E6A));
  canvas.drawOval(const Rect.fromLTWH(30, 240, 240, 260), Paint()..color = const Color(0xFF263238));
  final image = await recorder.endRecording().toImage(300, 400);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(bytes!.buffer.asUint8List());
}

Future<MemoryImage> _logo() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawCircle(const Offset(64, 64), 62, Paint()..color = const Color(0xFFC9A227));
  canvas.drawCircle(const Offset(64, 64), 52, Paint()..color = const Color(0xFF1B5E20));
  final image = await recorder.endRecording().toImage(128, 128);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(bytes!.buffer.asUint8List());
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  final l10n = AppLocalizationsPt();

  test('o título de campeão leva o escudo e as cores do pódio', () {
    const championship = ChampionshipDTO(
      id: 'c',
      title: 'Copa',
      championshipId: 11,
      closed: true,
      champion: ChampionshipPodiumTeam(
          teamId: 't1', name: 'Lava Jato', imageUrl: 'https://img/lj.png', primaryColor: '#0D47A1'),
    );
    final titles = AthleteTitles.of([
      SeasonTitleInput(season: '2025', player: _player, championships: const [championship], leaders: const {}),
    ]);
    expect(titles.single.kind, AthleteTitleKind.champion);
    expect(titles.single.crestUrl, 'https://img/lj.png');
    expect(titles.single.primaryColor, '#0D47A1');
  });

  test('TitleArtData: time do pódio, senão o do perfil pelo nome, e o link do atleta', () {
    final podium = TitleArtData.of(title: _champion, player: _player);
    expect(podium.team.crestUrl, 'memoria://escuro');
    expect(podium.link, 'https://arenasoccerflutter.web.app/atleta/2025/p1');
    expect(podium.championshipLogos, ['memoria://logo']);

    const scorer = AthleteTitle(kind: AthleteTitleKind.topScorer, season: '2025', team: 'Lava Jato', value: 9);
    const profile = TeamDTO(id: 't1', name: 'Lava Jato', imageUrl: 'https://img/lj.png', primaryColor: '#B71C1C');
    final fromProfile = TitleArtData.of(title: scorer, player: _player, profileTeam: profile);
    expect(fromProfile.team.crestUrl, 'https://img/lj.png');
    expect(fromProfile.team.primaryColor, '#B71C1C');

    const other = AthleteTitle(kind: AthleteTitleKind.topScorer, season: '2024', team: 'Outro Time');
    final onlyName = TitleArtData.of(title: other, player: _player, profileTeam: profile);
    expect(onlyName.team.name, 'Outro Time');
    expect(onlyName.team.crestUrl, isEmpty);
  });

  test('textos por tipo e o texto de compartilhar', () {
    TitleArtTexts texts(AthleteTitleKind kind, {int value = 0}) => TitleArtTexts.of(
        l10n, TitleArtData(kind: kind, name: 'Dudu', team: const ArtTeam(name: 'LJ'), season: '2025', value: value));
    expect(texts(AthleteTitleKind.champion).headline, 'CAMPEÃO!');
    expect(texts(AthleteTitleKind.champion).numbers, isEmpty);
    expect(texts(AthleteTitleKind.runnerUp).headline, 'VICE-CAMPEÃO');
    expect(texts(AthleteTitleKind.topScorer, value: 12).numbers, '12 GOLS');
    expect(texts(AthleteTitleKind.topAssists, value: 8).numbers, '8 ASSISTÊNCIAS');
    expect(texts(AthleteTitleKind.bestPlayer, value: 5).numbers, '5× ELEITO');
    expect(texts(AthleteTitleKind.bestPlayer).season, 'TEMPORADA 2025');

    final share = titleShareText(l10n, TitleArtData.of(title: _champion, player: _player));
    expect(share, startsWith('🏆 Campeão — Copa Floresta de Futsal · Temporada 2025!'));
    expect(share, endsWith('https://arenasoccerflutter.web.app/atleta/2025/p1'));
    expect(TitleArtTemplate.poster.supportsCutout, isFalse);
    expect(TitleArtTemplate.trophy.supportsCutout, isTrue);
  });

  testWidgets('os 3 modelos nos 4 formatos sem estouro (todos os casos)', (tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (data, _, withCutout) in _cases.values) {
      for (final template in TitleArtTemplate.values) {
        for (final format in ArtFormat.values) {
          await tester.pumpWidget(MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pt'),
            home: Align(
              alignment: Alignment.topLeft,
              child: ArtPhotoFramingScope(
                framing: ArtPhotoFraming.centered,
                cutout: withCutout ? 'memoria://recorte' : null,
                child: TitleArt(data: data, template: template, format: format, showQr: true),
              ),
            ),
          ));
          // Imagens de rede/memória falham no teste: só importa o layout.
          final error = tester.takeException();
          expect(error is FlutterError && error.toString().contains('overflowed'), isFalse,
              reason: '${data.kind.name}/${template.name}/${format.name}');
        }
      }
    }
  });

  testWidgets('prévias PNG', (tester) async {
    await tester.runAsync(() async {
      await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
      await _font('BarlowCondensed', [
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-SemiBold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-Bold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-ExtraBoldItalic.ttf',
      ]);
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    tester.view.physicalSize = const Size(2000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final crests = <String, MemoryImage>{
      'memoria://escuro': (await tester.runAsync(() => _crest('#0D47A1', '#FFC107')))!,
      'memoria://claro': (await tester.runAsync(() => _crest('#FFFFFF', '#111111')))!,
      'memoria://amarelo': (await tester.runAsync(() => _crest('#FDD835', '#1B5E20')))!,
    };
    final photo = (await tester.runAsync(_photo))!;
    final logo = (await tester.runAsync(_logo))!;
    final cutout = MemoryImage(File('test/fixtures/athlete_cutout.png').readAsBytesSync());
    final previousCrest = ArtTeamCrest.providerFor;
    final previousPhoto = ArtPlayerPhoto.providerFor;
    final previousLogo = ArtChampionshipLogo.providerFor;
    final previousCutout = ArtPlayerCutout.providerFor;
    ArtTeamCrest.providerFor = (url) => crests[url] ?? logo;
    ArtPlayerPhoto.providerFor = (_) => photo;
    ArtChampionshipLogo.providerFor = (_) => logo;
    ArtPlayerCutout.providerFor = (_) => cutout;
    addTearDown(() {
      ArtTeamCrest.providerFor = previousCrest;
      ArtPlayerPhoto.providerFor = previousPhoto;
      ArtChampionshipLogo.providerFor = previousLogo;
      ArtPlayerCutout.providerFor = previousCutout;
    });
    final dir = Directory('build/title_art_previews')..createSync(recursive: true);
    final palette = ArtPalette.values.firstWhere((p) => p.name == (Platform.environment['ART_PALETTE'] ?? 'teams'));
    final only = Platform.environment['ART_CASE'];
    Widget app(Widget child) => MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(
              backgroundColor: const Color(0xFF808080), body: Align(alignment: Alignment.topLeft, child: child)),
        );
    Future<void> precache(BuildContext context) => tester.runAsync(() async {
          for (final image in [...crests.values, photo, logo, cutout]) {
            await precacheImage(image, context);
          }
        });
    for (final template in TitleArtTemplate.values) {
      for (final entry in _cases.entries.where((e) => only == null || e.key.contains(only))) {
        final (data, withPhoto, withCutout) = entry.value;
        Widget art(ArtFormat format) => ArtPhotoFramingScope(
              framing: ArtPhotoFraming.centered,
              cutout: withCutout ? 'memoria://recorte' : null,
              child: TitleArt(data: data, template: template, format: format, palette: palette, showQr: true),
            );
        final suffix = '${template.name}_${entry.key}';
        final sheet = GlobalKey();
        await tester.pumpWidget(app(RepaintBoundary(
          key: sheet,
          child: ColoredBox(
            color: const Color(0xFF808080),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final format in ArtFormat.values)
                    Padding(padding: const EdgeInsets.only(right: 8), child: art(format)),
                ],
              ),
            ),
          ),
        )));
        await precache(tester.element(find.byKey(sheet)));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: suffix);
        final boundary = sheet.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.4);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          return data!.buffer.asUint8List();
        });
        File('${dir.path}/sheet_$suffix.png').writeAsBytesSync(bytes!);
        if (!withPhoto && template != TitleArtTemplate.trophy) continue;
        final key = GlobalKey();
        await tester.pumpWidget(app(RepaintBoundary(key: key, child: art(ArtFormat.feed))));
        await precache(tester.element(find.byKey(key)));
        await tester.pump();
        final png = await tester.runAsync(() => ArtExporter.capture(key, ArtFormat.feed));
        File('${dir.path}/${suffix}_feed.png').writeAsBytesSync(png!);
      }
    }
  }, skip: Platform.environment['TITLE_ART_PREVIEW'] != '1');

  test('playerSeason: o link usa a temporada do cadastro, não a do título', () {
    final data = TitleArtData.of(title: _champion, player: _player, playerSeason: '2026');
    expect(data.link, 'https://arenasoccerflutter.web.app/atleta/2026/p1');
  });

  test('cubit: "Usar minha foto" troca para a do aparelho e volta à do atleta', () {
    final cubit = TitleArtCubit(TitleArtData.of(title: _champion, player: _player));
    expect(cubit.state.template, TitleArtTemplate.trophy);
    cubit.moveFraming(0.4, 0.2);
    cubit.useLocalPhoto('/fotos/eu.jpg');
    expect(cubit.state.localPhoto, '/fotos/eu.jpg');
    expect(cubit.state.framing, ArtPhotoFraming.centered);
    cubit.clearLocalPhoto();
    expect(cubit.state.localPhoto, isNull);
    cubit.close();
  });

  for (final width in [400.0, 320.0]) {
    testWidgets('tela da arte em ${width.toInt()} px: modelos, formatos e sem estouro', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const data = TitleArtData(
        kind: AthleteTitleKind.champion,
        name: 'Eduardo Santos',
        team: ArtTeam(name: 'Lava Jato', primaryColor: '#0D47A1'),
        season: '2025',
        championship: 'Copa Floresta de Futsal',
      );
      final cubit = TitleArtCubit(data);
      addTearDown(cubit.close);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const TitleArtPage()),
      ));
      await tester.pump();
      expect(find.text('Arte do título'), findsOneWidget);
      expect(find.text('Usar minha foto'), findsOneWidget);
      for (final label in ['Taça', 'Pôster', 'Medalha']) {
        await tester.ensureVisible(find.text(label));
        await tester.pump();
        await tester.tap(find.text(label));
        await tester.pump();
      }
      expect(cubit.state.template, TitleArtTemplate.medal);
      cubit.selectFormat(ArtFormat.landscape);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
