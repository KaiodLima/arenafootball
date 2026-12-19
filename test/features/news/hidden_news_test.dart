import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/firebase/hidden_content.dart';
import 'package:arena_soccer/core/firebase/test_content.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/news_feed_page.dart';
import 'package:arena_soccer/features/news/domain/repositories/news_repository_interface.dart';
import 'package:arena_soccer/features/news/domain/usecases/delete_news_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/get_news_page_usecase.dart';
import 'package:arena_soccer/features/news/domain/usecases/watch_news_feed_usecase.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_feed_cubit.dart';
import 'package:arena_soccer/features/news/presentation/widgets/hidden_news_badge.dart';
import 'package:arena_soccer/features/news/presentation/widgets/news_tab.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _legacyHidden = NewsDTO(id: 'antiga', title: 'Antiga sem autor', isVisible: false);
const _mineHidden = NewsDTO(id: 'minha', title: 'Minha oculta', isVisible: false, authorId: 'parc');
const _otherHidden = NewsDTO(id: 'outra', title: 'De outro', isVisible: false, authorId: 'x');
const _adHidden = NewsDTO(id: 'pub', tag: NewsDTO.adTag, title: 'Pub', isVisible: false, authorId: 'parc');
const _legacyAdHidden = NewsDTO(id: 'pub-antiga', tag: NewsDTO.adTag, title: 'Pub antiga', isVisible: false);
const _goalHidden = NewsDTO(id: 'gol', tag: NewsDTO.goalTag, isVisible: false, authorId: 'parc');
const _shown = NewsDTO(id: 'visivel', title: 'Visível', isVisible: true, authorId: 'x');

List<String> _ids(List<NewsDTO> raw) => NewsFeedPage.fromRaw(raw, limit: 20).news.map((n) => n.id).toList();

class _Repo implements INewsRepository {
  final List<NewsDTO> feed;

  _Repo(this.feed);

  @override
  Stream<Either<Failure, List<NewsDTO>>> watchNews({String? region, int limit = 20}) => Stream.value(Right(feed));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session() : super(const SessionState(user: UserDTO(id: 'parc', name: 'Parceiro', email: 'p@x.com')));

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

NewsFeedCubit _cubit(List<NewsDTO> feed) {
  final repo = _Repo(feed);
  return NewsFeedCubit(WatchNewsFeedUseCase(repo), GetNewsPageUseCase(repo), DeleteNewsUseCase(repo));
}

void main() {
  tearDown(() {
    HiddenContent.configure(isAdmin: false);
    TestContent.configure(visible: false);
  });

  test('HiddenContent: o admin vê tudo; o autor, as dele; convidado, nada', () {
    HiddenContent.configure(isAdmin: false);
    expect(HiddenContent.allows('parc'), isFalse);
    expect(HiddenContent.allows(''), isFalse);
    HiddenContent.configure(userId: 'parc', isAdmin: false);
    expect(HiddenContent.allows('parc'), isTrue);
    expect(HiddenContent.allows('x'), isFalse);
    HiddenContent.configure(userId: '', isAdmin: false);
    expect(HiddenContent.userId, isNull);
    expect(HiddenContent.allows(''), isFalse);
    HiddenContent.configure(userId: 'adm', isAdmin: true);
    expect(HiddenContent.allows('x'), isTrue);
  });

  group('feed: "Exibir" desligado', () {
    const raw = [_legacyHidden, _mineHidden, _otherHidden, _adHidden, _legacyAdHidden, _goalHidden, _shown];

    test('comum sem autor (antiga) aparece para todos; com autor, só para o autor e o admin', () {
      HiddenContent.configure(isAdmin: false);
      expect(_ids(raw), ['antiga', 'visivel']);

      HiddenContent.configure(userId: 'parc', isAdmin: false);
      expect(_ids(raw), ['antiga', 'minha', 'pub', 'visivel'], reason: 'o autor vê a notícia e a publicidade dele');

      HiddenContent.configure(userId: 'outro', isAdmin: false);
      expect(_ids(raw), ['antiga', 'visivel'], reason: 'outra conta não vê');

      HiddenContent.configure(userId: 'adm', isAdmin: true);
      expect(_ids(raw), ['antiga', 'minha', 'outra', 'pub', 'visivel'],
          reason: 'o admin vê as ocultas com autor; o card de gol e a publicidade antiga, não');
    });

    test('isHiddenPost: só comum/publicidade com autor e oculta', () {
      expect(_mineHidden.isHiddenPost, isTrue);
      expect(_adHidden.isHiddenPost, isTrue);
      expect(_legacyHidden.isHiddenPost, isFalse);
      expect(_goalHidden.isHiddenPost, isFalse);
      expect(_shown.isHiddenPost, isFalse);
    });
  });

  test('cubit: mesma região com outra sessão refiltra; a mesma sessão não reabre', () async {
    HiddenContent.configure(isAdmin: false);
    final cubit = _cubit(const [_mineHidden, _shown]);
    cubit.watch(region: 'Floresta');
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.news.map((n) => n.id), ['visivel']);
    expect(cubit.isWatching('Floresta'), isTrue);

    HiddenContent.configure(userId: 'parc', isAdmin: false);
    expect(cubit.isWatching('Floresta'), isFalse, reason: 'o login muda quem vê o oculto');
    cubit.watch(region: 'Floresta');
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.news.map((n) => n.id), ['minha', 'visivel']);

    HiddenContent.configure(isAdmin: false);
    cubit.watch(region: 'Floresta');
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.news.map((n) => n.id), ['visivel'], reason: 'logout esconde de novo');
    await cubit.close();
  });

  testWidgets('card oculto do autor: apagado e com o selo "Oculta"; o visível não', (tester) async {
    HiddenContent.configure(userId: 'parc', isAdmin: false);
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session()),
        BlocProvider<PartnerCubit>(create: (_) => _Partner()),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
        BlocProvider<NewsFeedCubit>(create: (_) => _cubit(const [_mineHidden, _shown, _legacyHidden])),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: Scaffold(body: NewsTab()),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Minha oculta'), findsOneWidget);
    expect(find.text('Antiga sem autor'), findsOneWidget);
    expect(find.byType(HiddenNewsBadge), findsOneWidget, reason: 'a antiga sem autor não leva o selo');
    expect(find.text('Oculta'), findsOneWidget);
    final frame = find.ancestor(of: find.text('Minha oculta'), matching: find.byType(HiddenNewsFrame));
    expect(frame, findsOneWidget);
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('Minha oculta'), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, hiddenNewsOpacity);
    expect(find.ancestor(of: find.text('Visível'), matching: find.byType(HiddenNewsFrame)), findsNothing);
  });
}
