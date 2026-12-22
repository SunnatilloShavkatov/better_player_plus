import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class ControllerControlsPage extends StatefulWidget {
  const ControllerControlsPage({super.key});

  @override
  State<ControllerControlsPage> createState() => _ControllerControlsPageState();
}

class _ControllerControlsPageState extends State<ControllerControlsPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.bigBuckBunnyUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Controller controls',
    description: 'BetterPlayerController controls the player without the player UI.',
    actions: [
      ExampleAction(icon: Icons.play_arrow, label: 'Play', onPressed: _betterPlayerController.play),
      ExampleAction(icon: Icons.pause, label: 'Pause', onPressed: _betterPlayerController.pause),
      ExampleAction(
        icon: Icons.visibility,
        label: 'Show controls',
        onPressed: () => _betterPlayerController.setControlsVisibility(isVisible: true),
      ),
      ExampleAction(
        icon: Icons.visibility_off,
        label: 'Hide controls',
        onPressed: () => _betterPlayerController.setControlsVisibility(isVisible: false),
      ),
    ],
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
