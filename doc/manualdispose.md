## Manual dispose

`BetterPlayerController` is disposed automatically when the `BetterPlayer` widget is removed from the
tree (`autoDispose: true`, the default).

If you see `A VideoPlayerController was used after being disposed`, the widget was removed and the
controller disposed with it. In complex UI you can keep the controller alive:

```dart
const BetterPlayerConfiguration(autoDispose: false);
```

Now you must dispose it yourself. `dispose()` is a no-op while `autoDispose` is false, so pass
`forceDispose: true`:

```dart
controller.dispose(forceDispose: true);
```
