import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/utils.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class SubtitlesPage extends StatefulWidget {
  const SubtitlesPage({super.key});

  @override
  State<SubtitlesPage> createState() => _SubtitlesPageState();
}

class _SubtitlesPageState extends State<SubtitlesPage> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      subtitlesConfiguration: BetterPlayerSubtitlesConfiguration(backgroundColor: Colors.green, fontSize: 20),
    );

    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    _betterPlayerController.addEventsListener((event) {
      if (event.betterPlayerEventType == BetterPlayerEventType.progress) {
        debugPrint('Current subtitle line: ${_betterPlayerController.renderedSubtitle}');
      }
    });
    unawaited(_setupDataSource());
    super.initState();
  }

  Future<void> _setupDataSource() async {
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.sintelTrailerUrl,
      subtitles: await Utils.getExampleSubtitles(),
    );
    await _betterPlayerController.setupDataSource(dataSource);
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Subtitles',
    description: 'Subtitles are loaded from a file and enabled by default. Open the menu (three dots) to change them.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
