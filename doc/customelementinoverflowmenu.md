## Custom element in overflow menu

Add your own items to the overflow (three dots) menu:

```dart
BetterPlayerControlsConfiguration(
  overflowMenuCustomItems: [
    BetterPlayerOverflowMenuItem(
      Icons.account_circle_rounded, // icon
      'Custom element',             // title
      () => debugPrint('Click!'),   // onClicked
    ),
  ],
)
```
