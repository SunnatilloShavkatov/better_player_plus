import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

bool get isAndroid => false;

bool get isIOS => false;

/// Web replacement of the `dart:io` `File`: [path] is a URL the browser can open.
class File {
  const new(this.path);

  final String path;

  bool existsSync() => path.isNotEmpty;

  Future<String> readAsString() => fetchString(path);

  /// Frees the memory held by a `blob:` URL.
  Future<void> delete() async {
    if (path.startsWith('blob:')) {
      web.URL.revokeObjectURL(path);
    }
  }
}

/// Downloads [url] as text. Throws an [Exception] when the request fails or the answer is not 200.
Future<String> fetchString(String url, {Map<String, String?>? headers}) async {
  final web.Headers requestHeaders = web.Headers();
  try {
    headers?.forEach((name, value) {
      if (value != null) {
        requestHeaders.append(name, value);
      }
    });
    final web.Response response = await web.window.fetch(url.toJS, web.RequestInit(headers: requestHeaders)).toDart;
    if (response.status != 200) {
      throw Exception('HTTP ${response.status}');
    }
    return (await response.text().toDart).toDart;
  } on Exception {
    rethrow;
  } catch (error) {
    // JS errors (CORS, no network) are not Dart exceptions; callers only handle [Exception].
    throw Exception('Request failed: $error');
  }
}

/// The URI a player opens for the file at [path].
String fileUri(String path) => path;

/// Stores [bytes] in a `blob:` URL.
Future<File> createTempMediaFile(List<int> bytes, {String? extension}) async {
  final JSArray<web.BlobPart> parts = <web.BlobPart>[Uint8List.fromList(bytes).toJS].toJS;
  return File(web.URL.createObjectURL(web.Blob(parts)));
}
