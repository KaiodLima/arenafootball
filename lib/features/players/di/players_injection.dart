import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_player_awards_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_player_season_history_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/player_awards_cache_usecases.dart';
import 'package:arena_soccer/features/players/domain/usecases/player_season_history_cache_usecases.dart';
import 'package:arena_soccer/features/players/domain/usecases/assign_unassigned_stats_usecase.dart';
import 'package:arena_soccer/features/players/data/datasources/players_datasource.dart';
import 'package:arena_soccer/features/players/data/repositories/players_repository_impl.dart';
import 'package:arena_soccer/features/players/domain/repositories/players_repository_interface.dart';
import 'package:arena_soccer/features/players/domain/usecases/repair_player_totals_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/add_player_stats_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/adjust_player_stats_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/create_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/delete_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/enroll_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_top_players_in_championship_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_players_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/get_top_players_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/remove_player_from_squad_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/remove_deleted_enrollment_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/set_player_championships_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/update_player_photo_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/save_player_cutout_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/update_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_team_players_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/watch_user_player_usecase.dart';
import 'package:arena_soccer/features/players/domain/usecases/link_player_usecase.dart';

final _sl = GetIt.instance;

void registerPlayersDependencies() {
  // DataSource
  _sl.registerLazySingleton<PlayersDataSource>(() => PlayersDataSource(_sl()));

  // Repository (interface -> impl)
  _sl.registerLazySingleton<IPlayersRepository>(() => PlayersRepositoryImpl(_sl(), _sl()));

  // UseCases
  _sl.registerLazySingleton(() => WatchTeamPlayersUseCase(_sl()));
  _sl.registerLazySingleton(() => GetPlayersUseCase(_sl()));
  _sl.registerLazySingleton(() => LinkPlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => GetTopPlayersUseCase(_sl()));
  _sl.registerLazySingleton(() => CreatePlayerUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => AddPlayerStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => UpdatePlayerUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => UpdatePlayerPhotoUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => SavePlayerCutoutUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => WatchPlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => DeletePlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => RemovePlayerFromSquadUseCase(_sl()));
  _sl.registerLazySingleton(() => RemoveDeletedEnrollmentUseCase(_sl()));
  _sl.registerLazySingleton(() => EnrollPlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => AdjustPlayerStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => AssignUnassignedStatsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetPlayerSeasonHistoryUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => GetPlayerAwardsUseCase(_sl()));
  _sl.registerLazySingleton(() => RepairPlayerTotalsUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => WatchUserPlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => SetPlayerChampionshipsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetTopPlayersInChampionshipUseCase(_sl()));

  // Cache local (ver `cacheFirst`)
  _sl.registerLazySingleton(() => GetCachedPlayerAwardsUseCase(_sl()));
  _sl.registerLazySingleton(() => SavePlayerAwardsCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => GetPlayerAwardsCacheFirstUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => GetCachedPlayerSeasonSummaryUseCase(_sl()));
  _sl.registerLazySingleton(() => SavePlayerSeasonSummaryCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => GetPlayerSeasonHistoryCacheFirstUseCase(_sl(), _sl(), _sl()));
}
