## General player usage

There are two ways to show a video.

### 1. Quick: `BetterPlayer.network` / `BetterPlayer.file`

```dart
AspectRatio(
  aspectRatio: 16 / 9,
  child: BetterPlayer.network(
    "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
    betterPlayerConfiguration: const BetterPlayerConfiguration(aspectRatio: 16 / 9),
  ),
)
```

`BetterPlayer.file(path, betterPlayerConfiguration: ...)` plays a local file. You cannot control
the player from code in this mode; use a controller for that.

### 2. Controller: full control

`BetterPlayerDataSource` describes the video (url, type, subtitles, headers, cache, DRM, ...).
`BetterPlayerController` controls playback and owns the configuration.

Create the controller **once**, in `initState`:

```dart
late final BetterPlayerController _controller;

@override
void initState() {
  super.initState();
  _controller = BetterPlayerController(
    const BetterPlayerConfiguration(aspectRatio: 16 / 9),
    betterPlayerDataSource: BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
    ),
  );
}

@override
Widget build(BuildContext context) {
  return AspectRatio(
    aspectRatio: 16 / 9,
    child: BetterPlayer(controller: _controller),
  );
}
```

You can also pass the data source later: `await _controller.setupDataSource(dataSource);`

The controller is disposed together with the `BetterPlayer` widget (`autoDispose: true`). See
[Manual dispose](manualdispose.md) to change that.

### Controlling playback

```dart
await _controller.play();
await _controller.pause();
await _controller.seekTo(const Duration(seconds: 30));
await _controller.setVolume(0.5);
await _controller.setSpeed(1.5);
await _controller.setLooping(looping: true);
```

Full method list: [AI agent quick reference](ai-agents.md). Examples: [`example/lib/pages/`](https://github.com/SunnatilloShavkatov/better_player_plus/tree/master/example/lib/pages).
