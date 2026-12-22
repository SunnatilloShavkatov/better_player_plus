import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class EventListenerPage extends StatefulWidget {
  const EventListenerPage({super.key});

  @override
  State<EventListenerPage> createState() => _EventListenerPageState();
}

class _EventListenerPageState extends State<EventListenerPage> {
  late BetterPlayerController _betterPlayerController;
  List<BetterPlayerEvent> events = [];
  final StreamController<DateTime> _eventStreamController = StreamController.broadcast();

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
    _betterPlayerController.addEventsListener(_handleEvent);
    super.initState();
  }

  @override
  void dispose() {
    unawaited(_eventStreamController.close());
    _betterPlayerController.removeEventsListener(_handleEvent);
    super.dispose();
  }

  void _handleEvent(BetterPlayerEvent event) {
    events.insert(0, event);

    ///Used to refresh only list of events
    _eventStreamController.add(DateTime.now());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Event listener')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ExamplePage.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ExampleDescription('Start the player to see its events, the latest one is on top.'),
                const SizedBox(height: 16),
                PlayerFrame(child: BetterPlayer(controller: _betterPlayerController)),
                const SizedBox(height: 8),
                Expanded(
                  child: StreamBuilder(
                    stream: _eventStreamController.stream,
                    builder: (context, snapshot) => ListView.separated(
                      itemCount: events.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) => _buildEvent(events[index]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildEvent(BetterPlayerEvent event) {
    final Map<String, dynamic>? parameters = event.parameters;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(event.betterPlayerEventType.name),
      subtitle: parameters == null || parameters.isEmpty ? null : Text('$parameters'),
    );
  }
}
