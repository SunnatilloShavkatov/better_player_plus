import 'dart:async';
import 'dart:js_interop';
import 'dart:math';

import 'package:better_player_plus/src/asms/better_player_asms_utils.dart';
import 'package:better_player_plus/src/configuration/better_player_buffering_configuration.dart';
import 'package:better_player_plus/src/core/better_player_utils.dart';
import 'package:better_player_plus/src/video_player/video_player_platform_interface.dart';
import 'package:better_player_plus/src/web/hls_js.dart';
import 'package:better_player_plus/src/web/hls_level_selector.dart';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

/// One `<video>` element and its hls.js instance.
class WebVideoPlayer {
  new({this.bufferingConfiguration}) {
    _video
      ..playsInline = true
      ..preload = 'auto'
      ..controls = false;
    _video.style
      ..width = '100%'
      ..height = '100%'
      ..border = 'none'
      ..pointerEvents = 'none';
    _listen('loadedmetadata', () {
      _onMetadata();
      _restorePlayback();
    });
    _listen('durationchange', _onMetadata);
    _listen('progress', _onProgress);
    _listen('timeupdate', _onTimeUpdate);
    _listen('waiting', () => _emit(VideoEventType.bufferingStart));
    _listen('playing', () => _emit(VideoEventType.bufferingEnd));
    _listen('canplay', () => _emit(VideoEventType.bufferingEnd));
    _listen('ended', _complete);
    _listen('play', _onPlay);
    _listen('pause', _onPause);
    _listen('error', _onError);
    _listen('enterpictureinpicture', () => _emit(VideoEventType.pipStart));
    _listen('leavepictureinpicture', () => _emit(VideoEventType.pipStop));
  }

  static const int _maxNetworkRecoveries = 3;
  static const int _maxMediaRecoveries = 1;

  final BetterPlayerBufferingConfiguration? bufferingConfiguration;
  final web.HTMLVideoElement _video = web.HTMLVideoElement();
  final StreamController<VideoEvent> _events = StreamController<VideoEvent>.broadcast();
  final List<web.HTMLElement> _containers = <web.HTMLElement>[];

  HlsJs? _hls;
  String? _key;
  Duration? _overriddenDuration;
  double _speed = 1;
  bool _looping = false;
  bool _initialized = false;
  bool _shouldPlay = false;
  bool _disposed = false;
  int _networkRecoveries = 0;
  int _mediaRecoveries = 0;

  /// The audio track the app asked for; hls.js may know its tracks only later.
  ({String? name, int? index})? _requestedAudioTrack;

  Stream<VideoEvent> get events => _events.stream;

  Duration get position => _toDuration(_video.currentTime);

  DateTime? get absolutePosition {
    final JSAny? date = _hls?.playingDate;
    return date == null ? null : DateTime.fromMillisecondsSinceEpoch((date as _JSDate).getTime().toInt());
  }

  void _listen(String type, void Function() handler) {
    _video.addEventListener(
      type,
      (web.Event _) {
        if (!_disposed) {
          handler();
        }
      }.toJS,
    );
  }

  void _emit(VideoEventType type) => _events.add(VideoEvent(eventType: type, key: _key));

  void _fail(String message) {
    _shouldPlay = false;
    _events.addError(PlatformException(code: 'VideoError', message: 'Failed to load video: $message'));
  }

  // Source

  void setSource(String url, DataSource dataSource) {
    _reset();
    _key = dataSource.key;
    _overriddenDuration = dataSource.overriddenDuration;

    final Map<String, String?> headers = dataSource.headers ?? const <String, String?>{};
    final bool isHls = switch (dataSource.formatHint) {
      VideoFormat.hls => true,
      null => BetterPlayerAsmsUtils.isDataSourceHls(url),
      _ => false,
    };
    if (isHls && HlsJs.isAvailable) {
      _loadWithHlsJs(url, headers);
      return;
    }
    if (isHls && _video.canPlayType('application/vnd.apple.mpegurl').isEmpty) {
      throw PlatformException(
        code: 'hls_unsupported',
        message: 'This browser cannot play HLS by itself. Add hls.js to web/index.html.',
      );
    }
    if (headers.isNotEmpty) {
      BetterPlayerUtils.log('The browser does not send custom headers for this video, they are ignored.');
    }
    _video
      ..src = url
      ..load();
  }

  void _loadWithHlsJs(String url, Map<String, String?> headers) {
    final JSObject config =
        <String, Object?>{
              // Otherwise a live stream gets the current live edge as its duration.
              'liveDurationInfinity': true,
              if (bufferingConfiguration != null)
                'maxBufferLength': max(1, bufferingConfiguration!.minBufferMs ~/ 1000),
              if (bufferingConfiguration != null)
                'maxMaxBufferLength': max(1, bufferingConfiguration!.maxBufferMs ~/ 1000),
              if (headers.isNotEmpty)
                'xhrSetup': (web.XMLHttpRequest xhr, String url) {
                  // hls.js calls this before open(), and headers can only be set after it.
                  if (xhr.readyState == web.XMLHttpRequest.UNSENT) {
                    xhr.open('GET', url, true);
                  }
                  headers.forEach((name, value) {
                    if (value != null) {
                      xhr.setRequestHeader(name, value);
                    }
                  });
                }.toJS,
            }.jsify()!
            as JSObject;

    final HlsJs hls = HlsJs(config);
    _hls = hls;
    hls
      ..on('hlsError', ((JSAny? _, HlsErrorData data) => _onHlsError(hls, data)).toJS)
      ..on('hlsAudioTracksUpdated', ((JSAny? _, JSAny? _) => _applyAudioTrack(hls)).toJS)
      ..loadSource(url)
      ..attachMedia(_video);
  }

  void _onHlsError(HlsJs hls, HlsErrorData data) {
    if (_disposed || hls != _hls || !data.fatal) {
      return;
    }
    if (data.type == 'mediaError' && _mediaRecoveries < _maxMediaRecoveries) {
      _mediaRecoveries++;
      hls.recoverMediaError();
      return;
    }
    // Before the metadata is loaded a retry only delays the error the app is waiting for.
    if (data.type == 'networkError' && _initialized && _networkRecoveries < _maxNetworkRecoveries) {
      _networkRecoveries++;
      hls.startLoad();
      return;
    }
    hls.destroy();
    _hls = null;
    _fail(data.details);
  }

  /// Stops the current source and keeps the player.
  void clear() => _reset();

  /// Recovering from a media error loads the media again, which pauses it and resets its speed.
  void _restorePlayback() {
    if (!_initialized) {
      return;
    }
    _video.playbackRate = _speed;
    if (_shouldPlay && _video.paused && !_video.ended) {
      unawaited(_startPlayback());
    }
  }

  void _reset() {
    _requestedAudioTrack = null;
    _shouldPlay = false;
    _initialized = false;
    _networkRecoveries = 0;
    _mediaRecoveries = 0;
    _speed = 1;
    _hls?.destroy();
    _hls = null;
    _video.pause();
    if (_video.hasAttribute('src')) {
      _video
        ..removeAttribute('src')
        ..load();
    }
    _video.playbackRate = 1;
  }

  // Media events

  void _onMetadata() {
    if (_initialized || _video.readyState < web.HTMLMediaElement.HAVE_METADATA) {
      return;
    }
    _initialized = true;
    _video.playbackRate = _speed;
    _events.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        key: _key,
        duration: _duration,
        size: Size(_video.videoWidth.toDouble(), _video.videoHeight.toDouble()),
      ),
    );
  }

  /// Zero for live streams, like on the other platforms.
  Duration get _duration {
    final Duration duration = _toDuration(_video.duration);
    final Duration? limit = _overriddenDuration;
    return limit != null && limit > Duration.zero && limit < duration ? limit : duration;
  }

  void _onProgress() {
    final web.TimeRanges ranges = _video.buffered;
    _events.add(
      VideoEvent(
        eventType: VideoEventType.bufferingUpdate,
        key: _key,
        buffered: <DurationRange>[
          for (int i = 0; i < ranges.length; i++)
            DurationRange(_toDuration(ranges.start(i)), _toDuration(ranges.end(i))),
        ],
      ),
    );
  }

  void _onTimeUpdate() {
    _networkRecoveries = 0;
    final Duration? limit = _overriddenDuration;
    if (!_shouldPlay || limit == null || limit <= Duration.zero || position < limit) {
      return;
    }
    if (_looping) {
      _video.currentTime = 0;
    } else {
      _complete();
      _video.pause();
    }
  }

  void _complete() {
    _shouldPlay = false;
    _emit(VideoEventType.completed);
  }

  // The browser can start or stop playback without the app: media keys, the PiP window.
  void _onPlay() {
    if (_initialized && !_shouldPlay && !_video.paused) {
      _emit(VideoEventType.play);
    }
  }

  void _onPause() {
    if (!_shouldPlay || !_video.paused || _video.ended) {
      return;
    }
    if (!_video.isConnected) {
      // The browser pauses an element that leaves the page: it moves between views, or a route covers it.
      // Playback goes on without a view, like on the other platforms.
      unawaited(_startPlayback());
      return;
    }
    _shouldPlay = false;
    _emit(VideoEventType.pause);
  }

  void _onError() {
    // hls.js reports and recovers from its own errors.
    if (_hls != null || !_video.hasAttribute('src')) {
      return;
    }
    final web.MediaError? error = _video.error;
    _fail(switch (error?.code) {
      web.MediaError.MEDIA_ERR_NETWORK => 'network error',
      web.MediaError.MEDIA_ERR_DECODE => 'the video cannot be decoded',
      web.MediaError.MEDIA_ERR_SRC_NOT_SUPPORTED => 'the source is not available or its format is not supported',
      _ => 'unknown error',
    });
  }

  // Playback

  void play() {
    _shouldPlay = true;
    unawaited(_startPlayback());
  }

  Future<void> _startPlayback() async {
    try {
      await _video.play().toDart;
    } catch (error) {
      // An interrupted play() is rejected too; only a refusal (autoplay policy) needs a report.
      if (_disposed || !_shouldPlay || !error.toString().contains('NotAllowedError')) {
        return;
      }
      BetterPlayerUtils.log('The browser blocked playback: it needs a user gesture or a muted video.');
      _shouldPlay = false;
      _emit(VideoEventType.pause);
    }
  }

  void pause() {
    _shouldPlay = false;
    _video.pause();
  }

  // Mirrors the platform interface.
  // ignore: avoid_positional_boolean_parameters
  void setLooping(bool looping) {
    _looping = looping;
    _video.loop = looping;
  }

  void setVolume(double volume) {
    final double value = volume.clamp(0.0, 1.0);
    _video
      ..volume = value
      // iOS browsers ignore `volume` but honour `muted`, which also allows autoplay.
      ..muted = value == 0;
  }

  void setSpeed(double speed) {
    _speed = speed == 0 ? 1 : speed;
    _video.playbackRate = _speed;
  }

  void seekTo(Duration position) => _video.currentTime = position.inMilliseconds / 1000;

  void setTrackParameters(int? width, int? height, int? bitrate) {
    final HlsJs? hls = _hls;
    if (hls == null) {
      return;
    }
    final List<HlsLevelInfo> levels = <HlsLevelInfo>[
      for (final HlsLevel level in hls.levels?.toDart ?? const <HlsLevel>[])
        (width: level.width, height: level.height, bitrate: level.bitrate),
    ];
    hls.nextLevel = selectHlsLevel(levels, width: width, height: height, bitrate: bitrate);
  }

  void setAudioTrack(String? name, int? index) {
    _requestedAudioTrack = (name: name, index: index);
    final HlsJs? hls = _hls;
    if (hls != null) {
      _applyAudioTrack(hls);
    }
  }

  void _applyAudioTrack(HlsJs hls) {
    final ({String? name, int? index})? requested = _requestedAudioTrack;
    final List<HlsAudioTrack> tracks = hls.audioTracks?.toDart ?? const <HlsAudioTrack>[];
    if (_disposed || hls != _hls || requested == null || tracks.isEmpty) {
      return;
    }
    final (:String? name, :int? index) = requested;
    if (index != null && index >= 0 && index < tracks.length && tracks[index].name == name) {
      hls.audioTrack = index;
      return;
    }
    final int byName = tracks.indexWhere((HlsAudioTrack track) => track.name == name);
    if (byName != -1) {
      hls.audioTrack = byName;
    }
  }

  // Picture in Picture

  Future<void> enterPictureInPicture() async {
    try {
      await _video.requestPictureInPicture().toDart;
    } catch (error) {
      // Refused without a user gesture; playback goes on in the page.
      BetterPlayerUtils.log('Picture in Picture was refused: $error');
    }
  }

  Future<void> exitPictureInPicture() async {
    if (web.document.pictureInPictureElement != _video) {
      return;
    }
    try {
      await web.document.exitPictureInPicture().toDart;
    } catch (error) {
      // The window may be closed by the user in the meantime.
      BetterPlayerUtils.log('Picture in Picture could not be closed: $error');
    }
  }

  // Views

  void addContainer(web.HTMLElement container) {
    _containers.add(container);
    _attachWhenConnected(container);
  }

  void removeContainer(web.HTMLElement container) {
    _containers.remove(container);
    if (_containers.isEmpty) {
      // Without a view playback goes on, like on the other platforms.
      final bool wasAttached = _video.parentElement == container;
      _video.remove();
      if (wasAttached) {
        _resumeAfterMove();
      }
      return;
    }
    _attachWhenConnected(_containers.last);
  }

  /// Flutter puts a new container into the page after its factory returns. Moving the video before
  /// that would take it out of the page, which pauses it.
  void _attachWhenConnected(web.HTMLElement container) {
    if (_disposed || _containers.isEmpty || _containers.last != container) {
      return;
    }
    if (!container.isConnected) {
      web.window.requestAnimationFrame(((JSNumber _) => _attachWhenConnected(container)).toJS);
      return;
    }
    if (_video.parentElement != container) {
      container.append(_video);
      _resumeAfterMove();
    }
  }

  void _resumeAfterMove() {
    // The browser pauses a moved element in a later task.
    Timer.run(() {
      if (!_disposed && _shouldPlay && _video.paused && !_video.ended) {
        unawaited(_startPlayback());
      }
    });
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    unawaited(exitPictureInPicture());
    _reset();
    _disposed = true;
    _containers.clear();
    _video.remove();
    unawaited(_events.close());
  }

  static Duration _toDuration(double seconds) =>
      seconds.isFinite ? Duration(milliseconds: (seconds * 1000).round()) : Duration.zero;
}

@JS('Date')
extension type _JSDate._(JSObject _) implements JSObject {
  external double getTime();
}
