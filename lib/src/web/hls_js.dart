import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// The part of hls.js the player uses. The app adds the script to its `index.html`.
@JS('Hls')
extension type HlsJs._(JSObject _) implements JSObject {
  external new([JSObject config]);

  external static bool isSupported();

  external void loadSource(String url);
  external void attachMedia(web.HTMLMediaElement media);
  external void destroy();
  external void startLoad();
  external void recoverMediaError();
  external void on(String event, JSFunction callback);

  external JSArray<HlsLevel>? get levels;
  external int get nextLevel;
  external set nextLevel(int value);
  external JSArray<HlsAudioTrack>? get audioTracks;
  external int get audioTrack;
  external set audioTrack(int value);
  external JSAny? get playingDate;

  /// Whether the app loaded hls.js and the browser can run it.
  static bool get isAvailable => globalContext.has('Hls') && isSupported();
}

extension type HlsLevel._(JSObject _) implements JSObject {
  external int? get width;
  external int? get height;
  external int? get bitrate;
}

extension type HlsAudioTrack._(JSObject _) implements JSObject {
  external String? get name;
}

extension type HlsErrorData._(JSObject _) implements JSObject {
  external bool get fatal;
  external String get type;
  external String get details;
}
