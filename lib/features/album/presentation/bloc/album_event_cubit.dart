import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_pack_id.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';

/// Situação do pacotinho da conta num álbum ativo (selo e folha de escolha).
class AlbumPackSlot extends Equatable {
  final bool packAvailable;

  /// Quando libera o próximo; nulo = liberado (ou o álbum ainda carregando).
  final DateTime? nextPackAt;

  /// Figurinhas diferentes coladas.
  final int collected;

  const AlbumPackSlot({this.packAvailable = false, this.nextPackAt, this.collected = 0});

  @override
  List<Object?> get props => [packAvailable, nextPackAt, collected];
}

/// Álbuns ativos (vários ao mesmo tempo) e o pacotinho da conta em cada um
/// (o selo flutuante da home). [events] vazio = nenhum ligado.
class AlbumEventState extends Equatable {
  /// Todos os eventos ativos, do mais novo ao mais antigo (os em teste
  /// inclusive; [shown] filtra).
  final List<AlbumEventDTO> events;
  final String userId;
  final bool isAdmin;

  /// Pacotinho por id do evento.
  final Map<String, AlbumPackSlot> slots;

  /// Já chegou a 1ª resposta da escuta dos álbuns ativos (sucesso ou falha).
  /// Antes disso, [events] vazio não quer dizer "nenhum álbum": o push que
  /// abre o app a frio espera por ele ([waitLoaded]).
  final bool loaded;

  const AlbumEventState({
    this.events = const [],
    this.userId = '',
    this.isAdmin = false,
    this.slots = const {},
    this.loaded = false,
  });

  /// Os álbuns que a conta vê: conta logada; em teste, só o admin.
  List<AlbumEventDTO> get shown => userId.isEmpty ? const [] : events.where((e) => !e.adminOnly || isAdmin).toList();

  /// Mostra o selo flutuante: algum álbum visível.
  bool get visible => shown.isNotEmpty;

  /// O único álbum visível (nulo com nenhum ou com vários: aí a folha de escolha).
  AlbumEventDTO? get single {
    final list = shown;
    return list.length == 1 ? list.first : null;
  }

  /// Álbum visível [eventId] (nulo se desligado ou fora do alcance da conta).
  AlbumEventDTO? eventById(String eventId) {
    for (final event in shown) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  bool isActive(String eventId) => eventById(eventId) != null;

  AlbumPackSlot slotOf(String eventId) => slots[eventId] ?? const AlbumPackSlot();

  /// Algum álbum com pacotinho liberado (ou pendente no aparelho).
  bool get packAvailable => shown.any((e) => slotOf(e.id).packAvailable);

  /// O próximo pacotinho a liberar entre os álbuns (nulo = algum liberado).
  DateTime? get nextPackAt {
    if (packAvailable) return null;
    DateTime? next;
    for (final event in shown) {
      final at = slotOf(event.id).nextPackAt;
      if (at != null && (next == null || at.isBefore(next))) next = at;
    }
    return next;
  }

  @override
  List<Object?> get props => [events, userId, isAdmin, slots, loaded];
}

/// O álbum da conta num evento, como o cubit acompanha.
class _Tracked {
  StreamSubscription<Either<Failure, UserAlbumDTO>>? subscription;
  bool loaded = false;
  DateTime? lastPackAt;
  bool hasPending = false;
  int collected = 0;
}

/// Global: segue os álbuns ativos e o da conta logada em cada um (o
/// `OwnedTeamSync` chama [follow] quando a sessão muda). O pacote libera 24 h
/// depois do último (`ultimoPacote`, por álbum); um timer só vira o selo na
/// hora do mais próximo, com o app aberto. Falha de leitura só esconde o
/// selo. Pacote pedido e ainda não revelado (guardado no aparelho,
/// [PreferencesService.getPendingPacks], por evento) também conta como
/// disponível: o selo chama para voltar ao álbum e ver a abertura.
class AlbumEventCubit extends Cubit<AlbumEventState> {
  final AlbumUseCase albumUseCase;

  /// Pendentes no aparelho (só leitura local; nulo = sem).
  final PreferencesService? preferences;
  StreamSubscription<Either<Failure, List<AlbumEventDTO>>>? _events;
  final Map<String, _Tracked> _tracked = {};
  Timer? _readyTimer;
  List<AlbumEventDTO> _all = const [];
  String _userId = '';
  bool _isAdmin = false;
  bool _started = false;
  bool _loaded = false;

  AlbumEventCubit(this.albumUseCase, {this.preferences}) : super(const AlbumEventState());

  void follow(String? userId, {bool isAdmin = false}) {
    final userChanged = (userId ?? '') != _userId;
    _userId = userId ?? '';
    _isAdmin = isAdmin;
    if (userChanged) _untrackAll();
    if (!_started) {
      _started = true;
      _events = albumUseCase.watchActiveEvents().listen((response) {
        if (isClosed) return;
        _all = response.fold((_) => const <AlbumEventDTO>[], (list) => list);
        _loaded = true;
        _sync();
      });
    }
    _sync();
  }

  /// Espera a 1ª resposta dos álbuns ativos (até [timeout]; estourou = segue
  /// com o que tem). Para quem decide pelo estado logo na abertura do app.
  Future<AlbumEventState> waitLoaded({Duration timeout = const Duration(seconds: 10)}) async {
    if (state.loaded || isClosed) return state;
    try {
      return await stream.firstWhere((s) => s.loaded).timeout(timeout);
    } catch (_) {
      return state;
    }
  }

  /// Revê os pacotes e os pendentes (ex.: depois de abrir um, ao sair do álbum).
  Future<void> refresh() async {
    await Future.wait(_tracked.keys.map(_loadPending));
    if (!isClosed) _schedule();
  }

  List<AlbumEventDTO> get _shown => _userId.isEmpty ? const [] : _all.where((e) => !e.adminOnly || _isAdmin).toList();

  /// Acompanha o álbum da conta em cada evento visível e solta os que saíram.
  void _sync() {
    final ids = _shown.map((e) => e.id).toSet();
    for (final id in _tracked.keys.where((id) => !ids.contains(id)).toList()) {
      _tracked.remove(id)?.subscription?.cancel();
    }
    for (final id in ids.where((id) => !_tracked.containsKey(id))) {
      _track(id);
    }
    _schedule();
  }

  void _track(String eventId) {
    final tracked = _Tracked();
    _tracked[eventId] = tracked;
    _loadPending(eventId).then((_) {
      if (!isClosed) _schedule();
    });
    tracked.subscription = albumUseCase.watchMyAlbum(userId: _userId, eventId: eventId).listen((response) {
      if (isClosed || response.isLeft) return;
      tracked
        ..loaded = true
        ..lastPackAt = response.right.lastPackAt
        ..collected = response.right.counts.length;
      _schedule();
    });
  }

  void _untrackAll() {
    for (final tracked in _tracked.values) {
      tracked.subscription?.cancel();
    }
    _tracked.clear();
  }

  /// Há pacote pedido e não revelado neste aparelho (leitura local).
  Future<void> _loadPending(String eventId) async {
    final tracked = _tracked[eventId];
    final prefs = preferences;
    if (tracked == null) return;
    if (prefs == null || _userId.isEmpty) {
      tracked.hasPending = false;
      return;
    }
    tracked.hasPending = (await prefs.getPendingPacks(_userId, eventId)).isNotEmpty;
  }

  /// Liberado = já passaram 24 h do último (ou nunca abriu); senão, agenda
  /// a virada para a hora exata do mais próximo.
  void _schedule() {
    _readyTimer?.cancel();
    final now = DateTime.now();
    final slots = <String, AlbumPackSlot>{};
    Duration? soonest;
    for (final entry in _tracked.entries) {
      final t = entry.value;
      final ready = t.loaded && AlbumPackId.isAvailable(t.lastPackAt, now);
      final available = ready || t.hasPending;
      slots[entry.key] = AlbumPackSlot(
        packAvailable: available,
        nextPackAt: available || !t.loaded ? null : AlbumPackId.nextAt(t.lastPackAt),
        collected: t.collected,
      );
      if (t.loaded && !ready) {
        final wait = AlbumPackId.untilNext(t.lastPackAt, now);
        if (soonest == null || wait < soonest) soonest = wait;
      }
    }
    if (isClosed) return;
    emit(AlbumEventState(events: _all, userId: _userId, isAdmin: _isAdmin, slots: slots, loaded: _loaded));
    if (soonest != null) {
      _readyTimer = Timer(soonest, () {
        if (!isClosed) _schedule();
      });
    }
  }

  @override
  Future<void> close() {
    _events?.cancel();
    _untrackAll();
    _readyTimer?.cancel();
    return super.close();
  }
}
