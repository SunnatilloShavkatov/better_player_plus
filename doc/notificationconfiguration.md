## Notification configuration

<table>
  <tr>
    <td><img width="250px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/android_notification.png"></td>
    <td><img width="250px" src="https://raw.githubusercontent.com/SunnatilloShavkatov/better_player_plus/master/media/ios_notification.png"></td>
  </tr>
</table>

A media notification with play/pause and seek buttons is configured per data source with
`BetterPlayerNotificationConfiguration`.

```dart
final dataSource = BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
  notificationConfiguration: const BetterPlayerNotificationConfiguration(
    showNotification: true,
    title: 'Elephant dream',
    author: 'Some author',
    imageUrl: 'https://example.com/cover.jpg', // network url or local file
    activityName: 'MainActivity',
  ),
);
```

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `showNotification` | `bool?` | `null` | Is player controls notification enabled |
| `title` | `String?` | `null` | Title of the given data source, used in controls notification |
| `author` | `String?` | `null` | Author of the given data source, used in controls notification |
| `imageUrl` | `String?` | `null` | Image of the video, used in controls notification |
| `notificationChannelName` | `String?` | `null` | Name of the notification channel. Used only in Android. |
| `activityName` | `String?` | `null` | Name of activity used to open application from notification. Used only in Android. |

With `showNotification: true` and no `title`/`author` the notification is empty. If several players
exist, the last one is controlled by the notification. The notification appears after the first play.

To keep playing after the app goes to the background, set `handleLifecycle: false` in
`BetterPlayerConfiguration`.

### Android: background playback

With `showNotification: true` the plugin starts a foreground service
(`FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK`) so the stream survives Doze mode (Android 16+). The plugin
manifest declares `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `WAKE_LOCK` and its
service; the manifest merger adds them to your app. The service stops when the player is disposed, all
players are cleared or the plugin is detached from the engine.

To remove leftover notifications when the app task is killed, add a small service to your app, as the
example does: declare it in `AndroidManifest.xml` with
`android:foregroundServiceType="mediaPlayback"` and implement `onTaskRemoved` to cancel the
notification. See [`BetterPlayerService.kt`](https://github.com/SunnatilloShavkatov/better_player_plus/blob/master/example/android/app/src/main/kotlin/uz/plugin/better_player_example/BetterPlayerService.kt)
and the [example page](https://github.com/SunnatilloShavkatov/better_player_plus/blob/master/example/lib/pages/notification_player_page.dart).

### iOS

Enable `UIBackgroundModes` -> `audio` in `Info.plist` for playback in the background.
