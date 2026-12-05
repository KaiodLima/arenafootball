import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';

/// Escolhas da arte da escalação: frase, modelo, paleta, formato e QR.
class FantasyLineupArtState extends Equatable {
  final FantasyLineupArtData data;
  final FantasyLineupArtPhrase phrase;
  final FantasyLineupArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const FantasyLineupArtState({
    required this.data,
    required this.phrase,
    this.template = FantasyLineupArtTemplate.pitch,
    this.palette = ArtPalette.arena,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  FantasyLineupArtState copyWith({
    FantasyLineupArtPhrase? phrase,
    FantasyLineupArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      FantasyLineupArtState(
        data: data,
        phrase: phrase ?? this.phrase,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [data, phrase, template, palette, format, showQr, busy];
}

/// Os dados chegam prontos da tela de escalação (sem leitura nova).
class FantasyLineupArtCubit extends Cubit<FantasyLineupArtState> {
  FantasyLineupArtCubit(FantasyLineupArtData data)
      : super(FantasyLineupArtState(data: data, phrase: data.phrases.first));

  void selectPhrase(FantasyLineupArtPhrase phrase) {
    if (!state.data.phrases.contains(phrase)) return;
    emit(state.copyWith(phrase: phrase));
  }

  void selectTemplate(FantasyLineupArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
