import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class OverriddenDurationPage extends StatefulWidget {
  const OverriddenDurationPage({super.key});

  @override
  State<OverriddenDurationPage> createState() => _OverriddenDurationPageState();
}

class _OverriddenDurationPageState extends State<OverriddenDurationPage> {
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

      ///Play only 10 seconds of this video.
      overriddenDuration: const Duration(seconds: 10),
    );
    await _betterPlayerController.setupDataSource(dataSource);
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Overridden duration',
    description: 'The duration is overridden: only the first 10 seconds of the video are played.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
