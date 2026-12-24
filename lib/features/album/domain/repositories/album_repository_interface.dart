import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';

abstract class IAlbumRepository {
  Stream<Either<Failure, List<AlbumEventDTO>>> watchActiveEvents();

  Stream<Either<Failure, List<AlbumEventDTO>>> watchEvents();

  Stream<Either<Failure, List<StickerDTO>>> watchStickers(String eventId);

  Stream<Either<Failure, UserAlbumDTO>> watchMyAlbum({required String userId, required String eventId});

  Stream<Either<Failure, AlbumPackDTO?>> watchPack(String packId);

  Future<Either<Failure, List<AlbumRankingEntryDTO>>> getTopCollectors(String eventId);

  Future<Either<Failure, AlbumRankingEntryDTO?>> getCollector(String eventId, String userId);

  Future<Either<Failure, int>> collectorsAhead(String eventId, int collected);

  /// Álbuns completos da conta (com o evento, mesmo desligado).
  Future<Either<Failure, List<CompletedAlbumDTO>>> getCompletedAlbums(String userId);

  Future<Either<Failure, CachedValue<List<CompletedAlbumDTO>>?>> getCachedCompletedAlbums(String userId);

  Future<Either<Failure, void>> saveCompletedAlbumsCache(String userId, List<CompletedAlbumDTO> albums);

  /// Ranking de colecionadores do evento visto pela conta [userId] (cache).
  Future<Either<Failure, CachedValue<AlbumRankingView>?>> getCachedRanking(
      {required String eventId, required String userId});

  Future<Either<Failure, void>> saveRankingCache(AlbumRankingView view,
      {required String eventId, required String userId});

  Future<Either<Failure, void>> requestPack({
    required String packId,
    required String userId,
    required String eventId,
    bool extra = false,
    List<String> trade = const [],
  });

  Future<Either<Failure, String>> requestRedeem({
    required String userId,
    required String eventId,
    required String stickerId,
  });

  Stream<Either<Failure, AlbumRedeemDTO?>> watchRedeem(String redeemId);

  Future<Either<Failure, String>> saveEvent(AlbumEventDTO event);

  Future<Either<Failure, void>> setMode({required String eventId, required AlbumEventMode mode});

  Future<Either<Failure, void>> deleteEvent(String eventId);

  Future<Either<Failure, void>> saveStickers({required String eventId, required List<StickerDTO> stickers});

  Future<Either<Failure, void>> deleteSticker({required String eventId, required String stickerId});

  /// Várias de uma vez (em lotes).
  Future<Either<Failure, void>> deleteStickers({required String eventId, required List<String> stickerIds});

  Future<Either<Failure, void>> updateStickerPhotos({required String eventId, required Map<String, String> photos});
}
