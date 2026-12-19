import 'dart:async';
import 'dart:convert';

import 'package:either_dart/either.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/utils/whatsapp.dart';
import 'package:arena_soccer/features/auth/data/dtos/user_dto.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/domain/news_feed_page.dart';
import 'package:arena_soccer/features/registrations/domain/registration_draft.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/registration_export.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/manage_registration_usecase.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/registration_usecase.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_admin_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_form_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_state.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_admin_page.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_page.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_feed_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

final _now = DateTime(2026, 12, 18, 10);

NewsDTO _card({
  int slots = 0,
  int videos = 0,
  bool profile = false,
  bool closed = false,
  DateTime? closesAt,
  List<RegistrationQuestion> questions = const [],
}) =>
    NewsDTO(
      id: 'ins1',
      tag: NewsDTO.registrationTag,
      isVisible: true,
      title: 'Copa Açaí de Futsal Sub 14',
      description: 'Inscrições para a copa.',
      region: 'Floresta',
      registration: RegistrationEvent(
        ageGroup: 'Sub 14',
        slots: slots,
        closesAt: closesAt ?? _now.add(const Duration(days: 5)),
        closed: closed,
        requirements: RegistrationRequirements(videos: videos, completeProfile: profile),
        questions: questions,
      ),
    );

RegistrationEntry _entry(String uid,
        {RegistrationStatus? status, int order = 0, String name = 'Atleta', String imageUrl = 'https://x/foto.jpg'}) =>
    RegistrationEntry(
      uid: uid,
      name: name,
      birthDate: '2012-05-10',
      whatsapp: '68999990000',
      guardianName: 'Mãe',
      guardianWhatsapp: '68988880000',
      authorized: true,
      position: 'meia',
      currentTeam: 'Açaí FC',
      imageUrl: imageUrl,
      status: status,
      order: order,
    );

RegistrationFormData _validForm() => RegistrationFormData(
      name: 'João da Silva',
      birthDate: DateTime(2012, 5, 10),
      whatsapp: '(68) 99999-0000',
      guardianName: 'Maria da Silva',
      guardianWhatsapp: '68 98888-0000',
      authorized: true,
      position: 'meia',
      imageUrl: 'https://x/foto.jpg',
    );

class _UseCase implements RegistrationUseCase {
  final card = StreamController<Either<Failure, NewsDTO?>>.broadcast();
  final mine = StreamController<Either<Failure, RegistrationEntry?>>.broadcast();
  final videos = StreamController<Either<Failure, int>>.broadcast();
  final tally = StreamController<Either<Failure, RegistrationTally>>.broadcast();
  final submitted = <RegistrationFormData>[];

  @override
  Stream<Either<Failure, NewsDTO?>> watch(String id) => card.stream;

  @override
  Stream<Either<Failure, RegistrationEntry?>> watchMyEntry({required String eventId, required String userId}) =>
      mine.stream;

  @override
  Stream<Either<Failure, int>> watchVideos({required String eventId, required String userId}) => videos.stream;

  @override
  Stream<Either<Failure, RegistrationTally>> watchTally(String eventId) => tally.stream;

  @override
  Future<Either<Failure, void>> submit({
    required String eventId,
    required String userId,
    required RegistrationEvent event,
    required RegistrationFormData data,
    required bool isNew,
  }) async {
    submitted.add(data);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Manage implements ManageRegistrationUseCase {
  final card = StreamController<Either<Failure, NewsDTO?>>.broadcast();
  final entries = StreamController<Either<Failure, List<RegistrationEntry>>>.broadcast();
  final answers = <(String, RegistrationStatus, String)>[];

  @override
  Stream<Either<Failure, NewsDTO?>> watch(String id) => card.stream;

  @override
  Stream<Either<Failure, List<RegistrationEntry>>> watchEntries(String eventId) => entries.stream;

  @override
  Future<Either<Failure, void>> setStatus({
    required String eventId,
    required String userId,
    required RegistrationStatus status,
    String reason = '',
  }) async {
    answers.add((userId, status, reason));
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Ads implements AdsService {
  RewardedOutcome outcome;
  final calls = <(String, String)>[];

  _Ads(this.outcome);

  @override
  Future<RewardedOutcome> showRewarded({required String userId, String customData = ''}) async {
    calls.add((userId, customData));
    return outcome;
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

Widget _app(Widget home, {SessionCubit? session}) => BlocProvider<SessionCubit>.value(
      value: session ?? _Session(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: home,
      ),
    );

const _texts = RegistrationExportTexts(
  order: 'Nº',
  status: 'Situação',
  name: 'Nome',
  birthDate: 'Nascimento',
  age: 'Idade',
  whatsapp: 'WhatsApp',
  guardian: 'Responsável',
  guardianWhatsapp: 'WhatsApp do responsável',
  position: 'Posição',
  currentTeam: 'Time',
  reason: 'Motivo',
  photo: 'Foto',
  statusLabel: _statusLabel,
  positionLabel: _positionLabel,
);

String _statusLabel(RegistrationStatus? status) => status?.key ?? 'pendente';

String _positionLabel(String key) => key.toUpperCase();

void main() {
  group('domínio', () {
    test('requisitos: vídeos contados e perfil completo', () {
      const requirements = RegistrationRequirements(videos: 3, completeProfile: true);
      final partial = RegistrationProgress.of(requirements, videosDone: 1, profileComplete: false);
      expect(partial.videosLeft, 2);
      expect(partial.allMet, isFalse);
      final done = RegistrationProgress.of(requirements, videosDone: 5, profileComplete: true);
      expect(done.videosDone, 3);
      expect(done.allMet, isTrue);
      expect(RegistrationProgress.of(const RegistrationRequirements(), videosDone: 0, profileComplete: false).allMet,
          isTrue);
      expect(registrationProfileComplete(teamId: 't1', teamName: '', photoUrl: 'https://x'), isTrue);
      expect(registrationProfileComplete(teamId: '', teamName: 'Açaí', photoUrl: ''), isFalse);
    });

    test('aberto até o prazo; encerrado na mão fecha antes', () {
      final event = _card().registration!;
      expect(event.isOpenAt(_now), isTrue);
      expect(event.isOpenAt(_now.add(const Duration(days: 6))), isFalse);
      expect(_card(closed: true).registration!.isOpenAt(_now), isFalse);
    });

    test('vagas: ocupadas = pendentes + aprovadas', () {
      const tally = RegistrationTally(total: 6, pending: 2, approved: 3, waiting: 1);
      expect(tally.taken, 5);
      expect(tally.slotsLeft(8), 3);
      expect(tally.slotsLeft(0), isNull);
      expect(tally.isFull(5), isTrue);
      expect(tally.isFull(0), isFalse);
      expect(RegistrationTally.fromMap({'pendentes': 1, 'aprovadas': 2, 'espera': 4}).waiting, 4);
    });

    test('formulário valida na ordem e só as perguntas do evento', () {
      const question = RegistrationQuestion(id: 'p1', title: 'Escola?', required: true);
      final event = _card(questions: const [question]).registration!;
      expect(_validForm().validate(event, _now)?.error, RegistrationFormError.answer);
      final answered = _validForm().copyWith(answers: {'p1': 'Escola X', 'zz': 'sobra'});
      expect(answered.validate(event, _now), isNull);
      expect(answered.copyWith(name: 'Jo').validate(event, _now)?.error, RegistrationFormError.name);
      expect(answered.copyWith(whatsapp: '123').validate(event, _now)?.error, RegistrationFormError.whatsapp);
      expect(answered.copyWith(birthDate: _now.add(const Duration(days: 1))).validate(event, _now)?.error,
          RegistrationFormError.birthDate);
      expect(answered.copyWith(authorized: false).validate(event, _now)?.error, RegistrationFormError.authorization);
      expect(const RegistrationFormData(name: 'João da Silva').validate(event, _now)?.error,
          RegistrationFormError.birthDate);

      final entry = answered.toEntry(uid: 'u1', event: event, imageUrl: 'https://x/f.jpg');
      expect(entry.answers, {'p1': 'Escola X'});
      expect(entry.whatsapp, '68999990000');
      expect(entry.birthDate, '2012-05-10');
      expect(entry.ageAt(_now), 14);
      expect(whatsappLink('(68) 99999-0000'), 'https://wa.me/5568999990000');
    });

    test('aprovar não passa das vagas', () {
      final entries = [
        _entry('a', status: RegistrationStatus.approved),
        _entry('b', status: RegistrationStatus.pending),
        _entry('c', status: RegistrationStatus.waiting),
      ];
      expect(canApproveRegistration(entries, 2, entries[1]), isTrue);
      expect(canApproveRegistration(entries, 2, entries[2]), isFalse);
      expect(canApproveRegistration(entries, 1, entries[1]), isFalse);
      expect(canApproveRegistration(entries, 0, entries[2]), isTrue);
    });

    test('rascunho do admin vira o card com a tag reservada', () {
      final blank = RegistrationDraft.blank(region: 'Floresta', now: _now);
      expect(blank.validate(_now)?.error, RegistrationDraftError.title);
      final draft = blank.copyWith(
        title: 'Copa Açaí',
        slots: 20,
        videos: 2,
        questions: const [RegistrationQuestion(id: 'p1', title: '')],
      );
      expect(draft.validate(_now)?.error, RegistrationDraftError.question);
      final ok = draft.copyWith(questions: const [RegistrationQuestion(id: 'p1', title: 'Escola?')]);
      expect(ok.validate(_now), isNull);
      expect(ok.copyWith(closesAt: _now.subtract(const Duration(hours: 1))).validate(_now)?.error,
          RegistrationDraftError.closesAt);
      final news = ok.toNews(authorId: 'admin');
      expect(news.tag, 'inscricao');
      expect(news.isRegistration, isTrue);
      expect(news.registration!.slots, 20);
      final map = news.toMap();
      final inscricao = map['inscricao'] as Map<String, dynamic>;
      expect(inscricao['vagas'], 20);
      expect(inscricao['idsPerguntas'], ['p1']);
      expect((inscricao['requisitos'] as Map)['videos'], 2);
      expect(inscricao['encerraEm'], isNotNull);
    });

    test('cache do card guarda o evento', () {
      final card = _card(slots: 10, videos: 1, questions: const [RegistrationQuestion(id: 'p1', title: 'Escola?')]);
      final back = NewsDTO.fromCache(jsonDecode(jsonEncode(card.toCache())) as Map<String, dynamic>);
      expect(back.registration, card.registration);
      final hidden = card.copyWith(isVisible: false);
      expect(NewsFeedPage.fromRaw([card, hidden], limit: 20).news, [card]);
    });

    test('CSV: BOM, ";", aspas e fórmula neutralizada', () {
      final event = _card(questions: const [RegistrationQuestion(id: 'p1', title: 'Escola?')]).registration!;
      final entries = [
        _entry('b', status: RegistrationStatus.approved, order: 2, name: 'Bia; "B"'),
        _entry('a', order: 1, name: '=SOMA(A1)'),
      ];
      final csv = registrationsCsv(entries, event, _texts, now: _now);
      expect(csv.startsWith('\uFEFFNº;Situação;Nome'), isTrue);
      final lines = csv.trim().split('\r\n');
      expect(lines, hasLength(3));
      expect(lines[0], contains('Escola?'));
      expect(lines[1], startsWith("1;pendente;'=SOMA(A1);10/05/2012;14;"));
      expect(lines[2], contains('"Bia; ""B"""'));
      expect(lines[2], contains('MEIA'));
      expect(registrationExportName('Copa Açaí de Futsal Sub 14'), 'inscricoes_copa_acai_de_futsal_sub_14');
    });
  });

  group('cubits', () {
    test('vídeo do requisito: espera o servidor contar e libera', () async {
      final useCase = _UseCase();
      final ads = _Ads(RewardedOutcome.earned);
      final cubit = RegistrationCubit(useCase, ads: ads)..start(id: 'ins1', initial: _card(videos: 2), userId: 'u1');
      useCase.videos.add(const Right(0));
      await Future<void>.delayed(Duration.zero);

      await cubit.watchVideo();
      expect(ads.calls.single, ('u1', 'inscricao:ins1'));
      expect(cubit.state.videoStatus, RegistrationVideoStatus.waiting);

      useCase.videos.add(const Right(1));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.videoStatus, RegistrationVideoStatus.granted);
      expect(cubit.state.videosDone, 1);
      await cubit.close();
    });

    test('vídeo fechado antes do fim não conta', () async {
      final useCase = _UseCase();
      final cubit = RegistrationCubit(useCase, ads: _Ads(RewardedOutcome.dismissed))
        ..start(id: 'ins1', initial: _card(videos: 1), userId: 'u1');
      await cubit.watchVideo();
      expect(cubit.state.videoStatus, RegistrationVideoStatus.incomplete);
      await cubit.close();
    });

    test('formulário só envia válido', () async {
      final useCase = _UseCase();
      final cubit = RegistrationFormCubit(useCase, now: () => _now)..start(news: _card(), defaultName: 'Ana');
      await cubit.submit(userId: 'u1');
      expect(cubit.state.submitted, isTrue);
      expect(useCase.submitted, isEmpty);

      cubit.update(_validForm());
      await cubit.submit(userId: 'u1');
      expect(useCase.submitted, hasLength(1));
      expect(cubit.state.saved, isTrue);
      await cubit.close();
    });

    test('admin: aprovar além das vagas avisa e não grava', () async {
      final manage = _Manage();
      final cubit = RegistrationAdminCubit(manage)..start(id: 'ins1', initial: _card(slots: 1));
      final entries = [
        _entry('a', status: RegistrationStatus.approved, order: 1),
        _entry('b', status: RegistrationStatus.waiting, order: 2),
      ];
      manage.entries.add(Right(entries));
      await Future<void>.delayed(Duration.zero);

      await cubit.approve(entries[1]);
      expect(cubit.state.notice, RegistrationAdminNotice.slotsFull);
      expect(manage.answers, isEmpty);

      await cubit.reject(entries[1], 'Fora da idade');
      expect(manage.answers.single, ('b', RegistrationStatus.rejected, 'Fora da idade'));
      expect(cubit.state.notice, RegistrationAdminNotice.rejected);
      await cubit.close();
    });
  });

  group('telas', () {
    testWidgets('requisito de vídeos: o ⓘ junto com o botão do vídeo', (tester) async {
      Widget checklist({required bool available, int done = 0, RegistrationVideoStatus status = RegistrationVideoStatus.idle}) =>
          _app(Scaffold(
            body: SingleChildScrollView(
              child: RegistrationChecklist(
                progress: RegistrationProgress(videosRequired: 2, videosDone: done),
                videoStatus: status,
                videosAvailable: available,
                onWatchVideo: () {},
                onCompleteProfile: () {},
              ),
            ),
          ));
      const info = ValueKey('rewarded-ad-info');

      await tester.pumpWidget(checklist(available: true));
      expect(find.byKey(const ValueKey('registration-watch-video')), findsOneWidget);
      expect(find.byKey(info), findsOneWidget);

      await tester.pumpWidget(checklist(available: true, status: RegistrationVideoStatus.waiting));
      expect(find.byKey(info), findsOneWidget, reason: 'o ⓘ fica com o botão ocupado');

      await tester.pumpWidget(checklist(available: false));
      expect(find.byKey(const ValueKey('registration-watch-video')), findsNothing);
      expect(find.byKey(info), findsNothing);

      await tester.pumpWidget(checklist(available: true, done: 2));
      expect(find.byKey(const ValueKey('registration-watch-video')), findsNothing);
      expect(find.byKey(info), findsNothing);
    });

    testWidgets('card do feed: selo, vagas e chamada', (tester) async {
      await tester.pumpWidget(_app(Scaffold(
        body: SingleChildScrollView(
          child: RegistrationFeedCard(
            news: _card(slots: 20, videos: 2),
            tally: const RegistrationTally(total: 3, pending: 2, approved: 1),
            onTap: () {},
            onShare: () {},
            now: _now,
          ),
        ),
      )));
      await tester.pump();
      expect(find.text('INSCRIÇÕES'), findsOneWidget);
      expect(find.text('COPA AÇAÍ DE FUTSAL SUB 14'), findsOneWidget);
      expect(find.text('3/20 vagas'), findsOneWidget);
      expect(find.text('INSCREVER-SE'), findsOneWidget);
      expect(find.byKey(const ValueKey('registration-share-ins1')), findsOneWidget);
    });

    testWidgets('card do feed: inscrição feita e encerrado', (tester) async {
      await tester.pumpWidget(_app(Scaffold(
        body: SingleChildScrollView(
          child: RegistrationFeedCard(
            news: _card(closed: true),
            entry: _entry('u1', status: RegistrationStatus.approved),
            onTap: () {},
            now: _now,
          ),
        ),
      )));
      await tester.pump();
      expect(find.text('MINHA INSCRIÇÃO'), findsOneWidget);
    });

    testWidgets('painel: abas com a contagem e o resumo das vagas', (tester) async {
      final manage = _Manage();
      final cubit = RegistrationAdminCubit(manage);
      addTearDown(cubit.close);
      await tester.pumpWidget(_app(
        BlocProvider<RegistrationAdminCubit>.value(
          value: cubit,
          child: RegistrationAdminPage(news: _card(slots: 2)),
        ),
        session: _Session(admin: true),
      ));
      manage.entries.add(Right([
        _entry('a', status: RegistrationStatus.approved, order: 1, name: 'Ana Clara', imageUrl: ''),
        _entry('b', status: RegistrationStatus.pending, order: 2, name: 'Bruno', imageUrl: ''),
        _entry('c', status: RegistrationStatus.waiting, order: 3, name: 'Caio', imageUrl: ''),
      ]));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Pendentes (1)'), findsOneWidget);
      expect(find.text('Aprovadas (1)'), findsOneWidget);
      expect(find.text('Espera (1)'), findsOneWidget);
      expect(find.text('1 de 2 vagas aprovadas'), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
