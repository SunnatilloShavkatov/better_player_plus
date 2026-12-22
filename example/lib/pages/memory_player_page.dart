import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class MemoryPlayerPage extends StatefulWidget {
  const MemoryPlayerPage({super.key});

  @override
  State<MemoryPlayerPage> createState() => _MemoryPlayerPageState();
}

class _MemoryPlayerPageState extends State<MemoryPlayerPage> {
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
    final ByteData asset = await rootBundle.load('assets/${Constants.fileTestVideoUrl}');
    final List<int> bytes = Uint8List.sublistView(asset);
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource.memory(bytes, videoExtension: 'mp4');
    await _betterPlayerController.setupDataSource(dataSource);
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Memory player',
    description: 'Plays a video from a list of bytes. Here the bytes are read from an asset.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
