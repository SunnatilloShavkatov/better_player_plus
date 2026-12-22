import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class HlsAudioPage extends StatefulWidget {
  const HlsAudioPage({super.key});

  @override
  State<HlsAudioPage> createState() => _HlsAudioPageState();
}

class _HlsAudioPageState extends State<HlsAudioPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.hlsAudioUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'HLS audio',
    description: 'Open the menu (three dots) and select Audio to change the audio track of the HLS stream.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
