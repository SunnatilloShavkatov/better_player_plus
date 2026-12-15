## Cache configuration

`BetterPlayerCacheConfiguration` enables caching for **network** data sources. Set it in
`BetterPlayerDataSource.cacheConfiguration`.

```dart
final dataSource = BetterPlayerDataSource(
  BetterPlayerDataSourceType.network,
  "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
  cacheConfiguration: const BetterPlayerCacheConfiguration(
    useCache: true,
    preCacheSize: 10 * 1024 * 1024,
    maxCacheSize: 100 * 1024 * 1024,
    maxCacheFileSize: 10 * 1024 * 1024,
    key: 'big-buck-bunny', // reuse cached data between app sessions
  ),
);
```

Options:

| Option | Type | Default | Description |
|---|---|---|---|
| `useCache` | `bool` | `false` | Enable cache for network data source |
| `maxCacheSize` | `int` | `10 * 1024 * 1024` | The maximum cache size to keep on disk in bytes. This value is used only when first video access. cache. This value is used for all players within your app. It can't be changed during app work. Android only option. |
| `maxCacheFileSize` | `int` | `10 * 1024 * 1024` | The maximum size of each individual file in bytes. Android only option. |
| `preCacheSize` | `int` | `3 * 1024 * 1024` | The size to download. |
| `key` | `String?` | `null` | Cache key to re-use same cached data between app sessions. |

Controller methods:

```dart
await controller.clearCache();                  // delete all cached data
await controller.preCache(dataSource);          // start caching before playback
await controller.stopPreCache(dataSource);      // stop a running pre-cache
```

Android caches HLS and non-HLS sources the same way (ExoPlayer cache). On iOS, HLS streams are
played directly by `AVURLAsset` (keeps modern HLS variants such as fMP4/CMAF working) and other
sources use a caching player item.

| Feature | Android HLS | Android non-HLS | iOS HLS | iOS non-HLS |
|:--|:-:|:-:|:-:|:-:|
| Normal item cache | yes | yes | yes | yes |
| Pre-cache | yes | yes | no | yes |
| Stop pre-cache | yes | yes | no | yes |
