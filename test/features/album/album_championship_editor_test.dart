import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/repositories/album_repository_interface.dart';
import 'package:arena_soccer/features/album/domain/usecases/manage_album_usecase.dart';
import 'package:arena_soccer/features/album/presentation/bloc/manage_album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/page/manage_album_page.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _event = AlbumEventDTO(
  id: 'e1',
  title: 'Copa Floresta',
  kind: AlbumKind.championship,
  championshipDocId: 'c1',
  championshipTitle: 'Copa Floresta',
  pages: [AlbumPageDef(id: 'p1', title: 'Artilheiros'), AlbumPageDef(id: 'p2', title: 'Goleiros')],
  perPage: 3,
);
const _stickers = [
  StickerDTO(id: 's1', number: 1, name: 'Dudu', pageId: 'p1', order: 1, imageUrl: ''),
  StickerDTO(id: 's2', number: 2, name: 'Ana', pageId: 'p1', order: 2, caption: 'Lava Jato'),
];

class _Repo implements IAlbumRepository {
  final saved = <AlbumEventDTO>[];

  @override
  Stream<Either<Failure, List<AlbumEventDTO>>> watchEvents() => Stream.value(const Right([_event]));

  @override
  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) => Stream.value(const Right(_stickers));

  @override
  Future<Either<Failure, String>> saveEvent(AlbumEventDTO event) async {
    saved.add(event);
    return Right(event.id);
  }

  @override
  Future<Either<Failure, void>> saveStickers({required String eventId, required List<StickerDTO> stickers}) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements StorageUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Teams implements GetTeamsCacheFirstUseCase {
  @override
  Stream<Either<Failure, List<TeamDTO>>> call({String? region, String? season, bool force = false}) =>
      Stream.value(const Right([]));
}

class _Squads implements WatchTeamPlayersUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Championships implements GetSeasonChampionshipsCacheFirstUseCase {
  @override
  Future<Either<Failure, List<ChampionshipDTO>>> latest(String season, {bool force = false}) async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Region extends Cubit<RegionState> implements RegionCubit {
  _Region() : super(const RegionState(regions: ['Floresta'], selectedRegion: 'Floresta'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _title(int n) => 'Página $n';

void main() {
  late _Repo repo;
  late ManageAlbumCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = ManageAlbumCubit(ManageAlbumUseCase(repo, _Storage()), _Teams(), _Squads(), _Championships());
  });

  tearDown(() => cubit.close());

  test('cubit: acrescenta página e recusa cortar a que tem figurinhas', () async {
    cubit
      ..watch()
      ..edit(_event);
    await Future<void>.delayed(Duration.zero);

    expect(await cubit.setPages(count: 3, perPage: 3, defaultTitle: _title), isNull);
    expect(repo.saved.last.pages.map((p) => p.id), ['p1', 'p2', 'p3']);
    expect(repo.saved.last.pages.last.title, 'Página 3');

    final before = repo.saved.length;
    expect((await cubit.setPages(count: 3, perPage: 1, defaultTitle: _title))?.id, 'p1');
    expect(repo.saved.length, before);
  });

  testWidgets('editor: páginas com título, contagem, vagas livres e a folha com legenda', (tester) async {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<ManageAlbumCubit>.value(value: cubit),
        BlocProvider<RegionCubit>(create: (_) => _Region()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: ManageAlbumPage(),
      ),
    ));
    await tester.pumpAndSettle();
    cubit.edit(_event);
    await tester.pumpAndSettle();

    expect(find.text('ARTILHEIROS · 2/3'), findsOneWidget);
    expect(find.text('GOLEIROS · 0/3'), findsOneWidget);
    expect(find.byKey(const ValueKey('album-slot-p1-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('album-slot-p2-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('album-pages-value')), findsOneWidget);
    // O editor por times não aparece.
    expect(find.text('Gerar do elenco'), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('album-slot-p2-0')));
    await tester.tap(find.byKey(const ValueKey('album-slot-p2-0')));
    await tester.pumpAndSettle();
    expect(find.text('Legenda (opcional)'), findsOneWidget);
    expect(find.text('Escolha a foto: vaga sem foto não vira figurinha.'), findsOneWidget);
  });
}
