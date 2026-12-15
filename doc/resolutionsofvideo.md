## Resolutions of the video

Use `resolutions` for normal videos (not HLS, not DASH) that exist in several qualities. The user picks
one in the overflow menu. For HLS/DASH, qualities come from the stream itself (`useAsmsTracks`).

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  'https://example.com/video_480.mp4',
  resolutions: {
    'LOW': 'https://example.com/video_480.mp4',
    'MEDIUM': 'https://example.com/video_720.mp4',
    'HIGH': 'https://example.com/video_1080.mp4',
  },
);
```

With `BetterPlayerDataSource.network(...)` the parameter is named `qualities`. Switch from code with
`await controller.setResolution(url)`. Hide the menu entry with
`BetterPlayerControlsConfiguration(enableQualities: false)`.
