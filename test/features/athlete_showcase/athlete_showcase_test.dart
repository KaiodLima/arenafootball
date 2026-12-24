import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/storage_upload_service.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/showcase_draft.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/athlete_showcase_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/showcase_edit_cubit.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_podium.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_enrollment.dart';
import 'package:arena_soccer/features/players/domain/player_season_summary.dart';

import 'showcase_fakes.dart';

const _cup = ChampionshipDTO(
  id: 'doc-cup',
  championshipId: 7,
  title: 'Copa Floresta',
  closed: true,
  champion: ChampionshipPodiumTeam(teamId: 't1', name: 'Lava Jato'),
  runnerUp: ChampionshipPodiumTeam(teamId: 't2', name: 'Racing'),
);
const _league = ChampionshipDTO(
  id: 'doc-league',
  championshipId: 8,
  title: 'Liga Regional',
  closed: true,
  champion: ChampionshipPodiumTeam(teamId: 't9', name: 'Outro'),
  runnerUp: ChampionshipPodiumTeam(teamId: 't2', name: 'Racing'),
);
const _open = ChampionshipDTO(
  id: 'doc-open',
  championshipId: 9,
  title: 'Aberta',
  champion: ChampionshipPodiumTeam(teamId: 't1', name: 'Lava Jato'),
);

const _dudu = PlayerDTO(
  id: 'dudu',
  name: 'Dudu',
  team: 'Lava Jato',
  teamId: 't1',
  userId: 'u1',
  hasEnrollmentField: true,
  enrollments: [
    PlayerEnrollment(championshipId: 7, teamId: 't1', team: 'Lava Jato', goals: 9, assists: 2),
    PlayerEnrollment(championshipId: 8, teamId: 't2', team: 'Racing', goals: 4, assists: 6),
    PlayerEnrollment(championshipId: 9, teamId: 't1', team: 'Lava Jato', goals: 3),
  ],
);

class _FakeStorage implements StorageUploadService {
  final uploads = <String>[];

  @override
  Future<Either<Failure, String>> uploadImage({
    required File file,
    required String folder,
    String? fileName,
    ImageUploadProfile? profile,
  }) async {
    uploads.add('$folder/$fileName');
    return Right('https://img/$fileName.jpg');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AthleteTitles', () {
    test('campeão e vice pelo time da inscrição; competição aberta não conta', () {
      final titles = AthleteTitles.of([
        const SeasonTitleInput(season: '2025', player: _dudu, championships: [_cup, _league, _open]),
      ]);
      expect(titles.map((t) => (t.kind, t.championship, t.team)), [
        (AthleteTitleKind.champion, 'Copa Floresta', 'Lava Jato'),
        (AthleteTitleKind.runnerUp, 'Liga Regional', 'Racing'),
      ]);
    });

    test('atleta antigo (sem inscrições) conta pelo time principal', () {
      const legacy = PlayerDTO(id: 'old', name: 'Velho', team: 'Lava Jato', teamId: 't1');
      final titles = AthleteTitles.of([
        const SeasonTitleInput(season: '2023', player: legacy, championships: [_cup, _league]),
      ]);
      expect(titles.single.kind, AthleteTitleKind.champion);
      expect(titles.single.team, 'Lava Jato');
      // Sem números por competição: nenhum líder a ler.
      expect(AthleteTitles.leaderCandidates(legacy, [_cup, _league]), isEmpty);
    });

    test('artilheiro e garçom: maior número > 0, empate leva os dois', () {
      final titles = AthleteTitles.of([
        const SeasonTitleInput(
          season: '2025',
          player: _dudu,
          championships: [_cup, _league],
          leaders: {
            7: ChampionshipLeaders(
              goals: [LeaderEntry(playerId: 'dudu', value: 9), LeaderEntry(playerId: 'x', value: 9)],
              assists: [LeaderEntry(playerId: 'x', value: 5), LeaderEntry(playerId: 'dudu', value: 2)],
            ),
            8: ChampionshipLeaders(assists: [LeaderEntry(playerId: 'dudu', value: 6)]),
          },
        ),
      ]);
      final scorer = titles.where((t) => t.kind == AthleteTitleKind.topScorer).single;
      expect((scorer.championship, scorer.value), ('Copa Floresta', 9));
      final assists = titles.where((t) => t.kind == AthleteTitleKind.topAssists).single;
      expect((assists.championship, assists.value), ('Liga Regional', 6));
      expect(ChampionshipLeaders.leads(const [LeaderEntry(playerId: 'dudu', value: 0)], 'dudu'), isFalse);
    });

    test('só as encerradas em que ele marcou viram leitura de líderes', () {
      expect(AthleteTitles.leaderCandidates(_dudu, [_cup, _league, _open]).map((c) => c.championshipId), [7, 8]);
    });

    test('ordem: temporada mais recente primeiro, depois o tipo; craque soma no resumo', () {
      final titles = AthleteTitles.of([
        const SeasonTitleInput(season: '2024', player: _dudu, championships: [_cup], bestPlayerAwards: 2),
        const SeasonTitleInput(season: '2025', player: _dudu, championships: [_league], bestPlayerAwards: 3),
      ]);
      expect(titles.map((t) => (t.season, t.kind)), [
        ('2025', AthleteTitleKind.runnerUp),
        ('2025', AthleteTitleKind.bestPlayer),
        ('2024', AthleteTitleKind.champion),
        ('2024', AthleteTitleKind.bestPlayer),
      ]);
      final summary = AthleteTitles.summaryOf(titles);
      expect((summary.titles, summary.runnerUps, summary.bestPlayer), (1, 1, 5));
    });

    test('líderes vão e voltam do cache', () {
      const leaders = ChampionshipLeaders(
        goals: [LeaderEntry(playerId: 'a', value: 3)],
        assists: [LeaderEntry(playerId: 'b', value: 1)],
      );
      expect(ChampionshipLeaders.fromCache(leaders.toCache()), leaders);
    });
  });

  group('ShowcaseDTO', () {
    test('ida e volta pelo mapa do Firestore', () {
      const showcase = ShowcaseDTO(
        userId: 'u1',
        bio: 'Atacante',
        foot: DominantFoot.left,
        height: 178,
        city: 'Floresta',
        links: {ShowcaseNetwork.instagram: 'https://instagram.com/dudu'},
        coverUrl: 'https://img/capa.jpg',
        photos: [ShowcasePhoto(id: 'f1', url: 'https://img/1.jpg', caption: 'Final', addedAt: 5)],
        videos: [ShowcaseVideo(id: 'v1', url: 'https://youtu.be/x', title: 'Golaço', addedAt: 6)],
        titles: [DeclaredTitle(id: 't1', title: 'Copa Verão', competition: 'Liga X', year: 2022)],
      );
      final map = showcase.toMap();
      expect(map['uid'], 'u1');
      expect(map['peDominante'], 'esquerdo');
      expect(map['redes'], {'instagram': 'https://instagram.com/dudu'});
      expect(ShowcaseDTO.fromMap('u1', map), showcase);
      expect(showcase.isEmpty, isFalse);
      expect(const ShowcaseDTO(userId: 'u1').isEmpty, isTrue);
    });

    test('valores estranhos do doc viram padrões', () {
      final showcase = ShowcaseDTO.fromMap('u1', {
        'peDominante': 'canhoto',
        'altura': '180',
        'titulos': [
          {'id': 't', 'titulo': 'X', 'colocacao': 'qualquer'},
        ],
        'fotos': 'quebrado',
      });
      expect(showcase.foot, isNull);
      expect(showcase.height, 180);
      expect(showcase.titles.single.placement, DeclaredPlacement.other);
      expect(showcase.photos, isEmpty);
    });
  });

  group('ShowcaseValidation', () {
    test('limites e links', () {
      expect(ShowcaseValidation.issuesOf(const ShowcaseDTO(userId: 'u')), isEmpty);
      expect(
        ShowcaseValidation.issuesOf(ShowcaseDTO(
          userId: 'u',
          bio: 'x' * 301,
          height: 90,
          links: const {ShowcaseNetwork.tiktok: 'tiktok.com/@dudu'},
        )),
        [ShowcaseIssue.bioTooLong, ShowcaseIssue.heightInvalid, ShowcaseIssue.linkInvalid],
      );
      expect(ShowcaseValidation.heightOk(0), isTrue);
      expect(ShowcaseValidation.heightOk(231), isFalse);
    });

    test('vídeo: link obrigatório e válido, limite de 10', () {
      const empty = ShowcaseDTO(userId: 'u');
      expect(ShowcaseValidation.videoIssue(empty, url: '', title: ''), ShowcaseVideoIssue.linkInvalid);
      expect(ShowcaseValidation.videoIssue(empty, url: 'youtube', title: ''), ShowcaseVideoIssue.linkInvalid);
      expect(ShowcaseValidation.videoIssue(empty, url: 'https://youtu.be/x', title: ''), isNull);
      final full = ShowcaseDTO(
        userId: 'u',
        videos: [for (var i = 0; i < 10; i++) ShowcaseVideo(id: '$i', url: 'https://youtu.be/$i')],
      );
      expect(ShowcaseValidation.videoIssue(full, url: 'https://youtu.be/x', title: ''), ShowcaseVideoIssue.full);
    });

    test('título declarado: nome obrigatório e ano plausível', () {
      expect(ShowcaseValidation.titleIssue(const DeclaredTitle(id: 't', title: ' ')), DeclaredTitleIssue.titleMissing);
      expect(ShowcaseValidation.titleIssue(const DeclaredTitle(id: 't', title: 'Copa', year: 1800)),
          DeclaredTitleIssue.yearInvalid);
      expect(ShowcaseValidation.titleIssue(const DeclaredTitle(id: 't', title: 'Copa', year: 2024)), isNull);
    });
  });

  group('ShowcaseEditCubit', () {
    test('fotos até o limite; salvar envia as novas e grava as URLs', () async {
      final repository = FakeShowcaseRepository();
      final storage = _FakeStorage();
      final cubit = ShowcaseEditCubit(
        SaveShowcaseUseCase(repository, storage),
        initial: ShowcaseDTO(
          userId: 'u1',
          photos: [for (var i = 0; i < 10; i++) ShowcasePhoto(id: 'old$i', url: 'https://img/old$i.jpg')],
        ),
      );
      final added = cubit.addPhotos([File('a.jpg'), File('b.jpg'), File('c.jpg')]);
      expect(added, 2);
      expect(cubit.state.draft.photos.length, ShowcaseLimits.photos);
      expect(cubit.addVideo(url: 'nada', title: ''), ShowcaseVideoIssue.linkInvalid);
      expect(cubit.addVideo(url: 'https://youtu.be/x', title: 'Golaço'), isNull);
      await cubit.save();
      expect(cubit.state.status, ShowcaseEditStatus.saved);
      expect(storage.uploads.length, 2);
      expect(storage.uploads.first, startsWith('vitrines/u1/foto_'));
      final saved = repository.saved.single;
      expect(saved.photos.every((p) => p.url.startsWith('https://')), isTrue);
      expect(saved.videos.single.title, 'Golaço');
      await cubit.close();
    });

    test('nada mudou ou com problema: não salva', () async {
      final repository = FakeShowcaseRepository();
      final cubit =
          ShowcaseEditCubit(SaveShowcaseUseCase(repository, _FakeStorage()), initial: const ShowcaseDTO(userId: 'u1'));
      await cubit.save();
      cubit.setHeight(50);
      expect(cubit.state.canSave, isFalse);
      await cubit.save();
      expect(repository.saved, isEmpty);
      cubit.setHeight(180);
      expect(cubit.state.canSave, isTrue);
      await cubit.close();
    });

    test('título declarado novo e editado pelo id', () async {
      final cubit = ShowcaseEditCubit(SaveShowcaseUseCase(FakeShowcaseRepository(), _FakeStorage()),
          initial: const ShowcaseDTO(userId: 'u1'));
      final id = cubit.newTitleId();
      expect(cubit.saveTitle(DeclaredTitle(id: id, title: '')), DeclaredTitleIssue.titleMissing);
      expect(cubit.saveTitle(DeclaredTitle(id: id, title: ' Copa Verão ', year: 2022)), isNull);
      expect(cubit.saveTitle(DeclaredTitle(id: id, title: 'Copa Inverno', year: 2022)), isNull);
      expect(cubit.state.draft.titles.single.title, 'Copa Inverno');
      cubit.removeTitle(id);
      expect(cubit.state.draft.titles, isEmpty);
      await cubit.close();
    });
  });

  group('AthleteShowcaseCubit', () {
    test('segue a vitrine da conta; sem conta = carregada e vazia', () async {
      final cubit = fakeShowcaseCubit(showcases: {'u1': const ShowcaseDTO(userId: 'u1', bio: 'Oi')});
      cubit.follow('u1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.showcase?.bio, 'Oi');
      expect(cubit.state.loaded, isTrue);
      cubit.follow('');
      expect(cubit.state.showcase, isNull);
      expect(cubit.state.loaded, isTrue);
      await cubit.close();
    });

    test('títulos pelas temporadas do histórico, com os líderes das encerradas', () async {
      final leaders = FakeLeaders({
        7: const ChampionshipLeaders(goals: [LeaderEntry(playerId: 'dudu', value: 9)]),
      });
      final cubit = AthleteShowcaseCubit(
        WatchShowcaseUseCase(FakeShowcaseRepository()),
        FakeSeasonChampionships({
          '2025': [_cup],
          '2024': [_league],
        }),
        leaders,
      );
      await cubit.loadTitles(
        player: _dudu,
        season: '2025',
        history: const [
          PlayerSeasonSummary(season: '2025', player: _dudu, awards: 1),
          PlayerSeasonSummary(season: '2024', player: _dudu, awards: 2),
        ],
        awards: 3,
      );
      expect(cubit.state.titlesLoaded, isTrue);
      expect(cubit.state.titles.map((t) => (t.season, t.kind, t.value)), [
        ('2025', AthleteTitleKind.champion, 0),
        ('2025', AthleteTitleKind.topScorer, 9),
        ('2025', AthleteTitleKind.bestPlayer, 3),
        ('2024', AthleteTitleKind.runnerUp, 0),
        ('2024', AthleteTitleKind.bestPlayer, 2),
      ]);
      // Entrada nova (sem histórico) lê só a 2025; repetida não lê de novo.
      final calls = leaders.calls.length;
      await cubit.loadTitles(player: _dudu, season: '2025', history: const [], awards: 3);
      await cubit.loadTitles(player: _dudu, season: '2025', history: const [], awards: 3);
      expect(leaders.calls.length, calls + 1);
      await cubit.close();
    });
  });
}
