import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/free_kick/data/dtos/free_kick_ranking_dto.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';

/// Ranking do Desafio de Falta (`ranking_falta/{uid}`): semana e geral, do app
/// inteiro ou de uma região.
class FreeKickRankingDataSource {
  final FirebaseFirestore _firestore;

  FreeKickRankingDataSource(this._firestore);

  static const String _logName = 'FreeKickRankingDataSource';
  static const int topLimit = 50;

  CollectionReference<Map<String, dynamic>> get _ranking => _firestore.collection(FreeKickRankingDTO.collection);

  Query<Map<String, dynamic>> _scoped(FreeKickRankingScope scope, DateTime weekStart, String regionId) {
    Query<Map<String, dynamic>> query = _ranking;
    if (scope == FreeKickRankingScope.week) {
      query = query.where('inicioSemana', isEqualTo: Timestamp.fromDate(weekStart));
    }
    if (regionId.isNotEmpty) query = query.where(RegionRegistry.idField, isEqualTo: regionId);
    return query;
  }

  static String _pointsField(FreeKickRankingScope scope) =>
      scope == FreeKickRankingScope.week ? 'melhorSemana' : 'melhor';

  /// Os [topLimit] primeiros da aba ([regionId] vazio = o app inteiro).
  Future<Either<Failure, List<FreeKickRankingEntry>>> top({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    String regionId = '',
  }) async {
    try {
      final snapshot = await _scoped(scope, weekStart, regionId)
          .orderBy(_pointsField(scope), descending: true)
          .limit(topLimit)
          .get();
      return Right([
        for (final doc in snapshot.docs) FreeKickRankingDTO.entryOf(doc.data(), doc.id, scope),
      ]..removeWhere((e) => e.points <= 0));
    } catch (e) {
      AppLogger.e('top scope=$scope region=$regionId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar o ranking.'));
    }
  }

  /// O doc da conta (nulo = ainda não entrou no ranking).
  Future<Either<Failure, Map<String, dynamic>?>> mine(String uid) async {
    try {
      final doc = await _ranking.doc(uid).get();
      return Right(doc.exists ? doc.data() : null);
    } catch (e) {
      AppLogger.e('mine', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível carregar a sua posição.'));
    }
  }

  /// Quantos estão à frente de [points] na aba (posição = isso + 1).
  Future<Either<Failure, int>> aheadOf({
    required FreeKickRankingScope scope,
    required DateTime weekStart,
    required int points,
    String regionId = '',
  }) async {
    try {
      final result =
          await _scoped(scope, weekStart, regionId).where(_pointsField(scope), isGreaterThan: points).count().get();
      return Right(result.count ?? 0);
    } catch (e) {
      AppLogger.e('aheadOf scope=$scope', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível calcular a sua posição.'));
    }
  }

  /// Grava a partida se ela melhora o geral ou a semana (transação: relê o
  /// doc, para dois aparelhos não se atropelarem). Devolve o registro novo
  /// (nulo = não melhorou nada).
  Future<Either<Failure, FreeKickRankingRecord?>> submit({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRun run,
    required DateTime now,
  }) async {
    try {
      final ref = _ranking.doc(uid);
      final record = await _firestore.runTransaction<FreeKickRankingRecord?>((tx) async {
        final snapshot = await tx.get(ref);
        final previous = snapshot.exists ? FreeKickRankingDTO.recordOf(snapshot.data()!) : null;
        final next = FreeKickRankingUpdate.of(previous, run, now);
        if (next == null) return null;
        tx.set(
          ref,
          FreeKickRankingDTO.toFirestore(uid: uid, name: name, photoUrl: photoUrl, regionId: regionId, record: next),
        );
        return next;
      });
      return Right(record);
    } catch (e) {
      AppLogger.e('submit score=${run.score}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: 'Não foi possível enviar a pontuação ao ranking.'));
    }
  }
}
