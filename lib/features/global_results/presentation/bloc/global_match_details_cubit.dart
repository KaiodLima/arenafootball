import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/global_results/domain/entities/global_match.dart';
import 'package:arena_soccer/features/global_results/domain/entities/match_details.dart';
import 'package:arena_soccer/features/global_results/domain/usecases/get_match_details_cache_first_usecase.dart';

/// Situação dos detalhes de um jogo buscados sob demanda.
enum DetailsStatus { loading, loaded, failed }

class MatchDetailsEntry extends Equatable {
  final DetailsStatus status;
  final MatchDetails details;

  const MatchDetailsEntry(this.status, [this.details = const MatchDetails()]);

  @override
  List<Object?> get props => [status, details];
}

/// Detalhes dos jogos (gols, forma, números), por [GlobalMatch.detailsUrl].
/// Fica separado da lista para que só a folha do jogo reconstrua ao carregar.
class GlobalMatchDetailsCubit extends Cubit<Map<String, MatchDetailsEntry>> {
  final GetMatchDetailsCacheFirstUseCase getMatchDetailsCacheFirstUseCase;

  GlobalMatchDetailsCubit(this.getMatchDetailsCacheFirstUseCase) : super(const {});

  /// Busca os detalhes de [match] se ainda não carregou (ou se falhou antes).
  Future<void> load(GlobalMatch match) async {
    final url = match.detailsUrl;
    final current = state[url];
    if (url.isEmpty || current?.status == DetailsStatus.loading || current?.status == DetailsStatus.loaded) return;

    emit({...state, url: const MatchDetailsEntry(DetailsStatus.loading)});
    // Cache local primeiro (ver `cacheFirst`): reabrir o jogo não refaz o scraping.
    await for (final response in getMatchDetailsCacheFirstUseCase(url)) {
      if (isClosed) return;
      emit({
        ...state,
        url: response.fold(
          (_) => const MatchDetailsEntry(DetailsStatus.failed),
          (details) => MatchDetailsEntry(DetailsStatus.loaded, details),
        ),
      });
    }
  }
}
