## Player behavior on visibility change

`BetterPlayerConfiguration.playerVisibilityChangedBehavior` is called with the visible fraction of the
player (0.0 = not visible, 1.0 = fully visible). Use it to pause or resume the video in lists and
scroll views.

```dart
BetterPlayerConfiguration(
  playerVisibilityChangedBehavior: (double visibleFraction) {
    final initialized = controller.isVideoInitialized() ?? false;
    final playing = controller.isPlaying() ?? false;
    if (visibleFraction >= 0.8) {
      if (initialized && !playing) controller.play();
    } else if (initialized && playing) {
      controller.pause();
    }
  },
);
```

`controller.isPlaying()` and `controller.isVideoInitialized()` are synchronous and return `bool?`. `isVideoInitialized()` throws `StateError` if no data source was set up yet.
`BetterPlayerListVideoPlayer` already does this for you.
