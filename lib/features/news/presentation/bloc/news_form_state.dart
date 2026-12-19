import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/utils/web_link.dart';
import 'package:arena_soccer/core/utils/whatsapp.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';

/// Erro de validação do título, traduzido na página via l10n.
enum NewsTitleError { required, tooShort }

/// Destaque que pode receber a notícia: o id (gravado em `idDestaque`) e o
/// título (gravado na `tag`, como sempre).
class NewsHighlightOption extends Equatable {
  final String id;
  final String title;

  const NewsHighlightOption({required this.id, required this.title});

  /// Título para a ficha (sem espaços nas pontas).
  String get label => title.trim();

  @override
  List<Object?> get props => [id, title];
}

/// Dados do formulário de notícia/anúncio. Sobrevive às transições
/// Editing → Submitting → Error/Success.
class NewsFormData extends Equatable {
  /// Notícia sendo editada; nulo na criação.
  final NewsDTO? original;
  final String title;
  final String description;

  /// Na notícia comum, o título do destaque a que ela pertence (o destaque
  /// lista as notícias com essa tag); vazio = nenhum. Fixa em anúncio/gol.
  final String tag;
  final String link;
  final bool isVisible;
  final List<String> regions;
  final String? selectedRegion;

  /// Destaques que podem receber a notícia: todos os visíveis (admin) ou só
  /// os do parceiro, ocultos e vencidos inclusive.
  final List<NewsHighlightOption> highlights;

  /// Id do destaque escolhido (`idDestaque`); vazio = nenhum ou notícia antiga
  /// ainda sem o id.
  final String highlightId;

  /// Parceiro: só os próprios destaques valem; a tag de um destaque que não
  /// está em [highlights] trava o salvar ([highlightNotYours]).
  final bool ownHighlightsOnly;

  /// A lista de destaques já chegou (antes disso, nada de "sem destaques").
  final bool highlightsLoaded;

  /// Capa nova escolhida (substitui a atual).
  final File? cover;

  /// A capa atual foi removida (e nenhuma nova escolhida).
  final bool coverRemoved;

  /// Fotos novas do álbum (enviadas ao salvar).
  final List<File> album;

  /// Fotos do álbum já salvas que continuam (edição).
  final List<String> keptImages;

  /// uid de quem publica (gravado em `idAutor` nas notícias novas).
  final String authorId;

  /// Parceiro: a região é a dele (sem escolha).
  final bool regionLocked;

  /// Notícia comum e publicidade: chave do botão "Entrar em contato" (WhatsApp).
  final bool contactEnabled;

  /// Número do WhatsApp do botão (como digitado).
  final String whatsapp;

  /// Número sugerido ao ligar a chave numa notícia/publicidade nova (o
  /// contato do pedido de parceria); vazio = nenhum.
  final String suggestedWhatsapp;

  const NewsFormData({
    this.original,
    this.title = '',
    this.description = '',
    this.tag = '',
    this.link = '',
    this.isVisible = false,
    this.regions = const [],
    this.selectedRegion,
    this.highlights = const [],
    this.highlightId = '',
    this.ownHighlightsOnly = false,
    this.highlightsLoaded = false,
    this.cover,
    this.coverRemoved = false,
    this.album = const [],
    this.keptImages = const [],
    this.authorId = '',
    this.regionLocked = false,
    this.contactEnabled = false,
    this.whatsapp = '',
    this.suggestedWhatsapp = '',
  });

  bool get isEditing => original != null;

  /// Anúncio: o título é opcional.
  bool get isAd => tag == NewsDTO.adTag;

  /// O destaque da [tag] entre os [highlights] (pelo id, senão pelo título).
  NewsHighlightOption? get selectedHighlight {
    if (tag.isEmpty || isAd) return null;
    for (final option in highlights) {
      if (highlightId.isNotEmpty && option.id == highlightId && option.title == tag) return option;
    }
    for (final option in highlights) {
      if (option.title == tag) return option;
    }
    return null;
  }

  /// Parceiro com a notícia presa a um destaque que não é dele (notícia antiga
  /// ou aberta a partir do destaque de outro): só salva trocando ou tirando.
  bool get highlightNotYours => ownHighlightsOnly && !isAd && tag.isNotEmpty && selectedHighlight == null;

  /// URL da capa atual que continua valendo (edição sem troca/remoção).
  String get currentCoverUrl => cover == null && !coverRemoved ? (original?.imageUrl ?? '') : '';

  bool get hasCover => cover != null || currentCoverUrl.isNotEmpty;

  int get albumCount => keptImages.length + album.length;

  NewsTitleError? get titleError {
    if (isAd) return null;
    if (title.trim().isEmpty) return NewsTitleError.required;
    if (title.trim().length < 3) return NewsTitleError.tooShort;
    return null;
  }

  /// Link como será gravado: sem esquema, ganha "https://".
  String get normalizedLink => normalizeWebLink(link);

  /// Link preenchido que não é um endereço web (ex.: "abc").
  bool get linkInvalid => !isValidWebLink(link);

  /// Botão ligado com um número que não é de WhatsApp.
  bool get whatsappInvalid => contactEnabled && !validWhatsapp(whatsapp);

  /// Número como será gravado: só os dígitos; sem o botão, vazio.
  String get normalizedWhatsapp => contactEnabled ? phoneDigits(whatsapp) : '';

  /// Como no app antigo, título curto mostra aviso mas não bloqueia. O
  /// anúncio precisa do banner e de um link válido (se houver). Com o botão
  /// "Entrar em contato" ligado, o número precisa ser de WhatsApp.
  bool get canSubmit =>
      titleError != NewsTitleError.required &&
      selectedRegion != null &&
      !highlightNotYours &&
      !whatsappInvalid &&
      (!isAd || (hasCover && !linkInvalid));

  /// Há algo que se perderia ao sair (para o aviso de descartar).
  bool get isDirty {
    final base = original;
    if (cover != null || coverRemoved || album.isNotEmpty) return true;
    if (base == null) {
      return title.trim().isNotEmpty ||
          description.trim().isNotEmpty ||
          link.trim().isNotEmpty ||
          (contactEnabled && whatsapp.trim().isNotEmpty);
    }
    return title != base.title ||
        description != base.description ||
        tag != base.tag ||
        link != base.link ||
        isVisible != base.isVisible ||
        normalizedWhatsapp != base.whatsapp ||
        (selectedRegion != null && base.region.isNotEmpty && selectedRegion != base.region) ||
        keptImages.length != base.images.length;
  }

  /// Notícia pronta para gravar (sem as imagens novas, que o UseCase envia).
  NewsDTO toNews() {
    final base = original ?? const NewsDTO();
    return base.copyWith(
      title: title.trim(),
      description: description,
      tag: tag,
      // Sem vínculo (ou anúncio), sem `idDestaque`.
      highlightId: tag.isEmpty || isAd ? '' : (selectedHighlight?.id ?? highlightId),
      link: normalizedLink,
      isVisible: isVisible,
      region: selectedRegion,
      imageUrl: currentCoverUrl,
      images: keptImages,
      // Edição mantém o autor original (o admin editando o do parceiro).
      authorId: base.authorId.isNotEmpty ? base.authorId : authorId,
      whatsapp: normalizedWhatsapp,
    );
  }

  NewsFormData copyWith({
    String? title,
    String? description,
    String? tag,
    String? link,
    bool? isVisible,
    List<String>? regions,
    String? selectedRegion,
    List<NewsHighlightOption>? highlights,
    String? highlightId,
    bool? highlightsLoaded,
    File? cover,
    bool clearCover = false,
    bool? coverRemoved,
    List<File>? album,
    List<String>? keptImages,
    bool? contactEnabled,
    String? whatsapp,
  }) {
    return NewsFormData(
      original: original,
      title: title ?? this.title,
      description: description ?? this.description,
      tag: tag ?? this.tag,
      link: link ?? this.link,
      isVisible: isVisible ?? this.isVisible,
      regions: regions ?? this.regions,
      selectedRegion: selectedRegion ?? this.selectedRegion,
      highlights: highlights ?? this.highlights,
      highlightId: highlightId ?? this.highlightId,
      ownHighlightsOnly: ownHighlightsOnly,
      highlightsLoaded: highlightsLoaded ?? this.highlightsLoaded,
      cover: clearCover ? null : (cover ?? this.cover),
      coverRemoved: coverRemoved ?? this.coverRemoved,
      album: album ?? this.album,
      keptImages: keptImages ?? this.keptImages,
      authorId: authorId,
      regionLocked: regionLocked,
      contactEnabled: contactEnabled ?? this.contactEnabled,
      whatsapp: whatsapp ?? this.whatsapp,
      suggestedWhatsapp: suggestedWhatsapp,
    );
  }

  @override
  List<Object?> get props => [
        original,
        title,
        description,
        tag,
        link,
        isVisible,
        regions,
        selectedRegion,
        highlights,
        highlightId,
        ownHighlightsOnly,
        highlightsLoaded,
        cover?.path,
        coverRemoved,
        album,
        keptImages,
        authorId,
        regionLocked,
        contactEnabled,
        whatsapp,
        suggestedWhatsapp,
      ];
}

class NewsFormState extends Equatable {
  final NewsFormData form;

  const NewsFormState({this.form = const NewsFormData()});

  @override
  List<Object?> get props => [form];
}

class EditingNewsFormState extends NewsFormState {
  const EditingNewsFormState({super.form});
}

class SubmittingNewsFormState extends NewsFormState {
  const SubmittingNewsFormState({required super.form});
}

class SuccessNewsFormState extends NewsFormState {
  /// Foi para o admin aprovar (notícia do parceiro além do limite do dia).
  final bool pendingApproval;

  const SuccessNewsFormState({required super.form, this.pendingApproval = false});

  @override
  List<Object?> get props => [form, pendingApproval];
}

/// Parceiro sem vaga de notícia hoje: a página pergunta se manda para o admin.
class NewsLimitNewsFormState extends NewsFormState {
  final int limit;

  const NewsLimitNewsFormState({required super.form, required this.limit});

  @override
  List<Object?> get props => [form, limit];
}

class ErrorNewsFormState extends NewsFormState {
  final String errorMessage;

  /// Parceiro sem vaga livre de publicidade hoje.
  final bool limitReached;

  const ErrorNewsFormState({required super.form, required this.errorMessage, this.limitReached = false});

  @override
  List<Object?> get props => [form, errorMessage, limitReached];
}
