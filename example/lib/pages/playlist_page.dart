import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/utils.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistPage extends StatefulWidget {
  const PlaylistPage({super.key});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  static const BetterPlayerConfiguration _betterPlayerConfiguration = BetterPlayerConfiguration(
    aspectRatio: 16 / 9,
    fit: BoxFit.contain,
    showPlaceholderUntilPlay: true,
    subtitlesConfiguration: BetterPlayerSubtitlesConfiguration(fontSize: 10),
    deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
  );

  final GlobalKey<BetterPlayerPlaylistState> _betterPlayerPlaylistStateKey = GlobalKey();
  late final Future<List<BetterPlayerDataSource>> _dataSources = _createDataSources();

  BetterPlayerPlaylistController? get _playlistController =>
      _betterPlayerPlaylistStateKey.currentState?.betterPlayerPlaylistController;

  Future<List<BetterPlayerDataSource>> _createDataSources() async => [
    _createDataSource(Constants.sintelTrailerUrl, subtitles: await Utils.getExampleSubtitles()),
    _createDataSource(Constants.bunnyClipUrl),
    _createDataSource(Constants.butterflyUrl),
  ];

  BetterPlayerDataSource _createDataSource(String url, {List<BetterPlayerSubtitlesSource>? subtitles}) =>
      BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        url,
        subtitles: subtitles,
        placeholder: Image.network(Constants.placeholderUrl, fit: BoxFit.cover),
      );

  void _showCurrentIndex() {
    final int? index = _playlistController?.currentDataSourceIndex;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(index == null ? 'Nothing is playing' : 'Video ${index + 1} is playing')));
  }

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'Playlist',
    description: 'The next video starts when the current one ends. The controls are off while the video changes.',
    actions: [
      ExampleAction(
        icon: Icons.first_page,
        label: 'First video',
        onPressed: () => _playlistController?.setupDataSource(0),
      ),
      ExampleAction(
        icon: Icons.last_page,
        label: 'Last video',
        onPressed: () => _playlistController?.setupDataSource(2),
      ),
      ExampleAction(
        icon: Icons.pause,
        label: 'Pause',
        onPressed: () => unawaited(_playlistController?.betterPlayerController?.pause()),
      ),
      ExampleAction(icon: Icons.info_outline, label: 'Current video', onPressed: _showCurrentIndex),
      ExampleAction(
        icon: Icons.playlist_play,
        label: 'New playlist',
        onPressed: () => _playlistController?.setupDataSourceList([_createDataSource(Constants.beeUrl)]),
      ),
    ],
    children: [
      FutureBuilder<List<BetterPlayerDataSource>>(
        future: _dataSources,
        builder: (context, snapshot) {
          final List<BetterPlayerDataSource>? dataSources = snapshot.data;
          return PlayerFrame(
            child: dataSources == null
                ? const Center(child: CircularProgressIndicator())
                : BetterPlayerPlaylist(
                    key: _betterPlayerPlaylistStateKey,
                    betterPlayerConfiguration: _betterPlayerConfiguration,
                    betterPlayerPlaylistConfiguration: const BetterPlayerPlaylistConfiguration(),
                    betterPlayerDataSourceList: dataSources,
                  ),
          );
        },
      ),
    ],
  );
}
