import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/art_format.dart';
import 'package:arena_soccer/features/share_art/domain/art_palette.dart';
import 'package:arena_soccer/features/share_art/domain/usecases/prepare_result_art_usecase.dart';
import 'package:arena_soccer/features/share_art/domain/vote_call_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/templates/vote_call/vote_call_art.dart';

/// Escolhas da arte "Vote no craque": modelo, paleta, formato e QR.
class VoteCallArtState extends Equatable {
  /// Nulo enquanto prepara a partida (escudos e cores pelo cache).
  final VoteCallArtData? data;
  final VoteCallArtTemplate template;
  final ArtPalette palette;
  final ArtFormat format;
  final bool showQr;
  final bool busy;

  const VoteCallArtState({
    this.data,
    this.template = VoteCallArtTemplate.callout,
    this.palette = ArtPalette.teams,
    this.format = ArtFormat.feed,
    this.showQr = true,
    this.busy = false,
  });

  VoteCallArtState copyWith({
    VoteCallArtData? data,
    VoteCallArtTemplate? template,
    ArtPalette? palette,
    ArtFormat? format,
    bool? showQr,
    bool? busy,
  }) =>
      VoteCallArtState(
        data: data ?? this.data,
        template: template ?? this.template,
        palette: palette ?? this.palette,
        format: format ?? this.format,
        showQr: showQr ?? this.showQr,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [data, template, palette, format, showQr, busy];
}

/// Arte para divulgar a votação do craque: prepara a partida pela mesma
/// leitura em cache das outras artes e monta a vitrine com os participantes
/// que a tela de votação já carregou.
class VoteCallArtCubit extends Cubit<VoteCallArtState> {
  final PrepareResultArtUseCase _prepare;

  VoteCallArtCubit(this._prepare) : super(const VoteCallArtState());

  Future<void> load({
    required MatchDTO match,
    required String season,
    List<PlayerDTO> homePlayers = const [],
    List<PlayerDTO> awayPlayers = const [],
  }) async {
    final prepared = await _prepare(match: match, season: season);
    if (isClosed) return;
    emit(state.copyWith(
      data: VoteCallArtData.of(
        prepared,
        homePlayers: homePlayers,
        awayPlayers: awayPlayers,
        goals: match.goals,
        link: voteLink(season, match.id),
      ),
    ));
  }

  void selectTemplate(VoteCallArtTemplate template) => emit(state.copyWith(template: template));
  void selectPalette(ArtPalette palette) => emit(state.copyWith(palette: palette));
  void selectFormat(ArtFormat format) => emit(state.copyWith(format: format));
  void toggleQr(bool value) => emit(state.copyWith(showQr: value));
  void setBusy(bool value) => emit(state.copyWith(busy: value));
}
