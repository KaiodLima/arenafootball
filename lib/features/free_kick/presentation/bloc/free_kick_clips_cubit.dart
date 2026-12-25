import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/services/ads_service.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/domain/usecases/free_kick_clips_usecases.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_ads.dart';

/// Resultado do vídeo que libera espaço.
enum FreeKickSlotVideo { progress, unlocked, dismissed, failed }

class FreeKickClipsState extends Equatable {
  final FreeKickClipBook book;
  final bool loading;

  /// Vídeo de liberar espaço abrindo.
  final bool watching;

  const FreeKickClipsState({this.book = FreeKickClipBook.empty, this.loading = true, this.watching = false});

  FreeKickClipsState copyWith({FreeKickClipBook? book, bool? loading, bool? watching}) => FreeKickClipsState(
        book: book ?? this.book,
        loading: loading ?? this.loading,
        watching: watching ?? this.watching,
      );

  @override
  List<Object?> get props => [book.toJson(), loading, watching];
}

/// "Meus lances": os lances salvos no aparelho, excluir e o vídeo que libera
/// os espaços extras.
class FreeKickClipsCubit extends Cubit<FreeKickClipsState> {
  final GetFreeKickClipsUseCase getClips;
  final SaveFreeKickClipsUseCase saveClips;
  final String uid;

  FreeKickClipsCubit(this.getClips, this.saveClips, {required this.uid}) : super(const FreeKickClipsState());

  Future<void> load() async {
    final book = await getClips(uid);
    if (isClosed) return;
    emit(state.copyWith(book: book, loading: false));
  }

  Future<void> delete(int id) async {
    final book = state.book.remove(id);
    emit(state.copyWith(book: book));
    await saveClips(uid, book);
  }

  /// Assiste a um vídeo; até o fim conta para o espaço ([required] vídeos
  /// por espaço, do admin).
  Future<FreeKickSlotVideo> watchVideo(int required) async {
    if (state.watching || !state.book.canUnlock) return FreeKickSlotVideo.failed;
    emit(state.copyWith(watching: true));
    final outcome = await FreeKickAds.watchVideo(uid);
    if (isClosed) return FreeKickSlotVideo.failed;
    switch (outcome) {
      case RewardedOutcome.earned:
        final before = state.book;
        final book = before.watchedVideo(required);
        emit(state.copyWith(book: book, watching: false));
        await saveClips(uid, book);
        return book.unlocked > before.unlocked ? FreeKickSlotVideo.unlocked : FreeKickSlotVideo.progress;
      case RewardedOutcome.dismissed:
        emit(state.copyWith(watching: false));
        return FreeKickSlotVideo.dismissed;
      case RewardedOutcome.failed:
        emit(state.copyWith(watching: false));
        return FreeKickSlotVideo.failed;
    }
  }
}
