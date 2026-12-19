import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';

abstract class IRegistrationsRepository {
  Future<Either<Failure, String>> create(NewsDTO card);

  Future<Either<Failure, void>> update(NewsDTO card);

  Future<Either<Failure, void>> setClosed(String id, {required bool closed});

  Stream<Either<Failure, NewsDTO?>> watch(String id);

  Stream<Either<Failure, RegistrationEntry?>> watchMyEntry({required String eventId, required String userId});

  Stream<Either<Failure, int>> watchVideos({required String eventId, required String userId});

  Stream<Either<Failure, RegistrationTally>> watchTally(String eventId);

  Stream<Either<Failure, List<RegistrationEntry>>> watchEntries(String eventId);

  Future<Either<Failure, void>> submit({required String eventId, required RegistrationEntry entry, required bool isNew});

  Future<Either<Failure, void>> delete({required String eventId, required String userId});

  Future<Either<Failure, void>> setStatus({
    required String eventId,
    required String userId,
    required RegistrationStatus status,
    String reason,
  });
}
