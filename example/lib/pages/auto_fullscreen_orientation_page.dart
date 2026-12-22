import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class AutoFullscreenOrientationPage extends StatefulWidget {
  const AutoFullscreenOrientationPage({super.key});

  @override
  State<AutoFullscreenOrientationPage> createState() => _AutoFullscreenOrientationPageState();
}

class _AutoFullscreenOrientationPageState extends State<AutoFullscreenOrientationPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      autoDetectFullscreenDeviceOrientation: true,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    _play(Constants.sintelTrailerUrl);
    super.initState();
  }

  void _play(String url) => unawaited(
    _betterPlayerController.setupDataSource(BetterPlayerDataSource(BetterPlayerDataSourceType.network, url)),
  );

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Auto fullscreen orientation',
    description: 'Open fullscreen: the player selects the aspect ratio and the device orientation.',
    actions: [
      ExampleAction(
        icon: Icons.stay_current_landscape,
        label: 'Horizontal video',
        onPressed: () => _play(Constants.sintelTrailerUrl),
      ),
      ExampleAction(
        icon: Icons.stay_current_portrait,
        label: 'Vertical video',
        onPressed: () => _play(Constants.verticalVideoUrl),
      ),
    ],
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
