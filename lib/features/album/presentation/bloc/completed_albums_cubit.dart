import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/usecases/album_usecase.dart';

class CompletedAlbumsState extends Equatable {
  final List<CompletedAlbumDTO> albums;
  final bool loading;

  const CompletedAlbumsState({this.albums = const [], this.loading = false});

  @override
  List<Object?> get props => [albums, loading];
}

/// Álbuns de figurinhas que a conta completou ("Minhas conquistas"), mesmo
/// de evento já desligado. Falha = lista vazia (a seção some).
class CompletedAlbumsCubit extends Cubit<CompletedAlbumsState> {
  final AlbumUseCase albumUseCase;

  CompletedAlbumsCubit(this.albumUseCase) : super(const CompletedAlbumsState());

  Future<void> load(String userId, {bool force = false}) async {
    if (userId.isEmpty) return;
    emit(CompletedAlbumsState(albums: state.albums, loading: true));
    final response = await albumUseCase.getCompletedAlbumsCacheFirst(userId: userId, force: force);
    if (isClosed) return;
    emit(CompletedAlbumsState(albums: response.fold((_) => const [], (albums) => albums)));
  }
}
