## Enable/disable controls

Disable or enable the controls at runtime:

```dart
controller.setControlsEnabled(enabled: false);
```

Keep the controls always visible (they do not fade out):

```dart
controller.setControlsAlwaysVisible(controlsAlwaysVisible: true);
```

Show or hide them once:

```dart
controller.setControlsVisibility(isVisible: false);
```

Remove the controls from the start with `BetterPlayerControlsConfiguration(showControls: false)`.
Listen to visibility changes with `controller.controlsVisibilityStream`.
