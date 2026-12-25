import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_stats.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_stats_usecases.dart';

/// Card do Desafio de Falta no feed: o recorde de quem está vendo, lido do
/// aparelho (nulo = ainda lendo).
class FreeKickPromoCardCubit extends Cubit<FreeKickStats?> {
  final GetFreeKickStatsUseCase getStats;

  FreeKickPromoCardCubit(this.getStats) : super(null);

  Future<void> load(String uid) async {
    final stats = await getStats(uid);
    if (!isClosed) emit(stats);
  }
}
