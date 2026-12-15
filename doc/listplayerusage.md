## List player usage

`BetterPlayerListVideoPlayer` is a player for videos inside a list. It starts and pauses the video
automatically depending on how much of it is visible.

```dart
AspectRatio(
  aspectRatio: 16 / 9,
  child: BetterPlayerListVideoPlayer(
    BetterPlayerDataSource(BetterPlayerDataSourceType.network, videoUrl),
    key: Key(videoUrl),
    playFraction: 0.8, // 80% of the video must be visible to play
  ),
)
```

Options:

| Option | Default | Description |
|---|---|---|
| `dataSource` (positional) | required | The video |
| `configuration` | `BetterPlayerConfiguration()` | Player configuration |
| `playFraction` | `0.6` | Visible fraction (0.0-1.0) needed to play |
| `autoPlay` | `true` | Play when visible |
| `autoPause` | `true` | Pause when not visible |
| `betterPlayerListVideoPlayerController` | `null` | Controller for `play`, `pause`, `seekTo`, `setVolume`, `setMixWithOthers(mixWithOthers:)` |

```dart
final listController = BetterPlayerListVideoPlayerController();
// pass it as betterPlayerListVideoPlayerController: listController
listController.pause();
```

Each `BetterPlayerController` uses a lot of resources and low-end devices can only handle 2-3 at
once. For long lists, create 2-3 controllers and reuse them for the visible cells. See
[reusable video list](https://github.com/SunnatilloShavkatov/better_player_plus/tree/master/example/lib/pages/reusable_video_list).
See also [Player behavior on visibility change](playerbehavioronvisibilitychange.md).
