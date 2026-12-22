# Better Player Plus

[![Pub](https://img.shields.io/pub/v/better_player_plus.svg)](https://pub.dev/packages/better_player_plus)
[![License](https://img.shields.io/github/license/SunnatilloShavkatov/better_player_plus.svg?style=flat)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20macos%20%7C%20web-blue.svg)](https://flutter.dev)

Advanced video player for Flutter, based on `video_player` and inspired by Chewie and Better Player.
Android uses AndroidX Media3 (ExoPlayer), iOS and macOS use AVPlayer, the web uses the `<video>` element.

Maintained by [SunnatilloShavkatov](https://github.com/SunnatilloShavkatov). This repository is a fork of
[jhomlala/betterplayer](https://github.com/jhomlala/betterplayer) and is developed independently:
all issues, pull requests and releases for `better_player_plus` belong here.

<table>
  <tr>
    <td><img width="200px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/1.png"></td>
    <td><img width="200px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/2.png"></td>
    <td><img width="200px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/3.png"></td>
    <td><img width="200px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/4.png"></td>
  </tr>
</table>

## Features

- Material and Cupertino controls, fully customizable (or bring your own)
- Network, file and memory sources, HTTP headers
- HLS, DASH, MP4: quality tracks, audio tracks, subtitles
- Subtitles: SRT, WebVTT, HLS/DASH, multiple tracks
- Playlists and autoplay in `ListView`
- Caching and pre-caching
- Notification controls and background playback
- Picture-in-Picture
- DRM: token, Widevine, FairPlay (EZDRM), ClearKey
- Playback speed, `BoxFit`, aspect ratio, fullscreen, translations

## Requirements

| Item | Value |
|---|---|
| Dart / Flutter | `>=3.13.0` / `>=3.47.0` |
| Android | `minSdk 24`, `compileSdk 36`, Java 17 |
| iOS | 15.0+, Swift Package Manager only (no CocoaPods) |
| macOS | 12.0+, Swift Package Manager only (no CocoaPods) |
| Web | HLS outside Safari needs [hls.js](doc/install.md) in `web/index.html` |

## Platform support

| Feature | Android | iOS | macOS | Web |
|---|---|---|---|---|
| MP4, HLS | ✅ | ✅ | ✅ | ✅ |
| DASH | ✅ | ❌ | ❌ | ❌ |
| Caching | ✅ | ✅ | ❌ | browser cache |
| Notification controls | ✅ | ✅ | ❌ | ❌ |
| Picture-in-Picture | ✅ | ✅ | ❌ | ✅ (browser API) |
| DRM | ✅ | ✅ | ❌ | ❌ |
| HTTP headers | ✅ | ✅ | ✅ | HLS with hls.js |

## Install

```bash
flutter pub add better_player_plus
flutter config --enable-swift-package-manager
```

```dart
import 'package:better_player_plus/better_player_plus.dart';
```

Full setup (Android, iOS, macOS, web, optional features): [`doc/install.md`](doc/install.md).

## Quick start

```dart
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

The controller is disposed automatically with the widget. One-liner without a controller:
`BetterPlayer.network(url)`.

## Core API

| Need | Class |
|---|---|
| Widget | `BetterPlayer` |
| Playback control | `BetterPlayerController` (`play`, `pause`, `seekTo`, `setVolume`, `setSpeed`, `setLooping(looping:)`, ...) |
| General options | `BetterPlayerConfiguration` |
| Video source | `BetterPlayerDataSource` |
| Controls UI | `BetterPlayerControlsConfiguration` |
| Subtitles | `BetterPlayerSubtitlesSource`, `BetterPlayerSubtitlesConfiguration` |
| Cache / buffering | `BetterPlayerCacheConfiguration`, `BetterPlayerBufferingConfiguration` |
| Notification | `BetterPlayerNotificationConfiguration` |
| DRM | `BetterPlayerDrmConfiguration` |
| Playlist / list | `BetterPlayerPlaylist`, `BetterPlayerListVideoPlayer` |
| Events | `controller.addEventsListener`, `BetterPlayerEventType` |

Boolean controller arguments are named and required, for example
`setControlsEnabled(enabled: false)`, `setMixWithOthers(mixWithOthers: true)`.

## Documentation

For people and AI agents. Every option table is generated from the source code.

- [`llms.txt`](llms.txt): how AI coding agents add and use `better_player_plus` in an app (ships with the package)
- [AI agent quick reference](doc/ai-agents.md): API map, recipes, gotchas
- [Install and native setup](doc/install.md)
- Usage: [general](doc/generalplayerusage.md), [playlist](doc/playlistplayerusage.md), [list](doc/listplayerusage.md)
- Configuration: [general](doc/generalconfiguration.md), [data source](doc/datasourceconfiguration.md), [controls](doc/controlsconfiguration.md), [subtitles](doc/subtitlesconfiguration.md), [cache](doc/cacheconfiguration.md), [buffering](doc/bufferingconfiguration.md), [notification](doc/notificationconfiguration.md), [PiP](doc/pictureinpictureconfiguration.md), [DRM](doc/drmconfiguration.md), [playlist](doc/playlistconfiguration.md), [translations](doc/translationsconfiguration.md)
- Extras: [events](doc/events.md), [manual dispose](doc/manualdispose.md), [visibility behavior](doc/playerbehavioronvisibilitychange.md), [resolutions](doc/resolutionsofvideo.md), [mix audio](doc/mixaudiowithothers.md)
- Runnable examples: [`example/lib/pages/`](example/lib/pages/)
- Version history: [`CHANGELOG.md`](CHANGELOG.md)
- Contributor and agent rules for this repo: [`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md)

## Contributing

Issues and pull requests are welcome at [SunnatilloShavkatov/better_player_plus](https://github.com/SunnatilloShavkatov/better_player_plus). The package is actively evolving, so breaking changes may appear
between versions; check the changelog before upgrading.

## License

Apache 2.0, see [`LICENSE`](LICENSE).

## Credits

Fork of the original [Better Player](https://github.com/jhomlala/betterplayer) by Jakub Homlala, which builds on
[Chewie](https://github.com/brianegan/chewie). Thanks to all contributors of those projects.
