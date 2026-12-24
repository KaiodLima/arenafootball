import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/home/presentation/bloc/home_state.dart';
import 'package:arena_soccer/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_tab.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/domain/usecases/watch_my_player_request_usecase.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_state.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_user_player_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/themes/app_theme.dart';

// Prévia em PNG fora do CI: PROFILE_TAB_PREVIEW=1 flutter test test/features/home/profile_tab_test.dart
// → build/profile_tab_previews/<caso>.png

class _Session extends Cubit<SessionState> implements SessionCubit {
  _Session(UserDTO? user) : super(SessionState(user: user));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MyPlayer extends MyPlayerCubit {
  _MyPlayer(MyPlayerState state) : super(_NoRequest(), _NoUserPlayer()) {
    emit(state);
  }
}

class _NoRequest implements WatchMyPlayerRequestUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoUserPlayer implements WatchUserPlayerUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

const _user = UserDTO(id: 'u1', name: 'Kaio Lima', email: 'k@x.com', favoriteTeam: 'Lava Jato');
const _athlete = PlayerDTO(id: 'p1', name: 'Kaio Lima', team: 'Lava Jato', teamId: '1', userId: 'u1');

PlayerRequestDTO _request(PlayerRequestStatus status, {String reason = ''}) => PlayerRequestDTO(
      userId: 'u1',
      name: 'Kaio Lima',
      team: 'Lava Jato',
      region: 'Floresta',
      season: '2023',
      status: status,
      reason: reason,
    );

void main() {
  final pushed = <String?>[];
  final athleteCalls = <(String, String?)>[];

  Future<void> pump(
    WidgetTester tester, {
    UserDTO? user,
    MyPlayerState myPlayer = const MyPlayerState(),
    double width = 400,
    double height = 1300,
    GlobalKey? boundary,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    pushed.clear();
    athleteCalls.clear();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(create: (_) => _Session(user)),
        BlocProvider<MyPlayerCubit>(create: (_) => _MyPlayer(myPlayer)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        onGenerateRoute: (settings) {
          pushed.add(settings.name);
          return MaterialPageRoute(builder: (_) => const SizedBox());
        },
        home: RepaintBoundary(
          key: boundary,
          child: Scaffold(
            body: ProfileTab(
              athleteBuilder: (id, season, top) {
                athleteCalls.add((id, season));
                return Column(children: [top, const Text('perfil-embutido')]);
              },
            ),
            bottomNavigationBar: HomeBottomBar(selected: HomeTab.profile, onSelected: (_) {}),
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('convidado: prévia da vitrine e "Entrar"', (tester) async {
    await pump(tester);
    expect(find.text('Seu perfil no Arena'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-guest-login')));
    await tester.pump();
    expect(pushed.last, AppRoutes.loginPage);
  });

  testWidgets('logado sem atleta: conta, convite "Sou jogador" e atalhos', (tester) async {
    await pump(tester, user: _user);
    expect(find.byKey(const ValueKey('profile-account-card')), findsOneWidget);
    expect(find.text('Torcedor do Lava Jato'), findsOneWidget);
    expect(find.text('Monte sua vitrine de atleta'), findsOneWidget);
    expect(find.byKey(ValueKey('profile-shortcut-${AppRoutes.fanCardPage}')), findsOneWidget);
    expect(find.byKey(ValueKey('profile-shortcut-${AppRoutes.settingsPage}')), findsOneWidget);
    // Sem o cubit da indicação = desligada.
    expect(find.byKey(ValueKey('profile-shortcut-${AppRoutes.referralPage}')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('profile-player-request')));
    await tester.pump();
    expect(pushed.last, AppRoutes.playerRequestPage);
    expect(athleteCalls, isEmpty);
  });

  testWidgets('pedido pendente: "em análise" com o time e "Ver meu pedido"', (tester) async {
    await pump(tester, user: _user, myPlayer: MyPlayerState(request: _request(PlayerRequestStatus.pending)));
    expect(find.text('Pedido em análise'), findsOneWidget);
    expect(find.text('Lava Jato'), findsOneWidget);
    expect(find.text('Ver meu pedido'), findsOneWidget);
  });

  testWidgets('pedido rejeitado: o motivo e "Pedir de novo"', (tester) async {
    await pump(tester,
        user: _user, myPlayer: MyPlayerState(request: _request(PlayerRequestStatus.rejected, reason: 'Time errado')));
    expect(find.text('Pedido não aprovado'), findsOneWidget);
    expect(find.text('Time errado'), findsOneWidget);
    expect(find.text('Pedir de novo'), findsOneWidget);
  });

  testWidgets('com atleta: o perfil embutido do atleta da conta com a faixa da conta', (tester) async {
    await pump(tester, user: _user, myPlayer: const MyPlayerState(player: _athlete));
    expect(find.text('perfil-embutido'), findsOneWidget);
    expect(athleteCalls.single.$1, 'p1');
    expect(find.byKey(const ValueKey('profile-account-strip')), findsOneWidget);
    expect(find.text('Monte sua vitrine de atleta'), findsNothing);
  });

  testWidgets('barra com 5 abas: Perfil no fim, com a foto quando tem', (tester) async {
    HomeTab? chosen;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        bottomNavigationBar: HomeBottomBar(selected: HomeTab.news, onSelected: (tab) => chosen = tab),
      ),
    ));
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    await tester.tap(find.text('Perfil'));
    expect(chosen, HomeTab.profile);
    expect(find.byKey(const ValueKey('home-profile-photo')), findsNothing);
  });

  testWidgets('rótulos da barra em uma linha (360 px, normal e organizador)', (tester) async {
    // Fonte real: a do teste (Ahem) mede cada letra como um quadrado.
    await tester.runAsync(() => _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']));
    for (final organizer in [false, true]) {
      tester.view.physicalSize = const Size(360, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          bottomNavigationBar: HomeBottomBar(selected: HomeTab.news, onSelected: (_) {}, organizerMode: organizer),
        ),
      ));
      final one = tester.getSize(find.text('Início')).height;
      for (final label in ['Perfil', organizer ? 'Meus camp.' : 'Torneios', 'Times', 'Tabelas']) {
        expect(tester.getSize(find.text(label)).height, one, reason: label);
      }
    }
  });

  testWidgets('320 px sem estouro (sem atleta e barra)', (tester) async {
    await pump(tester,
        user: _user, myPlayer: MyPlayerState(request: _request(PlayerRequestStatus.pending)), width: 320, height: 1300);
    expect(tester.takeException(), isNull);
  });

  final skipPreview = Platform.environment['PROFILE_TAB_PREVIEW'] != '1';
  Future<void> preview(WidgetTester tester, String name,
      {UserDTO? user, MyPlayerState myPlayer = const MyPlayerState(), double width = 400}) async {
    await tester.runAsync(() async {
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    final key = GlobalKey();
    await pump(tester, user: user, myPlayer: myPlayer, width: width, height: 1250, boundary: key);
    const dir = 'build/profile_tab_previews';
    Directory(dir).createSync(recursive: true);
    final png = await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    File('$dir/$name.png').writeAsBytesSync(png!);
  }

  testWidgets('prévia: convidado', (tester) => preview(tester, 'convidado'), skip: skipPreview);
  testWidgets('prévia: sem atleta', (tester) => preview(tester, 'sem_atleta', user: _user), skip: skipPreview);
  testWidgets('prévia: barra 360', (tester) => preview(tester, 'sem_atleta_360', user: _user, width: 360),
      skip: skipPreview);
  testWidgets(
      'prévia: pedido pendente 320',
      (tester) => preview(tester, 'pendente_320',
          user: _user, myPlayer: MyPlayerState(request: _request(PlayerRequestStatus.pending)), width: 320),
      skip: skipPreview);
}
