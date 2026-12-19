import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/domain/highlight_expiry.dart';

/// Prazo de exibição dos destaques dos parceiros: a configuração do admin
/// (`config/destaques`), o destaque ao vivo (o vídeo muda o `exibeAte`), os
/// vídeos do dia (`indicacoes/{uid}.videosDestaqueDia`) e o "Renovar prazo".
class HighlightExpiryDataSource {
  final FirebaseFirestore _firestore;

  HighlightExpiryDataSource(this._firestore);

  static const String _logName = 'HighlightExpiryDataSource';

  DocumentReference<Map<String, dynamic>> get _config => _firestore.doc('config/destaques');

  /// Uma leitura (sem o doc = desligado).
  Future<Either<Failure, HighlightConfigDTO>> getConfig() async {
    try {
      final snap = await _config.get();
      return Right(HighlightConfigDTO.fromMap(snap.data()));
    } catch (e) {
      AppLogger.e('getConfig', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível ler o prazo dos destaques.'));
    }
  }

  /// Ao vivo (sem o doc = desligado): ligar/desligar no painel chega na hora.
  Stream<Either<Failure, HighlightConfigDTO>> watchConfig() {
    return _config.snapshots().toEither(
          (snap) => HighlightConfigDTO.fromMap(snap.data()),
          fallbackMessage: 'Não foi possível ler o prazo dos destaques.',
          logName: _logName,
        );
  }

  /// Admin grava (merge; `atualizadoEm` = hora do servidor).
  Future<Either<Failure, void>> saveConfig(HighlightConfigDTO config) async {
    try {
      await _config.set({...config.toMap(), 'atualizadoEm': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return const Right(null);
    } catch (e) {
      AppLogger.e('saveConfig', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível salvar o prazo dos destaques.'));
    }
  }

  /// O destaque [id] ao vivo (nulo = apagado).
  Stream<Either<Failure, HighlightDTO?>> watchHighlight(String id) {
    return _firestore.collection('destaques').doc(id).snapshots().toEither(
          (snap) => snap.exists ? HighlightDTO.fromFirestore(snap) : null,
          fallbackMessage: 'Não foi possível carregar o destaque.',
          logName: _logName,
        );
  }

  /// Vídeos do destaque já contados hoje para a conta (só as functions gravam).
  Stream<Either<Failure, HighlightVideoDay>> watchVideoDay(String userId) {
    return _firestore.collection('indicacoes').doc(userId).snapshots().toEither(
          (snap) => HighlightVideoDay.fromMap(snap.data()?['videosDestaqueDia']),
          fallbackMessage: 'Não foi possível ler os vídeos de hoje.',
          logName: _logName,
        );
  }

  /// "Renovar prazo" do admin: no ar até [until], fora do vencido e sem progresso.
  Future<Either<Failure, void>> renewHighlight({required String id, required DateTime until}) async {
    try {
      await _firestore.collection('destaques').doc(id).update({
        'exibeAte': Timestamp.fromDate(until),
        'exibir': 'true',
        'vencido': false,
        'videosReativar': 0,
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('renewHighlight id=$id', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível renovar o prazo do destaque.'));
    }
  }
}
