import 'dart:io';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:better_player_plus/src/io/platform_io.dart' show fetchString;
import 'package:better_player_plus/src/subtitles/better_player_subtitles_factory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late String url;
  String? receivedHeader;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    url = 'http://127.0.0.1:${server.port}';
    server.listen((HttpRequest request) async {
      receivedHeader = request.headers.value('x-test');
      request.response.statusCode = request.uri.path == '/ok' ? HttpStatus.ok : HttpStatus.notFound;
      request.response.write(request.uri.path == '/ok' ? 'WEBVTT\n\n00:01.000 --> 00:02.000\nHi' : 'missing');
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('fetchString returns the body and sends the headers', () async {
    expect(
      await fetchString('$url/ok', headers: <String, String?>{'x-test': 'value', 'x-null': null}),
      startsWith('WEBVTT'),
    );
    expect(receivedHeader, 'value');
  });

  test('fetchString throws when the status is not 200', () async {
    await expectLater(fetchString('$url/missing'), throwsA(isA<HttpException>()));
  });

  test('a subtitle segment that fails does not drop the others', () async {
    final List<Object> subtitles = await BetterPlayerSubtitlesFactory.parseSubtitles(
      BetterPlayerSubtitlesSource(
        type: BetterPlayerSubtitlesSourceType.network,
        urls: <String>['$url/ok', '$url/missing', '$url/ok'],
      ),
    );
    expect(subtitles, hasLength(2));
  });
}
