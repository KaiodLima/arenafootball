import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';

/// Anúncios do AdMob ligados/desligados pelo admin (`config/anuncios`).
class AdsConfigDataSource {
  final FirebaseFirestore _firestore;

  AdsConfigDataSource(this._firestore);

  static const String _logName = 'AdsConfigDataSource';

  DocumentReference<Map<String, dynamic>> get _doc => _firestore.doc('config/anuncios');

  /// Uma leitura (sem o doc = desligado); offline, o cache do Firestore.
  Future<Either<Failure, AdsConfigDTO>> getConfig() async {
    try {
      final snap = await _doc.get();
      return Right(AdsConfigDTO.fromMap(snap.data()));
    } catch (e) {
      AppLogger.e('getConfig', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível ler a configuração dos anúncios.'));
    }
  }

  /// Admin grava (merge; `atualizadoEm` = hora do servidor).
  Future<Either<Failure, void>> saveConfig(AdsConfigDTO config) async {
    try {
      await _doc.set({...config.toMap(), 'atualizadoEm': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveConfig', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível salvar a configuração dos anúncios.'));
    }
  }
}
