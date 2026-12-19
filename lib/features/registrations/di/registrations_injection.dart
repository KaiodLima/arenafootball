import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/registrations/data/datasources/registrations_datasource.dart';
import 'package:arena_soccer/features/registrations/data/repositories/registrations_repository_impl.dart';
import 'package:arena_soccer/features/registrations/domain/repositories/registrations_repository_interface.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/manage_registration_usecase.dart';
import 'package:arena_soccer/features/registrations/domain/usecases/registration_usecase.dart';

final _sl = GetIt.instance;

void registerRegistrationsDependencies() {
  // DataSource
  _sl.registerLazySingleton<RegistrationsDataSource>(() => RegistrationsDataSource(_sl()));

  // Repository (interface -> impl)
  _sl.registerLazySingleton<IRegistrationsRepository>(() => RegistrationsRepositoryImpl(_sl()));

  // UseCases
  _sl.registerLazySingleton(() => RegistrationUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => ManageRegistrationUseCase(_sl(), _sl()));
}
