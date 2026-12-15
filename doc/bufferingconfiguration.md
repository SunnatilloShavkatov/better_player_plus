## Buffering configuration

`BetterPlayerBufferingConfiguration` tunes buffering. **Android only**; ignored on iOS. Set it in
`BetterPlayerDataSource.bufferingConfiguration`.

```dart
final dataSource = BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
  bufferingConfiguration: const BetterPlayerBufferingConfiguration(
    minBufferMs: 50000,
    maxBufferMs: 13107200,
    bufferForPlaybackMs: 2500,
    bufferForPlaybackAfterRebufferMs: 5000,
  ),
);
```

Options (all values in milliseconds):

| Option | Type | Default | Description |
|---|---|---|---|
| `minBufferMs` | `int` | `defaultMinBufferMs` | The default minimum duration of media that the player will attempt to ensure is buffered at all times, in milliseconds. |
| `maxBufferMs` | `int` | `defaultMaxBufferMs` | The default maximum duration of media that the player will attempt to buffer, in milliseconds. |
| `bufferForPlaybackMs` | `int` | `defaultBufferForPlaybackMs` | The default duration of media that must be buffered for playback to start or resume following a user action such as a seek, in milliseconds. |
| `bufferForPlaybackAfterRebufferMs` | `int` | `defaultBufferForPlaybackAfterRebufferMs` | The default duration of media that must be buffered for playback to resume after a rebuffer, in milliseconds. A rebuffer is defined to be caused by buffer depletion rather than a user action. |
