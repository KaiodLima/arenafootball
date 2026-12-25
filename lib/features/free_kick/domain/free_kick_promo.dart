import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';

/// Problema do rascunho do card do Desafio de Falta.
enum FreeKickPromoError { title, text }

/// Rascunho do card do admin que divulga o Desafio de Falta no feed: título e
/// frase (já preenchidos com os padrões da tela, editáveis).
class FreeKickPromoDraft {
  static const int titleMax = 60;
  static const int textMax = 140;

  final String title;
  final String text;

  const FreeKickPromoDraft({required this.title, required this.text});

  /// Rascunho a partir do card publicado (editar).
  factory FreeKickPromoDraft.of(NewsDTO news) => FreeKickPromoDraft(title: news.title, text: news.description);

  FreeKickPromoDraft copyWith({String? title, String? text}) =>
      FreeKickPromoDraft(title: title ?? this.title, text: text ?? this.text);

  /// Primeiro problema (nulo = pode publicar).
  FreeKickPromoError? validate() {
    final t = title.trim();
    if (t.isEmpty || t.length > titleMax) return FreeKickPromoError.title;
    if (text.trim().length > textMax) return FreeKickPromoError.text;
    return null;
  }

  /// Card (`tag: "desafio_falta"`) na região [region] e em todas as
  /// [regionIds] (o feed de cada região acha pelo `idsRegioes`); [base] = o
  /// card em edição (id e data ficam).
  NewsDTO toNews({NewsDTO? base, required String region, required List<String> regionIds}) {
    return (base ?? const NewsDTO()).copyWith(
      title: title.trim(),
      description: text.trim(),
      region: region,
      regionIds: [
        ...{...regionIds}
      ],
      tag: NewsDTO.freeKickTag,
      isVisible: true,
    );
  }

  @override
  bool operator ==(Object other) => other is FreeKickPromoDraft && other.title == title && other.text == text;

  @override
  int get hashCode => Object.hash(title, text);
}
