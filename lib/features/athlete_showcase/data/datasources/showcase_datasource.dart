import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';

/// Vitrine do atleta em `vitrines_atleta/{uid}` (leitura pública; o dono e o
/// admin gravam, ver `firestore.rules`).
class ShowcaseDataSource {
  final FirebaseFirestore _firestore;

  ShowcaseDataSource(this._firestore);

  static const String _loadFallback = 'Não foi possível carregar a vitrine.';
  static const String _saveFallback = 'Não foi possível salvar a vitrine.';

  DocumentReference<Map<String, dynamic>> _doc(String userId) =>
      _firestore.collection(ShowcaseDTO.collection).doc(userId);

  /// A vitrine da conta ao vivo; sem o doc = nula.
  Stream<Either<Failure, ShowcaseDTO?>> watch(String userId) {
    return _doc(userId).snapshots().toEither(
          (doc) => doc.exists ? ShowcaseDTO.fromMap(userId, doc.data() ?? const {}) : null,
          fallbackMessage: _loadFallback,
          logName: 'ShowcaseDataSource',
        );
  }

  /// Grava o doc inteiro (o que saiu da vitrine sai do doc) com a hora do servidor.
  Future<Either<Failure, void>> save(ShowcaseDTO showcase) async {
    try {
      await _doc(showcase.userId).set({...showcase.toMap(), 'atualizadoEm': FieldValue.serverTimestamp()});
      return const Right(null);
    } catch (e) {
      AppLogger.e('save showcase uid=${showcase.userId}', name: 'ShowcaseDataSource', error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }
}
