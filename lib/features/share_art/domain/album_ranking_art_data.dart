import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/share_links.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';

/// Modelos da arte do ranking de colecionadores ([mine] só com a conta no ranking).
enum AlbumRankingArtTemplate { podium, table, leader, mine }

/// Uma linha da arte: um colecionador.
class AlbumRankingArtRow extends Equatable {
  final int position;
  final String name;
  final String photoUrl;

  /// Figurinhas diferentes coladas e, entre elas, as raras.
  final int collected;
  final int rares;
  final bool complete;

  /// A conta logada (destaque "VOCÊ").
  final bool mine;

  /// 0..1: coladas em relação ao total do álbum (a barra da linha).
  final double fraction;

  const AlbumRankingArtRow({
    required this.position,
    required this.name,
    this.photoUrl = '',
    this.collected = 0,
    this.rares = 0,
    this.complete = false,
    this.mine = false,
    this.fraction = 0,
  });

  @override
  List<Object?> get props => [position, name, photoUrl, collected, rares, complete, mine, fraction];
}

/// A posição da conta (modelo "Minha posição").
class AlbumRankingArtMine extends Equatable {
  final int position;
  final int collected;
  final bool complete;
  final String name;
  final String photoUrl;

  /// Quem a conta persegue (vazio = lidera) e quantas figurinhas faltam.
  final String chaseName;
  final int chaseGap;

  const AlbumRankingArtMine({
    required this.position,
    required this.collected,
    this.complete = false,
    this.name = '',
    this.photoUrl = '',
    this.chaseName = '',
    this.chaseGap = 0,
  });

  bool get leads => chaseName.isEmpty;

  @override
  List<Object?> get props => [position, collected, complete, name, photoUrl, chaseName, chaseGap];
}

/// Dados da arte do ranking de colecionadores do álbum, montados do que a aba
/// "Ranking" já carregou (sem leitura nova). O link abre o álbum no app.
class AlbumRankingArtData extends Equatable {
  /// Linhas que a arte mostra no máximo.
  static const int maxRows = 10;

  /// Tamanho do top lido (`AlbumDataSource`): a lista cheia = "50+".
  static const int rankingLimit = 50;

  final String eventTitle;

  /// Figurinhas do álbum.
  final int total;
  final List<AlbumRankingArtRow> rows;

  /// Colecionadores no top carregado (o limite = "50+").
  final int collectors;
  final AlbumRankingArtMine? mine;
  final String link;

  const AlbumRankingArtData({
    this.eventTitle = '',
    this.total = 0,
    this.rows = const [],
    this.collectors = 0,
    this.mine,
    this.link = albumLink,
  });

  /// Do [view] da aba (o top já ordenado pelas functions: mais coladas e, no
  /// empate, quem chegou primeiro) e do [total] de figurinhas do álbum.
  factory AlbumRankingArtData.of({
    required AlbumRankingView view,
    required int total,
    String eventTitle = '',
    String userId = '',
  }) {
    final top = view.top;
    double fraction(int collected) => total <= 0 ? 0 : (collected / total).clamp(0.0, 1.0);
    final count = top.length < maxRows ? top.length : maxRows;
    final rows = [
      for (var i = 0; i < count; i++)
        AlbumRankingArtRow(
          position: i + 1,
          name: top[i].name,
          photoUrl: top[i].imageUrl,
          collected: top[i].collected,
          rares: top[i].rares,
          complete: top[i].complete,
          mine: userId.isNotEmpty && top[i].userId == userId,
          fraction: fraction(top[i].collected),
        ),
    ];
    AlbumRankingArtMine? mine;
    final me = view.me;
    final myIndex = userId.isEmpty ? -1 : top.indexWhere((e) => e.userId == userId);
    final myPosition = myIndex >= 0 ? myIndex + 1 : view.myPosition;
    final own = myIndex >= 0 ? top[myIndex] : me;
    if (own != null && myPosition != null) {
      // Persegue o mais perto com mais coladas (no empate, quem chegou antes
      // está na frente: falta 1 para passar).
      AlbumRankingEntryDTO? target;
      if (myPosition > 1) {
        final above = myIndex >= 0 ? myIndex - 1 : top.length - 1;
        if (above >= 0 && above < top.length) target = top[above];
      }
      mine = AlbumRankingArtMine(
        position: myPosition,
        collected: own.collected,
        complete: own.complete,
        name: own.name,
        photoUrl: own.imageUrl,
        chaseName: target?.name ?? '',
        chaseGap: target == null ? 0 : (target.collected - own.collected + 1).clamp(1, total > 0 ? total : 1),
      );
    }
    return AlbumRankingArtData(
      eventTitle: eventTitle,
      total: total,
      rows: rows,
      collectors: top.length,
      mine: mine,
    );
  }

  bool get isEmpty => rows.isEmpty;

  /// O top carregado bateu no limite da consulta (há mais colecionadores).
  bool get collectorsCapped => collectors >= rankingLimit;

  /// Modelos que fazem sentido com estes dados, na ordem das fichas.
  List<AlbumRankingArtTemplate> get availableTemplates => [
        if (rows.length >= 3) AlbumRankingArtTemplate.podium,
        AlbumRankingArtTemplate.table,
        AlbumRankingArtTemplate.leader,
        if (mine != null) AlbumRankingArtTemplate.mine,
      ];

  AlbumRankingArtTemplate get defaultTemplate =>
      rows.length >= 3 ? AlbumRankingArtTemplate.podium : AlbumRankingArtTemplate.table;

  /// "77%" das figurinhas do álbum.
  String percentText(int collected) => total <= 0 ? '0%' : '${((collected / total).clamp(0.0, 1.0) * 100).floor()}%';

  @override
  List<Object?> get props => [eventTitle, total, rows, collectors, mine, link];
}
