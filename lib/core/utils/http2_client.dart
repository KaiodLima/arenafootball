import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http2/http2.dart';

/// `http.Client` que fala **HTTP/2** (pacote `http2`, Dart puro).
///
/// O cliente padrão do Dart só fala HTTP/1.1, e sites atrás do Cloudflare
/// (ex.: soccerstats.com) respondem 403 a ele mesmo com os cabeçalhos de
/// navegador. Uma conexão por pedido, segue até [maxRedirects] redirecionamentos
/// e descompacta gzip. Só GET/HEAD sem corpo (o que o scraping usa).
class Http2Client extends http.BaseClient {
  Http2Client({this.timeout = const Duration(seconds: 20), this.maxRedirects = 3});

  final Duration timeout;
  final int maxRedirects;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    var uri = request.url;
    for (var hop = 0; hop <= maxRedirects; hop++) {
      final response = await _once(request, uri).timeout(timeout);
      final location = response.headers['location'];
      final redirect = response.statusCode >= 300 && response.statusCode < 400 && location != null;
      if (!redirect || !request.followRedirects) return response;
      uri = uri.resolve(location);
    }
    throw http.ClientException('Muitos redirecionamentos', request.url);
  }

  Future<http.StreamedResponse> _once(http.BaseRequest request, Uri uri) async {
    final socket = await SecureSocket.connect(uri.host, uri.hasPort ? uri.port : 443, supportedProtocols: const ['h2']);
    final transport = ClientTransportConnection.viaSocket(socket);
    try {
      final path = uri.hasQuery ? '${uri.path}?${uri.query}' : (uri.path.isEmpty ? '/' : uri.path);
      final stream = transport.makeRequest([
        Header.ascii(':method', request.method),
        Header.ascii(':path', path),
        Header.ascii(':scheme', 'https'),
        Header.ascii(':authority', uri.host),
        ...requestHeaders(request.headers).entries.map((e) => Header.ascii(e.key, e.value)),
      ], endStream: true);

      final headers = <String, String>{};
      var status = 0;
      final body = BytesBuilder(copy: false);
      await for (final message in stream.incomingMessages) {
        if (message is HeadersStreamMessage) {
          for (final header in message.headers) {
            final name = utf8.decode(header.name).toLowerCase();
            final value = utf8.decode(header.value, allowMalformed: true);
            if (name == ':status') {
              status = int.tryParse(value) ?? 0;
            } else {
              headers[name] = value;
            }
          }
        } else if (message is DataStreamMessage) {
          body.add(message.bytes);
        }
      }

      var bytes = body.takeBytes();
      if (headers.remove('content-encoding') == 'gzip') bytes = Uint8List.fromList(gzip.decode(bytes));
      headers.remove('content-length');
      return http.StreamedResponse(
        Stream.value(bytes),
        status,
        contentLength: bytes.length,
        request: request,
        headers: headers,
      );
    } finally {
      unawaited(transport.finish().catchError((_) {}));
    }
  }

  /// Cabeçalhos do pedido em minúsculas (exigência do HTTP/2), sem os que o
  /// HTTP/2 proíbe, e pedindo gzip (a página do dia tem ~1 MB sem compressão).
  static Map<String, String> requestHeaders(Map<String, String> headers) {
    const forbidden = {'host', 'connection', 'keep-alive', 'transfer-encoding', 'upgrade', 'proxy-connection'};
    final result = <String, String>{'accept-encoding': 'gzip'};
    headers.forEach((key, value) {
      final name = key.toLowerCase();
      if (!forbidden.contains(name)) result[name] = value;
    });
    return result;
  }
}
