import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';
import 'package:arena_soccer/features/fantasy/domain/repositories/fantasy_repository_interface.dart';
import 'package:arena_soccer/features/fantasy/domain/usecases/fantasy_config_usecases.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_ranking_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/widgets/fantasy_entry_card.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _Repo implements IFantasyRepository {
  Map<String, dynamic> doc = const {};

  @override
  Stream<Either<Failure, FantasyConfigDTO>> watchConfig(ChampionshipDTO championship) =>
      Stream.value(Right(FantasyConfigDTO.fromMap(championship.id, doc)));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _championship = ChampionshipDTO(id: 'c1', championshipId: 3, title: 'Copa Antiga', season: '2026');

void main() {
  late _Repo repo;
  Object? opened;
  String? route;

  setUp(() {
    repo = _Repo();
    opened = null;
    route = null;
    sl.registerLazySingleton<WatchFantasyConfigUseCase>(() => WatchFantasyConfigUseCase(repo));
  });
  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      onGenerateRoute: (settings) {
        route = settings.name;
        opened = settings.arguments;
        return MaterialPageRoute(builder: (_) => const SizedBox());
      },
      home: const Scaffold(body: FantasyEntryCard(championship: _championship)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('encerrado: "Encerrado" com o campeão e abre o ranking na aba Geral', (tester) async {
    repo.doc = {
      'ativo': false,
      'participantes': 7,
      'campeao': [
        {'uid': 'u1', 'nome': 'Ana', 'pontos': 98.5},
      ],
    };
    await pump(tester);
    expect(find.text('Arena Fantasy · Encerrado'), findsOneWidget);
    expect(find.textContaining('Campeão: Ana'), findsOneWidget);
    await tester.tap(find.text('Ver resultados'));
    await tester.pumpAndSettle();
    expect(route, AppRoutes.fantasyRankingPage);
    final args = opened as FantasyRankingArgs;
    expect((args.championship.id, args.tab), ('c1', FantasyRankingTab.overall));
  });

  testWidgets('desligado sem uso: escondido', (tester) async {
    repo.doc = {'ativo': false};
    await pump(tester);
    expect(find.byKey(const ValueKey('fantasy-entry')), findsNothing);
  });

  testWidgets('ativo: abre a escalação, como antes', (tester) async {
    repo.doc = {'ativo': true};
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('fantasy-entry')));
    await tester.pumpAndSettle();
    expect(route, AppRoutes.fantasyLineupPage);
  });
}
