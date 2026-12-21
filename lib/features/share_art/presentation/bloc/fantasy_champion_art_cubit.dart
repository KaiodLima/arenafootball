import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_champion_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/fantasy_champion/fantasy_champion_art.dart';

/// Escolhas da arte do campeão do Arena Fantasy: modelo, paleta, formato e QR.
class FantasyChampionArtState extends Equatable {
  final FantasyChampionArtData data;
  final FantasyChampionArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const FantasyChampionArtState({
    required this.data,
    this.template = FantasyChampionArtTemplate.champion,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  FantasyChampionArtState copyWith({
    FantasyChampionArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      FantasyChampionArtState(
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

class FantasyChampionArtCubit extends Cubit<FantasyChampionArtState> {
  FantasyChampionArtCubit(FantasyChampionArtData data) : super(FantasyChampionArtState(data: data));

  void selectTemplate(FantasyChampionArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
