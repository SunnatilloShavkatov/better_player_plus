import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class ControlsAlwaysVisiblePage extends StatefulWidget {
  const ControlsAlwaysVisiblePage({super.key});

  @override
  State<ControlsAlwaysVisiblePage> createState() => _ControlsAlwaysVisiblePageState();
}

class _ControlsAlwaysVisiblePageState extends State<ControlsAlwaysVisiblePage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_setupDataSource());
    super.initState();
  }

  Future<void> _setupDataSource() async {
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.bigBuckBunnyUrl,
    );
    await _betterPlayerController.setupDataSource(dataSource);
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Controls always visible',
    description: 'The controls can stay on the screen all the time.',
    actions: [
      ExampleAction(
        icon: Icons.push_pin_outlined,
        label: 'Toggle always visible',
        onPressed: () => _betterPlayerController.setControlsAlwaysVisible(
          controlsAlwaysVisible: !_betterPlayerController.controlsAlwaysVisible,
        ),
      ),
    ],
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
