## Translations configuration

Provide texts for other languages with `BetterPlayerTranslations` in
`BetterPlayerConfiguration.translations`.

```dart
BetterPlayerConfiguration(
  translations: [
    BetterPlayerTranslations(
      languageCode: 'uz',
      generalDefaultError: 'Video ijro etilmadi',
      generalNone: "Yo'q",
      generalDefault: 'Standart',
      generalRetry: 'Qayta urinish',
      playlistLoadingNextVideo: 'Keyingi video yuklanmoqda',
      controlsLive: 'JONLI',
      controlsNextVideoIn: 'Keyingi video',
      overflowMenuPlaybackSpeed: 'Tezlik',
      overflowMenuSubtitles: 'Subtitrlar',
      overflowMenuQuality: 'Sifat',
      overflowMenuAudioTracks: 'Audio',
      qualityAuto: 'Avto',
    ),
  ],
)
```

Built-in languages: English (default), Polish (`pl`), Chinese (`zh`), Hindi (`hi`), Arabic (`ar`),
Turkish (`tr`), Vietnamese (`vi`) and Spanish (`es`). Without your own translations the built-in one that
matches the device locale is used, otherwise English. Set up Flutter
[localization](https://docs.flutter.dev/ui/internationalization) in your app first.

Options (all `String`):

| Option | Default | Used for |
|---|---|---|
| `languageCode` | `'en'` | Language code, e.g. `pl` |
| `generalDefaultError` | `"Video can't be played"` | Error text |
| `generalNone` | `'None'` | "None" item (subtitles) |
| `generalDefault` | `'Default'` | "Default" item |
| `generalRetry` | `'Retry'` | Retry button |
| `playlistLoadingNextVideo` | `'Loading next video'` | Playlist loading text |
| `controlsLive` | `'LIVE'` | Live stream label |
| `controlsNextVideoIn` | `'Next video in'` | Playlist countdown |
| `overflowMenuPlaybackSpeed` | `'Playback speed'` | Overflow menu item |
| `overflowMenuSubtitles` | `'Subtitles'` | Overflow menu item |
| `overflowMenuQuality` | `'Quality'` | Overflow menu item |
| `overflowMenuAudioTracks` | `'Audio'` | Overflow menu item |
| `qualityAuto` | `'Auto'` | Automatic quality label |
