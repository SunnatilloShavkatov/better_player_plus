## Data source configuration

`BetterPlayerDataSource` describes one video. There are three types:

* `network`: play from a url
* `file`: play a local file (path in `url`)
* `memory`: play from bytes (`bytes` and `videoExtension` required)

```dart
final dataSource = BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
  headers: {'Authorization': 'Bearer <token>'},
  subtitles: BetterPlayerSubtitlesSource.single(
    type: BetterPlayerSubtitlesSourceType.network,
    url: 'https://example.com/subtitles.srt',
  ),
);
```

Named factories `BetterPlayerDataSource.network`, `.file` and `.memory` build the same object with
fewer arguments (note: on `.network` the alternative resolutions parameter is called `qualities`).

If the url has no valid extension, set `videoFormat` (`hls`, `dash`, `ss`, `other`) so the
native player picks the right media source.

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `type` | `BetterPlayerDataSourceType` | required | Type of source of video |
| `url` | `String` | required | Url of the video |
| `subtitles` | `List<BetterPlayerSubtitlesSource>?` | `null` | Subtitles configuration |
| `liveStream` | `bool?` | `false` | Flag to determine if current data source is live stream |
| `headers` | `Map<String, String>?` | `null` | Custom headers for player |
| `useAsmsSubtitles` | `bool?` | `true` | Should player use hls / dash subtitles (ASMS - Adaptive Streaming Media Sources). |
| `useAsmsTracks` | `bool?` | `true` | Should player use hls tracks |
| `useAsmsAudioTracks` | `bool?` | `true` | Should player use hls /das audio tracks |
| `asmsTrackNames` | `List<String>?` | `null` | List of strings that represents tracks names. If empty, then better player will choose name based on track parameters |
| `resolutions` | `Map<String, String>?` | `null` | Optional, alternative resolutions for non-hls/dash video. Used to setup different qualities for video. Data should be in given format: {"360p": "url", "540p": "url2" } |
| `cacheConfiguration` | `BetterPlayerCacheConfiguration?` | `null` | Optional cache configuration, used only for network data sources |
| `bytes` | `List<int>?` | `null` | List of bytes, used only in memory player |
| `notificationConfiguration` | `BetterPlayerNotificationConfiguration?` | `const BetterPlayerNotificationConfiguration(showNotification: false)` | Configuration of remote controls notification |
| `overriddenDuration` | `Duration?` | `null` | Duration which will be returned instead of original duration |
| `videoFormat` | `BetterPlayerVideoFormat?` | `null` | Video format hint when data source url has not valid extension. |
| `videoExtension` | `String?` | `null` | Extension of video without dot. |
| `drmConfiguration` | `BetterPlayerDrmConfiguration?` | `null` | Configuration of content protection |
| `placeholder` | `Widget?` | `null` | Placeholder widget which will be shown until video load or play. This placeholder may be useful if you want to show placeholder before each video in playlist. Otherwise, you should use placeholder from BetterPlayerConfiguration. |
| `bufferingConfiguration` | `BetterPlayerBufferingConfiguration` | `const BetterPlayerBufferingConfiguration()` | Configuration of video buffering. Currently only supported in Android platform. |

Related pages: [subtitles](subtitlesconfiguration.md), [cache](cacheconfiguration.md),
[buffering](bufferingconfiguration.md), [notification](notificationconfiguration.md),
[DRM](drmconfiguration.md), [resolutions](resolutionsofvideo.md),
[overridden duration](overriddenduration.md).
