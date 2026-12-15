## Multiple gesture detector

To wrap `BetterPlayer` in gesture handling use `BetterPlayerMultipleGestureDetector`. A plain
`GestureDetector` would steal gestures from the player controls.

```dart
BetterPlayerMultipleGestureDetector(
  onTap: () => debugPrint('Tap'),
  onDoubleTap: () => debugPrint('Double tap'),
  onLongPress: () => debugPrint('Long press'),
  child: AspectRatio(
    aspectRatio: 16 / 9,
    child: BetterPlayer(controller: controller),
  ),
)
```

For other gestures use a normal `GestureDetector`.
