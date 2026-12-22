import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class FadePlaceholderPage extends StatefulWidget {
  const FadePlaceholderPage({super.key});

  @override
  State<FadePlaceholderPage> createState() => _FadePlaceholderPageState();
}

class _FadePlaceholderPageState extends State<FadePlaceholderPage> {
  late BetterPlayerController _betterPlayerController;
  final StreamController<bool> _playController = StreamController.broadcast();

  @override
  void initState() {
    final BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      placeholder: _buildPlaceholder(),
      showPlaceholderUntilPlay: true,
      placeholderOnTop: false,
    );
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.sintelTrailerUrl,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(dataSource));
    _betterPlayerController.addEventsListener((event) {
      if (event.betterPlayerEventType == BetterPlayerEventType.play && !_playController.isClosed) {
        _playController.add(false);
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    unawaited(_playController.close());
    super.dispose();
  }

  Widget _buildPlaceholder() => StreamBuilder<bool>(
    stream: _playController.stream,
    builder: (context, snapshot) {
      final bool showPlaceholder = snapshot.data ?? true;
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 500),
        opacity: showPlaceholder ? 1.0 : 0.0,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.network(Constants.placeholderUrl, fit: BoxFit.cover),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Fade placeholder',
    description: 'The placeholder fades out when the video starts.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
