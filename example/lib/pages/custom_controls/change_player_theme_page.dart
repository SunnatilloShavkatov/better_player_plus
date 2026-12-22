import 'package:better_player_example/constants.dart';
import 'package:better_player_example/pages/custom_controls/custom_controls_widget.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class ChangePlayerThemePage extends StatefulWidget {
  const ChangePlayerThemePage({super.key});

  @override
  State<ChangePlayerThemePage> createState() => _ChangePlayerThemePageState();
}

class _ChangePlayerThemePageState extends State<ChangePlayerThemePage> {
  BetterPlayerTheme _playerTheme = BetterPlayerTheme.material;
  late BetterPlayerController _betterPlayerController = _createController();

  BetterPlayerController _createController() => BetterPlayerController(
    BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      controlsConfiguration: BetterPlayerControlsConfiguration(
        playerTheme: _playerTheme,
        customControlsBuilder: _playerTheme == BetterPlayerTheme.custom
            ? (controller, onControlsVisibilityChanged, controlsConfiguration) =>
                  CustomControlsWidget(controller: controller, onControlsVisibilityChanged: onControlsVisibilityChanged)
            : null,
      ),
    ),
    betterPlayerDataSource: BetterPlayerDataSource(BetterPlayerDataSourceType.network, Constants.bunnyClipUrl),
  );

  void _changeTheme(BetterPlayerTheme theme) => setState(() {
    _playerTheme = theme;
    // The key below replaces the player, and the removed player disposes its controller.
    _betterPlayerController = _createController();
  });

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Player theme',
    description: 'The player has Material and Cupertino controls, or you can build your own.',
    children: [
      PlayerFrame(
        child: BetterPlayer(key: ValueKey(_playerTheme), controller: _betterPlayerController),
      ),
      const SizedBox(height: 16),
      SegmentedButton<BetterPlayerTheme>(
        segments: const [
          ButtonSegment(value: BetterPlayerTheme.material, label: Text('Material')),
          ButtonSegment(value: BetterPlayerTheme.cupertino, label: Text('Cupertino')),
          ButtonSegment(value: BetterPlayerTheme.custom, label: Text('Custom')),
        ],
        selected: {_playerTheme},
        onSelectionChanged: (selection) => _changeTheme(selection.first),
      ),
    ],
  );
}
