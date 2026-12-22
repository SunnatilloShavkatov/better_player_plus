import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class RotationAndFitPage extends StatefulWidget {
  const RotationAndFitPage({super.key});

  @override
  State<RotationAndFitPage> createState() => _RotationAndFitPageState();
}

class _RotationAndFitPageState extends State<RotationAndFitPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(aspectRatio: 1, rotation: 90);
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.sintelTrailerUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Rotation and fit',
    description: 'Video rotated by 90 degrees.',
    children: [PlayerFrame(aspectRatio: 1, child: BetterPlayer(controller: _betterPlayerController))],
  );
}
