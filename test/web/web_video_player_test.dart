@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:better_player_plus/src/video_player/video_player_platform_interface.dart';
import 'package:better_player_plus/src/web/web_video_player.dart';
import 'package:better_player_plus/src/web/web_video_player_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

/// A stand-in for hls.js. `fake` is the last instance; its video plays only on request.
const String _fakeHls = '''
window.Hls = class {
  static isSupported() { return true; }
  constructor(config) { this.config = config; this.handlers = {}; this.audioTracks = []; this.audioTrack = -1; window.fake = this; }
  on(name, callback) { this.handlers[name] = callback; }
  loadSource(url) { this.url = url; }
  attachMedia(video) {
    this.video = video; this.plays = 0; this.isPaused = true; this.duration = 60;
    const define = (name, get) => Object.defineProperty(video, name, { get, configurable: true });
    define('readyState', () => 4);
    define('paused', () => this.isPaused);
    define('ended', () => false);
    define('duration', () => this.duration);
    video.play = () => { this.plays++; this.isPaused = false; return Promise.resolve(); };
    video.pause = () => { this.isPaused = true; };
  }
  recoverMediaError() { this.recovered = true; this.isPaused = true; this.video.playbackRate = 1; }
  startLoad() {}
  destroy() { this.destroyed = true; }
};
''';

extension type _Fake(JSObject _) implements JSObject {
  external JSObject get config;
  external JSObject get handlers;
  external web.HTMLVideoElement get video;
  external int get plays;
  external bool? get recovered;
  external int get audioTrack;
  external JSAny get audioTracks;
  external set audioTracks(JSAny value);
  external bool get isPaused;
  external set isPaused(bool value);
  external double get duration;
  external set duration(double value);

  void emit(String event, [Map<String, Object?> data = const <String, Object?>{}]) =>
      (handlers[event]! as JSFunction).callAsFunction(null, null, data.jsify());

  void dispatch(String type) => video.dispatchEvent(web.Event(type));
}

void main() {
  late WebVideoPlayer player;
  late List<VideoEvent> events;

  _Fake fake() => _Fake(globalContext['fake']! as JSObject);

  setUpAll(() {
    final web.HTMLScriptElement script = web.HTMLScriptElement()..text = _fakeHls;
    web.document.head!.append(script);
  });

  setUp(() {
    player = WebVideoPlayer();
    events = <VideoEvent>[];
    player.events.listen(events.add, onError: (Object _) {});
    player.setSource(
      'https://example.com/a.m3u8',
      DataSource(sourceType: DataSourceType.network, uri: 'https://example.com/a.m3u8', formatHint: VideoFormat.hls),
    );
  });

  tearDown(() => player.dispose());

  test('a live stream has no duration', () async {
    expect((fake().config['liveDurationInfinity']! as JSBoolean).toDart, isTrue);
    fake()
      ..duration = double.infinity
      ..dispatch('loadedmetadata');
    await pumpEventQueue();
    expect(events.single.eventType, VideoEventType.initialized);
    expect(events.single.duration, Duration.zero);
  });

  test('playback and speed are restored after a media error', () async {
    web.document.body!.append(fake().video);
    fake().dispatch('loadedmetadata');
    player
      ..setSpeed(1.5)
      ..play();
    fake()
      ..emit('hlsError', <String, Object?>{'fatal': true, 'type': 'mediaError', 'details': 'x'})
      ..dispatch('loadedmetadata');
    await pumpEventQueue();
    expect(fake().recovered, isTrue);
    expect(fake().plays, 2);
    expect(fake().video.playbackRate, 1.5);
  });

  test('a video taken out of the page goes on playing without a pause event', () async {
    fake().dispatch('loadedmetadata');
    player.play();
    fake()
      ..isPaused = true
      ..dispatch('pause');
    await pumpEventQueue();
    expect(fake().plays, 2);
    expect(events.map((VideoEvent e) => e.eventType), isNot(contains(VideoEventType.pause)));
  });

  test('a pause by the browser in the page is reported', () async {
    web.document.body!.append(fake().video);
    fake().dispatch('loadedmetadata');
    player.play();
    fake()
      ..isPaused = true
      ..dispatch('pause');
    await pumpEventQueue();
    expect(fake().plays, 1);
    expect(events.last.eventType, VideoEventType.pause);
  });

  test('an audio track chosen before the tracks are known is applied later', () {
    player.setAudioTrack('uz', 1);
    fake()
      ..audioTracks = <Map<String, String>>[
        <String, String>{'name': 'en'},
        <String, String>{'name': 'uz'},
      ].jsify()!
      ..emit('hlsAudioTracksUpdated');
    expect(fake().audioTrack, 1);
  });

  test('events after dispose are ignored', () {
    final _Fake current = fake();
    player.dispose();
    expect(() => current.dispatch('ended'), returnsNormally);
  });

  test('every kind of DRM source is refused', () async {
    final WebVideoPlayerPlatform platform = WebVideoPlayerPlatform();
    final int? id = await platform.create();
    for (final DataSource source in <DataSource>[
      DataSource(sourceType: DataSourceType.network, uri: 'https://example.com/a.mp4', licenseUrl: 'x'),
      DataSource(sourceType: DataSourceType.network, uri: 'https://example.com/a.mp4', certificateUrl: 'x'),
      DataSource(sourceType: DataSourceType.network, uri: 'https://example.com/a.mp4', clearKey: 'x'),
    ]) {
      await expectLater(
        platform.setDataSource(id, source),
        throwsA(isA<PlatformException>().having((PlatformException e) => e.code, 'code', 'unsupported_drm')),
      );
    }
    await platform.dispose(id);
  });
}
