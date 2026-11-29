import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';

/// Configuração geral das partidas (`config/partidas`).
class MatchSettingsDataSource {
  final FirebaseFirestore _firestore;

  MatchSettingsDataSource(this._firestore);

  static const String _logName = 'MatchSettingsDataSource';

  DocumentReference<Map<String, dynamic>> get _doc => _firestore.doc('config/partidas');

  /// Uma leitura (sem o doc = os padrões); offline, o cache do Firestore.
  Future<Either<Failure, MatchSettingsDTO>> getSettings() async {
    try {
      final snap = await _doc.get();
      return Right(MatchSettingsDTO.fromMap(snap.data()));
    } catch (e) {
      AppLogger.e('getSettings', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível ler a configuração das partidas.'));
    }
  }

  /// Admin grava (merge; `atualizadoEm` = hora do servidor).
  Future<Either<Failure, void>> saveSettings(MatchSettingsDTO settings) async {
    try {
      await _doc.set({...settings.toMap(), 'atualizadoEm': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveSettings', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível salvar a configuração das partidas.'));
    }
  }
}
