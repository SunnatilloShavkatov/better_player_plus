import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class OverriddenAspectRatioPage extends StatefulWidget {
  const OverriddenAspectRatioPage({super.key});

  @override
  State<OverriddenAspectRatioPage> createState() => _OverriddenAspectRatioPageState();
}

class _OverriddenAspectRatioPageState extends State<OverriddenAspectRatioPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(aspectRatio: 16 / 9);
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.sintelTrailerUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    _betterPlayerController.setOverriddenAspectRatio(1);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Overridden aspect ratio',
    description: 'The 16:9 aspect ratio of the configuration is overridden with 1:1.',
    children: [PlayerFrame(aspectRatio: 1, child: BetterPlayer(controller: _betterPlayerController))],
  );
}
