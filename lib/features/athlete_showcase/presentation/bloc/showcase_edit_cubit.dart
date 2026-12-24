import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/showcase_draft.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/usecases/showcase_usecases.dart';

enum ShowcaseEditStatus { editing, saving, saved, failed }

class ShowcaseEditState extends Equatable {
  final ShowcaseDTO draft;

  /// Capa nova escolhida no aparelho (enviada ao salvar).
  final File? cover;

  /// Fotos novas da galeria, pelo id da foto (enviadas ao salvar).
  final Map<String, File> newPhotos;
  final ShowcaseEditStatus status;
  final String errorMessage;

  /// Algo mudou desde a abertura.
  final bool dirty;

  const ShowcaseEditState({
    required this.draft,
    this.cover,
    this.newPhotos = const {},
    this.status = ShowcaseEditStatus.editing,
    this.errorMessage = '',
    this.dirty = false,
  });

  List<ShowcaseIssue> get issues => ShowcaseValidation.issuesOf(draft);

  bool get canSave => dirty && issues.isEmpty && status != ShowcaseEditStatus.saving;

  ShowcaseEditState copyWith({
    ShowcaseDTO? draft,
    File? cover,
    bool clearCover = false,
    Map<String, File>? newPhotos,
    ShowcaseEditStatus? status,
    String? errorMessage,
    bool? dirty,
  }) =>
      ShowcaseEditState(
        draft: draft ?? this.draft,
        cover: clearCover ? null : (cover ?? this.cover),
        newPhotos: newPhotos ?? this.newPhotos,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
        dirty: dirty ?? this.dirty,
      );

  @override
  List<Object?> get props => [draft, cover?.path, newPhotos.keys.toList(), status, errorMessage, dirty];
}

/// "Editar vitrine": rascunho no aparelho; "Salvar" envia as fotos novas e
/// grava o doc inteiro.
class ShowcaseEditCubit extends Cubit<ShowcaseEditState> {
  final SaveShowcaseUseCase _save;

  /// Relógio e ids (trocáveis nos testes).
  final DateTime Function() _now;

  ShowcaseEditCubit(this._save, {required ShowcaseDTO initial, DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(ShowcaseEditState(draft: initial));

  int _sequence = 0;

  String _newId(String prefix) => '$prefix${_now().microsecondsSinceEpoch}${_sequence++}';

  void _change(ShowcaseDTO draft, {File? cover, bool clearCover = false, Map<String, File>? newPhotos}) {
    emit(state.copyWith(
      draft: draft,
      cover: cover,
      clearCover: clearCover,
      newPhotos: newPhotos,
      status: ShowcaseEditStatus.editing,
      dirty: true,
    ));
  }

  void setBio(String value) => _change(state.draft.copyWith(bio: value));

  void setCity(String value) => _change(state.draft.copyWith(city: value));

  /// Altura em cm (0 = sem).
  void setHeight(int value) => _change(state.draft.copyWith(height: value));

  void setFoot(DominantFoot? foot) => _change(state.draft.copyWith(foot: foot, clearFoot: foot == null));

  void setLink(ShowcaseNetwork network, String value) =>
      _change(state.draft.copyWith(links: {...state.draft.links, network: value.trim()}));

  void setCover(File file) => _change(state.draft, cover: file);

  void removeCover() => _change(state.draft.copyWith(coverUrl: ''), clearCover: true);

  /// Adiciona as fotos até o limite; devolve quantas entraram.
  int addPhotos(List<File> files) {
    final free = ShowcaseValidation.photoSlotsLeft(state.draft);
    final chosen = files.take(free).toList();
    if (chosen.isEmpty) return 0;
    final photos = [...state.draft.photos];
    final newPhotos = {...state.newPhotos};
    final now = _now().millisecondsSinceEpoch;
    for (final file in chosen) {
      final id = _newId('f');
      photos.add(ShowcasePhoto(id: id, url: '', addedAt: now));
      newPhotos[id] = file;
    }
    _change(state.draft.copyWith(photos: photos), newPhotos: newPhotos);
    return chosen.length;
  }

  void removePhoto(String id) {
    _change(
      state.draft.copyWith(photos: [
        for (final p in state.draft.photos)
          if (p.id != id) p
      ]),
      newPhotos: {...state.newPhotos}..remove(id),
    );
  }

  void setCaption(String id, String caption) => _change(state.draft.copyWith(photos: [
        for (final p in state.draft.photos) p.id == id ? p.copyWith(caption: caption.trim()) : p,
      ]));

  /// Vídeo novo; devolve o problema (nulo = entrou).
  ShowcaseVideoIssue? addVideo({required String url, required String title}) {
    final issue = ShowcaseValidation.videoIssue(state.draft, url: url, title: title);
    if (issue != null) return issue;
    _change(state.draft.copyWith(videos: [
      ...state.draft.videos,
      ShowcaseVideo(id: _newId('v'), url: url.trim(), title: title.trim(), addedAt: _now().millisecondsSinceEpoch),
    ]));
    return null;
  }

  void removeVideo(String id) => _change(state.draft.copyWith(videos: [
        for (final v in state.draft.videos)
          if (v.id != id) v
      ]));

  /// Título declarado novo ou editado (pelo id); devolve o problema.
  DeclaredTitleIssue? saveTitle(DeclaredTitle title) {
    final issue = ShowcaseValidation.titleIssue(title);
    if (issue != null) return issue;
    final cleaned = title.copyWith(title: title.title.trim(), competition: title.competition.trim());
    final exists = state.draft.titles.any((t) => t.id == title.id);
    if (!exists && state.draft.titles.length >= ShowcaseLimits.titles) return null;
    _change(state.draft.copyWith(
      titles: exists
          ? [for (final t in state.draft.titles) t.id == title.id ? cleaned : t]
          : [...state.draft.titles, cleaned],
    ));
    return null;
  }

  /// Id para um título novo.
  String newTitleId() => _newId('t');

  void removeTitle(String id) => _change(state.draft.copyWith(titles: [
        for (final t in state.draft.titles)
          if (t.id != id) t
      ]));

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(status: ShowcaseEditStatus.saving));
    final response = await _save(state.draft, cover: state.cover, photos: state.newPhotos);
    if (isClosed) return;
    response.fold(
      (failure) => emit(state.copyWith(status: ShowcaseEditStatus.failed, errorMessage: failure.toString())),
      (saved) => emit(ShowcaseEditState(draft: saved, status: ShowcaseEditStatus.saved)),
    );
  }
}
