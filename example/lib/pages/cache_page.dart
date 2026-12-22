import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class CachePage extends StatefulWidget {
  const CachePage({super.key});

  @override
  State<CachePage> createState() => _CachePageState();
}

class _CachePageState extends State<CachePage> {
  late BetterPlayerController _betterPlayerController;
  late BetterPlayerDataSource _betterPlayerDataSource;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    _betterPlayerDataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.sintelTrailerUrl,
      cacheConfiguration: const BetterPlayerCacheConfiguration(
        useCache: true,
        preCacheSize: 10 * 1024 * 1024,

        ///Android only option to use cached video between app sessions
        key: 'testCacheKey',
      ),
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Cache',
    description:
        'Play the video, leave this page, turn the internet off and open the page again: the video plays from the cache.',
    actions: [
      ExampleAction(
        icon: Icons.play_arrow,
        label: 'Play video',
        onPressed: () => unawaited(_betterPlayerController.setupDataSource(_betterPlayerDataSource)),
      ),
      ExampleAction(
        icon: Icons.download,
        label: 'Start pre-cache',
        onPressed: () => unawaited(_betterPlayerController.preCache(_betterPlayerDataSource)),
      ),
      ExampleAction(
        icon: Icons.stop,
        label: 'Stop pre-cache',
        onPressed: () => unawaited(_betterPlayerController.stopPreCache(_betterPlayerDataSource)),
      ),
      ExampleAction(
        icon: Icons.delete_outline,
        label: 'Clear cache',
        onPressed: () => unawaited(_betterPlayerController.clearCache()),
      ),
    ],
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
