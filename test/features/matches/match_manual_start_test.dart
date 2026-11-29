import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/datasources/match_settings_datasource.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';
import 'package:arena_soccer/features/matches/data/repositories/match_settings_repository_impl.dart';
import 'package:arena_soccer/features/matches/domain/live_match_card.dart';
import 'package:arena_soccer/features/matches/domain/match_clock.dart';
import 'package:arena_soccer/features/matches/domain/match_start.dart';
import 'package:arena_soccer/features/matches/domain/repositories/match_settings_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/match_settings_usecases.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/presentation/widgets/match_card.dart';
import 'package:arena_soccer/features/news/data/dtos/live_clock.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/predictions/domain/prediction_hub.dart';
import 'package:arena_soccer/features/predictions/presentation/bloc/prediction_hub_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/result_art_data.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

// Partida de 22/11/2026 às 16:00 de Brasília (19:00 UTC), 90 min, início
// automático desligado.
const _manual = MatchDTO(
  id: 'm1',
  homeTeam: 'Lava Jato',
  awayTeam: 'Volta',
  date: '22/11/2026',
  time: '16:00',
  manualStart: true,
);

final _before = DateTime.utc(2026, 11, 22, 18, 30); // 15:30 Brasília
final _after = DateTime.utc(2026, 11, 22, 21, 0); // 18:00 Brasília (passou do fim pelo horário)
final _lateNight = DateTime.utc(2026, 11, 23, 2, 30); // 23:30 Brasília, mesmo dia
final _nextDay = DateTime.utc(2026, 11, 23, 12, 0); // 09:00 Brasília do dia seguinte

/// `config/partidas` falso: conta as leituras.
class _SettingsSource implements MatchSettingsDataSource {
  MatchSettingsDTO settings = const MatchSettingsDTO(autoStart: false);
  int reads = 0;
  final saved = <MatchSettingsDTO>[];

  @override
  Future<Either<Failure, MatchSettingsDTO>> getSettings() async {
    reads++;
    return Right(settings);
  }

  @override
  Future<Either<Failure, void>> saveSettings(MatchSettingsDTO settings) async {
    saved.add(settings);
    this.settings = settings;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('MatchStart', () {
    test('pendente: início manual sem status nem inicioEm', () {
      expect(MatchStart.isManualPending(_manual), isTrue);
      expect(MatchStart.isManualPending(_manual.copyWith(manualStart: false)), isFalse);
      expect(
        MatchStart.isManualPending(_manual.copyWith(
          manualStatus: MatchManualStatus.live,
          startedAt: DateTime.utc(2026, 11, 22, 19, 30),
        )),
        isFalse,
      );
      expect(MatchStart.isManualPending(_manual.copyWith(manualStatus: MatchManualStatus.finished)), isFalse);
    });

    test('dia passado em Brasília', () {
      expect(MatchStart.isPastDay(_manual, _lateNight), isFalse);
      expect(MatchStart.isPastDay(_manual, _nextDay), isTrue);
    });

    test('DTO: lê e grava `inicioManual` (doc e cache); ausente = automático', () {
      expect(_manual.toMap()['inicioManual'], isTrue);
      expect(_manual.copyWith(manualStart: false).toMap().containsKey('inicioManual'), isFalse);
      expect(MatchDTO.fromCache(_manual.toCache()).manualStart, isTrue);
      expect(MatchDTO.fromCache(_manual.copyWith(manualStart: false).toCache()).manualStart, isFalse);
      // "Atrasou" e "Iniciar" de novo mantêm a escolha.
      expect(_manual.withDelay('17:00', originalTime: '16:00', resetClock: true).manualStart, isTrue);
      expect(_manual.withRestartedClock(_after).manualStart, isTrue);
    });
  });

  group('MatchCardStatus com início manual', () {
    test('antes do horário: antes do jogo, muda no horário', () {
      final status = MatchCardStatus.of(_manual, _before);
      expect(status.upcoming, isTrue);
      expect(status.nextChange, DateTime.utc(2026, 11, 22, 19, 0));
    });

    test('depois do horário, no mesmo dia: AGUARDANDO (sem AO VIVO nem fim pelo horário)', () {
      for (final now in [DateTime.utc(2026, 11, 22, 19, 5), _after, _lateNight]) {
        final status = MatchCardStatus.of(_manual, now);
        expect(status.waiting, isTrue, reason: '$now');
        expect(status.live, isFalse);
        expect(status.finished, isFalse);
        expect(status.upcoming, isFalse);
      }
    });

    test('dia seguinte: encerrada (sem resultado)', () {
      final status = MatchCardStatus.of(_manual, _nextDay);
      expect(status.finished, isTrue);
      expect(status.waiting, isFalse);
    });

    test('iniciada (inicioEm): segue o relógio real', () {
      final started = _manual.copyWith(
        manualStatus: MatchManualStatus.live,
        startedAt: DateTime.utc(2026, 11, 22, 20, 0), // 17:00 Brasília, 1 h atrasada
      );
      final status = MatchCardStatus.of(started, DateTime.utc(2026, 11, 22, 20, 30));
      expect(status.live, isTrue);
      final clock = MatchClock.of(started, DateTime.utc(2026, 11, 22, 20, 30));
      expect(clock.minute, 31);
      expect(MatchClock.expectedEnd(started, _after), DateTime.utc(2026, 11, 22, 21, 30));
    });

    test('automático (sem a chave): como sempre, AO VIVO e encerrada pelo horário', () {
      final auto = _manual.copyWith(manualStart: false);
      expect(MatchCardStatus.of(auto, DateTime.utc(2026, 11, 22, 19, 30)).live, isTrue);
      expect(MatchCardStatus.of(auto, _after).finished, isTrue);
    });

    test('ações do admin: "Iniciar" enquanto aguarda', () async {
      final status = MatchCardStatus.of(_manual, _after);
      final l10n = await AppLocalizations.delegate.load(const Locale('pt'));
      final actions = matchPhaseActions(l10n, _manual, status, _after);
      expect(actions.map((a) => a.phase), contains(MatchPhase.start));
    });
  });

  group('relógio', () {
    test('MatchClock: sem minuto nem fim esperado enquanto pendente', () {
      final clock = MatchClock.of(_manual, _after);
      expect(clock.minute, isNull);
      expect(clock.minuteLabel, isNull);
      expect(MatchClock.expectedEnd(_manual, _after), isNull);
      expect(MatchClock.runningLabel(_manual, _after), isNull);
    });

    test('card ao vivo do feed: o relógio copiado leva a chave e espera o "Iniciar"', () {
      final clock = LiveClock.of(_manual);
      expect(clock.manualStart, isTrue);
      expect(clock.toMap()['inicioManual'], isTrue);
      expect(LiveClock.fromMap(clock.toCache())!.manualStart, isTrue);
      expect(MatchClock.of(clock.toMatch(), _after).minute, isNull);
      expect(LiveClock.of(_manual.copyWith(manualStart: false)).toMap().containsKey('inicioManual'), isFalse);
    });
  });

  group('não marcam encerrada enquanto espera', () {
    test('LiveMatchCard.statusOf: pendente e pausada no mesmo dia = ao vivo; dia seguinte = fim', () {
      expect(LiveMatchCard.statusOf(_manual, _after), NewsDTO.matchStatusLive);
      final paused = _manual.copyWith(manualStart: false, manualStatus: MatchManualStatus.waiting);
      expect(LiveMatchCard.statusOf(paused, _after), NewsDTO.matchStatusLive);
      expect(LiveMatchCard.statusOf(_manual, _nextDay), NewsDTO.matchStatusFinished);
    });

    test('ResultArtData.statusOf: pendente e pausada = antes do jogo; dia seguinte = encerrada', () {
      expect(ResultArtData.statusOf(_manual, _after), ArtMatchStatus.notStarted);
      final paused = _manual.copyWith(manualStart: false, manualStatus: MatchManualStatus.waiting);
      expect(ResultArtData.statusOf(paused, _after), ArtMatchStatus.notStarted, reason: 'pausada passou do horário');
      expect(ResultArtData.statusOf(_manual, _nextDay), ArtMatchStatus.finished);
      final auto = _manual.copyWith(manualStart: false);
      expect(ResultArtData.statusOf(auto, _after), ArtMatchStatus.finished);
    });
  });

  test('palpite fecha no horário marcado mesmo com início manual', () {
    expect(MatchCardStatus.of(_manual, _before).upcoming, isTrue);
    expect(hubPhaseOf(_manual, _before), HubMatchPhase.open);
    final afterKickoff = DateTime.utc(2026, 11, 22, 19, 1);
    expect(MatchCardStatus.of(_manual, afterKickoff).upcoming, isFalse, reason: 'a folha do palpite trava');
    expect(hubPhaseOf(_manual, afterKickoff), HubMatchPhase.waiting);
  });

  group('configuração geral (`config/partidas`)', () {
    late Directory dir;
    late Box<String> box;

    setUpAll(() {
      dir = Directory.systemTemp.createTempSync('arena_match_settings_test');
      Hive.init(dir.path);
    });

    tearDownAll(() async {
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    setUp(() async => box = await Hive.openBox<String>('match_settings_${DateTime.now().microsecondsSinceEpoch}'));

    tearDown(() async => box.deleteFromDisk());

    MatchSettingsCacheFirstUseCase useCase(IMatchSettingsRepository repository) => MatchSettingsCacheFirstUseCase(
          GetMatchSettingsUseCase(repository),
          GetCachedMatchSettingsUseCase(repository),
          SaveMatchSettingsCacheUseCase(repository),
        );

    test('sem o doc = início automático ligado', () {
      expect(MatchSettingsDTO.fromMap(null).autoStart, isTrue);
      expect(MatchSettingsDTO.fromMap(const {'inicioAutomatico': false}).autoStart, isFalse);
    });

    test('cache de 1 h: válido não lê; salvar apaga e o próximo lê de novo', () async {
      final source = _SettingsSource();
      final repository = MatchSettingsRepositoryImpl(source, CacheStore(box));
      expect((await useCase(repository).latest()).autoStart, isFalse);
      expect(source.reads, 1);
      expect((await useCase(repository).latest()).autoStart, isFalse);
      expect(source.reads, 1, reason: 'dentro da validade');

      await SaveMatchSettingsUseCase(repository)(const MatchSettingsDTO());
      expect(source.saved.single.autoStart, isTrue);
      expect((await useCase(repository).latest()).autoStart, isTrue);
      expect(source.reads, 2, reason: 'salvar apagou o cache');
    });

    test('cache vencido revalida', () async {
      final source = _SettingsSource();
      final old = MatchSettingsRepositoryImpl(
        source,
        CacheStore(box, now: () => DateTime.now().subtract(const Duration(hours: 2))),
      );
      await useCase(old).latest();
      source.settings = const MatchSettingsDTO();
      final repository = MatchSettingsRepositoryImpl(source, CacheStore(box));
      expect((await useCase(repository).latest()).autoStart, isTrue);
      expect(source.reads, 2);
    });
  });

  testWidgets('card: selo de início manual só para quem gerencia', (tester) async {
    Widget card(bool admin) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(
            body: MatchCard(
              match: _manual,
              isAdmin: admin,
              now: _after,
              onVotingTap: () {},
              onToggleVoting: () {},
              onEditScore: () {},
              onDelete: () {},
            ),
          ),
        );
    await tester.pumpWidget(card(true));
    expect(find.byKey(const ValueKey('match-manual-start')), findsOneWidget);
    expect(find.text('AGUARDANDO'), findsOneWidget);
    await tester.pumpWidget(card(false));
    expect(find.byKey(const ValueKey('match-manual-start')), findsNothing);
  });
}
