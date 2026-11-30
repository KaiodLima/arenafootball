import 'package:get_it/get_it.dart';
import 'package:arena_soccer/core/services/background_remover.dart';
import 'package:arena_soccer/core/services/cutout_cache.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/player_cutout_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/prepare_result_art_usecase.dart';

final _sl = GetIt.instance;

/// Cards compartilháveis: leitura pelos caches de times e campeonatos e o
/// recorte do atleta (no aparelho; gravado no atleta por quem pode); o cubit
/// fica na rota.
void registerShareArtDependencies() {
  _sl.registerLazySingleton(() => PrepareResultArtUseCase(_sl(), _sl()));

  // Recorte do atleta (foto sem fundo).
  _sl.registerLazySingleton<BackgroundRemover>(() => const DeviceBackgroundRemover());
  _sl.registerLazySingleton(() => CutoutCache());
  _sl.registerLazySingleton(() => const ImageBytesLoader());
  _sl.registerLazySingleton(() => PlayerCutoutUseCase(_sl(), _sl(), _sl(), _sl()));
}
