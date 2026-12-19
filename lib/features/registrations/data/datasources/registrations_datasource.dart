import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/core/errors/firebase_error.dart';
import 'package:arena_soccer/core/firebase/either_stream.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

/// Eventos com inscrição: o card é uma notícia (`tag: "inscricao"`) em
/// `noticias`; as inscrições ficam em `noticias/{id}/inscricoes/{uid}` (uma
/// por conta), os vídeos assistidos em `noticias/{id}/requisitos/{uid}` e a
/// contagem em `noticias/{id}/apuracao/inscricoes` (essas duas, só as
/// functions gravam).
class RegistrationsDataSource {
  final FirebaseFirestore _firestore;

  RegistrationsDataSource(this._firestore);

  static const String _news = 'noticias';
  static const String entriesCollection = 'inscricoes';
  static const String requirementsCollection = 'requisitos';
  static const String _tallyCollection = 'apuracao';
  static const String _tallyId = 'inscricoes';
  static const String _logName = 'RegistrationsDataSource';
  static const String _loadFallback = 'Não foi possível carregar as inscrições.';
  static const String _saveFallback = 'Não foi possível salvar o evento.';
  static const String _submitFallback = 'Não foi possível enviar a sua inscrição.';
  static const String _answerFallback = 'Não foi possível atualizar a inscrição.';

  DocumentReference<Map<String, dynamic>> _doc(String id) => _firestore.collection(_news).doc(id);

  DocumentReference<Map<String, dynamic>> _entry(String eventId, String uid) =>
      _doc(eventId).collection(entriesCollection).doc(uid);

  /// Novo evento: o doc inteiro (campos de notícia legíveis no app antigo +
  /// o mapa `inscricao`) com a hora do servidor; devolve o id.
  Future<Either<Failure, String>> create(NewsDTO card) async {
    try {
      final ref = _firestore.collection(_news).doc();
      await ref.set({...card.copyWith(id: ref.id).toMap(), 'data': FieldValue.serverTimestamp()});
      return Right(ref.id);
    } catch (e) {
      AppLogger.e('create registration event', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// Edição: só os campos do card e da inscrição (a data e o resto ficam).
  Future<Either<Failure, void>> update(NewsDTO card) async {
    final registration = card.registration ?? const RegistrationEvent();
    try {
      await _doc(card.id).update({
        'titulo': card.title,
        'descricao': card.description,
        'urlImagem': card.imageUrl,
        ...RegionRegistry.fieldsFor(card.region),
        NewsDTO.registrationField: NewsDTO.registrationMap(registration),
      });
      return const Right(null);
    } catch (e) {
      AppLogger.e('update registration event id=${card.id}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// "Encerrar agora" / "Reabrir" do admin.
  Future<Either<Failure, void>> setClosed(String id, {required bool closed}) async {
    try {
      await _doc(id).update({'${NewsDTO.registrationField}.encerrado': closed});
      return const Right(null);
    } catch (e) {
      AppLogger.e('setClosed id=$id closed=$closed', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _saveFallback));
    }
  }

  /// O card ao vivo (encerrar/prazo mudam na tela). Apagado = nulo.
  Stream<Either<Failure, NewsDTO?>> watch(String id) {
    return _doc(id).snapshots().toEither(
          (doc) => doc.exists ? NewsDTO.fromFirestore(doc) : null,
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  static RegistrationEntry _entryOf(DocumentSnapshot<Map<String, dynamic>> doc) =>
      RegistrationEntry.fromMap(doc.id, doc.data() ?? const {},
          createdAt: (doc.data()?['criadoEm'] as Timestamp?)?.toDate());

  /// A inscrição da conta; sem inscrição = nula.
  Stream<Either<Failure, RegistrationEntry?>> watchMyEntry({required String eventId, required String userId}) {
    return _entry(eventId, userId).snapshots().toEither(
          (doc) => doc.exists ? _entryOf(doc) : null,
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  /// Vídeos da conta já contados pelo servidor (sem o doc = 0).
  Stream<Either<Failure, int>> watchVideos({required String eventId, required String userId}) {
    return _doc(eventId).collection(requirementsCollection).doc(userId).snapshots().toEither(
          (doc) => (doc.data()?['videos'] as num?)?.toInt() ?? 0,
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  /// Contagem das inscrições (pública).
  Stream<Either<Failure, RegistrationTally>> watchTally(String eventId) {
    return _doc(eventId).collection(_tallyCollection).doc(_tallyId).snapshots().toEither(
          (doc) => RegistrationTally.fromMap(doc.data() ?? const {}),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  /// Todas as inscrições do evento (admin).
  Stream<Either<Failure, List<RegistrationEntry>>> watchEntries(String eventId) {
    return _doc(eventId).collection(entriesCollection).snapshots().toEither(
          (snapshot) => byArrival(snapshot.docs.map(_entryOf)),
          fallbackMessage: _loadFallback,
          logName: _logName,
        );
  }

  /// Envia a inscrição: nova = `set` com as horas do servidor (sem status, as
  /// functions põem); editando = só os dados e a hora da edição.
  Future<Either<Failure, void>> submit({
    required String eventId,
    required RegistrationEntry entry,
    required bool isNew,
  }) async {
    try {
      final ref = _entry(eventId, entry.uid);
      if (isNew) {
        await ref.set({
          ...entry.toOwnerMap(),
          'criadoEm': FieldValue.serverTimestamp(),
          'atualizadoEm': FieldValue.serverTimestamp(),
        });
      } else {
        final data = entry.toOwnerMap()..remove('uid');
        await ref.update({...data, 'atualizadoEm': FieldValue.serverTimestamp()});
      }
      return const Right(null);
    } catch (e) {
      AppLogger.e('submit event=$eventId new=$isNew', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _submitFallback));
    }
  }

  /// Cancelar a inscrição (o dono, antes da aprovação; o admin, quando quiser).
  Future<Either<Failure, void>> delete({required String eventId, required String userId}) async {
    try {
      await _entry(eventId, userId).delete();
      return const Right(null);
    } catch (e) {
      AppLogger.e('delete event=$eventId', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _answerFallback));
    }
  }

  /// Resposta do admin: só o status e o motivo.
  Future<Either<Failure, void>> setStatus({
    required String eventId,
    required String userId,
    required RegistrationStatus status,
    String reason = '',
  }) async {
    try {
      await _entry(eventId, userId).update({'status': status.key, 'motivo': reason.trim()});
      return const Right(null);
    } catch (e) {
      AppLogger.e('setStatus event=$eventId status=${status.key}', name: _logName, error: e);
      return Left(mapFirebaseError(e, fallbackMessage: _answerFallback));
    }
  }
}
