import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/ads/domain/rewarded_pack.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_layout.dart';
import 'package:arena_soccer/features/album/domain/album_pack_id.dart';
import 'package:arena_soccer/features/album/domain/album_points.dart';
import 'package:arena_soccer/features/album/domain/album_trade.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';
import 'package:arena_soccer/features/referrals/data/dtos/referral_dto.dart';
import 'package:arena_soccer/features/referrals/domain/usecases/referral_usecases.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/domain/usecases/get_teams_cache_first_usecase.dart';

/// Vídeo premiado (+1 pacotinho extra): o prêmio chega pelo servidor (SSV),
/// então depois do vídeo a tela espera o saldo subir.
enum VideoRewardStatus {
  idle,

  /// Carregando/mostrando o vídeo.
  loading,

  /// Assistiu: esperando o servidor somar o pacotinho.
  waiting,

  /// Passou do tempo esperado; o pacotinho chega sozinho depois.
  slow,

  /// O saldo subiu: pacotinho ganho.
  granted,

  /// Fechou o vídeo antes do fim.
  incomplete,

  /// Sem vídeo agora.
  failed;

  bool get busy => this == loading || this == waiting;
}

/// Resgate com pontos de troca: o servidor confere e cola; a tela espera.
enum RedeemStatus {
  idle,

  /// Pedido gravado, esperando a resposta das functions.
  waiting,

  /// Passou do tempo esperado; a figurinha chega sozinha depois.
  slow;

  bool get busy => this != idle;
}

class AlbumState extends Equatable {
  final AlbumEventDTO? event;
  final List<StickerDTO> stickers;
  final UserAlbumDTO album;

  /// Pacote pedido agora (acompanhado até o sorteio do servidor).
  final AlbumPackDTO? todayPack;

  /// Já passaram 24 h do último pacote (ou nunca abriu).
  final bool packReady;

  /// Pacotinhos extras da indicação (abrem antes das 24 h).
  final int extraPacks;
  final bool loading;

  /// Pacote pedido, esperando o sorteio do servidor.
  final bool opening;

  /// Repetidas entregues no pedido em andamento (0 = não é troca).
  final int tradeCount;

  /// Times da temporada (cores e escudo das páginas), pelo id.
  final Map<String, TeamDTO> teams;

  /// Ranking de colecionadores (carregado ao abrir a aba; nulo = ainda não).
  final AlbumRankingView? ranking;
  final bool rankingLoading;

  /// `indicacoes/{uid}` (saldo extra e os vídeos premiados do dia).
  final ReferralDTO referral;
  final VideoRewardStatus videoStatus;

  /// Vídeo que libera uma troca de repetidas (separado do botão do pacotinho).
  final VideoRewardStatus tradeVideoStatus;

  /// Vídeo que dá pontos de troca (`pontos:<idEvento>`).
  final VideoRewardStatus pointsVideoStatus;

  /// Resgate de figurinha com os pontos de troca em andamento.
  final RedeemStatus redeemStatus;

  const AlbumState({
    this.event,
    this.stickers = const [],
    this.album = const UserAlbumDTO(),
    this.todayPack,
    this.packReady = false,
    this.extraPacks = 0,
    this.loading = true,
    this.opening = false,
    this.tradeCount = 0,
    this.teams = const {},
    this.ranking,
    this.rankingLoading = false,
    this.referral = const ReferralDTO(),
    this.videoStatus = VideoRewardStatus.idle,
    this.tradeVideoStatus = VideoRewardStatus.idle,
    this.pointsVideoStatus = VideoRewardStatus.idle,
    this.redeemStatus = RedeemStatus.idle,
  });

  /// Pontos de troca do evento e o saldo da conta (nulo = sem evento).
  AlbumPoints? get points => event == null ? null : AlbumPoints(event!, album);

  List<AlbumTeamPage> get pages => event == null ? const [] : AlbumLayout.pages(event!, stickers);

  int get collected => album.collected(stickers);

  bool get packAvailable => (packReady || extraPacks > 0) && !opening;

  /// O próximo pacote é um extra (o do dia ainda não liberou).
  bool get nextIsExtra => !packReady && extraPacks > 0;

  /// Quando libera o próximo pacote (nulo = já liberado / nunca abriu).
  DateTime? get nextPackAt => AlbumPackId.nextAt(album.lastPackAt);

  /// Figurinha pelo id (nula se saiu do catálogo).
  StickerDTO? sticker(String id) {
    for (final s in stickers) {
      if (s.id == id) return s;
    }
    return null;
  }

  AlbumState copyWith({
    AlbumEventDTO? event,
    List<StickerDTO>? stickers,
    UserAlbumDTO? album,
    AlbumPackDTO? Function()? todayPack,
    bool? packReady,
    int? extraPacks,
    bool? loading,
    bool? opening,
    int? tradeCount,
    Map<String, TeamDTO>? teams,
    AlbumRankingView? Function()? ranking,
    bool? rankingLoading,
    ReferralDTO? referral,
    VideoRewardStatus? videoStatus,
    VideoRewardStatus? tradeVideoStatus,
    VideoRewardStatus? pointsVideoStatus,
    RedeemStatus? redeemStatus,
  }) {
    return AlbumState(
      event: event ?? this.event,
      stickers: stickers ?? this.stickers,
      album: album ?? this.album,
      todayPack: todayPack != null ? todayPack() : this.todayPack,
      packReady: packReady ?? this.packReady,
      extraPacks: extraPacks ?? this.extraPacks,
      loading: loading ?? this.loading,
      opening: opening ?? this.opening,
      tradeCount: tradeCount ?? this.tradeCount,
      teams: teams ?? this.teams,
      ranking: ranking != null ? ranking() : this.ranking,
      rankingLoading: rankingLoading ?? this.rankingLoading,
      referral: referral ?? this.referral,
      videoStatus: videoStatus ?? this.videoStatus,
      tradeVideoStatus: tradeVideoStatus ?? this.tradeVideoStatus,
      pointsVideoStatus: pointsVideoStatus ?? this.pointsVideoStatus,
      redeemStatus: redeemStatus ?? this.redeemStatus,
    );
  }

  @override
  List<Object?> get props => [
        event,
        stickers,
        album,
        todayPack,
        packReady,
        extraPacks,
        loading,
        opening,
        tradeCount,
        teams,
        ranking,
        rankingLoading,
        referral,
        videoStatus,
        tradeVideoStatus,
        pointsVideoStatus,
        redeemStatus,
      ];
}

/// O pacote acabou de abrir: a tela mostra a animação com [pack] e, no fim,
/// chama [AlbumCubit.revealed].
class PackOpenedAlbumState extends AlbumState {
  final AlbumPackDTO pack;

  /// Pedido numa visita anterior (a pessoa saiu antes do sorteio): a abertura
  /// vem com o aviso "Seu pacotinho chegou!".
  final bool arrived;

  PackOpenedAlbumState(AlbumState from, this.pack, {this.arrived = false})
      : super(
          event: from.event,
          stickers: from.stickers,
          album: from.album,
          todayPack: from.todayPack,
          packReady: from.packReady,
          extraPacks: from.extraPacks,
          loading: false,
          teams: from.teams,
          ranking: from.ranking,
          referral: from.referral,
          videoStatus: from.videoStatus,
          tradeVideoStatus: from.tradeVideoStatus,
          pointsVideoStatus: from.pointsVideoStatus,
          redeemStatus: from.redeemStatus,
        );

  @override
  List<Object?> get props => [...super.props, pack, arrived];
}

class ErrorAlbumState extends AlbumState {
  final String errorMessage;

  /// Troca recusada pelo servidor: o motivo (`motivo` do pacote); vazio = outro erro.
  final String refusal;

  /// Resgate com pontos recusado: o motivo (`motivo` do resgate; `erro` =
  /// falha do servidor); vazio = não é resgate.
  final String redeemRefusal;

  ErrorAlbumState(AlbumState from, this.errorMessage, {this.refusal = '', this.redeemRefusal = ''})
      : super(
          event: from.event,
          stickers: from.stickers,
          album: from.album,
          todayPack: from.todayPack,
          packReady: from.packReady,
          extraPacks: from.extraPacks,
          loading: false,
          teams: from.teams,
          ranking: from.ranking,
          referral: from.referral,
          videoStatus: from.videoStatus,
          tradeVideoStatus: from.tradeVideoStatus,
          pointsVideoStatus: from.pointsVideoStatus,
          redeemStatus: from.redeemStatus,
        );

  @override
  List<Object?> get props => [...super.props, errorMessage, refusal, redeemRefusal];
}

/// A figurinha pedida com os pontos de troca foi colada: a tela mostra a
/// revelação de [sticker].
class StickerRedeemedAlbumState extends AlbumState {
  final AlbumRedeemDTO redeem;

  StickerRedeemedAlbumState(AlbumState from, this.redeem)
      : super(
          event: from.event,
          stickers: from.stickers,
          album: from.album,
          todayPack: from.todayPack,
          packReady: from.packReady,
          extraPacks: from.extraPacks,
          loading: false,
          opening: from.opening,
          tradeCount: from.tradeCount,
          teams: from.teams,
          ranking: from.ranking,
          referral: from.referral,
          videoStatus: from.videoStatus,
          tradeVideoStatus: from.tradeVideoStatus,
          pointsVideoStatus: from.pointsVideoStatus,
          redeemStatus: from.redeemStatus,
        );

  /// A figurinha resgatada (nula se saiu do catálogo).
  StickerDTO? get redeemedSticker => sticker(redeem.stickerId);

  @override
  List<Object?> get props => [...super.props, redeem];
}

/// Tela do álbum: catálogo, figurinhas da conta e o pacote do dia (pedir e
/// esperar o sorteio do servidor).
///
/// Todo pacote pedido (dia, extra ou troca) fica guardado no aparelho como
/// pendente ([PreferencesService.addPendingPack]) até a animação terminar
/// ([revealed]): quem sai da tela antes do sorteio vê a abertura ao voltar
/// ([start] retoma os pendentes, um por vez). Recusado ou apagado sai da lista.
class AlbumCubit extends Cubit<AlbumState> {
  final AlbumUseCase albumUseCase;
  final GetTeamsCacheFirstUseCase getTeamsCacheFirstUseCase;
  final WatchReferralUseCase watchReferralUseCase;

  /// SDK do AdMob para o vídeo premiado (nulo = sem vídeo, ex.: testes).
  final AdsService? ads;

  /// Quanto esperar o servidor somar o pacotinho do vídeo antes do aviso.
  final Duration videoGrantTimeout;
  Timer? _videoTimer;

  /// `pacotesExtrasGanhos` antes do vídeo: subiu = o pacotinho chegou.
  int? _earnedBeforeVideo;

  /// Vídeo da troca: `trocasVideo` antes do vídeo (subiu = troca liberada).
  Timer? _tradeVideoTimer;
  int? _tradeVideosBefore;

  /// Vídeo de pontos: `pontosVideo` do álbum antes do vídeo (subiu = pontos somados).
  Timer? _pointsVideoTimer;
  int? _pointsVideosBefore;

  /// Resgate com pontos: quanto esperar a resposta antes do aviso.
  final Duration redeemTimeout;
  Timer? _redeemTimer;
  StreamSubscription<Either<Failure, AlbumRedeemDTO?>>? _redeem;

  /// Álbum encerrado (só leitura): sem pacotinho nem resgate.
  bool _readOnly = false;

  /// Pendentes no aparelho (nulo = sem guardar, ex.: testes antigos).
  final PreferencesService? preferences;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  StreamSubscription<Either<Failure, AlbumPackDTO?>>? _pack;
  Timer? _readyTimer;
  late String _userId;

  /// Pacote acompanhado agora.
  String? _packId;

  /// O acompanhado veio da lista de pendentes (pedido numa visita anterior).
  bool _resumed = false;

  AlbumCubit(
    this.albumUseCase,
    this.getTeamsCacheFirstUseCase,
    this.watchReferralUseCase, {
    this.preferences,
    this.ads,
    this.videoGrantTimeout = const Duration(seconds: 30),
    this.redeemTimeout = const Duration(seconds: 30),
  }) : super(const AlbumState());

  /// Evento atualizado (o admin voltou das configurações): título, pontos,
  /// troca e afins; as figurinhas seguem pelo stream.
  void updateEvent(AlbumEventDTO event) {
    if (isClosed || state.event?.id != event.id) return;
    emit(state.copyWith(event: event));
  }

  /// [readOnly]: álbum de evento encerrado (aberto por "Minhas conquistas"):
  /// só as figurinhas e o ranking, sem pacotinho, saldo extra nem pendentes.
  void start({required AlbumEventDTO event, required String userId, bool readOnly = false}) {
    _userId = userId;
    _readOnly = readOnly;
    emit(state.copyWith(event: event));
    _subscriptions
      ..add(albumUseCase.watchStickers(event.id).listen((response) {
        if (isClosed) return;
        response.fold(
          (failure) => emit(ErrorAlbumState(state, failure.toString())),
          (stickers) => emit(state.copyWith(stickers: stickers, loading: false)),
        );
      }))
      ..add(albumUseCase.watchMyAlbum(userId: userId, eventId: event.id).listen((response) {
        if (isClosed || response.isLeft) return;
        final album = response.right;
        final before = _pointsVideosBefore;
        final granted = before != null && album.pointsVideos > before;
        if (granted) {
          _pointsVideosBefore = null;
          _pointsVideoTimer?.cancel();
        }
        emit(state.copyWith(album: album, pointsVideoStatus: granted ? VideoRewardStatus.granted : null));
        if (!readOnly) _scheduleReady();
      }));
    _loadTeams();
    if (readOnly) return;
    // Saldo de pacotinhos extras da indicação (sem o doc = 0).
    _subscriptions.add(watchReferralUseCase(userId).listen((response) {
      if (isClosed || response.isLeft) return;
      final referral = response.right;
      final before = _earnedBeforeVideo;
      final granted = before != null && referral.extraPacksEarned > before;
      if (granted) {
        _earnedBeforeVideo = null;
        _videoTimer?.cancel();
      }
      final tradeBefore = _tradeVideosBefore;
      final tradeGranted = tradeBefore != null && referral.tradeVideos > tradeBefore;
      if (tradeGranted) {
        _tradeVideosBefore = null;
        _tradeVideoTimer?.cancel();
      }
      // A troca liberada já foi usada: o cartão volta ao normal.
      final tradeSpent = !tradeGranted &&
          state.tradeVideoStatus == VideoRewardStatus.granted &&
          referral.extraTrades < state.referral.extraTrades;
      emit(state.copyWith(
        extraPacks: referral.extraPacks,
        referral: referral,
        videoStatus: granted ? VideoRewardStatus.granted : null,
        tradeVideoStatus: tradeGranted
            ? VideoRewardStatus.granted
            : tradeSpent
                ? VideoRewardStatus.idle
                : null,
      ));
    }));
    _resumePending();
  }

  /// Retoma o próximo pacote pedido e ainda não revelado: já sorteado = a
  /// abertura; ainda pedido = a espera.
  Future<void> _resumePending() async {
    final event = state.event;
    final prefs = preferences;
    if (event == null || prefs == null || state.opening) return;
    final pending = await prefs.getPendingPacks(_userId, event.id);
    if (isClosed || pending.isEmpty || state.opening) return;
    emit(state.copyWith(opening: true, todayPack: () => null, tradeCount: 0));
    _watch(pending.first, resumed: true);
  }

  void _watch(String packId, {bool resumed = false}) {
    _packId = packId;
    _resumed = resumed;
    _pack?.cancel();
    _pack = albumUseCase.watchPack(packId).listen(_onPack);
  }

  /// Tira o pacote da lista de pendentes e segue para o próximo.
  Future<void> _forget(String? packId) async {
    final event = state.event;
    if (event == null || packId == null) return;
    await preferences?.removePendingPack(_userId, event.id, packId);
    if (!isClosed) await _resumePending();
  }

  /// A animação do pacote [packId] terminou: sai dos pendentes (e abre o
  /// próximo guardado, se houver).
  Future<void> revealed(String packId) async {
    if (state.event == null) return;
    if (_packId == packId) _resumed = false;
    await _forget(packId);
  }

  /// Cores e escudos das páginas. Falha só deixa as páginas no verde do app.
  Future<void> _loadTeams() async {
    final response = await getTeamsCacheFirstUseCase().last;
    if (isClosed || response.isLeft) return;
    emit(state.copyWith(teams: {for (final team in response.right) team.id: team}));
  }

  /// Libera o pacote exatamente 24 h depois do último (com a tela aberta).
  void _scheduleReady() {
    _readyTimer?.cancel();
    final now = DateTime.now();
    final ready = AlbumPackId.isAvailable(state.album.lastPackAt, now);
    if (ready != state.packReady) emit(state.copyWith(packReady: ready));
    if (!ready) {
      _readyTimer = Timer(AlbumPackId.untilNext(state.album.lastPackAt, now), () {
        if (!isClosed) _scheduleReady();
      });
    }
  }

  void _onPack(Either<Failure, AlbumPackDTO?> response) {
    if (isClosed || response.isLeft) return;
    final pack = response.right;
    final wasOpening = state.opening;
    final waiting = pack != null && !pack.isOpened && wasOpening;
    final next = state.copyWith(todayPack: () => pack, opening: waiting, tradeCount: waiting ? null : 0);
    if (!wasOpening) {
      emit(next);
      return;
    }
    // O pedido não existe (apagado): nada a revelar.
    if (pack == null) {
      emit(next);
      _forget(_packId);
      return;
    }
    if (pack.isOpened) {
      emit(PackOpenedAlbumState(next, pack, arrived: _resumed));
      return;
    }
    if (pack.status == AlbumPackStatus.refused || pack.status == AlbumPackStatus.error) {
      // A recusa aparece uma vez; depois sai dos pendentes.
      emit(ErrorAlbumState(next, '', refusal: pack.refusal));
      _forget(_packId);
      return;
    }
    emit(next);
  }

  /// Ranking de colecionadores (uma leitura do top 50 + a posição da conta).
  /// Já carregado: só com [force] (atualizar).
  Future<void> loadRanking({bool force = false}) async {
    final event = state.event;
    if (event == null || state.rankingLoading || (state.ranking != null && !force)) return;
    emit(state.copyWith(rankingLoading: true));
    final response = await albumUseCase.getRankingCacheFirst(eventId: event.id, userId: _userId, force: force);
    if (isClosed) return;
    response.fold(
      (failure) => emit(ErrorAlbumState(state.copyWith(rankingLoading: false), failure.toString())),
      (view) => emit(state.copyWith(ranking: () => view, rankingLoading: false)),
    );
  }

  /// Pede o próximo pacote; a animação começa quando o servidor sorteia.
  Future<void> openPack() async {
    final event = state.event;
    if (event == null || !state.packAvailable) return;
    final extra = state.nextIsExtra;
    emit(state.copyWith(opening: true, todayPack: () => null, tradeCount: 0));
    final response = await albumUseCase.openPack(
      userId: _userId,
      eventId: event.id,
      opened: state.album.packs,
      extra: extra,
    );
    await _onRequested(event, response);
  }

  /// Troca as repetidas [ids] por um pacotinho (o mesmo sorteio e a mesma
  /// animação do pacote do dia; não mexe no relógio das 24 h).
  Future<void> tradeDuplicates(List<String> ids) async {
    final event = state.event;
    if (event == null || state.opening || !AlbumTrade.validSelection(event, state.album, ids)) return;
    emit(state.copyWith(opening: true, todayPack: () => null, tradeCount: ids.length));
    final response = await albumUseCase.openPack(
      userId: _userId,
      eventId: event.id,
      opened: state.album.packs,
      trade: ids,
    );
    await _onRequested(event, response);
  }

  /// Pedido gravado: guarda como pendente (mesmo com a tela já fechada) e
  /// acompanha o sorteio.
  Future<void> _onRequested(AlbumEventDTO event, Either<Failure, String> response) async {
    if (response.isLeft) {
      if (!isClosed) {
        emit(ErrorAlbumState(state.copyWith(opening: false, tradeCount: 0), response.left.toString()));
      }
      return;
    }
    final packId = response.right;
    await preferences?.addPendingPack(_userId, event.id, packId);
    if (isClosed) return;
    _watch(packId);
  }

  /// Troca os pontos de troca pela figurinha [sticker] (que ainda falta). O
  /// servidor confere o saldo e cola; a tela espera a resposta pelo stream
  /// (passado [redeemTimeout], o aviso de que está demorando).
  Future<void> redeem(StickerDTO sticker) async {
    final points = state.points;
    if (points == null || _readOnly || state.redeemStatus.busy || !points.canRedeem(sticker)) return;
    emit(state.copyWith(redeemStatus: RedeemStatus.waiting));
    final response = await albumUseCase.redeem(userId: _userId, eventId: points.event.id, stickerId: sticker.id);
    if (isClosed) return;
    if (response.isLeft) {
      emit(ErrorAlbumState(state.copyWith(redeemStatus: RedeemStatus.idle), response.left.toString()));
      return;
    }
    _redeem?.cancel();
    _redeem = albumUseCase.watchRedeem(response.right).listen(_onRedeem);
    _redeemTimer?.cancel();
    _redeemTimer = Timer(redeemTimeout, () {
      if (!isClosed && state.redeemStatus == RedeemStatus.waiting) {
        emit(state.copyWith(redeemStatus: RedeemStatus.slow));
      }
    });
  }

  void _onRedeem(Either<Failure, AlbumRedeemDTO?> response) {
    if (isClosed || response.isLeft || response.right == null) return;
    final redeem = response.right!;
    if (redeem.status == AlbumPackStatus.requested) return;
    _redeemTimer?.cancel();
    _redeem?.cancel();
    _redeem = null;
    final next = state.copyWith(redeemStatus: RedeemStatus.idle);
    if (redeem.status == AlbumPackStatus.opened) {
      emit(StickerRedeemedAlbumState(next, redeem));
    } else {
      emit(ErrorAlbumState(next, '', redeemRefusal: redeem.refusal.isEmpty ? 'erro' : redeem.refusal));
    }
  }

  /// Mostra o vídeo premiado. Assistido até o fim, o Google avisa o servidor,
  /// que soma +1 pacotinho extra; a tela espera o saldo subir pelo stream.
  Future<void> watchVideo() async {
    final event = state.event;
    final service = ads;
    if (event == null || service == null || state.videoStatus.busy) return;
    final before = state.referral.extraPacksEarned;
    emit(state.copyWith(videoStatus: VideoRewardStatus.loading));
    final outcome = await service.showRewarded(userId: _userId, customData: event.id);
    if (isClosed) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        // O saldo pode ter subido enquanto o vídeo rodava.
        if (state.referral.extraPacksEarned > before) {
          emit(state.copyWith(videoStatus: VideoRewardStatus.granted));
          return;
        }
        _earnedBeforeVideo = before;
        emit(state.copyWith(videoStatus: VideoRewardStatus.waiting));
        _videoTimer?.cancel();
        _videoTimer = Timer(videoGrantTimeout, () {
          if (!isClosed && state.videoStatus == VideoRewardStatus.waiting) {
            emit(state.copyWith(videoStatus: VideoRewardStatus.slow));
          }
        });
      case RewardedOutcome.dismissed:
        emit(state.copyWith(videoStatus: VideoRewardStatus.incomplete));
      case RewardedOutcome.failed:
        emit(state.copyWith(videoStatus: VideoRewardStatus.failed));
    }
  }

  /// Vídeo que libera uma troca de repetidas (depois das grátis do dia). O
  /// `custom_data` `troca:<idEvento>` diz ao servidor que o prêmio é a troca
  /// (`trocasExtras` +1); a tela espera o `trocasVideo` subir pelo stream.
  Future<void> watchTradeVideo() async {
    final event = state.event;
    final service = ads;
    if (event == null || service == null || state.tradeVideoStatus.busy) return;
    final before = state.referral.tradeVideos;
    emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.loading));
    final outcome = await service.showRewarded(userId: _userId, customData: '$tradeRewardPrefix${event.id}');
    if (isClosed) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        if (state.referral.tradeVideos > before) {
          emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.granted));
          return;
        }
        _tradeVideosBefore = before;
        emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.waiting));
        _tradeVideoTimer?.cancel();
        _tradeVideoTimer = Timer(videoGrantTimeout, () {
          if (!isClosed && state.tradeVideoStatus == VideoRewardStatus.waiting) {
            emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.slow));
          }
        });
      case RewardedOutcome.dismissed:
        emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.incomplete));
      case RewardedOutcome.failed:
        emit(state.copyWith(tradeVideoStatus: VideoRewardStatus.failed));
    }
  }

  /// Vídeo que dá pontos de troca neste álbum. O `custom_data`
  /// `pontos:<idEvento>` diz ao servidor o prêmio (+`pontosPorVideo` no saldo);
  /// a tela espera o `pontosVideo` do álbum subir pelo stream.
  Future<void> watchPointsVideo() async {
    final event = state.event;
    final service = ads;
    if (_readOnly || event == null || service == null || state.pointsVideoStatus.busy) return;
    final before = state.album.pointsVideos;
    emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.loading));
    final outcome = await service.showRewarded(userId: _userId, customData: '$pointsRewardPrefix${event.id}');
    if (isClosed) return;
    switch (outcome) {
      case RewardedOutcome.earned:
        if (state.album.pointsVideos > before) {
          emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.granted));
          return;
        }
        _pointsVideosBefore = before;
        emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.waiting));
        _pointsVideoTimer?.cancel();
        _pointsVideoTimer = Timer(videoGrantTimeout, () {
          if (!isClosed && state.pointsVideoStatus == VideoRewardStatus.waiting) {
            emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.slow));
          }
        });
      case RewardedOutcome.dismissed:
        emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.incomplete));
      case RewardedOutcome.failed:
        emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.failed));
    }
  }

  /// A tela já mostrou o resultado do vídeo de pontos: volta ao normal.
  void clearPointsVideoStatus() {
    if (state.pointsVideoStatus == VideoRewardStatus.idle || state.pointsVideoStatus.busy) return;
    emit(state.copyWith(pointsVideoStatus: VideoRewardStatus.idle));
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _pack?.cancel();
    _readyTimer?.cancel();
    _videoTimer?.cancel();
    _tradeVideoTimer?.cancel();
    _pointsVideoTimer?.cancel();
    _redeemTimer?.cancel();
    _redeem?.cancel();
    return super.close();
  }
}
