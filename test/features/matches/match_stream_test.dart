import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/ads/presentation/widgets/feed_native_ad.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_round.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/matches/domain/match_stream.dart';
import 'package:arena_soccer/features/matches/domain/stream_unlock.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/edit_match_info_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_stream_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _id = 'dQw4w9WgXcQ';
const _link = 'https://www.youtube.com/watch?v=$_id';

// Quinta, 13/11/2026, 15h em Brasília.
final _now = DateTime.utc(2026, 11, 13, 18);

const _today = MatchDTO(
  id: 'a',
  homeTeam: 'Lava Jato FC',
  awayTeam: 'Volta Redonda',
  date: '13/11/2026',
  time: '19:30',
  streamUrl: _link,
);
const _live = MatchDTO(
  id: 'b',
  homeTeam: 'Açaí No Gralle',
  awayTeam: 'Santo Inácio EC',
  date: '13/11/2026',
  time: '14:30',
  homeGoals: 1,
  awayGoals: 2,
  streamUrl: _link,
);

class _Repo implements IMatchesRepository {
  final calls = <String?>[];

  @override
  Future<Either<Failure, void>> updateMatchInfo({
    required String matchId,
    required String date,
    required String time,
    required int durationMinutes,
    required String venue,
    MatchRound? round,
    bool writeRound = false,
    int? matchday,
    bool writeMatchday = false,
    bool? manualStart,
    String? streamUrl,
    String? region,
    List<String>? regionIds,
    String? season,
  }) async {
    calls.add(streamUrl);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MatchInfoEdit _info(MatchDTO match, String? stream) => (
      date: match.date,
      time: match.time,
      durationMinutes: match.durationMinutes,
      venue: match.venue,
      round: null,
      matchday: null,
      keepRound: true,
      manualStart: null,
      streamUrl: stream,
      region: null,
    );

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: home),
    );

Widget _card(MatchDTO match, {VoidCallback? onWatch, bool compact = false}) => MatchCard(
      match: match,
      compact: compact,
      isAdmin: false,
      now: _now,
      onWatchStream: onWatch,
      onVotingTap: () {},
      onToggleVoting: () {},
      onEditScore: () {},
      onDelete: () {},
    );

void main() {
  group('YoutubeLink', () {
    test('lê o id dos formatos do YouTube', () {
      for (final link in [
        _link,
        'https://youtube.com/watch?v=$_id&t=30s',
        'https://m.youtube.com/watch?v=$_id',
        'youtube.com/watch?v=$_id',
        'https://youtu.be/$_id?si=abc',
        'https://www.youtube.com/live/$_id?feature=share',
        'https://www.youtube.com/embed/$_id',
        'https://youtube.com/shorts/$_id',
        _id,
        '  $_link  ',
      ]) {
        expect(YoutubeLink.videoIdOf(link), _id, reason: link);
      }
    });

    test('canal, outro site e id inválido não valem', () {
      for (final link in [
        'https://www.youtube.com/@arenafootball/live',
        'https://www.youtube.com/channel/UC123',
        'https://exemplo.com/watch?v=$_id',
        'https://youtu.be/curto',
        'https://www.youtube.com/watch',
        '',
        null,
      ]) {
        expect(YoutubeLink.videoIdOf(link), isNull, reason: link);
      }
    });

    test('normaliza: vazio fica vazio, inválido = nulo', () {
      expect(YoutubeLink.normalize('https://youtu.be/$_id'), _link);
      expect(YoutubeLink.normalize('  '), '');
      expect(YoutubeLink.normalize('https://www.youtube.com/@canal/live'), isNull);
    });
  });

  group('MatchStream.visible', () {
    bool visible(MatchDTO match, DateTime now) => matchStreamVisible(match, MatchCardStatus.of(match, now));

    test('no dia antes do jogo e ao vivo; outro dia, encerrada ou sem link, não', () {
      expect(visible(_today, _now), isTrue);
      expect(visible(_live, _now), isTrue);
      expect(visible(_today.copyWith(date: '14/11/2026'), _now), isFalse);
      expect(visible(_today.copyWith(date: '12/11/2026'), _now), isFalse);
      expect(visible(_live.copyWith(manualStatus: MatchManualStatus.finished), _now), isFalse);
      expect(visible(_today.copyWith(date: ''), _now), isFalse);
      expect(visible(_today.copyWith(streamUrl: ''), _now), isFalse);
    });

    test('aguardando o início também mostra', () {
      expect(visible(_live.copyWith(manualStatus: MatchManualStatus.waiting), _now), isTrue);
    });
  });

  test('use case: grava o link novo, apaga com vazio e não grava sem mudança', () async {
    final repo = _Repo();
    final useCase = UpdateMatchInfoUseCase(repo);
    const plain = MatchDTO(id: 'm', homeTeam: 'A', awayTeam: 'B', date: '13/11/2026', time: '19:30');
    final saved = await useCase(match: plain, info: _info(plain, _link));
    expect(saved.right.streamUrl, _link);
    final same = await useCase(match: _today, info: _info(_today, _link));
    expect(same.right, _today);
    final cleared = await useCase(match: _today, info: _info(_today, ''));
    expect(cleared.right.streamUrl, '');
    expect(repo.calls, [_link, '']);
  });

  test('DTO: lê e grava `transmissao` (e no cache)', () {
    expect(_today.toMap()[MatchDTO.streamField], _link);
    expect(MatchDTO.fromCache(_today.toCache()).streamUrl, _link);
    expect(_today.copyWith(streamUrl: '').toMap().containsKey(MatchDTO.streamField), isFalse);
  });

  testWidgets('card: pílula da transmissão só quando aparece, e o toque abre', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(ListView(children: [
      _card(_live, onWatch: () => taps++),
      _card(_today.copyWith(id: 'x', date: '14/11/2026'), onWatch: () => taps++),
    ])));
    expect(find.byKey(const ValueKey('match-stream-chip')), findsOneWidget);
    expect(find.text('Assistir'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('match-stream-chip')));
    expect(taps, 1);
  });

  testWidgets('card antes do jogo: "Transmissão"; compacto: o ícone', (tester) async {
    await tester.pumpWidget(_app(ListView(children: [
      _card(_today, onWatch: () {}),
      _card(_live, onWatch: () {}, compact: true),
    ])));
    expect(find.text('Transmissão'), findsOneWidget);
    expect(find.byKey(const ValueKey('match-stream-action')), findsOneWidget);
  });

  testWidgets('folha "Editar partida": link inválido trava, válido sai normalizado', (tester) async {
    MatchInfoEdit? result;
    const plain = MatchDTO(id: 'm', homeTeam: 'A', awayTeam: 'B', date: '13/11/2026', time: '19:30');
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showEditMatchInfoSheet(context, match: plain),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final field =
        find.descendant(of: find.byKey(const ValueKey('edit-match-stream')), matching: find.byType(TextField));
    await tester.ensureVisible(field);
    await tester.enterText(field, 'https://www.youtube.com/@canal/live');
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.textContaining('não o do canal'), findsOneWidget);
    await tester.enterText(field, 'https://youtu.be/$_id');
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(result?.streamUrl, _link);
  });

  testWidgets('folha da transmissão: placar e "Abrir no YouTube"', (tester) async {
    MatchStreamSheet.embedPlayer = false;
    Uri? opened;
    MatchStreamSheet.open = (uri) async {
      opened = uri;
      return true;
    };
    addTearDown(() => MatchStreamSheet.embedPlayer = true);
    await tester.pumpWidget(_app(const MatchStreamSheet(match: _live)));
    expect(find.text('Acompanhar ao vivo'), findsOneWidget);
    expect(find.byKey(const ValueKey('match-stream-score')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
    await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
    await tester.pump();
    expect(opened.toString(), _link);
  });

  testWidgets('vídeo bloqueado: aviso, "Abrir no YouTube" em destaque e sem anúncio fora do gate', (tester) async {
    Uri? opened;
    MatchStreamSheet.open = (uri) async {
      opened = uri;
      return true;
    };
    await tester.pumpWidget(_app(const MatchStreamSheet(match: _live, blockedForTest: true)));
    expect(find.byKey(const ValueKey('match-stream-blocked')), findsOneWidget);
    expect(find.text('Transmissão só no YouTube'), findsOneWidget);
    expect(find.byType(FeedNativeAd), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
    await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
    await tester.pump();
    expect(opened.toString(), _link);
  });

  testWidgets('vídeo sem erro: sem o aviso de bloqueado', (tester) async {
    MatchStreamSheet.embedPlayer = false;
    addTearDown(() => MatchStreamSheet.embedPlayer = true);
    await tester.pumpWidget(_app(const MatchStreamSheet(match: _live)));
    expect(find.byKey(const ValueKey('match-stream-blocked')), findsNothing);
  });

  group('vídeo antes do "Abrir no YouTube"', () {
    test('StreamOpenFlow: sem vídeo abre; earned e failed abrem; fechado antes não', () async {
      var watched = 0;
      Future<StreamOpenResult> run(bool needs, RewardedOutcome outcome) => StreamOpenFlow.run(
            needsVideo: needs,
            watch: () async {
              watched++;
              return outcome;
            },
          );
      expect(await run(false, RewardedOutcome.dismissed), StreamOpenResult.open);
      expect(watched, 0);
      expect(await run(true, RewardedOutcome.earned), StreamOpenResult.open);
      expect(await run(true, RewardedOutcome.failed), StreamOpenResult.open);
      expect(await run(true, RewardedOutcome.dismissed), StreamOpenResult.incomplete);
    });

    test('liberação por partida e dia de Brasília', () {
      final key = StreamUnlock.key('m1', _now);
      expect(key, 'm1|2026-11-13');
      expect(StreamUnlock.dayOf(key), '2026-11-13');
      // 02h UTC do dia 14 ainda é dia 13 em Brasília.
      expect(StreamUnlock.key('m1', DateTime.utc(2026, 11, 14, 2)), key);
      expect(StreamUnlock.key('m1', DateTime.utc(2026, 11, 14, 4)), isNot(key));
      expect(StreamUnlock.needsVideo(adsOn: true, unlocked: false), isTrue);
      expect(StreamUnlock.needsVideo(adsOn: true, unlocked: true), isFalse);
      expect(StreamUnlock.needsVideo(adsOn: false, unlocked: false), isFalse);
    });

    late List<String> opened;
    late Set<String> saved;
    late RewardedOutcome nextOutcome;
    late int videos;

    void setUpSheet({required bool adsOn}) {
      opened = [];
      saved = {};
      videos = 0;
      nextOutcome = RewardedOutcome.earned;
      MatchStreamSheet.embedPlayer = false;
      MatchStreamSheet.adsOnForTest = adsOn;
      MatchStreamSheet.open = (uri) async {
        opened.add(uri.toString());
        return true;
      };
      MatchStreamSheet.watchVideo = (_) async {
        videos++;
        return nextOutcome;
      };
      MatchStreamSheet.unlocks = () async => {...saved};
      MatchStreamSheet.saveUnlock = (key, _) async => saved.add(key);
      addTearDown(() {
        MatchStreamSheet.embedPlayer = true;
        MatchStreamSheet.adsOnForTest = null;
      });
    }

    testWidgets('com anúncio: assiste até o fim e abre; depois abre direto', (tester) async {
      setUpSheet(adsOn: true);
      await tester.pumpWidget(_app(const MatchStreamSheet(match: _live)));
      await tester.pump();
      expect(find.text('Assistir vídeo e abrir no YouTube'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.pumpAndSettle();
      expect(videos, 1);
      expect(opened, [_link]);
      expect(saved, hasLength(1));
      expect(find.text('Abrir no YouTube'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.pumpAndSettle();
      expect((videos, opened.length), (1, 2));
    });

    testWidgets('fechou o vídeo antes do fim: não abre e avisa', (tester) async {
      setUpSheet(adsOn: true);
      nextOutcome = RewardedOutcome.dismissed;
      await tester.pumpWidget(_app(const MatchStreamSheet(match: _live)));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.pump();
      expect(opened, isEmpty);
      expect(saved, isEmpty);
      expect(find.text('Assista o vídeo até o fim para abrir no YouTube'), findsOneWidget);
    });

    testWidgets('já liberada hoje ou sem anúncio: abre direto', (tester) async {
      setUpSheet(adsOn: true);
      saved.add(StreamUnlock.key(_live.id, DateTime.now()));
      await tester.pumpWidget(_app(const MatchStreamSheet(match: _live)));
      await tester.pump();
      expect(find.text('Abrir no YouTube'), findsOneWidget);
      setUpSheet(adsOn: false);
      await tester.pumpWidget(_app(const MatchStreamSheet(key: ValueKey('b'), match: _live)));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.tap(find.byKey(const ValueKey('match-stream-open-youtube')));
      await tester.pumpAndSettle();
      expect(videos, 0);
      expect(opened, [_link]);
    });
  });

  group('compartilhar a transmissão', () {
    testWidgets('texto: placar ao vivo ou horário, e o link /aovivo', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(_app(Builder(builder: (context) {
        l10n = AppLocalizations.of(context);
        return const SizedBox();
      })));
      final live = matchStreamShareText(l10n, _live, season: '2026', now: _now);
      expect(live, contains('Ao vivo agora: Açaí No Gralle 1 × 2 Santo Inácio EC'));
      expect(live, contains('https://arenasoccerflutter.web.app/aovivo/2026/b'));
      final upcoming = matchStreamShareText(l10n, _today, season: '2026', now: _now);
      expect(upcoming, contains('Lava Jato FC x Volta Redonda às 19:30'));
      expect(upcoming, contains('/aovivo/2026/a'));
    });

    testWidgets('"Mandar no WhatsApp" abre o wa.me; sem WhatsApp, o compartilhar', (tester) async {
      final opened = <String>[];
      final shared = <String>[];
      var whatsapp = true;
      MatchStreamSheet.embedPlayer = false;
      MatchStreamSheet.adsOnForTest = false;
      MatchStreamSheet.open = (uri) async {
        opened.add(uri.toString());
        return whatsapp;
      };
      MatchStreamSheet.shareText = (text) async => shared.add(text);
      addTearDown(() {
        MatchStreamSheet.embedPlayer = true;
        MatchStreamSheet.adsOnForTest = null;
      });
      await tester.pumpWidget(_app(const MatchStreamSheet(match: _live, season: '2026')));
      await tester.tap(find.byKey(const ValueKey('match-stream-share-whatsapp')));
      await tester.pump();
      expect(opened.single, startsWith('https://wa.me/?text='));
      expect(Uri.decodeComponent(opened.single), contains('/aovivo/2026/b'));
      whatsapp = false;
      await tester.tap(find.byKey(const ValueKey('match-stream-share-whatsapp')));
      await tester.pump();
      expect(shared, hasLength(1));
      await tester.tap(find.byKey(const ValueKey('match-stream-share')));
      await tester.pump();
      expect(shared, hasLength(2));
    });
  });
}
