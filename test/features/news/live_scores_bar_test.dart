import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/news/data/dtos/live_clock.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/live_score_strip.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/delete_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/get_news_page_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/update_news_region_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/watch_news_feed_usecase.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_feed_cubit.dart';
import 'package:arena_soccer/features/news/presentation/widgets/live_scores_bar.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_tab.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

NewsDTO _live(String id, String home, String away, {String status = NewsDTO.matchStatusLive}) => NewsDTO(
      id: 'aovivo_$id',
      tag: NewsDTO.liveTag,
      isVisible: true,
      homeTeam: home,
      awayTeam: away,
      homeGoals: '2',
      awayGoals: '1',
      matchId: id,
      matchStatus: status,
    );

final _feed = [
  _live('m1', 'Açaí no Gralle', 'Mulekada'),
  _live('m2', 'Leões', 'Tigres'),
  for (var i = 0; i < 15; i++) NewsDTO(id: 'n$i', title: 'Notícia $i', description: 'Texto da notícia $i'),
];

class _Repo implements INewsRepository {
  @override
  Stream<Either<Failure, List<NewsDTO>>> watchNews({String? region, int limit = 20}) => Stream.value(Right(_feed));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const SessionState(user: UserDTO(id: 'u', name: 'Conta', email: 'c@x.com')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Partner extends Cubit<PartnerState> implements PartnerCubit {
  _Partner() : super(const PartnerState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LiveScoreStrip', () {
    test('só os ao vivo que não acabaram', () {
      final feed = [
        _live('a', 'A', 'B'),
        _live('b', 'C', 'D', status: NewsDTO.matchStatusFinished),
        const NewsDTO(id: 'n', title: 'Notícia'),
        NewsDTO(
          id: 'aovivo_c',
          tag: NewsDTO.liveTag,
          isVisible: true,
          liveClock: const LiveClock(status: NewsDTO.matchStatusFinished),
        ),
        _live('d', 'E', 'F', status: NewsDTO.matchStatusHalfTime),
      ];
      expect(LiveScoreStrip.matchesOf(feed).map((n) => n.id), ['aovivo_a', 'aovivo_d']);
    });

    test('aparece só depois de passar um card e sem card à vista', () {
      bool visible({bool has = true, double offset = 500, List<double> at = const [300], bool seen = false}) =>
          LiveScoreStrip.visible(hasMatches: has, offset: offset, passedAt: at, anyCardVisible: seen);
      expect(visible(), isTrue);
      expect(visible(offset: 200), isFalse);
      expect(visible(seen: true), isFalse);
      expect(visible(has: false), isFalse);
      expect(visible(at: const []), isFalse);
    });
  });

  testWidgets('feed: a faixa aparece ao rolar além dos cards ao vivo e abre a partida', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = <Object?>[];
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session()),
        BlocProvider<PartnerCubit>(create: (_) => _Partner()),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
        BlocProvider<NewsFeedCubit>(
          create: (_) {
            final repo = _Repo();
            return NewsFeedCubit(
              WatchNewsFeedUseCase(repo),
              GetNewsPageUseCase(repo),
              DeleteNewsUseCase(repo),
              UpdateNewsRegionUseCase(repo),
            );
          },
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: const Scaffold(body: NewsTab()),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.matchDetailsPage) opened.add(settings.arguments);
          return MaterialPageRoute(builder: (_) => const Scaffold(body: Text('detalhe')));
        },
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    bool barShown() =>
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(of: find.byType(LiveScoresBar), matching: find.byType(AnimatedOpacity)),
            )
            .opacity ==
        1;

    expect(barShown(), isFalse);

    await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
    await settle();
    expect(barShown(), isTrue);
    expect(find.byKey(const ValueKey('live-bar-carousel')), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await settle();
    expect(barShown(), isFalse);

    await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
    await settle();
    expect(barShown(), isTrue);
    await tester.tap(find.byKey(const ValueKey('live-bar-aovivo_m1')));
    await settle();
    expect(opened, hasLength(1));
  });

  testWidgets('2+ jogos: gira sozinho, em loop, e o toque abre o jogo à vista', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 380,
            child: LiveScoresBar(
              matches: [_live('m1', 'Açaí no Gralle', 'Mulekada'), _live('m2', 'Leões', 'Tigres')],
              onTap: (news) => tapped.add(news.matchId),
            ),
          ),
        ),
      ),
    ));
    final m1 = find.byKey(const ValueKey('live-bar-aovivo_m1'));
    final m2 = find.byKey(const ValueKey('live-bar-aovivo_m2'));
    expect(m1, findsOneWidget);
    expect(m2, findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 800));
    expect(m2, findsOneWidget);
    expect(m1, findsNothing);

    await tester.tap(m2);
    expect(tapped, ['m2']);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 800));
    expect(m1, findsOneWidget);
  });
}
