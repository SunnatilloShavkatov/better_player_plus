import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class NormalPlayerPage extends StatefulWidget {
  const NormalPlayerPage({super.key});

  @override
  State<NormalPlayerPage> createState() => _NormalPlayerPageState();
}

class _NormalPlayerPageState extends State<NormalPlayerPage> {
  late BetterPlayerController _betterPlayerController;
  late BetterPlayerDataSource _betterPlayerDataSource;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      autoPlay: true,
      looping: true,
      deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitDown, DeviceOrientation.portraitUp],
    );
    _betterPlayerDataSource = BetterPlayerDataSource(BetterPlayerDataSourceType.network, Constants.sintelTrailerUrl);
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(_betterPlayerDataSource));
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Normal player',
    description: 'Player which starts automatically and plays in a loop.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
