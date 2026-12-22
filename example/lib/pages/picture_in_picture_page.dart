import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class PictureInPicturePage extends StatefulWidget {
  const PictureInPicturePage({super.key});

  @override
  State<PictureInPicturePage> createState() => _PictureInPicturePageState();
}

class _PictureInPicturePageState extends State<PictureInPicturePage> {
  late BetterPlayerController _betterPlayerController;
  final GlobalKey _betterPlayerKey = GlobalKey();

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.bigBuckBunnyUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    _betterPlayerController.setBetterPlayerGlobalKey(_betterPlayerKey);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Picture in Picture',
    description: 'The video keeps playing in a small window above other apps.',
    actions: [
      ExampleAction(
        icon: Icons.picture_in_picture_alt,
        label: 'Show PiP',
        onPressed: () => unawaited(_betterPlayerController.enablePictureInPicture(_betterPlayerKey)),
      ),
      ExampleAction(
        icon: Icons.close,
        label: 'Close PiP',
        onPressed: () => unawaited(_betterPlayerController.disablePictureInPicture()),
      ),
    ],
    children: [
      PlayerFrame(
        child: BetterPlayer(controller: _betterPlayerController, key: _betterPlayerKey),
      ),
    ],
  );
}
