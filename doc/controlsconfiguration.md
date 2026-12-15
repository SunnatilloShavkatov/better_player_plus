## Controls configuration

`BetterPlayerControlsConfiguration` customizes the control UI. Set it in
`BetterPlayerConfiguration.controlsConfiguration`.

```dart
const BetterPlayerConfiguration(
  controlsConfiguration: BetterPlayerControlsConfiguration(
    textColor: Colors.black,
    iconsColor: Colors.black,
    enableFullscreen: false,
  ),
);
```

Platform theme: `playerTheme` is `BetterPlayerTheme.material` (default on Android),
`cupertino` (default on iOS) or `custom`. Set `custom` together with `customControlsBuilder`:

```dart
BetterPlayerControlsConfiguration(
  playerTheme: BetterPlayerTheme.custom,
  customControlsBuilder: (controller, onPlayerVisibilityChanged, controlsConfiguration) {
    return MyControls(controller: controller);
  },
)
```

Hide the controls completely with `showControls: false`.

Change the configuration at runtime:

```dart
controller.setBetterPlayerControlsConfiguration(
  const BetterPlayerControlsConfiguration(overflowModalColor: Colors.amber),
);
```

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `controlBarColor` | `Color` | `Colors.black87` | Color of the control bars |
| `textColor` | `Color` | `Colors.white` | Color of texts |
| `iconsColor` | `Color` | `Colors.white` | Color of icons |
| `playIcon` | `IconData` | `Icons.play_arrow_outlined` | Icon of play |
| `pauseIcon` | `IconData` | `Icons.pause_outlined` | Icon of pause |
| `muteIcon` | `IconData` | `Icons.volume_up_outlined` | Icon of mute |
| `unMuteIcon` | `IconData` | `Icons.volume_off_outlined` | Icon of unmute |
| `fullscreenEnableIcon` | `IconData` | `Icons.fullscreen_outlined` | Icon of fullscreen mode enable |
| `fullscreenDisableIcon` | `IconData` | `Icons.fullscreen_exit_outlined` | Icon of fullscreen mode disable |
| `skipBackIcon` | `IconData` | `Icons.replay_10_outlined` | Cupertino only icon, icon of skip |
| `skipForwardIcon` | `IconData` | `Icons.forward_10_outlined` | Cupertino only icon, icon of forward |
| `enableFullscreen` | `bool` | `true` | Flag used to enable/disable fullscreen |
| `enableMute` | `bool` | `true` | Flag used to enable/disable mute |
| `enableProgressText` | `bool` | `true` | Flag used to enable/disable progress texts |
| `enableProgressBar` | `bool` | `true` | Flag used to enable/disable progress bar |
| `enableProgressBarDrag` | `bool` | `true` | Flag used to enable/disable progress bar drag |
| `enablePlayPause` | `bool` | `true` | Flag used to enable/disable play-pause |
| `enableSkips` | `bool` | `true` | Flag used to enable skip forward and skip back |
| `progressBarPlayedColor` | `Color` | `Colors.white` | Progress bar played color |
| `progressBarHandleColor` | `Color` | `Colors.white` | Progress bar circle color |
| `progressBarBufferedColor` | `Color` | `Colors.white70` | Progress bar buffered video color |
| `progressBarBackgroundColor` | `Color` | `Colors.white60` | Progress bar background color |
| `controlsHideTime` | `Duration` | `const Duration(milliseconds: 300)` | Time to hide controls |
| `customControlsBuilder` | `Widget Function( BetterPlayerController controller, void Function({required bool visibility}) onPlayerVisibilityChanged, BetterPlayerControlsConfiguration controlsConfiguration, )?` | `null` | Parameter used to build custom controls |
| `playerTheme` | `BetterPlayerTheme?` | `null` | Parameter used to change theme of the player |
| `showControls` | `bool` | `true` | Flag used to show/hide controls |
| `showControlsOnInitialize` | `bool` | `true` | Flag used to show controls on init |
| `controlBarHeight` | `double` | `48.0` | Control bar height |
| `liveTextColor` | `Color` | `Colors.red` | Live text color; |
| `enableOverflowMenu` | `bool` | `true` | Flag used to show/hide overflow menu which contains playback, subtitles, qualities options. |
| `enablePlaybackSpeed` | `bool` | `true` | Flag used to show/hide playback speed |
| `enableSubtitles` | `bool` | `true` | Flag used to show/hide subtitles |
| `enableQualities` | `bool` | `true` | Flag used to show/hide qualities |
| `enablePip` | `bool` | `true` | Flag used to show/hide PiP mode |
| `enableRetry` | `bool` | `true` | Flag used to enable/disable retry feature |
| `enableAudioTracks` | `bool` | `true` | Flag used to show/hide audio tracks |
| `overflowMenuCustomItems` | `List<BetterPlayerOverflowMenuItem>` | `const []` | Custom items of overflow menu |
| `overflowMenuIcon` | `IconData` | `Icons.more_vert_outlined` | Icon of the overflow menu |
| `pipMenuIcon` | `IconData` | `Icons.picture_in_picture_outlined` | Icon of the PiP menu |
| `playbackSpeedIcon` | `IconData` | `Icons.shutter_speed_outlined` | Icon of the playback speed menu item from overflow menu |
| `subtitlesIcon` | `IconData` | `Icons.closed_caption_outlined` | Icon of the subtitles menu item from overflow menu |
| `qualitiesIcon` | `IconData` | `Icons.hd_outlined` | Icon of the qualities menu item from overflow menu |
| `audioTracksIcon` | `IconData` | `Icons.audiotrack_outlined` | Icon of the audios menu item from overflow menu |
| `overflowMenuIconsColor` | `Color` | `Colors.black` | Color of overflow menu icons |
| `forwardSkipTimeInMilliseconds` | `int` | `10000` | Time which will be used once user uses forward |
| `backwardSkipTimeInMilliseconds` | `int` | `10000` | Time which will be used once user uses backward |
| `loadingColor` | `Color` | `Colors.white` | Color of default loading indicator |
| `loadingWidget` | `Widget?` | `null` | Widget which can be used instead of default progress |
| `backgroundColor` | `Color` | `Colors.black` | Color of the background, when no frame is displayed. |
| `overflowModalColor` | `Color` | `Colors.white` | Color of the bottom modal sheet used for overflow menu items. |
| `overflowModalTextColor` | `Color` | `Colors.black` | Color of text in bottom modal sheet used for overflow menu items. |

Related: [custom overflow menu item](customelementinoverflowmenu.md),
[enable/disable controls](enabledisablecontrols.md), [translations](translationsconfiguration.md).
