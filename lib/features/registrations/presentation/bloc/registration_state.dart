import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// Vídeo do requisito: o vídeo é contado pelo servidor (SSV), então depois
/// dele a tela espera o contador `requisitos/{uid}.videos` subir.
enum RegistrationVideoStatus {
  idle,

  /// Carregando/mostrando o vídeo.
  loading,

  /// Assistiu: esperando o servidor contar.
  waiting,

  /// Passou do tempo esperado; o vídeo é contado sozinho depois.
  slow,

  /// O contador subiu.
  granted,

  /// Fechou o vídeo antes do fim.
  incomplete,

  /// Sem vídeo agora.
  failed;

  bool get busy => this == loading || this == waiting;
}

/// Avisos de uma vez só (snackbar).
enum RegistrationNotice { cancelled, closed, reopened, error }

class RegistrationState extends Equatable {
  /// O card do evento (notícia `tag: "inscricao"`); nulo enquanto carrega.
  final NewsDTO? news;

  /// A inscrição da conta; nula = ainda não se inscreveu.
  final RegistrationEntry? entry;

  /// Já leu a inscrição da conta (antes disso, nada de "Preencher inscrição").
  final bool entryLoaded;

  /// Vídeos da conta contados pelo servidor.
  final int videosDone;
  final RegistrationTally tally;
  final bool loading;
  final bool notFound;
  final RegistrationVideoStatus videoStatus;
  final bool busy;

  final RegistrationNotice? notice;
  final String errorMessage;

  /// Muda a cada aviso (dois avisos iguais seguidos também disparam).
  final int noticeSeq;

  const RegistrationState({
    this.news,
    this.entry,
    this.entryLoaded = false,
    this.videosDone = 0,
    this.tally = const RegistrationTally(),
    this.loading = true,
    this.notFound = false,
    this.videoStatus = RegistrationVideoStatus.idle,
    this.busy = false,
    this.notice,
    this.errorMessage = '',
    this.noticeSeq = 0,
  });

  RegistrationEvent get event => news?.registration ?? const RegistrationEvent();

  bool get registered => entry != null;

  RegistrationState copyWith({
    NewsDTO? news,
    RegistrationEntry? entry,
    bool clearEntry = false,
    bool? entryLoaded,
    int? videosDone,
    RegistrationTally? tally,
    bool? loading,
    bool? notFound,
    RegistrationVideoStatus? videoStatus,
    bool? busy,
  }) =>
      RegistrationState(
        news: news ?? this.news,
        entry: clearEntry ? null : entry ?? this.entry,
        entryLoaded: entryLoaded ?? this.entryLoaded,
        videosDone: videosDone ?? this.videosDone,
        tally: tally ?? this.tally,
        loading: loading ?? this.loading,
        notFound: notFound ?? this.notFound,
        videoStatus: videoStatus ?? this.videoStatus,
        busy: busy ?? this.busy,
        errorMessage: errorMessage,
        noticeSeq: noticeSeq,
      );

  /// O mesmo estado com um aviso novo.
  RegistrationState withNotice(RegistrationNotice notice, {String message = ''}) => RegistrationState(
        news: news,
        entry: entry,
        entryLoaded: entryLoaded,
        videosDone: videosDone,
        tally: tally,
        loading: loading,
        notFound: notFound,
        videoStatus: videoStatus,
        busy: false,
        notice: notice,
        errorMessage: message,
        noticeSeq: noticeSeq + 1,
      );

  @override
  List<Object?> get props => [
        news,
        entry,
        entryLoaded,
        videosDone,
        tally,
        loading,
        notFound,
        videoStatus,
        busy,
        notice,
        errorMessage,
        noticeSeq,
      ];
}
