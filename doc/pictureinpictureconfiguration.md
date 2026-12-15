## Picture in Picture configuration

Picture in Picture (PiP) is not supported on every device.

Requirements:

* Android 8.0 (API 26) or newer, enough RAM
* iOS 15.0 or newer (the plugin minimum)

Native setup:

* Android: add `android:supportsPictureInPicture="true"` to your `<activity>` in `AndroidManifest.xml`
  (see the [example manifest](https://github.com/SunnatilloShavkatov/better_player_plus/blob/master/example/android/app/src/main/AndroidManifest.xml)).
* iOS: enable `UIBackgroundModes` -> `audio` in `Info.plist`.

Usage. The data source must already be initialized, otherwise a `StateError` is thrown.

```dart
final GlobalKey _playerKey = GlobalKey();

// Widget: pass the key to BetterPlayer
AspectRatio(
  aspectRatio: 16 / 9,
  child: BetterPlayer(key: _playerKey, controller: controller),
)

if (await controller.isPictureInPictureSupported()) {
  await controller.enablePictureInPicture(_playerKey);
}

await controller.disablePictureInPicture();
```

The PiP menu item is shown in the overflow menu by default. Hide it with
`BetterPlayerControlsConfiguration(enablePip: false)`; change its icon with `pipMenuIcon`. On iOS,
automatic PiP when the app goes to the background is only armed when `enablePip` is true.
The `pipStart` and `pipStop` events are sent when PiP opens and closes ([Events](events.md)).

Known limitations:

* Android opens fullscreen to play correctly in PiP. When PiP closes, the previous settings are
  restored and the orientation can be wrong for about half a second.
* Test PiP on real devices before shipping.
