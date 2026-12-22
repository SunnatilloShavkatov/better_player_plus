import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class HlsTracksPage extends StatefulWidget {
  const HlsTracksPage({super.key});

  @override
  State<HlsTracksPage> createState() => _HlsTracksPageState();
}

class _HlsTracksPageState extends State<HlsTracksPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.hlsTestStreamUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'HLS tracks',
    description: 'Video tracks come from the HLS stream. Open the menu (three dots) to select a quality.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
