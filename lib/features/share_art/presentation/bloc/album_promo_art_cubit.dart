import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';

/// Escolhas da arte de divulgação do álbum: modelo, paleta, formato e QR.
class AlbumPromoArtState extends Equatable {
  final AlbumPromoArtData data;
  final AlbumPromoArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const AlbumPromoArtState({
    required this.data,
    required this.template,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  AlbumPromoArtState copyWith({
    AlbumPromoArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      AlbumPromoArtState(
        data: data,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [data, template, palette, format, showQr, busy];
}

/// Os dados chegam prontos da capa do álbum (sem leitura nova).
class AlbumPromoArtCubit extends Cubit<AlbumPromoArtState> {
  AlbumPromoArtCubit(AlbumPromoArtData data)
      : super(AlbumPromoArtState(data: data, template: AlbumPromoArtTemplate.launch));

  void selectTemplate(AlbumPromoArtTemplate template) {
    if (!state.data.availableTemplates.contains(template)) return;
    emit(state.copyWith(template: template));
  }

  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
