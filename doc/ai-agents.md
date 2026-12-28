## AI agent quick reference

Compact, copy-paste-safe reference for coding agents (Claude Code, Cursor, Codex, Copilot, ...).
Source of truth is the code under `lib/`; every snippet here compiles against `better_player_plus` 2.4.1.

### Facts

* Package: `better_player_plus`. Repository: `github.com/SunnatilloShavkatov/better_player_plus` (maintained by SunnatilloShavkatov). It is not the `better_player` package, whose docs and issues do not apply. One import: `package:better_player_plus/better_player_plus.dart`.
* Platforms: Android (AndroidX Media3), iOS and macOS (AVPlayer), web (`<video>`). No Windows, no Linux. macOS and web have no DRM, cache, notifications or DASH.
* Requirements: Dart `>=3.13.0`, Flutter `>=3.47.0`, Android `minSdk 24` / `compileSdk 36`, iOS 15.0+, Swift Package Manager only (no CocoaPods).
* Boolean parameters of controller methods are **named and required**, not positional.
* Do not import from `package:better_player_plus/src/...`; only the main library is public.

### Minimal player

```dart
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final BetterPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BetterPlayerController(
      const BetterPlayerConfiguration(aspectRatio: 16 / 9, autoPlay: true),
      betterPlayerDataSource: BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AspectRatio(
          aspectRatio: 16 / 9,
          child: BetterPlayer(controller: _controller),
        ),
      );
}
```

The controller is disposed automatically when the `BetterPlayer` widget is disposed (`autoDispose: true`).

Shortcut without a controller: `BetterPlayer.network(url, betterPlayerConfiguration: ...)` and `BetterPlayer.file(path, ...)`.

### Class map

| Need                 | Class                                                                                                                          |
|----------------------|--------------------------------------------------------------------------------------------------------------------------------|
| Widget               | `BetterPlayer`                                                                                                                 |
| Controller           | `BetterPlayerController(configuration, {betterPlayerDataSource, betterPlayerPlaylistConfiguration})`                           |
| General options      | `BetterPlayerConfiguration` ([docs](generalconfiguration.md))                                                                  |
| Video source         | `BetterPlayerDataSource(type, url, {...})` or `.network` / `.file` / `.memory` ([docs](datasourceconfiguration.md))            |
| Controls UI          | `BetterPlayerControlsConfiguration` ([docs](controlsconfiguration.md))                                                         |
| Subtitles            | `BetterPlayerSubtitlesSource`, `BetterPlayerSubtitlesConfiguration` ([docs](subtitlesconfiguration.md))                        |
| Cache                | `BetterPlayerCacheConfiguration` ([docs](cacheconfiguration.md))                                                               |
| Buffering (Android)  | `BetterPlayerBufferingConfiguration` ([docs](bufferingconfiguration.md))                                                       |
| Notification         | `BetterPlayerNotificationConfiguration` ([docs](notificationconfiguration.md))                                                 |
| DRM                  | `BetterPlayerDrmConfiguration`, `BetterPlayerDrmType` ([docs](drmconfiguration.md))                                            |
| Playlist             | `BetterPlayerPlaylist`, `BetterPlayerPlaylistConfiguration`, `BetterPlayerPlaylistController` ([docs](playlistplayerusage.md)) |
| Video in lists       | `BetterPlayerListVideoPlayer`, `BetterPlayerListVideoPlayerController` ([docs](listplayerusage.md))                            |
| Texts / localization | `BetterPlayerTranslations` ([docs](translationsconfiguration.md))                                                              |
| Events               | `BetterPlayerEvent`, `BetterPlayerEventType` ([docs](events.md))                                                               |

Enums: `BetterPlayerDataSourceType {network, file, memory}`, `BetterPlayerVideoFormat {dash, hls, ss, other}`,
`BetterPlayerSubtitlesSourceType {file, network, memory, none}`, `BetterPlayerDrmType {token, widevine, fairplay, clearKey}`.

### Controller API (`BetterPlayerController`)

Playback:

```dart
await controller.play();
await controller.pause();
await controller.seekTo(const Duration(seconds: 30));
await controller.setVolume(0.5);
await controller.setSpeed(1.5);
await controller.setLooping(looping: true);
bool? playing = controller.isPlaying();
bool? buffering = controller.isBuffering();
bool? initialized = controller.isVideoInitialized();
bool live = controller.isLiveStream();
```

Source and tracks:

```dart
await controller.setupDataSource(newDataSource);   // switch video on the same controller
await controller.retryDataSource();
await controller.setResolution('https://.../720p.mp4');
await controller.setTrack(asmsTrack);               // HLS/DASH video track
controller.setAudioTrack(asmsAudioTrack);           // HLS/DASH audio track
await controller.setupSubtitleSource(subtitlesSource);
```

UI and fullscreen:

```dart
controller.enterFullScreen();
controller.exitFullScreen();
controller.toggleFullScreen();
controller.setControlsEnabled(enabled: false);
controller.setControlsAlwaysVisible(controlsAlwaysVisible: true);
controller.setControlsVisibility(isVisible: true);
controller.setOverriddenAspectRatio(16 / 9);
controller.setOverriddenFit(BoxFit.cover);
controller.setBetterPlayerControlsConfiguration(const BetterPlayerControlsConfiguration());
```

Audio, cache, PiP:

```dart
controller.setMixWithOthers(mixWithOthers: true);
await controller.clearCache();
await controller.preCache(dataSource);
await controller.stopPreCache(dataSource);
await controller.isPictureInPictureSupported();      // needs initialized data source
await controller.enablePictureInPicture(globalKey);  // key of the BetterPlayer widget
await controller.disablePictureInPicture();
```

Events and lifecycle:

```dart
controller.addEventsListener((BetterPlayerEvent event) {
  if (event.betterPlayerEventType == BetterPlayerEventType.finished) {}
});
controller.removeEventsListener(listener);
controller.dispose(forceDispose: true); // needed when autoDispose is false
```

Read-only state: `videoPlayerController` (value: `VideoPlayerValue`), `isFullScreen`, `controlsEnabled`,
`betterPlayerDataSource`, `betterPlayerAsmsTracks`, `betterPlayerAsmsAudioTracks`, `controlsVisibilityStream`.

### Common recipes

HLS with subtitles and headers:

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  'https://example.com/master.m3u8',
  videoFormat: BetterPlayerVideoFormat.hls,
  headers: {'Authorization': 'Bearer <token>'},
  subtitles: BetterPlayerSubtitlesSource.single(
    type: BetterPlayerSubtitlesSourceType.network,
    name: 'EN',
    url: 'https://example.com/en.srt',
  ),
);
```

Cache + notification:

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  url,
  cacheConfiguration: const BetterPlayerCacheConfiguration(useCache: true, key: 'video-1'),
  notificationConfiguration: const BetterPlayerNotificationConfiguration(
    showNotification: true,
    title: 'Title',
    author: 'Author',
    activityName: 'MainActivity',
  ),
);
```

Hide controls:

```dart
const BetterPlayerConfiguration(
  controlsConfiguration: BetterPlayerControlsConfiguration(showControls: false),
);
```

Custom controls: pass `customControlsBuilder: (controller, onPlayerVisibilityChanged, controlsConfiguration) => MyControls()` in
`BetterPlayerControlsConfiguration` (see `example/lib/pages/custom_controls`).

### Gotchas

* `A VideoPlayerController was used after being disposed` means the widget was removed and the controller auto-disposed. Keep the widget mounted or set `autoDispose: false` and call `dispose(forceDispose: true)` yourself.
* `dispose()` without `forceDispose: true` is a no-op when `autoDispose` is false.
* Create the controller once (e.g. `initState`), never inside `build`.
* Notification, cache size options, and buffering configuration behave differently per platform; check the table in each doc page.
* iOS HLS pre-cache and stop-cache are not supported (see [cache](cacheconfiguration.md)).
* Android notification needs the `BetterPlayerService` pattern from the example app for the killed-app case.
* Many lists: reuse 2-3 controllers instead of one per item (see [list usage](listplayerusage.md)).

### Working examples

All scenarios are runnable in `example/lib/pages/`: basic, normal, playlist, video_list, reusable_video_list,
subtitles, hls_*, dash, drm, clearkey, cache, notification, picture_in_picture, custom_controls,
controls_configuration, event_listener, resolutions, memory_player, rotation_and_fit and more.
