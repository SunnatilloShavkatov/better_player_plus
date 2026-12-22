import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class NotificationPlayerPage extends StatefulWidget {
  const NotificationPlayerPage({super.key});

  @override
  State<NotificationPlayerPage> createState() => _NotificationPlayerPageState();
}

class _NotificationPlayerPageState extends State<NotificationPlayerPage> {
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
      notificationConfiguration: const BetterPlayerNotificationConfiguration(
        showNotification: true,
        title: 'Big Buck Bunny',
        author: 'Blender Foundation',
        imageUrl: Constants.placeholderUrl,
      ),
    );
    await _betterPlayerController.setupDataSource(dataSource);
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Notification player',
    description: 'Press play to show the player controls in the system notification.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
