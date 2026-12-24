import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/achievements/domain/achievement_metric.dart';
import 'package:arena_soccer/features/achievements/domain/suggested_achievements.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/repositories/album_repository_interface.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/page/album_page.dart';
import 'package:arena_soccer/features/album/presentation/widgets/completed_albums_section.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';
import 'package:arena_soccer/features/referrals/domain/usecases/referral_usecases.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_config_cubit.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _event = AlbumEventDTO(id: 'ev1', title: 'Copa 2025', teamIds: ['t1'], teams: ['Leões'], tradeSize: 2);
final _done = CompletedAlbumDTO(event: _event, stickers: 240, completedAt: DateTime(2026, 11, 20));

class _Repo implements IAlbumRepository {
  int remoteCalls = 0;
  List<CompletedAlbumDTO>? cached;

  @override
  Future<Either<Failure, List<CompletedAlbumDTO>>> getCompletedAlbums(String userId) async {
    remoteCalls++;
    return Right([_done]);
  }

  @override
  Future<Either<Failure, CachedValue<List<CompletedAlbumDTO>>?>> getCachedCompletedAlbums(String userId) async =>
      Right(cached == null ? null : CachedValue(cached!, DateTime.now()));

  @override
  Future<Either<Failure, void>> saveCompletedAlbumsCache(String userId, List<CompletedAlbumDTO> albums) async {
    cached = albums;
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) =>
      Stream.value(const Right([StickerDTO(id: 's1', number: 1, teamId: 't1', name: 'Rafa')]));

  @override
  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) =>
      Stream.value(const Right(UserAlbumDTO(counts: {'s1': 3}, complete: true)));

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

/// Conta quantas vezes o saldo extra foi seguido (o modo só leitura não segue).
class _Referral implements WatchReferralUseCase {
  int calls = 0;

  @override
  Stream<Either<Failure, ReferralDTO>> call(String uid) {
    calls++;
    return const Stream.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session({bool admin = false})
      : super(AuthenticatedSessionState(user: UserDTO(id: 'u1', name: 'Ana', email: 'a@x.com', isAdmin: admin)));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReferralConfig extends Cubit<ReferralConfigState> implements ReferralConfigCubit {
  _ReferralConfig() : super(const ReferralConfigState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: child,
    );

void main() {
  test('conquistas de álbum: sugeridas novas, as que faltam e a métrica como contagem', () {
    final old = [
      for (final a in suggestedAchievements())
        if (a.metric != AchievementMetric.albumComplete) a,
    ];
    final missing = missingSuggestedAchievements(old);
    expect(missing.map((a) => a.goal), [1, 3]);
    expect(missing.every((a) => a.metric == AchievementMetric.albumComplete), isTrue);
    expect(missing.first.packs, 1);
    expect(missing.first.category, AchievementCategory.album);
    expect(missingSuggestedAchievements(suggestedAchievements()), isEmpty);
    expect(AchievementMetric.albumComplete.isBoolean, isFalse, reason: 'conta os álbuns completos');
  });

  test('álbum completo: ida e volta pelo cache e leitura uma vez pelo cache', () async {
    expect(CompletedAlbumDTO.fromCache(_done.toCache()), _done);
    final repo = _Repo();
    final useCase = AlbumUseCase(repo);
    expect((await useCase.getCompletedAlbumsCacheFirst(userId: 'u1')).right.single.event.title, 'Copa 2025');
    await useCase.getCompletedAlbumsCacheFirst(userId: 'u1');
    expect(repo.remoteCalls, 1, reason: 'a 2ª vem do cache');
  });

  testWidgets('seção "Álbuns completos": cartão com o selo e o toque abre o álbum', (tester) async {
    CompletedAlbumDTO? opened;
    await tester.pumpWidget(_app(Scaffold(
      body: CompletedAlbumsSection(albums: [_done], onOpen: (a) => opened = a),
    )));
    expect(find.text('Álbuns completos'), findsOneWidget);
    expect(find.text('COMPLETO'), findsOneWidget);
    expect(find.text('240 figurinhas · completo em 20/11/2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('completed-album-ev1')));
    expect(opened, _done);
  });

  testWidgets('álbum de evento encerrado: só leitura, sem pacotinho nem troca', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final referral = _Referral();
    final cubit = AlbumCubit(AlbumUseCase(_Repo()), _Teams(), referral);
    addTearDown(cubit.close);
    await tester.pumpWidget(_app(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>.value(value: _Session()),
        BlocProvider<ReferralConfigCubit>.value(value: _ReferralConfig()),
        BlocProvider<AlbumCubit>.value(value: cubit),
      ],
      child: const StickerAlbumPage(archivedEvent: _event),
    )));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Copa 2025'), findsWidgets);
    expect(find.byKey(const ValueKey('album-archived')), findsOneWidget);
    expect(find.byKey(const ValueKey('album-trade-card')), findsNothing);
    expect(referral.calls, 0, reason: 'sem saldo extra no modo só leitura');
  });

  testWidgets('admin: engrenagem na capa abre as configurações já no evento', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> pump({required bool admin, List<Object?>? opened}) async {
      final cubit = AlbumCubit(AlbumUseCase(_Repo()), _Teams(), _Referral());
      addTearDown(cubit.close);
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        routes: {
          AppRoutes.manageAlbumPage: (context) {
            opened?.add(ModalRoute.of(context)?.settings.arguments);
            return const Scaffold(body: Text('editor'));
          },
        },
        home: MultiBlocProvider(
          providers: [
            BlocProvider<SessionCubit>.value(value: _Session(admin: admin)),
            BlocProvider<ReferralConfigCubit>.value(value: _ReferralConfig()),
            BlocProvider<AlbumCubit>.value(value: cubit),
          ],
          child: const StickerAlbumPage(archivedEvent: _event),
        ),
      ));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await pump(admin: false);
    expect(find.byKey(const ValueKey('album-admin-settings')), findsNothing);

    final opened = <Object?>[];
    await pump(admin: true, opened: opened);
    await tester.tap(find.byKey(const ValueKey('album-admin-settings')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('editor'), findsOneWidget);
    expect(opened.single, _event);
  });

  test('updateEvent: troca o evento só se for o mesmo id', () async {
    final cubit = AlbumCubit(AlbumUseCase(_Repo()), _Teams(), _Referral());
    addTearDown(cubit.close);
    cubit.start(event: _event, userId: 'u1', readOnly: true);
    cubit.updateEvent(_event.copyWith(title: 'Copa nova'));
    expect(cubit.state.event?.title, 'Copa nova');
    cubit.updateEvent(const AlbumEventDTO(id: 'outro', title: 'X'));
    expect(cubit.state.event?.id, 'ev1');
  });
}
