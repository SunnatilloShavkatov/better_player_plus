import 'package:better_player_example/constants.dart';
import 'package:better_player_example/utils.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class BasicPlayerPage extends StatefulWidget {
  const BasicPlayerPage({super.key});

  @override
  State<BasicPlayerPage> createState() => _BasicPlayerPageState();
}

class _BasicPlayerPageState extends State<BasicPlayerPage> {
  // The web has no file system.
  final Future<String>? _filePath = kIsWeb ? null : Utils.getFileUrl(Constants.fileTestVideoUrl);

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Basic player',
    description: 'The simplest way to play a video: one factory method and a source.',
    children: [
      PlayerFrame(label: 'From a URL', child: BetterPlayer.network(Constants.bunnyClipUrl)),
      if (_filePath != null)
        FutureBuilder<String>(
          future: _filePath,
          builder: (context, snapshot) {
            final String? path = snapshot.data;
            return PlayerFrame(label: 'From a file', child: path == null ? const SizedBox() : BetterPlayer.file(path));
          },
        ),
    ],
  );
}
