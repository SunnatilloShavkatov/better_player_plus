## Install

Requirements (source of truth: `pubspec.yaml`, `android/build.gradle.kts`, `ios/better_player_plus/Package.swift`, `macos/better_player_plus/Package.swift`):

| Item | Value |
|---|---|
| Dart SDK | `>=3.13.0 <4.0.0` |
| Flutter | `>=3.47.0` |
| Android | `minSdk 24`, `compileSdk 36`, Java 17, AndroidX Media3 |
| iOS | 15.0 or newer, Swift Package Manager only (no CocoaPods) |
| macOS | 12.0 or newer, Swift Package Manager only (no CocoaPods) |
| Web | hls.js for HLS outside Safari |

### 1. Add the dependency

```bash
flutter pub add better_player_plus
```

or in `pubspec.yaml`:

```yaml
dependencies:
  better_player_plus: ^2.4.0
```

### 2. Import

```dart
import 'package:better_player_plus/better_player_plus.dart';
```

All public API comes from this single import.

### 3. iOS (required)

* Deployment target: **iOS 15.0** or newer.
* Enable Swift Package Manager once (the plugin has no CocoaPods podspec):

```bash
flutter config --enable-swift-package-manager
```

### 4. Android (required)

* `minSdk` must be **24** or newer (`android/app/build.gradle.kts`).
* `compileSdk` must be **36** or newer.
* Java/Kotlin target 17.
* Plugin package is `uz.plugin.better_player_plus`. Update ProGuard/R8 rules if you referenced the old `uz.shs.better_player_plus` package.
* Add network permission to your app `AndroidManifest.xml` if it is not there yet:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### 5. macOS

* Deployment target: **macOS 12.0** or newer, Swift Package Manager enabled as for iOS.
* A sandboxed app needs network access in `macos/Runner/DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

* Not supported: DRM, DASH, caching, notification controls, Picture in Picture.

### 6. Web

* Only Safari plays HLS by itself. For the other browsers add [hls.js](https://github.com/video-dev/hls.js) to the
  `<head>` of `web/index.html`. The plugin does not load it. Keep the version pinned with its `integrity` hash, or host
  the file yourself:

```html
<script src="https://cdn.jsdelivr.net/npm/hls.js@1.7.5/dist/hls.min.js"
        integrity="sha256-maQwL8IULTbCIas0qIoIBO/h9GcLRCDajipxL0932Fo="
        crossorigin="anonymous"></script>
```

* HLS playlists, segments and subtitles from another origin need CORS headers on the server.
* Browsers block autoplay with sound until the user interacts with the page. Start muted (`setVolume(0)`) or after a tap.
* HTTP headers are sent only for HLS played by hls.js. They go to every playlist, segment and key URL of the stream, so
  do not use secret headers with a stream that points to hosts you do not trust.
* `BetterPlayerDataSource.file` takes a URL, there is no file system.
* Not supported: DRM, DASH, `useCache`, notification controls.

### 7. Optional iOS: fullscreen rotation

Add to `Info.plist` so fullscreen can rotate to landscape:

```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

### 8. Optional features that need native setup

| Feature | Setup |
|---|---|
| Notification / background playback (Android) | [Notification configuration](notificationconfiguration.md) |
| Background audio (iOS) | `UIBackgroundModes` -> `audio` in `Info.plist` |
| Picture in Picture | [Picture in Picture configuration](pictureinpictureconfiguration.md) |
| DRM | [DRM configuration](drmconfiguration.md) |
