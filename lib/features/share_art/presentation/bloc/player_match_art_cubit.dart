import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/player_cutout_usecase.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/art_cutout_logic.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_photo_framing.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/player_match_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/prepare_result_art_usecase.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/player_match/player_match_art.dart';

class PlayerMatchArtState extends Equatable {
  /// Nulo enquanto prepara a partida (escudos e cores pelo cache).
  final PlayerMatchArtData? data;
  final PlayerMatchArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  /// Enquadramento da foto (arrastar e pinça na prévia).
  final ArtPhotoFraming framing;

  /// Foto do aparelho (galeria/câmera) usada só nesta arte, no lugar da do
  /// atleta: nada é enviado nem muda o cadastro. Nulo = a foto do atleta.
  final String? localPhoto;

  /// Recorte do atleta (foto sem fundo): URL ou arquivo no aparelho; nulo =
  /// sem recorte (ainda processando, falhou ou sem foto).
  final String? cutout;

  /// Recortando a foto agora (selo "Recortando…" na prévia).
  final bool cutoutBusy;

  /// Chave "Sem fundo" (ligada por padrão quando há recorte).
  final bool useCutout;

  /// Não há recorte neste aparelho/build (simulador do iPhone, plugin nativo
  /// ausente): a chave fica desabilitada com a dica.
  final bool cutoutUnavailable;

  /// O recorte que vai para a arte (nulo = a foto normal).
  String? get activeCutout => useCutout ? cutout : null;

  const PlayerMatchArtState({
    this.data,
    this.template = PlayerMatchArtTemplate.cover,
    this.palette = ArtPalette.teams,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
    this.framing = ArtPhotoFraming.centered,
    this.localPhoto,
    this.cutout,
    this.cutoutBusy = false,
    this.useCutout = true,
    this.cutoutUnavailable = false,
  });

  PlayerMatchArtState copyWith({
    PlayerMatchArtData? data,
    PlayerMatchArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
    ArtPhotoFraming? framing,
    String? Function()? localPhoto,
    String? Function()? cutout,
    bool? cutoutBusy,
    bool? useCutout,
    bool? cutoutUnavailable,
  }) =>
      PlayerMatchArtState(
        data: data ?? this.data,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
        framing: framing ?? this.framing,
        localPhoto: localPhoto != null ? localPhoto() : this.localPhoto,
        cutout: cutout != null ? cutout() : this.cutout,
        cutoutBusy: cutoutBusy ?? this.cutoutBusy,
        useCutout: useCutout ?? this.useCutout,
        cutoutUnavailable: cutoutUnavailable ?? this.cutoutUnavailable,
      );

  @override
  List<Object?> get props => [
        data,
        template,
        palette,
        format,
        showQr,
        busy,
        framing,
        localPhoto,
        cutout,
        cutoutBusy,
        useCutout,
        cutoutUnavailable
      ];
}

/// Arte do atleta na partida: prepara a partida (a mesma leitura em cache da
/// divulgação) e guarda as escolhas de modelo, cores, formato e QR.
class PlayerMatchArtCubit extends Cubit<PlayerMatchArtState> with ArtCutoutLogic {
  final PrepareResultArtUseCase _prepare;

  @override
  final PlayerCutoutUseCase? cutouts;

  PlayerMatchArtCubit(this._prepare, {this.cutouts}) : super(const PlayerMatchArtState());

  /// [canSaveCutout] = quem abre pode gravar o atleta ([canSavePlayerCutout]):
  /// o recorte novo vai para todos.
  Future<void> load({
    required MatchDTO match,
    required String season,
    required PlayerDTO player,
    required MatchSide side,
    bool canSaveCutout = false,
  }) async {
    final prepared = await _prepare(match: match, season: season);
    if (isClosed) return;
    emit(state.copyWith(
      data: PlayerMatchArtData.of(
        player: player,
        match: prepared,
        side: side,
        championshipId: match.championshipId,
        season: season,
      ),
    ));
    await startCutout(PlayerCutoutRequest.of(player, season: season, canSave: canSaveCutout));
  }

  void selectTemplate(PlayerMatchArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
  void moveFraming(double dx, double dy) => emit(state.copyWith(framing: state.framing.moved(dx, dy)));
  void zoomFraming(double factor) => emit(state.copyWith(framing: state.framing.zoomed(factor)));
  void resetFraming() => emit(state.copyWith(framing: ArtPhotoFraming.centered));

  void toggleCutout(bool value) => emit(state.copyWith(useCutout: value));

  /// Usa a foto do aparelho só nesta arte (o enquadramento recomeça) e o
  /// recorte dela (um PNG sem fundo já é o recorte).
  void useLocalPhoto(String path) {
    emit(state.copyWith(localPhoto: () => path, framing: ArtPhotoFraming.centered));
    cutoutLocalPhoto(path);
  }

  /// Volta à foto do atleta (e ao recorte dela).
  void clearLocalPhoto() {
    emit(state.copyWith(localPhoto: () => null, framing: ArtPhotoFraming.centered));
    restoreAthleteCutout();
  }

  @override
  void emitCutout({required bool busy, String? Function()? cutout, bool? unavailable}) {
    if (isClosed) return;
    emit(state.copyWith(cutoutBusy: busy, cutout: cutout, cutoutUnavailable: unavailable));
  }
}
