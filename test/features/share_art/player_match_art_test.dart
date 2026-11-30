// Prévia visual dos modelos Escudo e Matchday (fora da suíte normal): grava
// os PNGs em build/player_match_art_previews/ com as fontes de verdade:
//   PLAYER_MATCH_ART_PREVIEW=1 flutter test test/features/share_art/player_match_art_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/domain/match_pitch.dart';
import 'package:arena_soccer/features/matches/domain/match_squads.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_photo_framing.dart';
import 'package:arena_soccer/features/share_art/domain/player_match_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/art_exporter.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/art_graphics.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';
import 'package:arena_soccer/features/share_art/presentation/widgets/match_art_sheet.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

final _now = DateTime.utc(2026, 11, 13, 15);

const _match = MatchDTO(
  id: 'm1',
  homeTeam: 'Lava Jato FC',
  awayTeam: 'Volta Redonda',
  homeTeamId: 't1',
  awayTeamId: 't2',
  date: '15/11/2026',
  time: '18:00',
  venue: 'Campo do Ipê',
  championshipId: 11,
);

const _enrolled = PlayerDTO(
  id: 'p1',
  name: 'Ronaldo Nazário',
  team: 'Volta Redonda',
  teamId: 't2',
  goals: 9,
  enrollments: [PlayerEnrollment(championshipId: 11, teamId: 't2', team: 'Volta Redonda', goals: 4, assists: 1)],
  hasEnrollmentField: true,
);

ResultArtData _prepared({String time = '18:00', String venue = 'Campo do Ipê'}) => ResultArtData.of(
      _match.copyWith(time: time, venue: venue),
      homeTeam: const TeamDTO(id: 't1', name: 'Lava Jato FC', primaryColor: '#D32F2F'),
      awayTeam: const TeamDTO(id: 't2', name: 'Volta Redonda', primaryColor: '#1E88E5'),
      championship: 'Copa da Floresta',
      now: _now,
    );

// ---- Escudo e Matchday: casos de time (escuro, branco, amarelo, nome longo) ----

const _teamCases = <String, TeamDTO>{
  'escuro': TeamDTO(
      id: 'tA', name: 'Volta Redonda', imageUrl: 'crest://escuro', primaryColor: '#16307A', secondaryColor: '#FFD600'),
  'branco': TeamDTO(
      id: 'tA', name: 'Santos do Vale', imageUrl: 'crest://branco', primaryColor: '#FFFFFF', secondaryColor: '#1B5E20'),
  'amarelo': TeamDTO(
      id: 'tA', name: 'Amarelinho EC', imageUrl: 'crest://amarelo', primaryColor: '#FFD600', secondaryColor: '#FFFFFF'),
  'longo': TeamDTO(
      id: 'tA',
      name: 'Associação Atlética Floresta do Vale Unidos',
      imageUrl: 'crest://longo',
      primaryColor: '#C62828'),
};

const _rival = TeamDTO(
    id: 'tB', name: 'Lava Jato FC', imageUrl: 'crest://rival', primaryColor: '#D32F2F', secondaryColor: '#FFFFFF');

/// A partida (o time do caso como visitante); [live] = começou, 2 × 1 para o time.
PlayerMatchArtData _teamArt(TeamDTO team, {bool live = false, bool photo = true, List<String> logos = const []}) {
  final match = MatchDTO(
    id: 'm9',
    homeTeam: _rival.name,
    awayTeam: team.name,
    homeTeamId: _rival.id,
    awayTeamId: team.id,
    date: '15/11/2026',
    time: '18:00',
    venue: 'Arena Orlandão',
    championshipId: 11,
    manualStatus: live ? MatchManualStatus.live : MatchManualStatus.none,
    goals: live
        ? const [
            MatchGoal(id: 'a', side: MatchSide.away, scorerId: 'p1', scorerName: 'Ronaldo Nazário', minute: 12),
            MatchGoal(id: 'b', side: MatchSide.home, scorerId: 'x', scorerName: 'Dudu', minute: 30),
            MatchGoal(id: 'c', side: MatchSide.away, scorerId: 'p1', scorerName: 'Ronaldo Nazário', minute: 61),
          ]
        : const [],
  );
  return PlayerMatchArtData.of(
    player: PlayerDTO(
      id: 'p1',
      name: 'Ronaldo Nazário',
      team: team.name,
      teamId: team.id,
      imageUrl: photo ? 'memoria://foto' : '',
      position: 'atacante',
      enrollments: [PlayerEnrollment(championshipId: 11, teamId: team.id, team: team.name, goals: 4, assists: 2)],
      hasEnrollmentField: true,
    ),
    match: ResultArtData.of(match,
        homeTeam: _rival, awayTeam: team, championship: 'Copa da Floresta', championshipLogos: logos, now: _now),
    side: MatchSide.away,
    championshipId: 11,
    season: '2026',
  );
}

Color? _hex(String hex) => hex.isEmpty ? null : Color(int.parse('FF${hex.substring(1)}', radix: 16));

/// Escudo de teste (PNG transparente): o escudo na cor principal com a faixa
/// na secundária.
Future<MemoryImage> _crest(TeamDTO team) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final shield = Path()
    ..moveTo(20, 16)
    ..lineTo(236, 16)
    ..lineTo(236, 130)
    ..quadraticBezierTo(236, 210, 128, 244)
    ..quadraticBezierTo(20, 210, 20, 130)
    ..close();
  final primary = _hex(team.primaryColor) ?? const Color(0xFF555555);
  final secondary = _hex(team.secondaryColor) ?? const Color(0xFFFFFFFF);
  canvas.drawPath(shield, Paint()..color = const Color(0xFF111111));
  canvas.save();
  canvas.clipPath(shield);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 256, 256), Paint()..color = primary);
  canvas.drawRect(const Rect.fromLTWH(98, 0, 60, 256), Paint()..color = secondary);
  canvas.restore();
  canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..color = const Color(0xFF111111));
  canvas.drawCircle(const Offset(128, 104), 34, Paint()..color = const Color(0xFFFFFFFF));
  canvas.drawCircle(const Offset(128, 104), 22, Paint()..color = primary);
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

const _teamTemplates = [PlayerMatchArtTemplate.crest, PlayerMatchArtTemplate.crowd];

void main() {
  test('lado do atleta: inscrição na competição, outro time, amistoso e antigo', () {
    expect(playerArtSideOf(_match, _enrolled), MatchSide.away);
    expect(playerArtSideOf(_match, null), isNull);
    // Inscrito por outro time nesta competição: não joga.
    const other = PlayerDTO(
      name: 'X',
      team: 'Lava Jato FC',
      teamId: 't1',
      enrollments: [PlayerEnrollment(championshipId: 11, teamId: 't9', team: 'Outro', goals: 0)],
      hasEnrollmentField: true,
    );
    expect(playerArtSideOf(_match, other), isNull);
    // Amistoso: o elenco geral (time principal).
    expect(playerArtSideOf(_match.copyWith(championshipId: 0), other), MatchSide.home);
    // Atleta antigo (sem inscrições): o time principal vale em toda competição.
    expect(playerArtSideOf(_match, const PlayerDTO(name: 'Y', team: 'Lava Jato FC', teamId: 't1')), MatchSide.home);
  });

  test('dados: adversário e números da competição da partida', () {
    final data = PlayerMatchArtData.of(
      player: _enrolled,
      match: _prepared(),
      side: MatchSide.away,
      championshipId: 11,
      season: '2026',
    );
    expect((data.team.name, data.opponent.name), ('Volta Redonda', 'Lava Jato FC'));
    expect((data.player.goals, data.player.assists), (4, 1));
    expect(data.player.championship, 'Copa da Floresta');
    expect(data.player.link, athleteLink('2026', 'p1'));
  });

  test('contagem: hoje, amanhã, dias, longe e sem data', () {
    final l10n = AppLocalizationsPt();
    PlayerMatchArtTexts texts(String date) => PlayerMatchArtTexts.of(
          l10n,
          PlayerMatchArtData.of(
            player: _enrolled,
            match: ResultArtData.of(_match.copyWith(date: date), now: _now),
            side: MatchSide.away,
            championshipId: 11,
            season: '2026',
          ),
          _now,
        );
    (String, String, bool) count(String date) {
      final t = texts(date);
      return (t.countdownNumber, t.countdownLabel, t.countdownIsNumber);
    }

    expect(count('13/11/2026'), ('HOJE', 'DIA DE JOGO', false));
    expect(count('14/11/2026'), ('1', 'DIA PARA O JOGO', true));
    expect(count('15/11/2026'), ('2', 'DIAS PARA O JOGO', true));
    expect(count('31/12/2026'), ('PRÓXIMO JOGO', 'DIA DE JOGO', false));
    expect(count(''), ('PRÓXIMO JOGO', 'DIA DE JOGO', false));
  });

  test('escalação: goleiro perto do próprio gol, atacante perto do ataque', () {
    expect(lineupDepth('goleiro'), greaterThan(lineupDepth('zagueiro')));
    expect(lineupDepth('zagueiro'), greaterThan(lineupDepth('meia')));
    expect(lineupDepth('meia'), greaterThan(lineupDepth('atacante')));
    expect(lineupDepth(''), inInclusiveRange(0.3, 0.6));
  });

  testWidgets('modelos x 4 formatos x paletas sem estouro', (tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cases = [
      PlayerMatchArtData.of(
          player: _enrolled, match: _prepared(), side: MatchSide.away, championshipId: 11, season: '2026'),
      PlayerMatchArtData.of(
        player: const PlayerDTO(name: 'Maximiliano Bartolomeu Constantino Fernandes de Albuquerque', team: ''),
        match: ResultArtData.of(
          const MatchDTO(
            id: 'm2',
            homeTeam: 'Associação Atlética Floresta do Vale Unidos',
            awayTeam: 'Esporte Clube Santo Inácio de Loyola',
          ),
          now: _now,
        ),
        side: MatchSide.home,
        championshipId: 0,
        season: '2026',
      ),
    ];
    for (final data in cases) {
      for (final template in PlayerMatchArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final palette in [ArtPalette.teams, ArtPalette.ocean]) {
            await tester.pumpWidget(MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('pt'),
              home: Scaffold(
                body: Center(
                  child: PlayerMatchArt(
                      data: data, template: template, format: format, palette: palette, showQr: true, now: _now),
                ),
              ),
            ));
            expect(tester.takeException(), isNull, reason: '${data.player.name}/${template.name}/${format.name}');
          }
        }
      }
    }
  });

  Future<List<String>> tapMegaphone(WidgetTester tester, {required bool isAdmin, PlayerDTO? myPlayer}) async {
    final pushed = <String>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      onGenerateRoute: (settings) {
        pushed.add(settings.name!);
        return MaterialPageRoute(builder: (_) => const SizedBox());
      },
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => openMatchArt(context, match: _match, season: '2026', isAdmin: isAdmin, myPlayer: myPlayer),
          child: const Text('go'),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return pushed;
  }

  testWidgets('megafone: usuário comum vai direto à divulgação', (tester) async {
    final pushed = await tapMegaphone(tester, isAdmin: false);
    expect(pushed, [AppRoutes.shareArtPage]);
  });

  testWidgets('megafone: atleta da partida escolhe e vai à arte dele', (tester) async {
    final pushed = await tapMegaphone(tester, isAdmin: false, myPlayer: _enrolled);
    expect(pushed, isEmpty);
    expect(find.text('Arte do atleta'), findsOneWidget);
    expect(find.text('Divulgar partida'), findsOneWidget);
    await tester.tap(find.text('Arte do atleta'));
    await tester.pumpAndSettle();
    expect(pushed, [AppRoutes.playerMatchArtPage]);
  });

  testWidgets('megafone: admin vê as duas opções', (tester) async {
    final pushed = await tapMegaphone(tester, isAdmin: true);
    expect(pushed, isEmpty);
    expect(find.text('Arte do atleta'), findsOneWidget);
    await tester.tap(find.text('Divulgar partida'));
    await tester.pumpAndSettle();
    expect(pushed, [AppRoutes.shareArtPage]);
  });

  testWidgets('Escudo e Matchday x 4 formatos com nome de time longo, antes e depois, sem estouro', (tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final failures = <String>[];
    for (final live in [false, true]) {
      for (final photo in [true, false]) {
        final data =
            _teamArt(_teamCases['longo']!, live: live, photo: photo, logos: const ['memoria://a', 'memoria://b']);
        for (final template in _teamTemplates) {
          for (final format in ArtFormat.values) {
            for (final palette in [ArtPalette.teams, ArtPalette.night]) {
              await tester.pumpWidget(MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('pt'),
                home: Scaffold(
                  body: Center(
                    child: PlayerMatchArt(
                        data: data, template: template, format: format, palette: palette, showQr: true, now: _now),
                  ),
                ),
              ));
              final error = tester.takeException();
              if (error != null) failures.add('${template.name}/${format.name}/live=$live/foto=$photo: ${error is FlutterError ? error.toStringDeep() : error}');
            }
          }
        }
      }
    }
    expect(failures, isEmpty);
  });

  testWidgets('prévias PNG do Escudo e do Matchday', (tester) async {
    await tester.runAsync(() async {
      await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
      await _font('BarlowCondensed', [
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-SemiBold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-Bold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-ExtraBoldItalic.ttf',
      ]);
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
    });
    tester.view.physicalSize = const Size(2000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final crests = <String, MemoryImage>{
      for (final t in [..._teamCases.values, _rival]) t.imageUrl: (await tester.runAsync(() => _crest(t)))!,
    };
    final photo = (await tester.runAsync(_photo))!;
    final logo = (await tester.runAsync(_logo))!;
    // Atleta recortado de verdade (PNG com transparência).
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
    final dir = Directory('build/player_match_art_previews')..createSync(recursive: true);
    final palette = ArtPalette.values.firstWhere((p) => p.name == (Platform.environment['ART_PALETTE'] ?? 'teams'));
    final only = Platform.environment['ART_CASE'];
    final cases = [
      for (final e in _teamCases.entries) ...[
        ('${e.key}_recorte', e.value, true, true),
        ('${e.key}_foto', e.value, true, false),
      ],
      ('semfoto', _teamCases['escuro']!, false, false),
    ].where((c) => only == null || c.$1.contains(only));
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
    for (final template in _teamTemplates) {
      for (final live in [false, true]) {
        for (final (name, team, withPhoto, withCutout) in cases) {
          final data = _teamArt(team, live: live, photo: withPhoto, logos: const ['memoria://logo']);
          Widget art(ArtFormat format) => ArtPhotoFramingScope(
                framing: ArtPhotoFraming.centered,
                cutout: withCutout ? 'memoria://recorte' : null,
                child: PlayerMatchArt(
                    data: data, template: template, format: format, palette: palette, showQr: true, now: _now),
              );
          final suffix = '${template.name}_${live ? 'aovivo' : 'antes'}_$name';
          // Folha com os 4 formatos lado a lado (conferência rápida).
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
          // Cada formato no tamanho final.
          for (final format in ArtFormat.values) {
            final key = GlobalKey();
            await tester.pumpWidget(app(RepaintBoundary(key: key, child: art(format))));
            await precache(tester.element(find.byKey(key)));
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '$suffix/${format.name}');
            final png = await tester.runAsync(() => ArtExporter.capture(key, format));
            File('${dir.path}/${suffix}_${format.name}.png').writeAsBytesSync(png!);
          }
        }
      }
    }
  }, skip: Platform.environment['PLAYER_MATCH_ART_PREVIEW'] != '1');
}
