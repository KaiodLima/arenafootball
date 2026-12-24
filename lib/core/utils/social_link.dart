/// Rede social do link do vídeo: o ícone e o nome no botão "Ver no …".
enum SocialNetwork { instagram, youtube, tiktok, facebook, x, other }

abstract final class SocialLink {
  /// A rede pelo endereço; link vazio ou inválido = nulo.
  static SocialNetwork? of(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    final host = uri.host.toLowerCase();
    bool on(List<String> domains) => domains.any((d) => host == d || host.endsWith('.$d'));
    if (on(['instagram.com', 'instagr.am'])) return SocialNetwork.instagram;
    if (on(['youtube.com', 'youtu.be'])) return SocialNetwork.youtube;
    if (on(['tiktok.com'])) return SocialNetwork.tiktok;
    if (on(['facebook.com', 'fb.watch', 'fb.com'])) return SocialNetwork.facebook;
    if (on(['x.com', 'twitter.com'])) return SocialNetwork.x;
    return SocialNetwork.other;
  }

  /// Link aceito no formulário: http(s) com host.
  static bool isValid(String link) {
    final uri = Uri.tryParse(link.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.contains('.');
  }
}
