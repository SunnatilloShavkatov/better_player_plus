## Playlist player usage

`BetterPlayerPlaylist` plays a list of videos one after another. When a video finishes, a
(skippable) countdown of `nextVideoDelay` is shown, then the next video starts.

```dart
final List<BetterPlayerDataSource> dataSourceList = [
  BetterPlayerDataSource(
    BetterPlayerDataSourceType.network,
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
  ),
  BetterPlayerDataSource(
    BetterPlayerDataSourceType.network,
    "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
  ),
];

AspectRatio(
  aspectRatio: 16 / 9,
  child: BetterPlayerPlaylist(
    betterPlayerConfiguration: const BetterPlayerConfiguration(),
    betterPlayerPlaylistConfiguration: const BetterPlayerPlaylistConfiguration(),
    betterPlayerDataSourceList: dataSourceList,
  ),
)
```

All three constructor arguments are required. Options: [Playlist configuration](playlistconfiguration.md).

Control the playlist through the state of the widget:

```dart
final GlobalKey<BetterPlayerPlaylistState> _playlistKey = GlobalKey();
// BetterPlayerPlaylist(key: _playlistKey, ...)
final playlistController = _playlistKey.currentState!.betterPlayerPlaylistController!;
playlistController.setupDataSource(1);               // jump to item
playlistController.currentDataSourceIndex;           // current index
playlistController.betterPlayerController;           // underlying BetterPlayerController
```

The `changedPlaylistItem` event is sent when the item changes (see [Events](events.md)).
