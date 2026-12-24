import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';

/// Álbum de figurinhas: eventos (`album_eventos`), catálogo (subcoleção
/// `figurinhas`), o álbum da conta (`usuarios/{uid}/album/{evento}`, só as
/// functions gravam) e o pacote do dia (`album_pacotes`).
class AlbumDataSource {
  final FirebaseFirestore _firestore;

  AlbumDataSource(this._firestore);

  static const String _logName = 'AlbumDataSource';
  static const String _loadFallback = 'Não foi possível carregar o álbum.';
  static const String _saveFallback = 'Não foi possível salvar o álbum.';

  CollectionReference<Map<String, dynamic>> get _events => _firestore.collection('album_eventos');

  CollectionReference<Map<String, dynamic>> _stickers(String eventId) => _events.doc(eventId).collection('figurinhas');

  /// Eventos ativos (vários ao mesmo tempo), do mais novo ao mais antigo.
  Stream<Either<Failure, List<AlbumEventDTO>>> watchActiveEvents() {
    return _events.where('ativo', isEqualTo: true).snapshots().toEither(
          (snapshot) => snapshot.docs.map(AlbumEventDTO.fromFirestore).toList()
            ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  Stream<Either<Failure, List<AlbumEventDTO>>> watchEvents() {
    return _events.snapshots().toEither(
          (snapshot) => snapshot.docs.map(AlbumEventDTO.fromFirestore).toList()
            ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId) {
    return _stickers(eventId).snapshots().toEither(
          (snapshot) =>
              snapshot.docs.map(StickerDTO.fromFirestore).toList()..sort((a, b) => a.number.compareTo(b.number)),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId}) {
    return _firestore.doc('usuarios/$userId/album/$eventId').snapshots().toEither(
          (doc) => doc.exists ? UserAlbumDTO.fromMap(doc.data()!) : const UserAlbumDTO(),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  CollectionReference<Map<String, dynamic>> _ranking(String eventId) => _events.doc(eventId).collection('ranking');

  /// Top [limit] colecionadores do álbum (uma leitura por linha; sem stream).
  Future<Either<Failure, List<AlbumRankingEntryDTO>>> getTopCollectors(String eventId, {int limit = 50}) async {
    try {
      final snapshot = await _ranking(eventId).orderBy('coladas', descending: true).limit(limit).get();
      return Right(AlbumRankingEntryDTO.sorted(snapshot.docs.map(AlbumRankingEntryDTO.fromFirestore).toList()));
    } catch (e) {
      AppLogger.e('getTopCollectors $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _loadFallback));
    }
  }

  /// Álbuns que a conta [userId] completou (`usuarios/{uid}/album` com
  /// `completo`) com o evento de cada um, mesmo desligado; evento apagado
  /// fica de fora. Do mais recente ao mais antigo.
  Future<Either<Failure, List<CompletedAlbumDTO>>> getCompletedAlbums(String userId) async {
    try {
      final albums = await _firestore
          .collection('usuarios')
          .doc(userId)
          .collection('album')
          .where('completo', isEqualTo: true)
          .get();
      final result = <CompletedAlbumDTO>[];
      for (final doc in albums.docs) {
        final event = await _events.doc(doc.id).get();
        if (!event.exists) continue;
        final data = doc.data();
        result.add(CompletedAlbumDTO(
          event: AlbumEventDTO.fromFirestore(event),
          stickers: (data['coladas'] as num?)?.toInt() ?? UserAlbumDTO.fromMap(data).counts.length,
          completedAt: (data['completoEm'] as Timestamp?)?.toDate(),
        ));
      }
      result.sort((a, b) => (b.completedAt ?? DateTime(0)).compareTo(a.completedAt ?? DateTime(0)));
      return Right(result);
    } catch (e) {
      AppLogger.e('getCompletedAlbums $userId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _loadFallback));
    }
  }

  /// A linha da conta no ranking (nula = ainda não abriu pacote).
  Future<Either<Failure, AlbumRankingEntryDTO?>> getCollector(String eventId, String userId) async {
    try {
      final doc = await _ranking(eventId).doc(userId).get();
      return Right(doc.exists ? AlbumRankingEntryDTO.fromFirestore(doc) : null);
    } catch (e) {
      AppLogger.e('getCollector $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _loadFallback));
    }
  }

  /// Quantos têm mais coladas que [collected] (`count()`: uma leitura a cada mil).
  Future<Either<Failure, int>> collectorsAhead(String eventId, int collected) async {
    try {
      final result = await _ranking(eventId).where('coladas', isGreaterThan: collected).count().get();
      return Right(result.count ?? 0);
    } catch (e) {
      AppLogger.e('collectorsAhead $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _loadFallback));
    }
  }

  /// Pacote [packId] (nulo = ainda não pedido hoje).
  Stream<Either<Failure, AlbumPackDTO?>> watchPack(String packId) {
    return _firestore.collection('album_pacotes').doc(packId).snapshots().toEither(
          (doc) => doc.exists ? AlbumPackDTO.fromFirestore(doc) : null,
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  /// Pede o pacote do dia (as functions sorteiam); [extra] = pacotinho extra
  /// da indicação (antes das 24 h, gasta o saldo); [trade] = as repetidas
  /// entregues na troca (fora das 24 h; a function confere e tira 1 de cada).
  Future<Either<Failure, void>> requestPack({
    required String packId,
    required String userId,
    required String eventId,
    bool extra = false,
    List<String> trade = const [],
  }) async {
    try {
      await _firestore.collection('album_pacotes').doc(packId).set({
        'uid': userId,
        'idEvento': eventId,
        'status': AlbumPackStatus.requested.key,
        'pedidoEm': FieldValue.serverTimestamp(),
        if (extra) 'extra': true,
        if (trade.isNotEmpty) 'troca': trade,
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('requestPack $packId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível abrir o pacote.'));
    }
  }

  /// Pede a figurinha [stickerId] com os pontos de troca (as functions
  /// conferem o saldo e colam); devolve o id do pedido.
  Future<Either<Failure, String>> requestRedeem({
    required String userId,
    required String eventId,
    required String stickerId,
  }) async {
    try {
      final ref = _firestore.collection('album_resgates').doc();
      await ref.set({
        'uid': userId,
        'idEvento': eventId,
        'idFigurinha': stickerId,
        'status': AlbumPackStatus.requested.key,
        'pedidoEm': FieldValue.serverTimestamp(),
      });
      return Right(ref.id);
    } catch (e) {
      AppLogger.e('requestRedeem $eventId/$stickerId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível trocar os pontos.'));
    }
  }

  /// Pedido de resgate [redeemId] (nulo = ainda não existe).
  Stream<Either<Failure, AlbumRedeemDTO?>> watchRedeem(String redeemId) {
    return _firestore.collection('album_resgates').doc(redeemId).snapshots().toEither(
          (doc) => doc.exists ? AlbumRedeemDTO.fromFirestore(doc) : null,
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  // ---------------------------------------------------------------- admin

  /// Cria ([AlbumEventDTO.id] vazio) ou atualiza o evento; devolve o id.
  Future<Either<Failure, String>> saveEvent(AlbumEventDTO event) async {
    try {
      if (event.id.isEmpty) {
        final ref = _events.doc();
        await ref.set({...event.toMap(), 'ativo': false, 'criadoEm': FieldValue.serverTimestamp()});
        return Right(ref.id);
      }
      await _events.doc(event.id).set(event.toMap(), SetOptions(merge: true));
      return Right(event.id);
    } catch (e) {
      AppLogger.e('saveEvent ${event.id}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Põe [eventId] no [mode]. Vários eventos podem ficar ativos ao mesmo
  /// tempo: mexe só neste.
  Future<Either<Failure, void>> setMode({required String eventId, required AlbumEventMode mode}) async {
    final active = mode != AlbumEventMode.off;
    try {
      await _events.doc(eventId).update({'ativo': active, 'somenteAdmin': mode == AlbumEventMode.test});
      return const Right(null);
    } catch (e) {
      AppLogger.e('setMode $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Apaga o evento e as figurinhas dele (os álbuns das contas ficam órfãos).
  Future<Either<Failure, void>> deleteEvent(String eventId) async {
    try {
      final stickers = await _stickers(eventId).get();
      final batch = _firestore.batch();
      for (final doc in stickers.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_events.doc(eventId));
      await batch.commit();
      return const Right(null);
    } catch (e) {
      AppLogger.e('deleteEvent $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Grava as figurinhas (novas, sem id, ganham um) e o total no evento.
  Future<Either<Failure, void>> saveStickers({required String eventId, required List<StickerDTO> stickers}) async {
    try {
      final batch = _firestore.batch();
      for (final sticker in stickers) {
        final ref = sticker.id.isEmpty ? _stickers(eventId).doc() : _stickers(eventId).doc(sticker.id);
        batch.set(ref, sticker.toMap());
      }
      await batch.commit();
      await _syncTotal(eventId);
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveStickers $eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  Future<Either<Failure, void>> deleteSticker({required String eventId, required String stickerId}) async {
    try {
      await _stickers(eventId).doc(stickerId).delete();
      await _syncTotal(eventId);
      return const Right(null);
    } catch (e) {
      AppLogger.e('deleteSticker $stickerId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Apaga várias figurinhas em lotes (até 450 por lote) e acerta o `total`
  /// uma vez no fim.
  Future<Either<Failure, void>> deleteStickers({required String eventId, required List<String> stickerIds}) async {
    try {
      for (var start = 0; start < stickerIds.length; start += 450) {
        final batch = _firestore.batch();
        for (final id in stickerIds.skip(start).take(450)) {
          batch.delete(_stickers(eventId).doc(id));
        }
        await batch.commit();
      }
      await _syncTotal(eventId);
      return const Right(null);
    } catch (e) {
      AppLogger.e('deleteStickers $eventId (${stickerIds.length})', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Troca só a foto (`urlImagem`) de várias figurinhas ([photos]: id → URL),
  /// em lotes de até 450.
  Future<Either<Failure, void>> updateStickerPhotos({
    required String eventId,
    required Map<String, String> photos,
  }) async {
    try {
      final entries = photos.entries.toList();
      for (var start = 0; start < entries.length; start += 450) {
        final batch = _firestore.batch();
        for (final entry in entries.skip(start).take(450)) {
          batch.update(_stickers(eventId).doc(entry.key), {'urlImagem': entry.value});
        }
        await batch.commit();
      }
      return const Right(null);
    } catch (e) {
      AppLogger.e('updateStickerPhotos $eventId (${photos.length})', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// `total` do evento = figurinhas do catálogo (`count()`, uma leitura).
  Future<void> _syncTotal(String eventId) async {
    final count = await _stickers(eventId).count().get();
    await _events.doc(eventId).update({'total': count.count ?? 0});
  }
}
