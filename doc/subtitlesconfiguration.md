## Subtitles

Subtitles are supported from files, network and memory (SRT and WebVTT with HTML tags), and from
HLS/DASH streams.

### Subtitles source

Pass subtitles in `BetterPlayerDataSource.subtitles` (a list). Use `BetterPlayerSubtitlesSource.single`
for one subtitle:

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
  subtitles: BetterPlayerSubtitlesSource.single(
    type: BetterPlayerSubtitlesSourceType.network,
    url: 'https://example.com/subtitles.srt',
  ),
);
```

For a local file use `BetterPlayerSubtitlesSourceType.file` with a file path in `url`; for in-memory
text use `BetterPlayerSubtitlesSourceType.memory` with `content`.

Several subtitles for one video (the user picks one in the overflow menu):

```dart
BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  'https://example.com/master.m3u8',
  useAsmsSubtitles: true,
  subtitles: [
    BetterPlayerSubtitlesSource(
      type: BetterPlayerSubtitlesSourceType.network,
      name: 'EN',
      urls: ['https://example.com/en.srt'],
      selectedByDefault: true,
    ),
    BetterPlayerSubtitlesSource(
      type: BetterPlayerSubtitlesSourceType.network,
      name: 'DE',
      urls: ['https://example.com/de.srt'],
    ),
  ],
);
```

`BetterPlayerSubtitlesSource` options (`asms*` fields are filled automatically, do not set them):

| Option | Type | Default | Description |
|---|---|---|---|
| `type` | `BetterPlayerSubtitlesSourceType?` | `null` | Source type |
| `name` | `String?` | `'Default subtitles'` | Name of the subtitles, default value is "Default subtitles" |
| `urls` | `List<String?>?` | `null` | Url of the subtitles, used with file or network subtitles |
| `content` | `String?` | `null` | Content of subtitles, used when type is memory |
| `selectedByDefault` | `bool?` | `null` | Subtitles selected by default, without user interaction |
| `headers` | `Map<String, String>?` | `null` |  |
| `asmsIsSegmented` | `bool?` | `null` | Is ASMS segmented source (more than 1 subtitle file). This shouldn't be configured manually. |
| `asmsSegmentsTime` | `int?` | `null` | Max. time between segments in milliseconds. This shouldn't be configured manually. |
| `asmsSegments` | `List<BetterPlayerAsmsSubtitleSegment>?` | `null` | List of segments (start,end,url of the segment). This shouldn't be configured manually. |

Set `useAsmsSubtitles: false` in the data source to ignore subtitles embedded in HLS/DASH streams.
Switch subtitles at runtime with `controller.setupSubtitleSource(source)`.

### Appearance

`BetterPlayerSubtitlesConfiguration` styles the subtitle text. Set it in
`BetterPlayerConfiguration.subtitlesConfiguration`:

```dart
const BetterPlayerConfiguration(
  subtitlesConfiguration: BetterPlayerSubtitlesConfiguration(
    fontSize: 20,
    fontColor: Colors.green,
  ),
);
```

| Option | Type | Default | Description |
|---|---|---|---|
| `fontSize` | `double` | `14` | Subtitle font size |
| `fontColor` | `Color` | `Colors.white` | Subtitle font color |
| `outlineEnabled` | `bool` | `true` | Enable outline (border) of the text |
| `outlineColor` | `Color` | `Colors.black` | Color of the outline stroke |
| `outlineSize` | `double` | `2.0` | Outline stroke size |
| `fontFamily` | `String` | `'Roboto'` | Font family of the subtitle |
| `leftPadding` | `double` | `8.0` | Left padding of the subtitle |
| `rightPadding` | `double` | `8.0` | Right padding of the subtitle |
| `bottomPadding` | `double` | `20.0` | Bottom padding of the subtitle |
| `alignment` | `Alignment` | `Alignment.center` | Alignment of the subtitle |
| `backgroundColor` | `Color` | `Colors.transparent` | Background color of the subtitle |

### Current subtitle

The subtitle that is displayed right now is in `controller.renderedSubtitle`
(`BetterPlayerSubtitle?`).
