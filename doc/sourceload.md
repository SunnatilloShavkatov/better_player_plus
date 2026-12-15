## Source load

`setupDataSource` returns a `Future`. Await it to know whether the source loaded:

```dart
try {
  await controller.setupDataSource(source);
  // loaded
} catch (error) {
  // url invalid or source failed to load
}
```

Reload the current source after an error with `await controller.retryDataSource();`. The
`exception` event is also sent on errors (see [Events](events.md)).
