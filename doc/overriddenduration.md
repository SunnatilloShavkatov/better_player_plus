## Overridden duration

With `overriddenDuration` the player treats the video as that long. Use it to play only the start of
a long video.

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
  overriddenDuration: const Duration(seconds: 10), // play only 10 seconds
);
```
