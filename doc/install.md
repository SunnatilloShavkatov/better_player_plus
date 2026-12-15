## Install

Requirements (source of truth: `pubspec.yaml`, `android/build.gradle.kts`, `ios/better_player_plus/Package.swift`):

| Item | Value |
|---|---|
| Dart SDK | `>=3.13.0 <4.0.0` |
| Flutter | `>=3.47.0` |
| Android | `minSdk 24`, `compileSdk 36`, Java 17, AndroidX Media3 |
| iOS | 15.0 or newer, Swift Package Manager only (no CocoaPods) |

### 1. Add the dependency

```bash
flutter pub add better_player_plus
```

or in `pubspec.yaml`:

```yaml
dependencies:
  better_player_plus: ^2.2.1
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

### 5. Optional iOS: fullscreen rotation

Add to `Info.plist` so fullscreen can rotate to landscape:

```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

### 6. Optional features that need native setup

| Feature | Setup |
|---|---|
| Notification / background playback (Android) | [Notification configuration](notificationconfiguration.md) |
| Background audio (iOS) | `UIBackgroundModes` -> `audio` in `Info.plist` |
| Picture in Picture | [Picture in Picture configuration](pictureinpictureconfiguration.md) |
| DRM | [DRM configuration](drmconfiguration.md) |
