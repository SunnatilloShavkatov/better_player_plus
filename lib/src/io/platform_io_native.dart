import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

export 'dart:io' show File;

bool get isAndroid => Platform.isAndroid;

bool get isIOS => Platform.isIOS;

final HttpClient _httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 5);

/// Downloads [url] as text. Throws an [HttpException] when the answer is not 200.
Future<String> fetchString(String url, {Map<String, String?>? headers}) async {
  final HttpClientRequest request = await _httpClient.getUrl(Uri.parse(url));
  headers?.forEach((name, value) {
    if (value != null) {
      request.headers.add(name, value);
    }
  });
  final HttpClientResponse response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    await response.drain<void>();
    throw HttpException('HTTP ${response.statusCode}');
  }
  return response.transform(const Utf8Decoder()).join();
}

/// The URI a player opens for the file at [path].
String fileUri(String path) => 'file://$path';

/// Stores [bytes] in a temporary file.
Future<File> createTempMediaFile(List<int> bytes, {String? extension}) async {
  final String dir = (await getTemporaryDirectory()).path;
  final File temp = File('$dir/better_player_${DateTime.now().millisecondsSinceEpoch}.$extension');
  await temp.writeAsBytes(bytes);
  return temp;
}
