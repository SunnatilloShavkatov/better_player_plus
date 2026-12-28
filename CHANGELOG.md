## 2.4.1

**Maintenance**

* Web: removed a lint ignore comment that newer Dart versions report as unnecessary
* iOS: renamed the internal platform view type to `uz.plugin.better_player_plus/player_view`
* Updated the package description, README and docs

## 2.4.0

**Features**

* Web support: MP4 and HLS (with hls.js, or natively in Safari), quality and audio tracks, subtitles, fullscreen, Picture in Picture. No DRM, DASH, caching or notification controls
* macOS support (12.0+, Swift Package Manager): MP4 and HLS with AVPlayer. No DRM, DASH, caching, notification controls or Picture in Picture

**Fixes**

* The controls no longer throw `Cannot add new events after calling close` when their hide animation ends after the controller is disposed
* HLS/DASH playlist and subtitle downloads with an HTTP error status are reported as errors, their body is no longer parsed
* The log of a failed playlist download no longer contains the query of the URL

## 2.3.0

**Fixes**

* Android: playback resumes after rebuffering; the plugin no longer pauses the player when the buffer runs empty
* iOS: a cached (`useCache`) video is downloaded to a file and played from it instead of being kept in memory. Videos cached by earlier versions are downloaded again

**Performance**

* While playing, the position is requested without overlapping calls, listeners are notified at most once per update and only when the position changed, and the absolute position is requested rarely for streams without one

**Maintenance**

* Upgraded Android Media3 dependencies from 1.11.1 to 1.11.2
* iOS: removed the `Cache` Swift package dependency

## 2.2.2

**Documentation**

* Added `llms.txt`: how AI coding agents install and use `better_player_plus` (API map, recipes, mistakes to avoid); it ships with the package

**Maintenance**

* Bumped `path_provider` to `^2.1.7` and `analysis_lints` to `^1.2.2` (package and example app)

## 2.2.1

**Documentation**

* Rewrote all pages in `doc/` and `README.md` for developers and AI agents; all links now point to `SunnatilloShavkatov/better_player_plus` and the fork origin is stated
* `README.md`: current requirements, install, quick start, API map and documentation index
* Added `doc/ai-agents.md`: compact API reference, recipes and gotchas
* `pubspec.yaml` `homepage` and `documentation` point to the repository
* Option tables in the configuration docs are now generated from the source (general, data source, controls, subtitles, cache, buffering, playlist) and match the current API
* Fixed outdated install steps (old package name and versions, Android SDK/Kotlin requirements) and dead links to the upstream repository
* Fixed examples: named boolean arguments (`setControlsEnabled(enabled:)`, `setControlsAlwaysVisible(controlsAlwaysVisible:)`, `setMixWithOthers(mixWithOthers:)`), `dispose(forceDispose: true)` for manual dispose, `BetterPlayerSubtitlesSource.single`, `asmsTrackNames`, and the null-safe playlist example
* Documented native setup for Picture in Picture and the `notificationChannelName` option

## 2.2.0

**Fixes**

* `VideoPlayerController` no longer throws `Bad state: Future already completed` when a repeated `initialized` event arrives for the same data source (#145)
* Cupertino controls: tapping the mute button before a video value is available no longer throws a null check error (#149)
* Retry and quality change started from the controls no longer produce uncaught async errors when the new source fails (#150)
* iOS: automatic Picture in Picture is only armed when `enablePip` is true, so `enablePip: false` no longer opens a PiP window when the app goes to the background (#152)
* A listener can now remove listeners or dispose the controller during an event without a `Concurrent modification during iteration` error (#160)

**Maintenance**

* Removed unnecessary `avoid_positional_boolean_parameters` ignore comments and replaced the deprecated `GlobalMaterialLocalizations` import in the example app

## 2.1.0

**Breaking changes**

* Android: plugin package renamed from `uz.shs.better_player_plus` to `uz.plugin.better_player_plus` (namespace, Maven group and Kotlin package). Update any ProGuard/R8 rules or native code that references the old package
* iOS: CocoaPods support removed; the plugin is Swift Package Manager only. Enable SPM with `flutter config --enable-swift-package-manager` (and remove the plugin's pod from your `Podfile` if you still use CocoaPods for other plugins). The `Cache` 6.x dependency, privacy manifest and iOS 15.0 minimum are declared in `ios/better_player_plus/Package.swift`
* iOS: removed the unused `BetterPlayerPlugin.h`/`.m` Objective-C files and the empty `ios/Assets` folder

**Fixes**

* iOS: `clearCache`, `preCache` and `stopPreCache` no longer throw `MissingPluginException`; they are handled before the player lookup, as on Android (#144)
* Material and Cupertino controls no longer call `setState` after dispose when the fullscreen button is pressed twice quickly (#146)
* Progress bar can seek back to 0:00; dragging past the left edge now seeks to the start (Material and Cupertino) (#147)
* Position and duration labels use tabular figures, so the controls no longer jitter while the time changes (#148)
* iOS: the stall check no longer loops and freezes the app when AVPlayer refuses to resume with a full buffer; after 3 attempts the player is paused (#153)
* HLS: an empty or non-200 master playlist is rejected instead of throwing `RangeError` (#157)
* iOS: restoring from Picture in Picture waits until the player view is on screen and always completes, so the PiP window no longer flies onto nothing or hangs (#159)
* Subtitles: a WEBVTT header block or a malformed timestamp no longer throws `RangeError`/`TypeError` and stops all subtitles from loading
* HLS: a subtitle rendition that returns a master playlist is skipped instead of throwing `TypeError`
* Token DRM: the `Authorization` header is no longer written into the caller's `headers` map (a `const` map threw `UnsupportedError`)
* Playlist: `setupDataSourceList` no longer adds duplicate listeners that made the playlist skip items; `setupDataSource` rejects an index equal to the list length
* Segmented ASMS subtitles keep loading after a failed segment request
* Errors that are not a `PlatformException` are now stored in `errorDescription`
* Android: a URL without a file extension (or with several dots) no longer crashes when detecting the content type
* Android: closing the activity from Picture in Picture no longer crashes with a `NullPointerException`
* Android: pre-cache requests now send their headers (previously every header was dropped)
* Android: the foreground service no longer leaks a WiFi lock or wake lock each time a new source starts
* Android: a disposed player no longer stays in memory while a notification image worker is pending; the image file is written into the cache directory and its stream is closed
* Android: pre-cache and image worker logs no longer contain the full URL
* iOS: a cached URL without a scheme falls back to a normal player item instead of crashing with `fatalError`
* iOS: an HTTP error response (4xx/5xx) is no longer played or cached as the video
* iOS: cache download callbacks run on the main queue, fixing a data race that could crash while seeking
* iOS: the notification time observer is removed when another player starts, so the player is released after dispose; now-playing artwork is updated on the main thread

**Changes**

* Added tests for seeking to the start with the progress bar and for an empty HLS master playlist
* Example app: Android package and iOS bundle ID renamed to `uz.plugin.better_player_example` and `uz.plugin.betterPlayerPlus`
* Added tests for malformed subtitle cues and token DRM with `const` headers

## 2.0.1

**Fixes**

* Next-video countdown: only the badge is tappable now (Material and Cupertino controls). Previously the whole player area was clickable during the countdown and tapping anywhere skipped to the next video
* `skipForward` no longer throws when the video duration is unknown
* Pending seek position is reset when the data source changes, so a shorter next video no longer appears stuck at or past its end
* `showPlaceholderUntilPlay`: a paused source change no longer hides the video; it is hidden only while waiting for play is requested

**Changes**

* Updated dependencies: `material_ui` to ^1.8.0, `cupertino_ui` to ^1.1.4, `wakelock_plus` to ^1.8.2
* Added placeholder regression tests (`test/better_player_placeholder_test.dart`)

## 2.0.0

**Breaking changes**

* Minimum SDK raised to Dart `>=3.13.0` and Flutter `>=3.47.0`
* Minimum iOS deployment target raised from 13.0 to 15.0 (podspec and Swift Package)
* Material and Cupertino widgets now come from the `material_ui` and `cupertino_ui` packages instead of `package:flutter/material.dart` / `package:flutter/cupertino.dart`
* Codebase migrated to Dart 3.13 primary constructor syntax

**Changes**

* Upgraded Android Media3 dependencies to 1.11.1
* Upgraded `wakelock_plus` to ^1.8.1 and `flutter_widget_from_html_core` to ^0.17.4
* Example app now targets iOS 15.0
* Fixed iOS stall check resuming a player that was paused while it was still buffering (a pause landing in the first second of playback was undone, and looping videos kept streaming off screen)
* iOS now honours `BetterPlayerBufferingConfiguration.maxBufferMs` through `AVPlayerItem.preferredForwardBufferDuration` when a bounded value is passed; the default keeps AVFoundation's own behaviour

## 1.4.1

* Added support for Built-in Kotlin on Android (AGP 9.0+) while maintaining full backward compatibility with Flutter 3.41.0+ and AGP < 9 (#128)
* Fixed iOS native player memory leak on dispose: unregister `dataSourceDict`, break FlutterEventChannel retain cycle, detach player layers, and clean up notification center (#129)
* Fixed iOS latent KVO crash on deallocation: weakly track `observedItem` to safely unregister observers, and ensure observers are removed before `currentItem` checks in `clear()` (#129)
* Preserved iOS background transition notification handler when playback ends or loops (#129)
* Upgraded Android Media3 dependencies to 1.11.0

## 1.4.0

* Inlined and modernized `visibility_detector` to remove the unmaintained external dependency and prevent Flutter/Dart version conflicts
* Fixed static analysis issue (`prefer_if_elements_to_conditional_expressions`) restoring full 160/160 pub points
* Optimized Android native dependencies by removing unused `media3-datasource-cronet`, `media3-session`, and obsolete artifacts
* Added Android R8 / Proguard consumer rules (`consumer-rules.pro`) for safe and effective release shrinking
* Fixed Android Activity memory leak on detachment (`onDetachedFromActivity`)
* Fixed potential event queue leak on player disposal in Android (`BetterPlayer.kt`)
* Hardened `BetterPlayerListVideoPlayer` against race conditions during fast list scrolling/disposal
* Optimized package archive size on pub.dev by excluding heavy example native runners and test media in `.pubignore`

## 1.3.5

* Fixed Android hardware decoder failure by adding software decoder fallback (thanks @ZhaosongRen)
* Fixed Android play/pause notification state not syncing from native player changes (thanks @mmeshrif)
* Fixed `NullPointerException` in `_BetterPlayerVideoFitWidgetState.dispose` and unassigned ClearKey `DrmSessionManager` on Android (thanks @vivek995378)
* Fixed Simplified Chinese translations (thanks @zs)

## 1.3.4

* Fixed iOS build error: duplicate `BetterPlayerPlugin` interface definition caused by CocoaPods exposing ObjC header alongside Swift-generated header; excluded `BetterPlayerPlugin.h/m` from podspec source files
* Fixed iOS Profile build configuration missing `Profile.xcconfig`, causing CocoaPods base config conflict
* Fixed Android example `build.gradle.kts` missing `org.jetbrains.kotlin.android` plugin, causing unresolved `kotlin { compilerOptions }` block

## 1.3.3

* Fixed iOS podspec version mismatch (was stuck at `1.3.0`), now synced with `pubspec.yaml`
* Fixed initial track setup not awaiting `setTrack`, which could race with data source setup

## 1.3.2

* Fixed iOS HLS playback with `useCache: true` for modern fMP4/CMAF streams (`#EXT-X-MAP`, `.m4s`, external audio renditions) by playing HLS directly through `AVURLAsset` instead of the localhost reverse proxy
* Fixed iOS Swift compile errors: aligned `Cache` dependency to 6.x for both CocoaPods and SPM (Cache 7.x is not published on CocoaPods) and restored the `AVURLAssetHTTPHeaderFieldsKey` string literal
* Fixed player layout not refreshing after manual HLS/DASH quality track switch: `setTrack` now updates the reported video size and emits a `changedTrack` controller event
* Fixed duplicate `@interface BetterPlayerPlugin` definition in the iOS plugin header
* Hardened iOS HLS header conversion with typed `String`/`NSNumber` handling
* Removed unused `HLSCachingReverseProxyServer`, `GCDWebServer` and `PINCache` dependencies from the iOS podspec
* Optimized iOS BoxFit handling with scheduled application
* `CacheManager.setup()` is now a deprecated no-op on iOS (no HLS proxy setup needed)

## 1.3.1

* Updated iOS dependencies and cleaned up stale SPM `Package.resolved` pins
* Minor cleanup in `better_player_with_controls.dart`

## 1.3.0

* Added iOS Swift Package Manager (SPM) support
* Added `Package.swift` to support native SPM integration
* Migrated iOS plugin source files from `Classes/` to `better_player_plus/Sources/better_player_plus/` for SPM compatibility
* Cleaned up legacy CocoaPods integration from the iOS example project for smoother SPM-based builds

## 1.2.1

* Fixed MissingPluginException for `setAspectRatio` on Android by guarding the call with `Platform.isIOS`

## 1.2.0

* Dart SDK updated → 3.11.0, Flutter SDK updated → 3.41.0
* Android Media3 updated → 1.10.0
* Fixed controlsVisibilityStream feedback loop by guarding against duplicate state updates
* Fixed controlsVisibilityStream not emitting when UI auto-hides
* Fixed aspect ratio issues for iOS AVPlayer
* Fixed audio track override not being cleared before applying a new one
* Preserved iOS playback speed across player actions (seek, pause, resume)
* Fixed HLS parsing for default audio source selection in HLS streams
* Added iOS wakelock (disable auto-sleep) support during playback
* Resolved all dart analyze warnings and errors (zero issues)

## 1.1.5

* Fixed error in WebVTT file parser for subtitle handling
* Fixed issue where 'hideFullscreen' event was not fired when exiting fullscreen mode
* Improved subtitle parsing reliability and error handling

## 1.1.4

* Added custom controls configuration feature for enhanced player customization
* Fixed Android Kotlin build errors and compatibility issues
* Fixed player reference usage when accessing DRM, timeline, and video format
* Improved DrmSessionManagerProvider initialization with safe let expressions
* Enhanced video format access with proper null safety guards
* Minor code improvements and optimizations

## 1.1.3

* Documentation improvements with enhanced README formatting and structure
* Added LinkedIn contact information for Flutter-related inquiries
* Code cleanup: Removed unnecessary TODO comments
* Improved text readability and formatting throughout documentation
* Minor version bump with maintenance updates

## 1.1.2

* Fixed missing type annotation in method_channel_video_player.dart
* Updated iOS podspec metadata with proper project information
* Fixed example app dependency version constraints
* Improved code quality and static analysis compliance
* Enhanced project documentation and version consistency

## 1.1.1

* iOS implementation migrated from Objective-C to Swift
* Fixed Swift compiler errors and deprecated API usage
* Removed deprecated GLKit dependency
* Updated UIApplication.keyWindow usage for iOS 13+ compatibility
* Improved plugin registration with proper Objective-C bridging
* Enhanced code maintainability and modern iOS development practices
* Special thanks to Cursor AI for assistance with the migration

## 1.1.0

* Flutter SDK updated → 3.35.0
* Dart SDK updated → 3.9.0
* Gradle updated → 8.13.0
* Kotlin Gradle Plugin updated → 2.2.20
* Android Media3 Player updated → 1.8.0
* Minimum iOS version raised to → 13
* Package updates and compatibility improvements

## 1.0.8

* package update

## 1.0.7

* package update

## 1.0.6

* package update.
* Kotlin version update to 1.9.22
* Media3 version update to 1.3.1
* gradle version update to 8.1.4
* targetSdkVersion update to 34

## 1.0.5

* package update

## 1.0.4

* ios player bug fix

## 1.0.3

* ExoPlayer migration Media3

## 1.0.2

* bug fix

## 1.0.1

* bug fix

## 1.0.0

* Initial release.
