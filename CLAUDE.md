# CLAUDE.md — better_player_plus

`better_player_plus` is an advanced video player plugin for Flutter based on `video_player` and inspired by Chewie and Better Player. It supports caching, DRM, HLS, DASH, subtitles, notification controls, Picture-in-Picture (PiP), background playback, and custom playlists.

## 🏗 Project Architecture

- **Dart Plugin (`lib/`)**: Public API, player controllers (`BetterPlayerController`), configuration objects, UI components, subtitles, and notification listeners.
- **Android Plugin (`android/`)**:
  - Namespace: `uz.plugin.better_player_plus`
  - Engine: AndroidX Media3 (`1.11.2`)
  - Target/Compile SDK: `compileSdk = 36`, `minSdk = 24`
  - Compatibility: Java 17 (`sourceCompatibility` & `targetCompatibility = JavaVersion.VERSION_17`, `JvmTarget.JVM_17`)
  - AGP Compatibility: Supports both AGP < 9 (conditional KGP plugin) and AGP 9.0+ (Built-in Kotlin).
- **iOS Plugin (`ios/`)**:
  - Engine: Native AVPlayer, AVPlayerViewController, AVPlayerItem
  - Written in: Swift (`ios/better_player_plus/Sources/better_player_plus/`)
  - Swift Package Manager only (no CocoaPods): `ios/better_player_plus/Package.swift`
  - Cache: progressive videos are downloaded to plain files (`VideoFileStorage`), never held in memory; no remote Swift packages
- **macOS Plugin (`macos/`)**: AVPlayer frames through `AVPlayerItemVideoOutput` into a Flutter texture, macOS 12.0+, Swift Package Manager only. No DRM, cache, notifications or PiP.
- **Web Plugin (`lib/better_player_plus_web.dart`, `lib/src/web/`)**: `<video>` element, HLS through the app's hls.js. Code outside `lib/src/web/` must not import `dart:io` directly; use `lib/src/io/platform_io.dart`.
- **Example App (`example/`)**:
  - Showcase application demonstrating player configurations, playlists, caching, and custom controls.

---

## ⚠️ Critical Non-Negotiable Rules

### 1. Synchronized 2-File Versioning
Whenever the plugin version changes, you **MUST** update both files to the exact same version string, and document the changes in `CHANGELOG.md`:
1. `pubspec.yaml` -> `version: X.Y.Z`
2. `android/build.gradle.kts` -> `version = "X.Y.Z"`
3. `CHANGELOG.md` -> Add `## X.Y.Z` section detailing the changes.

*Verification command*: `bash .claude/hooks/check-versions.sh`

### 2. Flutter SDK Compatibility
- The `pubspec.yaml` constraints are `sdk: ">=3.13.0 <4.0.0"` and `flutter: ">=3.47.0"`. Do NOT raise them without the maintainer's approval, and do not use APIs newer than Flutter 3.47.0.

### 3. Android Kotlin Gradle Plugin (KGP) & Built-in Kotlin
In `android/build.gradle.kts`:
- Do NOT unconditionally apply `id("org.jetbrains.kotlin.android")`.
- Keep the conditional AGP check:
  ```kotlin
  val agpMajor = com.android.Version.ANDROID_GRADLE_PLUGIN_VERSION.substringBefore('.').toInt()
  if (agpMajor < 9) {
      apply(plugin = "org.jetbrains.kotlin.android")
  }
  ```
- Target Java 17 (`JavaVersion.VERSION_17`).

### 4. iOS Memory Management & Lifecycle
- Prevent retain cycles: Always use `[weak self]` in closures, notification observers, and delegates.
- Differentiate `clear()` vs `dispose()`:
  - `clear()` is for resetting or switching media streams without destroying the player instance or platform channels.
  - `dispose()` must completely release AVPlayer, detach player layers, remove all observers (`NotificationCenter` & KVO), and nullify `eventChannel`/`eventSink`.
- Prevent KVO dealloc crashes:
  - Track observed AVPlayerItem using `private weak var observedItem: AVPlayerItem?`.
  - Always call `removeObservers()` safely and unregister before discarding the player item.

### 5. Pub.dev Code Quality
- Ensure 160/160 pub points:
  - No analysis warnings (`analysis_options.yaml`).
  - Keep `.pubignore` up to date to exclude heavy example runners and test media.

---

## 🛠 Useful Commands

```bash
# Verify version synchronization
bash .claude/hooks/check-versions.sh

# Dart static analysis
flutter analyze

# Format Dart code
dart format .

# Run tests
flutter test

# Run the web player tests
flutter test --platform chrome test/web

# Run example app
cd example && flutter run
```
