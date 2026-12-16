import 'package:get_it/get_it.dart';
import 'package:arena_soccer/features/matches/domain/usecases/export_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/sync_live_match_card_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_goals_usecase.dart';
import 'package:arena_soccer/features/matches/data/datasources/matches_datasource.dart';
import 'package:arena_soccer/features/matches/data/repositories/matches_repository_impl.dart';
import 'package:arena_soccer/features/matches/domain/repositories/matches_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/create_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delete_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_phase_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/toggle_match_voting_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_voting_paused_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/set_match_best_player_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_cached_region_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_region_matches_cache_first_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_region_matches_cache_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/get_today_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/publish_goal_cards_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/save_match_report_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_score_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/watch_matches_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/delay_match_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/domain/usecases/bulk_update_match_info_usecase.dart';
import 'package:arena_soccer/features/matches/data/datasources/match_settings_datasource.dart';
import 'package:arena_soccer/features/matches/data/repositories/match_settings_repository_impl.dart';
import 'package:arena_soccer/features/matches/domain/repositories/match_settings_repository_interface.dart';
import 'package:arena_soccer/features/matches/domain/usecases/match_settings_usecases.dart';

final _sl = GetIt.instance;

void registerMatchesDependencies() {
  // DataSource
  _sl.registerLazySingleton<MatchesDataSource>(() => MatchesDataSource(_sl()));

  // Repository (interface -> impl)
  _sl.registerLazySingleton<IMatchesRepository>(() => MatchesRepositoryImpl(_sl(), _sl()));

  // UseCases
  _sl.registerLazySingleton(() => WatchMatchesUseCase(_sl()));
  _sl.registerLazySingleton(() => WatchMatchUseCase(_sl()));
  _sl.registerLazySingleton(() => CreateMatchUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => UpdateMatchScoreUseCase(_sl()));
  _sl.registerLazySingleton(() => UpdateMatchGoalsUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => PublishGoalCardsUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => SyncLiveMatchCardUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => ExportMatchReportUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => SaveMatchReportUseCase(_sl(), _sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => GetTodayMatchesUseCase(_sl()));
  _sl.registerLazySingleton(() => GetRegionMatchesUseCase(_sl()));
  _sl.registerLazySingleton(() => ToggleMatchVotingUseCase(_sl()));
  _sl.registerLazySingleton(() => SetVotingPausedUseCase(_sl()));
  _sl.registerLazySingleton(() => SetMatchBestPlayerUseCase(_sl()));
  _sl.registerLazySingleton(() => DeleteMatchUseCase(_sl()));
  _sl.registerLazySingleton(() => SetMatchPhaseUseCase(_sl(), _sl()));
  _sl.registerLazySingleton(() => DelayMatchUseCase(_sl()));
  _sl.registerLazySingleton(() => UpdateMatchInfoUseCase(_sl()));
  _sl.registerLazySingleton(() => BulkUpdateMatchInfoUseCase(_sl()));

  // Cache local (ver `cacheFirst`)
  _sl.registerLazySingleton(() => GetCachedRegionMatchesUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveRegionMatchesCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => GetRegionMatchesCacheFirstUseCase(_sl(), _sl(), _sl()));

  // Configuração geral das partidas (`config/partidas`)
  _sl.registerLazySingleton<MatchSettingsDataSource>(() => MatchSettingsDataSource(_sl()));
  _sl.registerLazySingleton<IMatchSettingsRepository>(() => MatchSettingsRepositoryImpl(_sl(), _sl()));
  _sl.registerLazySingleton(() => GetMatchSettingsUseCase(_sl()));
  _sl.registerLazySingleton(() => GetCachedMatchSettingsUseCase(_sl()));
  _sl.registerLazySingleton(() => SaveMatchSettingsCacheUseCase(_sl()));
  _sl.registerLazySingleton(() => MatchSettingsCacheFirstUseCase(_sl(), _sl(), _sl()));
  _sl.registerLazySingleton(() => SaveMatchSettingsUseCase(_sl()));
}
