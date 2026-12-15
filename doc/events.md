## Events

Add a listener after creating the controller:

```dart
controller.addEventsListener((BetterPlayerEvent event) {
  switch (event.betterPlayerEventType) {
    case BetterPlayerEventType.progress:
      final progress = event.parameters?['progress'] as Duration?;
    case BetterPlayerEventType.exception:
      final error = event.parameters?['exception'];
    case BetterPlayerEventType.finished:
      break;
    default:
      break;
  }
});
```

You can also set `BetterPlayerConfiguration.eventListener`. Listeners are removed when the controller is
disposed; remove one earlier with `controller.removeEventsListener(listener)`.

| Event | Sent when | `parameters` |
|---|---|---|
| `initialized` | video is ready | |
| `play`, `pause` | playback state changes | |
| `seekTo` | seek requested | `duration` |
| `setVolume` | volume changed | `volume` |
| `setSpeed` | speed changed | `speed` |
| `progress` | position updates | `progress`, `duration` |
| `bufferingStart`, `bufferingUpdate`, `bufferingEnd` | buffering state | `buffered` (on update) |
| `finished` | video ended | `progress`, `duration` |
| `exception` | playback error | `exception` |
| `openFullscreen`, `hideFullscreen` | fullscreen toggled | |
| `controlsVisible`, `controlsHiddenStart`, `controlsHiddenEnd` | controls visibility | |
| `changedSubtitles` | subtitles changed | |
| `changedTrack` | HLS/DASH track changed | track info |
| `changedResolution` | resolution changed | `url` |
| `changedPlayerVisibility` | widget visibility changed | |
| `pipStart`, `pipStop` | Picture in Picture | |
| `setupDataSource` | new data source set | `dataSource` |
| `changedPlaylistItem` | playlist item changed | |

Parameter keys are read from `event.parameters` (a `Map<String, dynamic>?`); check for `null` and cast.
