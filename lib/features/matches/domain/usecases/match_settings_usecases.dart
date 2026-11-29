import 'package:either_dart/either.dart';
import 'package:arena_soccer/core/cache/cache_first.dart';
import 'package:arena_soccer/core/cache/cache_store.dart';
import 'package:arena_soccer/core/cache/cache_ttl.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_settings_dto.dart';
import 'package:arena_soccer/features/matches/domain/repositories/match_settings_repository_interface.dart';

/// Configuração geral das partidas (`config/partidas`), sempre do Firestore.
class GetMatchSettingsUseCase {
  final IMatchSettingsRepository _repository;

  GetMatchSettingsUseCase(this._repository);

  Future<Either<Failure, MatchSettingsDTO>> call() => _repository.getSettings();
}

/// Do cache local (nunca falha: sem cache = `Right(null)`).
class GetCachedMatchSettingsUseCase {
  final IMatchSettingsRepository _repository;

  GetCachedMatchSettingsUseCase(this._repository);

  Future<Either<Failure, CachedValue<MatchSettingsDTO>?>> call() => _repository.getCachedSettings();
}

class SaveMatchSettingsCacheUseCase {
  final IMatchSettingsRepository _repository;

  SaveMatchSettingsCacheUseCase(this._repository);

  Future<Either<Failure, void>> call(MatchSettingsDTO settings) => _repository.saveSettingsCache(settings);
}

/// Configuração pelo fluxo [cacheFirst] (validade [CacheTtl.matchSettings]),
/// para o padrão da chave "Início automático" no cadastro de partida. O
/// painel do admin lê sempre o Firestore e salvar apaga o cache.
class MatchSettingsCacheFirstUseCase {
  final GetMatchSettingsUseCase _get;
  final GetCachedMatchSettingsUseCase _getCached;
  final SaveMatchSettingsCacheUseCase _saveCache;

  MatchSettingsCacheFirstUseCase(this._get, this._getCached, this._saveCache);

  Stream<Either<Failure, MatchSettingsDTO>> call({bool force = false}) => cacheFirst<MatchSettingsDTO>(
        readCache: _getCached.call,
        fetchRemote: _get.call,
        saveCache: _saveCache.call,
        ttl: CacheTtl.matchSettings,
        force: force,
        logName: 'MatchSettingsCacheFirstUseCase',
      );

  /// O valor mais novo (cache válido ou o remoto); falha = os padrões.
  Future<MatchSettingsDTO> latest() async {
    var settings = const MatchSettingsDTO();
    await for (final response in call()) {
      if (response.isRight) settings = response.right;
    }
    return settings;
  }
}

/// Admin grava a configuração geral.
class SaveMatchSettingsUseCase {
  final IMatchSettingsRepository _repository;

  SaveMatchSettingsUseCase(this._repository);

  Future<Either<Failure, void>> call(MatchSettingsDTO settings) => _repository.saveSettings(settings);
}
