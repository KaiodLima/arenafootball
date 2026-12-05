import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_athlete_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_round_dtos.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_lineup.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_lineup_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_lineup_page.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/art_theme.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_lineup_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_lineup/fantasy_lineup_art.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';

// Prévia em PNG fora do CI:
// FANTASY_LINEUP_ART_PREVIEW=1 flutter test test/features/share_art/fantasy_lineup_art_test.dart
// → build/fantasy_lineup_art_previews/<caso>_<modelo>_<formato>.png

const _theme = ArtTheme(
  brandDark: AppColors.primaryDark,
  brand: AppColors.primary,
  accent: AppColors.gold,
  home: AppColors.primary,
  away: AppColors.primaryDark,
);

const _copa =
    ChampionshipDTO(id: 'doc1', championshipId: 8, title: 'Copa Verde 2026', region: 'Floresta', season: '2026');

const _athletes = {
  'gk': FantasyAthleteDTO(id: 'gk', name: 'Rafael Goleiro', position: 'goleiro', teamId: 't2', team: 'Leões'),
  'cb': FantasyAthleteDTO(id: 'cb', name: 'Caio Zagueiro', position: 'lateral', teamId: 't2', team: 'Leões'),
  'mf': FantasyAthleteDTO(id: 'mf', name: 'Mateus Meia', position: 'meia', teamId: 't1', team: 'Tigres'),
  'fw':
      FantasyAthleteDTO(id: 'fw', name: 'Ângelo Atacante da Silva', position: 'atacante', teamId: 't1', team: 'Tigres'),
  'fw2': FantasyAthleteDTO(
      id: 'fw2', name: 'Zé Roberto', position: 'atacante', teamId: 't3', team: 'Associação Esportiva Floresta'),
  'cb2': FantasyAthleteDTO(
      id: 'cb2', name: 'Bruno Lima', position: 'zagueiro', teamId: 't3', team: 'Associação Esportiva Floresta'),
  'mf2': FantasyAthleteDTO(id: 'mf2', name: 'Davi Volante', position: 'volante', teamId: 't1', team: 'Tigres'),
};

const _teams = {
  't1': TeamDTO(id: 't1', name: 'Tigres', primaryColor: '#F5A623', secondaryColor: '#111111'),
  't2': TeamDTO(id: 't2', name: 'Leões', primaryColor: '#1565C0'),
  't3': TeamDTO(id: 't3', name: 'Associação Esportiva Floresta', primaryColor: '#2E7D32'),
};

const _gk = FantasySpot(FantasySlot.goalkeeper);
const _zag = FantasySpot(FantasySlot.defender);
const _mei = FantasySpot(FantasySlot.midfielder);
const _ata = FantasySpot(FantasySlot.forward);
const _livre = FantasySpot(FantasySlot.flex);

/// 5 vagas: a LIVRE com um atacante (vai para a frente).
final _lineup = FantasyLineup(
  athletes: {_gk: 'gk', _zag: 'cb', _mei: 'mf', _ata: 'fw', _livre: 'fw2'},
  captainId: 'fw',
);

/// 7 vagas, 3 na defesa (ZAG ×2 + LIVRE zagueiro).
const _wide = FantasyFormation({
  FantasySlot.goalkeeper: 1,
  FantasySlot.defender: 2,
  FantasySlot.midfielder: 2,
  FantasySlot.forward: 1,
  FantasySlot.flex: 1,
});
final _lineup7 = FantasyLineup(
  athletes: {
    _gk: 'gk',
    _zag: 'cb',
    FantasySpot(FantasySlot.defender, 1): 'cb2',
    _mei: 'mf',
    FantasySpot(FantasySlot.midfielder, 1): 'mf2',
    _ata: 'fw',
    _livre: 'fw2',
  },
  captainId: 'mf',
  formation: _wide,
);

FantasyLineupArtData _open([FantasyLineup? lineup]) => FantasyLineupArtData.of(
      phase: FantasyLineupArtPhase.open,
      lineup: lineup ?? _lineup,
      athletes: _athletes,
      teams: _teams,
      points: const {'fw': 33},
      totalPoints: 50,
      round: 3,
      championship: 'Copa Verde 2026',
      championshipDocId: 'doc1',
      userName: 'Kaio Lima',
    );

FantasyLineupArtData _result([FantasyLineup? lineup]) => FantasyLineupArtData.of(
      phase: FantasyLineupArtPhase.result,
      lineup: lineup ?? _lineup,
      athletes: _athletes,
      teams: _teams,
      points: const {'gk': 5, 'cb': -3, 'mf': 7.5, 'fw': 33, 'fw2': 9.5, 'cb2': 2, 'mf2': 4},
      totalPoints: 52,
      round: 3,
      championship: 'Copa Verde 2026',
      championshipDocId: 'doc1',
      userName: 'Kaio Lima',
    );

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

Widget _app(Widget child, {Key? boundary}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: Center(child: RepaintBoundary(key: boundary, child: child))),
    );

final _cases = {
  'aberta': _open(),
  'resultado': _result(),
  'sete': _result(_lineup7),
};

FantasyLineupState _state({
  FantasyLineup? draft,
  FantasyLineupDTO? saved,
  bool open = true,
  FantasyLineupDTO? last,
  bool viewingLast = false,
}) {
  final now = DateTime(2026, 12, 5, 10);
  return FantasyLineupState(
    uid: 'u1',
    config: const FantasyConfigDTO(championshipDocId: 'doc1', active: true),
    round: FantasyRoundDTO(
      number: 4,
      status: open ? 'aberta' : 'fechada',
      closesAt: now.add(Duration(hours: open ? 5 : -5)),
    ),
    participantLoaded: true,
    participant: const FantasyParticipantDTO(uid: 'u1'),
    saved: saved,
    draft: draft ?? saved?.lineup ?? const FantasyLineup(),
    athletes: _athletes.values.toList(),
    athletesLoaded: true,
    teams: _teams,
    lastRound: last == null ? null : const FantasyRoundDTO(number: 3, status: 'fechada'),
    lastLineup: last,
    viewingLast: viewingLast,
    now: now,
  );
}

void main() {
  test('dados: ordem das vagas, LIVRE na linha do atleta, capitão, times e o link da escalação', () {
    final data = _open();
    expect(data.players.map((p) => p.id), ['gk', 'cb', 'mf', 'fw', 'fw2']);
    expect(data.players.last.slot, FantasySlot.flex);
    expect(data.players.last.line, FantasySlot.forward);
    expect(data.captain!.id, 'fw');
    expect(data.players.first.team.name, 'Leões');
    expect(data.players.first.team.primaryColor, '#1565C0');
    // Rodada aberta não mostra pontos.
    expect(data.totalPoints, isNull);
    expect(data.players.every((p) => p.points == null), isTrue);
    expect(data.pitchRows.map((r) => r.map((p) => p.id).toList()), [
      ['fw', 'fw2'],
      ['mf'],
      ['cb'],
      ['gk'],
    ]);
    expect(data.link, 'https://arenasoccerflutter.web.app/fantasy/doc1');
    expect(data.phrases.first, FantasyLineupArtPhrase.ready);
    expect(data.players[3].shortName, 'Ângelo');
    expect(data.players[4].shortName, 'Zé Roberto');
  });

  test('resultado: pontos por atleta, total e as frases de resultado', () {
    final data = _result();
    expect(data.totalPoints, 52);
    expect(data.players.firstWhere((p) => p.id == 'cb').points, -3);
    expect(data.phrases.first, FantasyLineupArtPhrase.scored);
    expect(data.phrases, isNot(contains(FantasyLineupArtPhrase.ready)));
  });

  test('tela de escalação: o que dá para compartilhar em cada situação', () {
    final saved = FantasyLineupDTO(uid: 'u1', lineup: _lineup);
    // Rodada aberta, salva e completa: compartilha (sem pontos).
    final ok = fantasyLineupArtDataOf(_state(saved: saved), _copa);
    expect(ok?.phase, FantasyLineupArtPhase.open);
    expect(ok?.round, 4);
    // Mudança não salva: nada (a tela pede para confirmar).
    final dirty = FantasyLineup(athletes: _lineup.athletes, captainId: 'gk');
    expect(fantasyLineupArtDataOf(_state(saved: saved, draft: dirty), _copa), isNull);
    // Sem escalação salva.
    expect(fantasyLineupArtDataOf(_state(), _copa), isNull);
    // Rodada travada: a gravada com os pontos.
    final scored = FantasyLineupDTO(
      uid: 'u1',
      lineup: _lineup,
      points: 40,
      athletePoints: const {'fw': 30, 'gk': 10},
      playedIds: const ['fw'],
    );
    final locked = fantasyLineupArtDataOf(_state(saved: scored, open: false), _copa);
    expect(locked?.phase, FantasyLineupArtPhase.locked);
    expect(locked?.totalPoints, 40);
    expect(locked?.players.firstWhere((p) => p.id == 'fw').points, 30);
    // Só quem já jogou mostra os pontos.
    expect(locked?.players.firstWhere((p) => p.id == 'gk').points, isNull);
    // Resultado da rodada anterior na tela.
    final last = fantasyLineupArtDataOf(_state(saved: saved, last: scored, viewingLast: true), _copa);
    expect(last?.phase, FantasyLineupArtPhase.result);
    expect(last?.round, 3);
    // Convidado: sem botão.
    expect(fantasyLineupCanShare(_state(saved: saved).copyWith(uid: '', participant: () => null)), isFalse);
  });

  testWidgets('texto de compartilhar: frase, time com o capitão, pontos e o link', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      l10n = AppLocalizations.of(context);
      return const SizedBox();
    })));
    final open = fantasyLineupShareText(l10n, _open(), FantasyLineupArtPhrase.captainCall);
    expect(open, startsWith('⚽ Ângelo é meu capitão!'));
    expect(open, contains('Copa Verde 2026 (rodada 3): GOL Rafael Goleiro, ZAG Caio Zagueiro'));
    expect(open, contains('ATA Ângelo Atacante da Silva (C)'));
    expect(open, isNot(contains('Fiz')));
    expect(open, endsWith('https://arenasoccerflutter.web.app/fantasy/doc1'));
    final result = fantasyLineupShareText(l10n, _result(), FantasyLineupArtPhrase.scored);
    expect(result, startsWith('⚽ Fiz 52 pts na rodada 3!'));
    expect(result, contains('Fiz 52 pts!'));
  });

  testWidgets('3 modelos × 4 formatos × todas as frases desenham sem estouro', (tester) async {
    final failures = <String>[];
    for (final entry in _cases.entries) {
      for (final template in FantasyLineupArtTemplate.values) {
        for (final format in ArtFormat.values) {
          for (final phrase in entry.value.phrases) {
            await tester.pumpWidget(_app(FantasyLineupArt(
              data: entry.value,
              template: template,
              phrase: phrase,
              format: format,
              colors: ArtPalette.arena.resolve(_theme),
            )));
            final error = tester.takeException();
            if (error != null) failures.add('${entry.key} ${template.name} ${format.name} ${phrase.name}: $error');
          }
        }
      }
    }
    expect(failures, isEmpty);
    await tester.pumpWidget(_app(FantasyLineupArt(
      data: _result(),
      template: FantasyLineupArtTemplate.pitch,
      phrase: FantasyLineupArtPhrase.scored,
      format: ArtFormat.feed,
      colors: ArtPalette.arena.resolve(_theme),
    )));
    expect(find.text('FIZ 52 PTS NA RODADA 3'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('TIME DE KAIO LIMA · COPA VERDE 2026'), findsOneWidget);
  });

  testWidgets('prévias', (tester) async {
    await tester.runAsync(() async {
      await _font('Anton', ['lib/assets/fonts/anton/Anton-Regular.ttf']);
      await _font('BarlowCondensed', [
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-SemiBold.ttf',
        'lib/assets/fonts/barlow_condensed/BarlowCondensed-Bold.ttf',
      ]);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    Directory('build/fantasy_lineup_art_previews').createSync(recursive: true);
    for (final entry in _cases.entries) {
      for (final template in FantasyLineupArtTemplate.values) {
        for (final format in ArtFormat.values) {
          if (entry.key != 'resultado' && format != ArtFormat.feed) continue;
          final key = GlobalKey();
          await tester.pumpWidget(_app(
            FantasyLineupArt(
              data: entry.value,
              template: template,
              phrase: entry.value.phrases.first,
              format: format,
              colors: ArtPalette.arena.resolve(_theme),
            ),
            boundary: key,
          ));
          final png = await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/fantasy_lineup_art_previews/${entry.key}_${template.name}_${format.name}.png')
              .writeAsBytesSync(png!);
        }
      }
    }
  }, skip: Platform.environment['FANTASY_LINEUP_ART_PREVIEW'] != '1');
}
