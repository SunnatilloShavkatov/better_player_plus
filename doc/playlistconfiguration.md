## Playlist configuration

`BetterPlayerPlaylistConfiguration` customizes `BetterPlayerPlaylist`
(see [Playlist player usage](playlistplayerusage.md)).

```dart
const BetterPlayerPlaylistConfiguration(
  loopVideos: false,
  nextVideoDelay: Duration(seconds: 5),
);
```

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `nextVideoDelay` | `Duration` | `const Duration(milliseconds: 3000)` | How long user should wait for next video |
| `loopVideos` | `bool` | `true` | Should videos be looped |
| `initialStartIndex` | `int` | `0` | Index of video that will start on playlist start. Id must be less than elements in data source list. Default is 0. |
