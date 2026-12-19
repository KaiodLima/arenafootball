import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/data/datasources/registrations_datasource.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/repositories/registrations_repository_interface.dart';

class RegistrationsRepositoryImpl implements IRegistrationsRepository {
  final RegistrationsDataSource _dataSource;

  RegistrationsRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, String>> create(NewsDTO card) => _dataSource.create(card);

  @override
  Future<Either<Failure, void>> update(NewsDTO card) => _dataSource.update(card);

  @override
  Future<Either<Failure, void>> setClosed(String id, {required bool closed}) =>
      _dataSource.setClosed(id, closed: closed);

  @override
  Stream<Either<Failure, NewsDTO?>> watch(String id) => _dataSource.watch(id);

  @override
  Stream<Either<Failure, RegistrationEntry?>> watchMyEntry({required String eventId, required String userId}) =>
      _dataSource.watchMyEntry(eventId: eventId, userId: userId);

  @override
  Stream<Either<Failure, int>> watchVideos({required String eventId, required String userId}) =>
      _dataSource.watchVideos(eventId: eventId, userId: userId);

  @override
  Stream<Either<Failure, RegistrationTally>> watchTally(String eventId) => _dataSource.watchTally(eventId);

  @override
  Stream<Either<Failure, List<RegistrationEntry>>> watchEntries(String eventId) => _dataSource.watchEntries(eventId);

  @override
  Future<Either<Failure, void>> submit({required String eventId, required RegistrationEntry entry, required bool isNew}) =>
      _dataSource.submit(eventId: eventId, entry: entry, isNew: isNew);

  @override
  Future<Either<Failure, void>> delete({required String eventId, required String userId}) =>
      _dataSource.delete(eventId: eventId, userId: userId);

  @override
  Future<Either<Failure, void>> setStatus({
    required String eventId,
    required String userId,
    required RegistrationStatus status,
    String reason = '',
  }) =>
      _dataSource.setStatus(eventId: eventId, userId: userId, status: status, reason: reason);
}
