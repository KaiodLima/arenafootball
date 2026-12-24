/// Link do vídeo do YouTube da transmissão de uma partida (`transmissao`).
abstract final class YoutubeLink {
  static final _id = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Id do vídeo (11 caracteres) do link: `youtube.com/watch?v=`,
  /// `youtu.be/<id>`, `/live/<id>`, `/embed/<id>`, `/shorts/<id>` (com ou sem
  /// `www.`/`m.`) ou o id puro. Link de canal (`/@canal/live`), de outro site
  /// ou inválido = nulo.
  static String? videoIdOf(String? link) {
    final text = link?.trim() ?? '';
    if (text.isEmpty) return null;
    if (_id.hasMatch(text)) return text;
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null) return null;
    var host = uri.host.toLowerCase();
    for (final prefix in ['www.', 'm.', 'music.']) {
      if (host.startsWith(prefix)) host = host.substring(prefix.length);
    }
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    String? id;
    if (host == 'youtu.be') {
      id = segments.isEmpty ? null : segments.first;
    } else if (host == 'youtube.com' || host == 'youtube-nocookie.com') {
      if (segments.length == 1 && segments.first == 'watch') {
        id = uri.queryParameters['v'];
      } else if (segments.length >= 2 && const ['live', 'embed', 'shorts', 'v'].contains(segments.first)) {
        id = segments[1];
      }
    }
    return id != null && _id.hasMatch(id) ? id : null;
  }

  /// Link gravado na partida: `https://www.youtube.com/watch?v=<id>`; vazio
  /// fica vazio (sem transmissão) e inválido = nulo.
  static String? normalize(String? link) {
    if ((link?.trim() ?? '').isEmpty) return '';
    final id = videoIdOf(link);
    return id == null ? null : 'https://www.youtube.com/watch?v=$id';
  }
}

/// Quando o "Acompanhar ao vivo" aparece.
abstract final class MatchStream {
  /// Com link válido, no dia da partida antes do jogo ([upcomingToday]), ao
  /// vivo (intervalo inclusive) ou aguardando o início; encerrada, sem data
  /// ou em outro dia, não.
  static bool visible({
    required String streamUrl,
    required bool live,
    required bool waiting,
    required bool upcomingToday,
  }) =>
      YoutubeLink.videoIdOf(streamUrl) != null && (live || waiting || upcomingToday);
}
