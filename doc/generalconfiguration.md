## General configuration

`BetterPlayerConfiguration` holds player-wide options. Pass it as the first argument of
`BetterPlayerController`.

```dart
final controller = BetterPlayerController(
  const BetterPlayerConfiguration(
    aspectRatio: 16 / 9,
    autoPlay: true,
    looping: true,
    fullScreenByDefault: false,
  ),
  betterPlayerDataSource: dataSource,
);
```

Nested configurations: `controlsConfiguration` ([controls](controlsconfiguration.md)),
`subtitlesConfiguration` ([subtitles](subtitlesconfiguration.md)), `translations`
([translations](translationsconfiguration.md)).

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `autoPlay` | `bool` | `false` | Play the video as soon as it's displayed |
| `startAt` | `Duration?` | `null` | Start video at a certain position |
| `looping` | `bool` | `false` | Whether or not the video should loop |
| `errorBuilder` | `Widget Function(BuildContext context, String? errorMessage)?` | `null` | When the video playback runs  into an error, you can build a custom error message. |
| `aspectRatio` | `double?` | `null` | The Aspect Ratio of the Video. Important to get the correct size of the video!  Will fallback to fitting within the space allowed. |
| `aspectRatioIOS` | `AspectRatioTypeIOS?` | `AspectRatioTypeIOS.fill` |  |
| `placeholder` | `Widget?` | `null` | The placeholder is displayed underneath the Video before it is initialized or played. |
| `showPlaceholderUntilPlay` | `bool` | `false` | Should the placeholder be shown until play is pressed |
| `placeholderOnTop` | `bool` | `true` | Placeholder position of player stack. If false, then placeholder will be displayed on the bottom, so user need to hide it manually. Default is true. |
| `overlay` | `Widget?` | `null` | A widget which is placed between the video and the controls |
| `fullScreenByDefault` | `bool` | `false` | Defines if the player will start in fullscreen when play is pressed |
| `allowedScreenSleep` | `bool` | `true` | Defines if the player will sleep in fullscreen or not |
| `fullScreenAspectRatio` | `double?` | `null` | Defines aspect ratio which will be used in fullscreen |
| `deviceOrientationsOnFullScreen` | `List<DeviceOrientation>` | `const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]` | Defines the set of allowed device orientations on entering fullscreen |
| `systemOverlaysAfterFullScreen` | `List<SystemUiOverlay>` | `SystemUiOverlay.values` | Defines the system overlays visible after exiting fullscreen |
| `deviceOrientationsAfterFullScreen` | `List<DeviceOrientation>` | `const [ DeviceOrientation.portraitUp, DeviceOrientation.portraitDown, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight, ]` | Defines the set of allowed device orientations after exiting fullscreen |
| `routePageBuilder` | `BetterPlayerRoutePageBuilder?` | `null` | Defines a custom RoutePageBuilder for the fullscreen |
| `eventListener` | `void Function(BetterPlayerEvent)?` | `null` | Defines a event listener where video player events will be send |
| `subtitlesConfiguration` | `BetterPlayerSubtitlesConfiguration` | `const BetterPlayerSubtitlesConfiguration()` | Defines subtitles configuration |
| `controlsConfiguration` | `BetterPlayerControlsConfiguration` | `const BetterPlayerControlsConfiguration()` | Defines controls configuration |
| `fit` | `BoxFit` | `BoxFit.fill` | Defines fit of the video, allows to fix video stretching, see possible values here: https://api.flutter.dev/flutter/painting/BoxFit-class.html |
| `rotation` | `double` | `0` | Defines rotation of the video in degrees. Default value is 0. Can be 0, 90, 180, 270. Angle will rotate only video box, controls will be in the same place. |
| `playerVisibilityChangedBehavior` | `void Function(double visibilityFraction)?` | `null` | Defines function which will react on player visibility changed |
| `translations` | `List<BetterPlayerTranslations>?` | `null` | Defines translations used in player. If null, then default english translations will be used. |
| `autoDetectFullscreenDeviceOrientation` | `bool` | `false` | Defines if player should auto detect full screen device orientation based on aspect ratio of the video. If aspect ratio of the video is < 1 then video will played in full screen in portrait mode. If aspect ratio is >= 1 then video will be played horizontally. If this parameter is true, then [deviceOrientationsOnFullScreen] and [fullScreenAspectRatio] value will be ignored. |
| `autoDetectFullscreenAspectRatio` | `bool` | `false` | Defines if player should auto detect full screen aspect ration of the video. If [deviceOrientationsOnFullScreen] is true this is done automaticaly also. |
| `handleLifecycle` | `bool` | `true` | Defines flag which enables/disables lifecycle handling (pause on app closed, play on app resumed). Default value is true. |
| `autoDispose` | `bool` | `true` | Defines flag which enabled/disabled auto dispose of [BetterPlayerController] on [BetterPlayer] dispose. When it's true and [BetterPlayerController] instance has been attached to [BetterPlayer] widget and dispose has been called on [BetterPlayer] instance, then [BetterPlayerController] will be disposed. Default value is true. |
| `expandToFill` | `bool` | `true` | Flag which causes to player expand to fill all remaining space. Set to false to use minimum constraints |
| `useRootNavigator` | `bool` | `false` | Flag which causes to player use the root navigator to open new pages. Default value is false. |
