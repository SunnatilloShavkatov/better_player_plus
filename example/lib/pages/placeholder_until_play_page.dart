import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class PlaceholderUntilPlayPage extends StatefulWidget {
  const PlaceholderUntilPlayPage({super.key});

  @override
  State<PlaceholderUntilPlayPage> createState() => _PlaceholderUntilPlayPageState();
}

class _PlaceholderUntilPlayPageState extends State<PlaceholderUntilPlayPage> {
  late BetterPlayerController _betterPlayerController;
  final StreamController<bool> _placeholderStreamController = StreamController.broadcast();
  bool _showPlaceholder = true;

  @override
  void dispose() {
    unawaited(_placeholderStreamController.close());
    super.dispose();
  }

  @override
  void initState() {
    final BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      fit: BoxFit.contain,
      placeholder: _buildVideoPlaceholder(),
      showPlaceholderUntilPlay: true,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.bigBuckBunnyUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    _betterPlayerController.addEventsListener((event) {
      if (event.betterPlayerEventType == BetterPlayerEventType.play && !_placeholderStreamController.isClosed) {
        _setPlaceholderVisibleState(false);
      }
    });
    super.initState();
  }

  void _setPlaceholderVisibleState(bool hidden) {
    _placeholderStreamController.add(hidden);
    _showPlaceholder = hidden;
  }

  ///_placeholderStreamController is used only to refresh video placeholder
  ///widget.
  Widget _buildVideoPlaceholder() => StreamBuilder<bool>(
    stream: _placeholderStreamController.stream,
    builder: (context, snapshot) =>
        _showPlaceholder ? Image.network(Constants.placeholderUrl, fit: BoxFit.cover) : const SizedBox(),
  );

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Placeholder until play',
    description: 'The placeholder is shown until the video starts.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
