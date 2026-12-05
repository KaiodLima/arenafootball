import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/vote_call_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/page/vote_call_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Prévia em PNG fora do CI: VOTE_ART_PREVIEW=1 flutter test test/features/share_art/vote_call_art_test.dart
// → build/vote_art_previews/sheet_<modelo>_<caso>.png (4 formatos lado a lado) e <modelo>_<caso>_<formato>.png.
// ART_PALETTE=night muda a paleta; ART_CASE=longo filtra os casos.

const _link = 'https://arenasoccerflutter.web.app/votacao/2026/p1';

PlayerDTO _player(String id, String name, {String photo = '', String position = ''}) =>
    PlayerDTO(id: id, name: name, team: '', imageUrl: photo, position: position);

final _home = [
  _player('h1', 'Ângelo Atacante', photo: 'mem://h1', position: 'atacante'),
  _player('h2', 'Bruno Zagueiro', position: 'zagueiro'),
  _player('h3', 'Caio Meia', photo: 'mem://h3', position: 'meia'),
  _player('h4', 'Diego Goleiro', photo: 'mem://h4', position: 'goleiro'),
  _player('h5', 'Eduardo Lateral', position: 'lateral'),
];
final _away = [
  _player('a1', 'Fábio Volante', position: 'volante'),
  _player('a2', 'Gustavo dos Santos Pereira', photo: 'mem://a2', position: 'atacante'),
  _player('a3', 'Hugo Meia', photo: 'mem://a3', position: 'meia'),
  _player('a4', 'Igor Zagueiro', position: 'zagueiro'),
];
const _goals = [
  MatchGoal(id: 'g1', side: MatchSide.home, scorerId: 'h3', assistantId: 'h1', minute: 12),
  MatchGoal(id: 'g2', side: MatchSide.home, scorerId: 'h3', minute: 30),
  MatchGoal(id: 'g3', side: MatchSide.away, scorerId: 'a1', minute: 55),
];

ResultArtData _match({
  String home = 'Leões do Vale',
  String away = 'Tigres FC',
  String homeColor = '#1B5E20',
  String awayColor = '#B71C1C',
  String awaySecondary = '',
  ArtMatchStatus status = ArtMatchStatus.finished,
  String championship = 'Copa Verde 2026',
  List<String> logos = const ['mem://logo'],
}) =>
    ResultArtData(
      home: ArtTeam(name: home, crestUrl: 'mem://home', primaryColor: homeColor, secondaryColor: '#FFFFFF'),
      away: ArtTeam(name: away, crestUrl: 'mem://away', primaryColor: awayColor, secondaryColor: awaySecondary),
      homeGoals: 2,
      awayGoals: 1,
      championship: championship,
      championshipLogos: logos,
      status: status,
    );

final _cases = <String, VoteCallArtData>{
  'completo': VoteCallArtData.of(_match(), homePlayers: _home, awayPlayers: _away, goals: _goals, link: _link),
  'longo': VoteCallArtData.of(
    _match(
      home: 'Associação Atlética Floresta do Vale Verde',
      away: 'Esporte Clube Santo Inácio dos Campos Gerais',
      homeColor: '#FFFFFF',
      awayColor: '#FFEB3B',
      awaySecondary: '#0D47A1',
      championship: 'Campeonato Intermunicipal de Futebol Amador da Região Serrana',
      status: ArtMatchStatus.live,
    ),
    homePlayers: _home,
    awayPlayers: _away,
    goals: _goals,
    link: _link,
  ),
  'semfoto': VoteCallArtData.of(
    _match(home: 'Lava Jato', away: 'Unidos', homeColor: '#0D47A1', awayColor: '#FFEB3B', logos: const []),
    homePlayers: [for (final p in _home.take(2)) p.copyWith(imageUrl: '')],
    awayPlayers: [_away.first],
    link: _link,
  ),
  'vazio': VoteCallArtData.of(
    _match(championship: '', logos: const [], status: ArtMatchStatus.halfTime),
    link: _link,
  ),
};

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Widget _app(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        backgroundColor: const Color(0xFF808080),
        body: Align(alignment: Alignment.topLeft, child: child),
      ),
    );

Future<MemoryImage> _image(Size size, void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final image = await recorder.endRecording().toImage(size.width.toInt(), size.height.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(bytes!.buffer.asUint8List());
}

Future<MemoryImage> _crest(Color color) => _image(const Size(256, 256), (canvas) {
      final shield = Path()
        ..moveTo(20, 16)
        ..lineTo(236, 16)
        ..lineTo(236, 130)
        ..quadraticBezierTo(236, 210, 128, 244)
        ..quadraticBezierTo(20, 210, 20, 130)
        ..close();
      canvas.drawPath(shield, Paint()..color = color);
      canvas.drawPath(
          shield,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..color = const Color(0xFF111111));
      canvas.drawCircle(const Offset(128, 104), 34, Paint()..color = const Color(0xFFFFFFFF));
    });

Future<MemoryImage> _photo() => _image(const Size(300, 400), (canvas) {
      canvas.drawRect(const Rect.fromLTWH(0, 0, 300, 400), Paint()..color = const Color(0xFF9AA4AE));
      canvas.drawCircle(const Offset(150, 150), 70, Paint()..color = const Color(0xFFC68E6A));
      canvas.drawOval(const Rect.fromLTWH(30, 240, 240, 260), Paint()..color = const Color(0xFF263238));
    });

Future<MemoryImage> _logo() => _image(const Size(128, 128), (canvas) {
      canvas.drawCircle(const Offset(64, 64), 62, Paint()..color = const Color(0xFFC9A227));
      canvas.drawCircle(const Offset(64, 64), 52, Paint()..color = const Color(0xFF1B5E20));
    });

void main() {
  test('vitrine: até 6, equilibrada, com foto primeiro e depois gols + assistências', () {
    final data = VoteCallArtData.of(_match(), homePlayers: _home, awayPlayers: _away, goals: _goals, link: _link);
    expect(data.athletes, hasLength(6));
    expect(data.athletes.where((a) => a.side == ArtSide.home), hasLength(3));
    expect(data.athletes.where((a) => a.side == ArtSide.away), hasLength(3));
    // Mandante: com foto (Caio 2 gols, Ângelo 1 assistência, Diego) antes dos sem foto.
    expect(data.athletes.take(3).map((a) => a.id), ['h3', 'h1', 'h4']);
    // Visitante: com foto (Gustavo, Hugo) e depois o do gol (Fábio).
    expect(data.athletes.skip(3).map((a) => a.id), ['a2', 'a3', 'a1']);
    expect(data.athletes.first.goals, 2);
    expect(data.candidates, 9);
    expect(data.others, 3);
    expect(data.link, _link);
  });

  test('vitrine: um time curto cede as vagas ao outro; sem ninguém, vazia', () {
    final data = VoteCallArtData.of(_match(), homePlayers: _home, awayPlayers: [_away.first]);
    expect(data.athletes, hasLength(6));
    expect(data.athletes.where((a) => a.side == ArtSide.home), hasLength(5));
    expect(VoteCallArtData.of(_match()).athletes, isEmpty);
    expect(VoteCallArtData.of(_match(), homePlayers: _home.take(1).toList()).athletes, hasLength(1));
  });

  testWidgets('texto de compartilhar: o confronto com o placar e o link da votação', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final text = voteCallShareText(l10n, _cases['completo']!);
    expect(text, contains('Quem foi o craque de Leões do Vale 2 x 1 Tigres FC?'));
    expect(text, endsWith(_link));
  });

  testWidgets('3 modelos × 4 formatos desenham sem estouro (nome longo, sem foto, 0 a 6)', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in VoteCallArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final qr in [true, false]) {
            await tester.pumpWidget(_app(VoteCallArt(
              data: entry.value,
              template: template,
              format: format,
              palette: qr ? ArtPalette.teams : ArtPalette.night,
              showQr: qr,
            )));
            final error = tester.takeException();
            if (error != null) failures.add('${template.name} ${format.name} ${entry.key} qr=$qr: $error');
          }
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(VoteCallArt(
      data: _cases['completo']!,
      template: VoteCallArtTemplate.callout,
      format: ArtFormat.feed,
    )));
    expect(find.text('CRAQUE?'), findsOneWidget);
    expect(find.text('VOTE AGORA'), findsOneWidget);
  });

  testWidgets('prévias', (tester) async {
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
    final homeCrest = (await tester.runAsync(() => _crest(const Color(0xFF1B5E20))))!;
    final awayCrest = (await tester.runAsync(() => _crest(const Color(0xFFB71C1C))))!;
    final photo = (await tester.runAsync(_photo))!;
    final logo = (await tester.runAsync(_logo))!;
    final previousCrest = ArtTeamCrest.providerFor;
    final previousPhoto = ArtPlayerPhoto.providerFor;
    final previousLogo = ArtChampionshipLogo.providerFor;
    ArtTeamCrest.providerFor = (url) => url.contains('away') ? awayCrest : homeCrest;
    ArtPlayerPhoto.providerFor = (_) => photo;
    ArtChampionshipLogo.providerFor = (_) => logo;
    addTearDown(() {
      ArtTeamCrest.providerFor = previousCrest;
      ArtPlayerPhoto.providerFor = previousPhoto;
      ArtChampionshipLogo.providerFor = previousLogo;
    });
    final dir = Directory('build/vote_art_previews')..createSync(recursive: true);
    final palette = ArtPalette.values.firstWhere((p) => p.name == (Platform.environment['ART_PALETTE'] ?? 'teams'));
    final only = Platform.environment['ART_CASE'];
    Future<void> precache(BuildContext context) => tester.runAsync(() async {
          for (final image in [homeCrest, awayCrest, photo, logo]) {
            await precacheImage(image, context);
          }
        });
    for (final template in VoteCallArtTemplate.values) {
      for (final entry in _cases.entries) {
        if (only != null && !entry.key.contains(only)) continue;
        Widget art(ArtFormat format) => VoteCallArt(
              data: entry.value,
              template: template,
              format: format,
              palette: palette,
              showQr: entry.key != 'semfoto',
            );
        final suffix = '${template.name}_${entry.key}';
        final sheet = GlobalKey();
        await tester.pumpWidget(_app(RepaintBoundary(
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
        if (entry.key != 'completo') continue;
        for (final format in ArtFormat.values) {
          final key = GlobalKey();
          await tester.pumpWidget(_app(RepaintBoundary(key: key, child: art(format))));
          await precache(tester.element(find.byKey(key)));
          await tester.pump();
          final png = await tester.runAsync(() => ArtExporter.capture(key, format));
          File('${dir.path}/${suffix}_${format.name}.png').writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['VOTE_ART_PREVIEW'] != '1');
}
