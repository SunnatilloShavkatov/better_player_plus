## Mix audio with others

By default the player takes audio focus. To play together with audio from other apps:

```dart
controller.setMixWithOthers(mixWithOthers: true);
```

Default is `false`. For list players use
`BetterPlayerListVideoPlayerController.setMixWithOthers(mixWithOthers: true)`.
