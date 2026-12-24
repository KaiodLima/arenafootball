import 'package:arena_soccer/core/utils/social_link.dart';
import 'package:arena_soccer/features/athlete_showcase/data/dtos/showcase_dto.dart';

/// Limites da vitrine (iguais aos do `firestore.rules`, `vitrines_atleta`).
abstract final class ShowcaseLimits {
  static const int bio = 300;
  static const int city = 60;
  static const int minHeight = 120;
  static const int maxHeight = 230;
  static const int link = 200;
  static const int photos = 12;
  static const int caption = 80;
  static const int videos = 10;
  static const int videoTitle = 80;
  static const int titles = 20;
  static const int titleName = 60;
  static const int competition = 60;
  static const int minYear = 1950;
  static const int maxYear = 2100;
}

/// O que impede salvar a vitrine.
enum ShowcaseIssue { bioTooLong, cityTooLong, heightInvalid, linkInvalid, tooManyPhotos, tooManyVideos, tooManyTitles }

/// O que impede adicionar um vídeo.
enum ShowcaseVideoIssue { linkInvalid, titleTooLong, full }

/// O que impede salvar um título declarado.
enum DeclaredTitleIssue { titleMissing, titleTooLong, competitionTooLong, yearInvalid }

/// Validação pura da vitrine (a tela e o cubit usam; as regras conferem de novo).
abstract final class ShowcaseValidation {
  /// Link de rede/vídeo aceito: vazio (sem) ou http(s) válido até o limite.
  static bool linkOk(String link) {
    final value = link.trim();
    return value.isEmpty || (value.length <= ShowcaseLimits.link && SocialLink.isValid(value));
  }

  static bool heightOk(int height) =>
      height == 0 || (height >= ShowcaseLimits.minHeight && height <= ShowcaseLimits.maxHeight);

  static List<ShowcaseIssue> issuesOf(ShowcaseDTO showcase) => [
        if (showcase.bio.trim().length > ShowcaseLimits.bio) ShowcaseIssue.bioTooLong,
        if (showcase.city.trim().length > ShowcaseLimits.city) ShowcaseIssue.cityTooLong,
        if (!heightOk(showcase.height)) ShowcaseIssue.heightInvalid,
        if (showcase.links.values.any((link) => !linkOk(link))) ShowcaseIssue.linkInvalid,
        if (showcase.photos.length > ShowcaseLimits.photos) ShowcaseIssue.tooManyPhotos,
        if (showcase.videos.length > ShowcaseLimits.videos) ShowcaseIssue.tooManyVideos,
        if (showcase.titles.length > ShowcaseLimits.titles) ShowcaseIssue.tooManyTitles,
      ];

  /// Vídeo novo: link obrigatório e válido, título opcional curto, com vaga.
  static ShowcaseVideoIssue? videoIssue(ShowcaseDTO showcase, {required String url, required String title}) {
    if (showcase.videos.length >= ShowcaseLimits.videos) return ShowcaseVideoIssue.full;
    final link = url.trim();
    if (link.isEmpty || !linkOk(link)) return ShowcaseVideoIssue.linkInvalid;
    if (title.trim().length > ShowcaseLimits.videoTitle) return ShowcaseVideoIssue.titleTooLong;
    return null;
  }

  static DeclaredTitleIssue? titleIssue(DeclaredTitle title) {
    final name = title.title.trim();
    if (name.isEmpty) return DeclaredTitleIssue.titleMissing;
    if (name.length > ShowcaseLimits.titleName) return DeclaredTitleIssue.titleTooLong;
    if (title.competition.trim().length > ShowcaseLimits.competition) return DeclaredTitleIssue.competitionTooLong;
    if (title.year != 0 && (title.year < ShowcaseLimits.minYear || title.year > ShowcaseLimits.maxYear)) {
      return DeclaredTitleIssue.yearInvalid;
    }
    return null;
  }

  /// Vagas que sobram na galeria.
  static int photoSlotsLeft(ShowcaseDTO showcase) =>
      (ShowcaseLimits.photos - showcase.photos.length).clamp(0, ShowcaseLimits.photos);
}
